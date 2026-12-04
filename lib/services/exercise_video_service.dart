import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../core/constants/exercise_catalog.dart';
import '../core/constants/hostinger_config.dart';
import 'video_playback_error_logger.dart';

enum VideoLocalStatus { ready, downloading, missing, failed }

class _DownloadPaused implements Exception {
  @override
  String toString() => 'download-paused-for-priority';
}

/// Silent parallel download (4 at a time) of the 21 remote videos.
/// Complete files are skipped. Incomplete .part files resume.
class ExerciseVideoService {
  static const _minValidBytes = 8 * 1024;
  static const _cacheSubdir = 'exercise_videos';
  static const _retriesPerVideo = 3;
  static const _maxConcurrentHttp = 4;

  static Directory? _cacheDir;
  static http.Client? _httpClient;
  static bool _initialized = false;
  static bool _queueRunning = false;
  static bool _queueRestartRequested = false;
  static String? _foregroundCode;
  static final Map<String, Completer<File>> _waiters = {};
  static final Map<String, double> _progress = {};
  static final Map<String, VideoLocalStatus> _status = {};
  static final StreamController<String> _updates =
      StreamController<String>.broadcast();

  static Stream<String> get updates => _updates.stream;

  static VideoLocalStatus statusOf(String videoCode) =>
      _status[videoCode] ?? VideoLocalStatus.missing;

  static double progressOf(String videoCode) => _progress[videoCode] ?? 0;

  static http.Client get _client => _httpClient ??= http.Client();

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await cacheDirectory();
      debugPrint('[ExerciseVideo] جاهز — تنزيل صامت بالترتيب');
    } catch (e, st) {
      debugPrint('[ExerciseVideo] تهيئة فشلت: $e\n$st');
    }
  }

  static Future<Directory> cacheDirectory() async {
    if (_cacheDir != null) return _cacheDir!;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$_cacheSubdir');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  static Future<File> cacheFile(String videoCode) async {
    final dir = await cacheDirectory();
    return File('${dir.path}/$videoCode.mp4');
  }

  static Future<File> _partFile(String videoCode) async {
    final dir = await cacheDirectory();
    return File('${dir.path}/$videoCode.mp4.part');
  }

  static Future<File> _okFile(String videoCode) async {
    final dest = await cacheFile(videoCode);
    return File('${dest.path}.ok');
  }

  static bool isValidFile(File file) {
    if (!file.existsSync()) return false;
    final len = file.lengthSync();
    if (len < _minValidBytes) return false;
    try {
      final raf = file.openSync(mode: FileMode.read);
      final header = Uint8List(12);
      final read = raf.readIntoSync(header);
      raf.closeSync();
      if (read < 8) return false;
      return header[4] == 0x66 &&
          header[5] == 0x74 &&
          header[6] == 0x79 &&
          header[7] == 0x70;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _deleteInvalid(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }

  static Future<void> _markComplete(String videoCode) async {
    final ok = await _okFile(videoCode);
    if (!ok.existsSync()) {
      await ok.writeAsString('ok', flush: true);
    }
    _status[videoCode] = VideoLocalStatus.ready;
    _progress[videoCode] = 1;
  }

  static Future<bool> isCached(String videoCode) async {
    if (ExerciseCatalog.isBundledInApk(videoCode)) return true;
    final dest = await cacheFile(videoCode);
    final ok = await _okFile(videoCode);
    if (ok.existsSync() && isValidFile(dest)) {
      _status[videoCode] = VideoLocalStatus.ready;
      _progress[videoCode] = 1;
      return true;
    }

    if (dest.existsSync()) {
      if (ok.existsSync() && !isValidFile(dest)) {
        await _deleteInvalid(dest);
        await _deleteInvalid(ok);
        return false;
      }
      final expected = await _remoteContentLength(videoCode);
      if (expected != null &&
          dest.lengthSync() == expected &&
          isValidFile(dest)) {
        await _markComplete(videoCode);
        return true;
      }
      final part = await _partFile(videoCode);
      await _deleteInvalid(part);
      try {
        await dest.rename(part.path);
        debugPrint(
          '[ExerciseVideo] ملف غير مكتمل $videoCode — سيُستكمل من ${part.lengthSync()} بايت',
        );
      } catch (_) {
        await _deleteInvalid(dest);
      }
    }
    return false;
  }

  static Future<int?> _remoteContentLength(String videoCode) async {
    for (final url in HostingerConfig.trainingVideoUrls(videoCode)) {
      try {
        final response = await _client.head(Uri.parse(url)).timeout(
          const Duration(seconds: 12),
        );
        if (response.statusCode == 200 || response.statusCode == 206) {
          return int.tryParse(response.headers['content-length'] ?? '');
        }
      } catch (_) {}
    }
    return null;
  }

  static Future<File> resolvePlayableFile(String videoCode) async {
    if (ExerciseCatalog.isBundledInApk(videoCode)) {
      final dest = await cacheFile(videoCode);
      final file = await _materializeBundledAsset(videoCode, dest);
      _status[videoCode] = VideoLocalStatus.ready;
      return file;
    }

    if (await isCached(videoCode)) {
      return cacheFile(videoCode);
    }
    return ensureDownloaded(videoCode);
  }

  static Future<File> ensureDownloaded(String videoCode) async {
    if (ExerciseCatalog.isBundledInApk(videoCode)) {
      return resolvePlayableFile(videoCode);
    }
    if (await isCached(videoCode)) {
      return cacheFile(videoCode);
    }

    final existing = _waiters[videoCode];
    if (existing != null) return existing.future;

    final completer = Completer<File>();
    _waiters[videoCode] = completer;
    _status[videoCode] = VideoLocalStatus.downloading;
    _progress[videoCode] = 0;
    _emit(videoCode);

    () async {
      try {
        final file = await _downloadViaHttp(videoCode);
        await _markComplete(videoCode);
        if (!completer.isCompleted) completer.complete(file);
      } catch (e, st) {
        if (e is _DownloadPaused) {
          _status[videoCode] = VideoLocalStatus.missing;
          debugPrint('[ExerciseVideo] أُوقف $videoCode لإعطاء أولوية للتمرين المفتوح');
        } else {
          debugPrint('[ExerciseVideo] فشل التنزيل: $videoCode.mp4 — $e\n$st');
          unawaited(
            VideoPlaybackErrorLogger.log(
              videoCode: videoCode,
              stage: 'download',
              error: e,
              stackTrace: st,
              isBundled: false,
              player: 'http',
            ),
          );
          _status[videoCode] = VideoLocalStatus.failed;
        }
        if (!completer.isCompleted) completer.completeError(e, st);
      } finally {
        _waiters.remove(videoCode);
        _emit(videoCode);
      }
    }();

    return completer.future;
  }

  static Future<File> _downloadViaHttp(String videoCode) async {
    final dest = await cacheFile(videoCode);
    final part = await _partFile(videoCode);
    final urls = HostingerConfig.trainingVideoUrls(videoCode);
    Object? lastError;

    for (var i = 0; i < urls.length; i++) {
      final url = urls[i];
      try {
        return await _downloadUrlToCache(videoCode, url, part, dest);
      } catch (e) {
        if (e is _DownloadPaused) rethrow;
        lastError = e;
        debugPrint('[ExerciseVideo] رابط فشل $url: $e');
        if (i < urls.length - 1) {
          await _deleteInvalid(part);
        }
      }
    }
    throw StateError('تعذّر تنزيل $videoCode: $lastError');
  }

  static Future<File> _downloadUrlToCache(
    String videoCode,
    String url,
    File part,
    File dest,
  ) async {
    if (_foregroundCode != null && _foregroundCode != videoCode) {
      throw _DownloadPaused();
    }
    var existingLen = 0;
    if (part.existsSync()) {
      existingLen = part.lengthSync();
      if (existingLen > 0 && existingLen < 512) {
        await _deleteInvalid(part);
        existingLen = 0;
      }
    }

    final request = http.Request('GET', Uri.parse(url));
    request.headers['Connection'] = 'keep-alive';
    if (existingLen > 0) {
      request.headers['Range'] = 'bytes=$existingLen-';
    }

    final response = await _client.send(request).timeout(
      const Duration(seconds: 45),
    );

    final code = response.statusCode;
    final resumeOk = existingLen > 0 && code == 206;
    final fullOk = code == 200;
    if (!resumeOk && !fullOk) {
      throw StateError('HTTP $code');
    }

    final startAt = resumeOk ? existingLen : 0;
    if (!resumeOk && part.existsSync()) {
      await _deleteInvalid(part);
    }

    final totalHeader = response.headers['content-length'];
    final contentLen = int.tryParse(totalHeader ?? '');
    final total = resumeOk && contentLen != null
        ? startAt + contentLen
        : contentLen;

    if (_foregroundCode != null && _foregroundCode != videoCode) {
      throw _DownloadPaused();
    }
    final sink = part.openWrite(
      mode: resumeOk ? FileMode.append : FileMode.write,
    );
    var received = startAt;
    try {
      await for (final chunk in response.stream) {
        if (_foregroundCode != null && _foregroundCode != videoCode) {
          throw _DownloadPaused();
        }
        sink.add(chunk);
        received += chunk.length;
        if (total != null && total > 0) {
          _progress[videoCode] = (received / total).clamp(0.0, 0.99);
        }
        _status[videoCode] = VideoLocalStatus.downloading;
        _emit(videoCode);
      }
    } catch (e) {
      await sink.flush();
      await sink.close();
      debugPrint(
        '[ExerciseVideo] توقف $videoCode عند $received بايت — سيُستكمل لاحقاً',
      );
      rethrow;
    }
    await sink.flush();
    await sink.close();

    if (total != null && received < total) {
      throw StateError('تنزيل ناقص $received/$total');
    }
    if (!isValidFile(part)) {
      await _deleteInvalid(part);
      throw StateError('الملف ليس MP4 صالحاً من $url');
    }
    if (dest.existsSync()) {
      await _deleteInvalid(dest);
    }
    await part.rename(dest.path);
    _progress[videoCode] = 1;
    return dest;
  }

  static void _emit(String code) {
    if (!_updates.isClosed) _updates.add(code);
  }

  static Future<File> prioritizeDownload(String videoCode) async {
    await init();
    if (await isCached(videoCode)) {
      return resolvePlayableFile(videoCode);
    }
    _foregroundCode = videoCode;
    _queueRestartRequested = true;
    _status[videoCode] = VideoLocalStatus.downloading;
    _emit(videoCode);
    debugPrint('[ExerciseVideo] أولوية للتمرين المفتوح: $videoCode');
    try {
      return await ensureDownloaded(videoCode);
    } finally {
      if (_foregroundCode == videoCode) {
        _foregroundCode = null;
      }
      unawaited(startSilentSequentialDownload());
    }
  }

  /// Silent 4-at-a-time download of the 21 Hostinger videos.
  static Future<void> startSilentSequentialDownload() async {
    await init();
    if (_queueRunning) return;
    _queueRunning = true;
    debugPrint('[ExerciseVideo] بدء الطابور الصامت (4 بالتوازي)');
    try {
      do {
        _queueRestartRequested = false;
        while (_foregroundCode != null) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
        }
        final pending = <String>[];
        for (final code in ExerciseCatalog.remoteDownloadOrder) {
          if (await isCached(code)) continue;
          pending.add(code);
        }
        if (pending.isEmpty) {
          debugPrint('[ExerciseVideo] كل الفيديوهات جاهزة');
          break;
        }
        debugPrint('[ExerciseVideo] تنزيل ${pending.length} فيديو × $_maxConcurrentHttp');
        await _downloadHttpBatch(pending);
      } while (_queueRestartRequested || _foregroundCode != null);
      debugPrint('[ExerciseVideo] الطابور الصامت انتهى');
    } finally {
      _queueRunning = false;
    }
  }

  static Future<void> _downloadHttpBatch(List<String> codes) async {
    if (codes.isEmpty) return;
    var next = 0;
    Future<void> worker() async {
      while (!_queueRestartRequested) {
        while (_foregroundCode != null) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          if (_queueRestartRequested) return;
        }
        final i = next++;
        if (i >= codes.length) return;
        final code = codes[i];
        if (await isCached(code)) continue;
        var done = false;
        for (var attempt = 1; attempt <= _retriesPerVideo && !done; attempt++) {
          try {
            await ensureDownloaded(code);
            done = true;
          } catch (e) {
            if (e is _DownloadPaused) break;
            debugPrint(
              '[ExerciseVideo] محاولة $attempt/$_retriesPerVideo فشلت لـ $code: $e',
            );
            if (attempt < _retriesPerVideo) {
              await Future<void>.delayed(Duration(seconds: 2 * attempt));
            }
          }
        }
      }
    }

    await Future.wait(
      List.generate(
        _maxConcurrentHttp.clamp(1, codes.length),
        (_) => worker(),
      ),
    );
  }

  static Future<void> startBackgroundPrefetch({
    String? positionKey,
    String? formatKey,
    String? levelKey,
    int? currentDay,
  }) {
    return startSilentSequentialDownload();
  }

  static Future<File> _materializeBundledAsset(
    String videoCode,
    File dest,
  ) async {
    final assetPath = ExerciseCatalog.videoPath(videoCode);
    final byteData = await rootBundle.load(assetPath);
    final expectedLen = byteData.lengthInBytes;

    if (dest.existsSync() &&
        dest.lengthSync() == expectedLen &&
        isValidFile(dest)) {
      return dest;
    }

    await _deleteInvalid(dest);
    await dest.writeAsBytes(
      byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        expectedLen,
      ),
      flush: true,
    );
    if (!isValidFile(dest)) {
      throw StateError('أصل الفيديو تالف أو غير موجود: $assetPath');
    }
    return dest;
  }
}
