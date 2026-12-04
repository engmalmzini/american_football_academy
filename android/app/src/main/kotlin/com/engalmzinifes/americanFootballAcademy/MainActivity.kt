package com.engalmzinifes.americanFootballAcademy

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory(
                "gk/exercise_video",
                ExerciseVideoFactory(flutterEngine.dartExecutor.binaryMessenger),
            )
    }
}
