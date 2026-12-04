import '../../models/exercise_model.dart';
import 'format_keys.dart';
import 'position_keys.dart';

class ExerciseCatalog {
  ExerciseCatalog._();

  static String videoPath(String code) => 'assets/videos/$code.mp4';

  /// 10 daily videos in the APK: 7 warmups (every session) + 3 agility finishers.
  /// The other 21 position/skill videos download from Hostinger.
  static const bundledCodes = [
    'f4001', 'f4002', 'f4003',
    'f5001', 'f5002', 'f5003', 'f5004', 'f5005', 'f5006', 'f5007',
  ];

  static const rbCodes = ['f1001', 'f1002', 'f1003', 'f1004', 'f1005'];
  static const qbCodes = ['f2001', 'f2002', 'f2003', 'f2004', 'f2005'];
  static const wrCodes = ['f3001', 'f3002', 'f3003', 'f3004', 'f3005'];
  static const agilityCodes = ['f4001', 'f4002', 'f4003', 'f4004'];
  static const conditioningCodes = [
    'f5001', 'f5002', 'f5003', 'f5004', 'f5005', 'f5006', 'f5007',
  ];
  static const flagPullingCodes = ['f6001', 'f6002', 'f6003'];
  static const fundamentalsCodes = ['f7001', 'f8000'];

  static const athleticCodes = [
    ...agilityCodes,
    ...conditioningCodes,
    ...flagPullingCodes,
    ...fundamentalsCodes,
  ];

  /// 21 Hostinger videos, downloaded silently in this order.
  static const remoteDownloadOrder = [
    ...rbCodes,
    ...qbCodes,
    ...wrCodes,
    'f4004',
    ...flagPullingCodes,
    ...fundamentalsCodes,
  ];

  static bool isBundledInApk(String code) => bundledCodes.contains(code);

  static String? videoCodeFromAsset(String videoAsset) {
    final match = RegExp(r'/([a-zA-Z0-9_]+)\.mp4$').firstMatch(videoAsset);
    return match?.group(1);
  }

  static List<String> positionCodes(String positionKey) {
    switch (positionKey) {
      case PositionKeys.qb:
        return [...qbCodes, 'f7001', 'f8000'];
      case PositionKeys.wr:
        return [...wrCodes, 'f7001'];
      case PositionKeys.rb:
        return [...rbCodes];
      case PositionKeys.te:
        return [...wrCodes, 'f8000'];
      case PositionKeys.ol:
        return ['f8000', ...agilityCodes];
      case PositionKeys.dl:
      case PositionKeys.lb:
      case PositionKeys.cb:
      case PositionKeys.s:
        return [...flagPullingCodes, ...agilityCodes];
      case PositionKeys.k:
        return [...conditioningCodes, ...agilityCodes];
      case PositionKeys.ret:
        return [...rbCodes, ...wrCodes];
      default:
        return List<String>.from(athleticCodes);
    }
  }

  static List<String> relatedPositions(String position) {
    switch (position) {
      case PositionKeys.te:
        return [PositionKeys.te, PositionKeys.wr];
      case PositionKeys.ret:
        return [PositionKeys.ret, PositionKeys.rb, PositionKeys.wr];
      case PositionKeys.s:
        return [PositionKeys.s, PositionKeys.cb];
      default:
        return [position];
    }
  }

  static final List<ExerciseModel> catalog = [
    // --- RUNNING BACK ---
    _drill(
      id: 'rb_receive',
      code: 'f1001',
      name: 'Receiving the Football',
      nameAr: 'استلام الكرة ووضع اليدين',
      description:
          'Build a secure pocket so the ball stays tight to the torso after every exchange or catch.',
      descriptionAr:
          'تكوين جيب محكم لاستلام الكرة وتثبيتها على الجذع بعد كل تسليم أو التقاط.',
      position: PositionKeys.rb,
      category: 'footwork',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Keep both arms close to the body, not floating away from the ribs.',
        'Place the dominant arm across the stomach and the other across the chest.',
        'Cup the hands into an oval so the ball seats into the pocket, not the fingertips.',
        'Clamp the ball high and tight against the torso immediately after contact.',
      ],
      instructionsAr: [
        'أبقِ الذراعين قريبتين من الجسم وليس بعيدتين عن الأضلاع.',
        'ضع الذراع الأقوى عبر البطن والأخرى عبر الصدر.',
        'كوّن باليدين شكلاً بيضوياً حتى تستقر الكرة داخل الجيب وليس على أطراف الأصابع.',
        'اضغط الكرة فوراً في وضعية عالية محكمة على الجذع بعد التلامس.',
      ],
      mistakesEn: [
        'Catching with lazy fingers and a soft pocket.',
        'Letting the ball sit away from the body after the exchange.',
      ],
      mistakesAr: [
        'استلام رخو بأطراف الأصابع دون تكوين جيب.',
        'ترك الكرة بعيدة عن الجسم بعد التسليم.',
      ],
      safetyEn: 'Keep the chin up and eyes forward while the hands work.',
      safetyAr: 'أبقِ الذقن مرفوعاً والعينين للأمام أثناء عمل اليدين.',
    ),
    _drill(
      id: 'rb_2step',
      code: 'f1002',
      name: '2-Step Handoff',
      nameAr: 'تسليم الكرة بخطوتين',
      description:
          'Meet the quarterback after two steps, take a firm mesh, and accelerate north-south.',
      descriptionAr:
          'الالتقاء بصانع الألعاب بعد خطوتين، استلام حاسم، ثم الانطلاق للأمام.',
      position: PositionKeys.rb,
      category: 'footwork',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Align a few paces behind the quarterback, angled or straight, still behind the line.',
        'On the snap, both players move so paths cross after two quarterback steps.',
        'Present the oval pocket; the quarterback seats the ball firmly into the arms.',
        'Do not stop at the mesh — keep running through the exchange and finish the course.',
      ],
      instructionsAr: [
        'قف على بعد خطوات قصيرة خلف صانع الألعاب، بميل أو مباشرة، مع البقاء خلف خط البداية.',
        'عند الانطلاق يتحرك الاثنان حتى تتقاطع مساراتهما بعد خطوتي صانع الألعاب.',
        'قدّم جيب اليدين؛ يضع صانع الألعاب الكرة بقوة داخل الذراعين.',
        'لا تتوقف عند نقطة التسليم — أكمل الجري بعد الاستلام حتى نهاية المسار.',
      ],
      mistakesEn: [
        'Standing still at the mesh and losing momentum.',
        'A soft exchange that lets the ball bounce in the pocket.',
      ],
      mistakesAr: [
        'التوقف عند نقطة التسليم وفقدان الاندفاع.',
        'تسليم رخو يجعل الكرة تهتز داخل الجيب.',
      ],
      safetyEn: 'Keep the exchange in front of the body and watch the ball into the pocket.',
      safetyAr: 'اجعل التسليم أمام الجسم وراقب الكرة حتى تستقر في الجيب.',
    ),
    _drill(
      id: 'rb_3step',
      code: 'f1003',
      name: '3-Step Handoff',
      nameAr: 'تسليم الكرة بثلاث خطوات',
      description:
          'Take a deeper mesh after three quarterback steps, then tuck and explode.',
      descriptionAr:
          'تسليم أعمق بعد ثلاث خطوات من صانع الألعاب ثم حضن الكرة والانطلاق.',
      position: PositionKeys.rb,
      category: 'footwork',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Start close enough to reach the quarterback after three of their steps.',
        'Stay behind the line of scrimmage until the ball is secured.',
        'Receive a firm seat of the ball, then immediately high-and-tight tuck.',
        'Accelerate through the lane without dancing east-west.',
      ],
      instructionsAr: [
        'ابدأ قريباً بما يكفي للوصول إلى صانع الألعاب بعد ثلاث خطوات.',
        'ابقَ خلف خط البداية حتى تثبيت الكرة.',
        'استلم الكرة بقوة ثم احضنها فوراً في الوضعية العالية المحكمة.',
        'اندفع عبر الفجوة للأمام دون ركض جانبي.',
      ],
      mistakesEn: [
        'Crossing the line before the ball is away.',
        'Looking at defenders before the ball is tucked.',
      ],
      mistakesAr: [
        'تجاوز خط البداية قبل تثبيت الكرة.',
        'النظر إلى المدافعين قبل حضن الكرة.',
      ],
      safetyEn: 'Secure the ball before you raise your eyes to the field.',
      safetyAr: 'ثبّت الكرة قبل رفع عينيك إلى الملعب.',
    ),
    _drill(
      id: 'rb_fake',
      code: 'f1004',
      name: '1-Step Fake Handoff',
      nameAr: 'خداع التسليم بخطوة واحدة',
      description:
          'Sell a handoff after one step so the defense follows the back while the ball stays with the quarterback.',
      descriptionAr:
          'بيع خدعة التسليم بعد خطوة واحدة حتى يتبع الدفاع المهاجم الخلفي بينما تبقى الكرة مع صانع الألعاب.',
      position: PositionKeys.rb,
      category: 'footwork',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Start a few quick paces from the quarterback, on a slant or directly behind.',
        'Meet after one step and oversell the exchange with body lean and pocket.',
        'Continue the route as if you have the ball so the defense chases you.',
        'The quarterback rips the ball back and rolls the opposite way.',
      ],
      instructionsAr: [
        'ابدأ على بعد خطوات سريعة من صانع الألعاب، بميل أو من الخلف مباشرة.',
        'التقيا بعد خطوة واحدة وبالغ في تمثيل التسليم بميل الجسم والجيب.',
        'أكمل مسارك كأن الكرة معك حتى يلاحقك الدفاع.',
        'يسحب صانع الألعاب الكرة بسرعة وينطلق في الاتجاه المعاكس.',
      ],
      mistakesEn: [
        'A half-sell that tells the defense who has the ball.',
        'Stopping after the fake instead of finishing the decoy route.',
      ],
      mistakesAr: [
        'تمثيل ضعيف يكشف من يحمل الكرة.',
        'التوقف بعد الخدعة بدل إكمال مسار التمويه.',
      ],
      safetyEn: 'Keep the fake tight so there is no collision at the mesh.',
      safetyAr: 'اجعل الخدعة محكمة حتى لا يحدث اصطدام عند نقطة التسليم.',
    ),
    _drill(
      id: 'rb_stretch',
      code: 'f1005',
      name: 'Stretch Fake Handoff',
      nameAr: 'خدعة التسليم الممدود',
      description:
          'Sell a stretch exchange at arm length, then continue the wide path as a decoy.',
      descriptionAr:
          'بيع تسليم ممدود على امتداد الذراع ثم متابعة المسار العرضي كتمويه.',
      position: PositionKeys.rb,
      category: 'footwork',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Start a few yards away so you can reach the quarterback quickly behind the line.',
        'The quarterback extends the ball into your pocket as if tucking a stretch play.',
        'Lean and run as if you secured it; do not peek back at the ball.',
        'Finish the wide route so the defense is pulled off the quarterback.',
      ],
      instructionsAr: [
        'ابدأ على بعد ياردات قليلة حتى تصل بسرعة إلى صانع الألعاب خلف الخط.',
        'يمد صانع الألعاب الكرة إلى جيبك كأن التسليم حقيقي في لعب عرضي.',
        'مِل وانطلق كأنك استلمت الكرة، ولا تلتفت إليها.',
        'أكمل المسار العرضي حتى يُسحب الدفاع بعيداً عن صانع الألعاب.',
      ],
      mistakesEn: [
        'Looking at the quarterback after the fake.',
        'A loose mesh that does not look like a real stretch handoff.',
      ],
      mistakesAr: [
        'النظر إلى صانع الألعاب بعد الخدعة.',
        'تسليم فضفاض لا يشبه التسليم الحقيقي.',
      ],
      safetyEn: 'Communicate the fake before the play so nobody collides.',
      safetyAr: 'اتفق على الخدعة قبل التنفيذ حتى لا يحدث اصطدام.',
    ),

    // --- QUARTERBACK ---
    _drill(
      id: 'qb_release',
      code: 'f2001',
      name: 'Grip and Release',
      nameAr: 'القبضة والإطلاق الصحيح',
      description:
          'Lock a laces-up grip, high elbow slot, and a full wrist snap for a tight spiral.',
      descriptionAr:
          'تثبيت القبضة على الخيوط، رفع المرفق، وإطلاق المعصم بالكامل للحصول على دوران محكم.',
      position: PositionKeys.qb,
      category: 'throwing',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Spin the ball so the laces are on top. Thumb under, fingers on the laces.',
        'Raise the ball to the ear-hole, not down by the hip.',
        'Square the shoulders to the target, then step with the opposite foot.',
        'Follow through past the release and pop the wrist down for spiral.',
      ],
      instructionsAr: [
        'أدر الكرة حتى تكون الخيوط للأعلى. الإبهام من الأسفل والأصابع على الخيوط.',
        'ارفع الكرة إلى مستوى الأذن وليس بجانب الورك.',
        'وجّه الكتفين نحو الهدف ثم اخطُ بالقدم المعاكسة لذراع الرمي.',
        'أكمل المتابعة بعد الإطلاق واثنِ المعصم للأسفل للحصول على الدوران.',
      ],
      mistakesEn: [
        'Sidearm slinging that drops the elbow.',
        'Stopping the arm at the release instead of following through.',
      ],
      mistakesAr: [
        'الرمي الجانبي الذي يخفض المرفق.',
        'إيقاف الذراع عند الإطلاق بدل المتابعة الكاملة.',
      ],
      safetyEn: 'Warm the shoulder and do not force max distance on the first throws.',
      safetyAr: 'أحمِ الكتف ولا تُجبر أقصى مسافة من أول رميات.',
    ),
    _drill(
      id: 'qb_under_snap',
      code: 'f2002',
      name: 'Under-Center Snap',
      nameAr: 'استلام الكرة من تحت المركز',
      description:
          'Hands ready under the center for a firm placement snap, no toss.',
      descriptionAr:
          'اليدان جاهزتان تحت لاعب الوسط لاستلام حاسم بدون رمي.',
      position: PositionKeys.qb,
      category: 'throwing',
      level: 'beginner',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Line up directly behind the center, knees bent, hands open under the tail.',
        'On hike, the center carries the ball through the legs into your hands.',
        'There is no toss — it is a firm placement into the pocket.',
        'Bring the ball to the throwing shoulder immediately and get your eyes up.',
      ],
      instructionsAr: [
        'قف مباشرة خلف لاعب الوسط، الركبتان مثنيتان واليدان مفتوحتان تحت الكرة.',
        'عند الإشارة يحمل لاعب الوسط الكرة بين الساقين ويضعها في يديك.',
        'لا يوجد رمي — بل وضع حاسم داخل اليدين.',
        'ارفع الكرة فوراً إلى كتف الرمي وافتح عينيك إلى الملعب.',
      ],
      mistakesEn: [
        'Soft hands that let the snap bounce.',
        'Standing tall before the ball arrives.',
      ],
      mistakesAr: [
        'يدان رخوتان تجعلان التسليم يهتز.',
        'الوقوف منتصباً قبل وصول الكرة.',
      ],
      safetyEn: 'Keep the head behind the ball so nobody crosses the line early.',
      safetyAr: 'أبقِ الرأس خلف الكرة حتى لا يتجاوز أحد خط البداية مبكراً.',
    ),
    _drill(
      id: 'qb_shotgun',
      code: 'f2003',
      name: 'Shotgun Snap Catch',
      nameAr: 'التقاط تسليم الشوتغن',
      description:
          'Catch a shotgun snap from five yards, then reset the throwing platform.',
      descriptionAr:
          'التقاط تسليم الشوتغن من خمس ياردات ثم إعادة منصة الرمي.',
      position: PositionKeys.qb,
      category: 'throwing',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Stand about five yards behind the center, knees bent, hands a target.',
        'The center looks back and shoots the ball between the legs.',
        'Catch with two hands, then immediately load to the throwing shoulder.',
        'Practice several distances so the snap strength matches your depth.',
      ],
      instructionsAr: [
        'قف على بعد نحو خمس ياردات خلف لاعب الوسط، الركبتان مثنيتان واليدان هدفاً واضحاً.',
        'ينظر لاعب الوسط للخلف ويقذف الكرة بين الساقين.',
        'التقط بكلتا اليدين ثم ارفع الكرة فوراً إلى كتف الرمي.',
        'تمرّن على مسافات مختلفة حتى تتناسب قوة التسليم مع عمق وقوفك.',
      ],
      mistakesEn: [
        'One-hand stabbing at the snap.',
        'Dropping the eyes and missing the catch.',
      ],
      mistakesAr: [
        'محاولة التقاط التسليم بيد واحدة.',
        'خفض العينين وإضاعة الالتقاط.',
      ],
      safetyEn: 'Start at short depth until the snap is accurate.',
      safetyAr: 'ابدأ بعمق قصير حتى يصبح التسليم دقيقاً.',
    ),
    _drill(
      id: 'qb_3step',
      code: 'f2004',
      name: '3-Step Drop',
      nameAr: 'التراجع بثلاث خطوات',
      description:
          'Drop three quick steps after the snap, square up, and throw.',
      descriptionAr:
          'تراجع ثلاث خطوات سريعة بعد التسليم ثم وجّه الكتفين وارمِ.',
      position: PositionKeys.qb,
      category: 'throwing',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Start under center, knees bent, hands ready.',
        'After the snap, shuffle back three steps, straight or on a slight angle.',
        'Find the target, open the shoulders, step into the throw.',
        'Use this drop to practice pump fakes and looking off a defender.',
      ],
      instructionsAr: [
        'ابدأ تحت المركز، الركبتان مثنيتان واليدان جاهزتان.',
        'بعد التسليم تراجع ثلاث خطوات، مباشرة أو بزاوية خفيفة.',
        'حدد الهدف، افتح الكتفين، ثم اخطُ داخل الرمية.',
        'استخدم هذا التراجع للتدريب على الخداع بالنظر أو بحركة الرمي الوهمية.',
      ],
      mistakesEn: [
        'High-knee backpedaling instead of a smooth drop.',
        'Throwing before the front foot is planted.',
      ],
      mistakesAr: [
        'التراجع بركب مرتفعة بدل الانزلاق السلس.',
        'الرمي قبل تثبيت القدم الأمامية.',
      ],
      safetyEn: 'Clear the grass behind you before every drop.',
      safetyAr: 'تأكد من خلو المساحة خلفك قبل كل تراجع.',
    ),
    _drill(
      id: 'qb_rollout',
      code: 'f2005',
      name: 'Rollout Pass',
      nameAr: 'الرمي مع الانطلاق الجانبي',
      description:
          'Roll out after the snap, square the hips, and throw on the move.',
      descriptionAr:
          'الانطلاق الجانبي بعد التسليم، توجيه الوركين، والرمي أثناء الحركة.',
      position: PositionKeys.qb,
      category: 'throwing',
      level: 'intermediate',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'From under center or shotgun, take a rounded three-step shuffle to the side.',
        'Keep the ball in two hands until you are ready to throw.',
        'Square the shoulders to the target, especially when rolling to the non-throwing side.',
        'Practice rolling both directions so the weak side feels natural.',
      ],
      instructionsAr: [
        'من تحت المركز أو الشوتغن خذ ثلاث خطوات مقوّسة إلى الجانب.',
        'أبقِ الكرة بكلتا اليدين حتى لحظة الرمي.',
        'وجّه الكتفين نحو الهدف، خاصة عند الانطلاق عكس ذراع الرمي.',
        'تمرّن على الاتجاهين حتى يصبح الجانب الأضعف طبيعياً.',
      ],
      mistakesEn: [
        'Throwing across the body without turning the hips.',
        'Sprinting so fast you cannot plant.',
      ],
      mistakesAr: [
        'الرمي عبر الجسم دون دوران الوركين.',
        'الركض بسرعة تمنع تثبيت القدم.',
      ],
      safetyEn: 'Plant before you release so the knee stays in line.',
      safetyAr: 'ثبّت القدم قبل الإطلاق حتى تبقى الركبة في مسارها.',
    ),

    // --- WIDE RECEIVER ---
    _drill(
      id: 'wr_slant',
      code: 'f3001',
      name: 'Slant Route',
      nameAr: 'مسار السلانت',
      description:
          'Sell vertical for a few yards, then cut 45 degrees inside for a quick catch.',
      descriptionAr:
          'بِع الجري العمودي لعدة ياردات ثم اقطع 45 درجة للداخل لالتقاط سريع.',
      position: PositionKeys.wr,
      category: 'route_running',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Line up on the line of scrimmage on either side of the quarterback.',
        'Sprint two to three yards, then plant the outside foot and cut 45 degrees inside.',
        'Keep the pad level low through the break so the defender stumbles.',
        'Show the hands late and catch the ball in front of the numbers.',
      ],
      instructionsAr: [
        'قف على خط البداية على أحد جانبي صانع الألعاب.',
        'انطلق ياردتين إلى ثلاث ثم اغرس القدم الخارجية واقطع 45 درجة للداخل.',
        'أبقِ الجسم منخفضاً عند القطع حتى يختل توازن المدافع.',
        'أظهر اليدين متأخراً والتقط الكرة أمام الصدر.',
      ],
      mistakesEn: [
        'Rounding the cut instead of planting.',
        'Catching into the body instead of the hands.',
      ],
      mistakesAr: [
        'تقويس القطع بدل غرس القدم.',
        'حضن الكرة بالصدر بدل الالتقاط باليدين.',
      ],
      safetyEn: 'Decelerate after the catch before you turn upfield.',
      safetyAr: 'خفف السرعة بعد الالتقاط قبل الدوران للأمام.',
    ),
    _drill(
      id: 'wr_comeback',
      code: 'f3002',
      name: 'Comeback Route',
      nameAr: 'مسار العودة',
      description:
          'Drive to a set depth, plant, and work back one yard to the ball.',
      descriptionAr:
          'انطلق إلى عمق متفق عليه، اغرس القدم، ثم ارجع ياردة نحو الكرة.',
      position: PositionKeys.wr,
      category: 'route_running',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Agree the depth with the quarterback before the snap.',
        'Sprint to that mark, plant, and turn back one yard.',
        'Come back to the ball; do not drift away from the throw.',
        'After the catch, pivot and get upfield immediately.',
      ],
      instructionsAr: [
        'اتفق على العمق مع صانع الألعاب قبل الانطلاق.',
        'انطلق إلى تلك العلامة، اغرس القدم، ثم ارجع ياردة للخلف.',
        'ارجع نحو الكرة ولا تبتعد عن مسار الرمية.',
        'بعد الالتقاط دُر فوراً وانطلق للأمام.',
      ],
      mistakesEn: [
        'Stopping without a hard plant.',
        'Drifting away from the quarterback after the break.',
      ],
      mistakesAr: [
        'التوقف دون غرس حاد للقدم.',
        'الابتعاد عن صانع الألعاب بعد القطع.',
      ],
      safetyEn: 'Keep the knees bent on the plant to protect the joints.',
      safetyAr: 'أبقِ الركبتين مثنيتين عند الغرس لحماية المفاصل.',
    ),
    _drill(
      id: 'wr_out',
      code: 'f3003',
      name: '5-Yard Out',
      nameAr: 'مسار الأوت من 5 ياردات',
      description:
          'Stem vertical five yards, then break 90 degrees to the sideline.',
      descriptionAr:
          'اجرِ عمودياً خمس ياردات ثم اقطع 90 درجة نحو خط التماس.',
      position: PositionKeys.wr,
      category: 'route_running',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Align with enough space from the sideline to finish the out.',
        'Sprint five yards, plant the inside foot, and break 90 degrees outside.',
        'Run parallel to the line of scrimmage until the ball arrives.',
        'Catch facing the quarterback, then turn up the sideline.',
      ],
      instructionsAr: [
        'قف بمسافة كافية عن خط التماس لإكمال القطع للخارج.',
        'انطلق خمس ياردات، اغرس القدم الداخلية، واقطع 90 درجة للخارج.',
        'اركض موازياً لخط البداية حتى تصل الكرة.',
        'التقط وأنت مواجه لصانع الألعاب ثم انطلق على الخط.',
      ],
      mistakesEn: [
        'Breaking inside instead of to the sideline.',
        'Rounding the 90-degree cut.',
      ],
      mistakesAr: [
        'القطع للداخل بدل خط التماس.',
        'تقويس قطع التسعين درجة.',
      ],
      safetyEn: 'Stay in bounds; plant before you look for the ball.',
      safetyAr: 'ابقَ داخل الملعب واغرس القدم قبل البحث عن الكرة.',
    ),
    _drill(
      id: 'wr_fly',
      code: 'f3004',
      name: 'Fly Route',
      nameAr: 'المسار العمودي العميق',
      description:
          'Take the top off the defense: sprint vertical and track the ball over the shoulder.',
      descriptionAr:
          'اسحب الدفاع للعمق: انطلق عمودياً وتتبع الكرة فوق الكتف.',
      position: PositionKeys.wr,
      category: 'route_running',
      level: 'intermediate',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Release vertical and do not throttle down.',
        'Near the target depth, look over the shoulder without stopping the feet.',
        'Track the ball, then attack it at the highest point.',
        'Keep running through the catch.',
      ],
      instructionsAr: [
        'انطلق عمودياً ولا تخفف السرعة.',
        'قرب العمق المطلوب انظر فوق الكتف دون إيقاف القدمين.',
        'تتبع الكرة ثم انقضّ عليها في أعلى نقطة.',
        'استمر في الجري أثناء الالتقاط.',
      ],
      mistakesEn: [
        'Raising the hands too early.',
        'Stopping the feet just before the catch.',
      ],
      mistakesAr: [
        'رفع اليدين مبكراً جداً.',
        'إيقاف القدمين قبل الالتقاط مباشرة.',
      ],
      safetyEn: 'Land balanced after a high-point catch.',
      safetyAr: 'اهبط بتوازن بعد الالتقاط العالي.',
    ),
    _drill(
      id: 'wr_chair',
      code: 'f3005',
      name: 'Chair Route',
      nameAr: 'مسار الكرسي',
      description:
          'Run an out, then add a second 90-degree cut up the sideline.',
      descriptionAr:
          'نفّذ مسار أوت ثم أضف قطعة ثانية 90 درجة للأعلى على خط التماس.',
      position: PositionKeys.wr,
      category: 'route_running',
      level: 'intermediate',
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Sprint about five yards, then break 90 degrees toward the sideline.',
        'After the out, plant again and cut 90 degrees upfield.',
        'Sell the first catch with the hands so the defender sits on the out.',
        'Stay low on both cuts so the second break is explosive.',
      ],
      instructionsAr: [
        'انطلق نحو خمس ياردات ثم اقطع 90 درجة نحو خط التماس.',
        'بعد الأوت اغرس مجدداً واقطع 90 درجة للأمام.',
        'مثّل الالتقاط في القطع الأول حتى يجلس المدافع على الأوت.',
        'ابقَ منخفضاً في القطعتين حتى تكون الثانية انفجارية.',
      ],
      mistakesEn: [
        'Rounding either of the two cuts.',
        'Standing up after the first break.',
      ],
      mistakesAr: [
        'تقويس أي من القطعتين.',
        'الارتفاع بعد القطع الأول.',
      ],
      safetyEn: 'Make two controlled plants; do not throw the body into the cut.',
      safetyAr: 'اجعل الغرستين مسيطرتين ولا ترمِ الجسم داخل القطع.',
    ),

    // --- AGILITY (bundled) ---
    _drill(
      id: 'ag_4corner',
      code: 'f4001',
      name: '4-Corner Drill',
      nameAr: 'تمرين الأركان الأربعة',
      description:
          'Backpedal, shuffle, sprint, and shuffle around a four-cone square.',
      descriptionAr:
          'ركض للخلف ثم انزلاق ثم انطلاق ثم انزلاق حول مربع من أربعة أقماع.',
      position: PositionKeys.athletic,
      category: 'agility',
      equipmentEn: '4 cones',
      equipmentAr: '4 أقماع',
      instructionsEn: [
        'Set four cones in a square about five yards apart.',
        'Backpedal from cone 1 to cone 2 without looking backward.',
        'Shuffle to cone 3, sprint to cone 4, then shuffle back to the start.',
        'Stay low, pump the arms, and never cross the feet on shuffles.',
      ],
      instructionsAr: [
        'ضع أربعة أقماع في مربع بنحو خمس ياردات بين كل قمع.',
        'اركض للخلف من القمع 1 إلى 2 دون النظر إلى الخلف.',
        'انزلق إلى القمع 3، انطلق إلى 4، ثم انزلق عائداً للبداية.',
        'ابقَ منخفضاً، حرّك الذراعين، ولا تقاطع القدمين أثناء الانزلاق.',
      ],
      mistakesEn: [
        'Crossing the feet on the shuffle.',
        'Standing tall through the direction changes.',
      ],
      mistakesAr: [
        'تقاطع القدمين أثناء الانزلاق.',
        'الوقوف منتصباً عند تغيير الاتجاه.',
      ],
      safetyEn: 'Use a dry field and keep the square small until the pattern is clean.',
      safetyAr: 'استخدم أرضاً جافة وصغّر المربع حتى يصبح المسار نظيفاً.',
    ),
    _drill(
      id: 'ag_zigzag',
      code: 'f4002',
      name: 'Zigzag Cone Drill',
      nameAr: 'تمرين الأقماع المتعرجة',
      description:
          'Cut through staggered cones to train sharp route breaks.',
      descriptionAr:
          'القطع بين أقماع متعرجة لتدريب تغيير الاتجاه الحاد.',
      position: PositionKeys.athletic,
      category: 'agility',
      equipmentEn: '6 cones',
      equipmentAr: '6 أقماع',
      instructionsEn: [
        'Build two staggered rows of three cones about ten yards long.',
        'Sprint to the first staggered cone, plant the outside foot, and cut.',
        'Repeat through every cone at a fast but controlled pace.',
        'Do not cross the feet on the cuts.',
      ],
      instructionsAr: [
        'كوّن صفين متعرجين من ثلاثة أقماع بطول نحو عشر ياردات.',
        'انطلق إلى أول قمع متعرج، اغرس القدم الخارجية، واقطع.',
        'كرر ذلك عبر كل الأقماع بسرعة مسيطر عليها.',
        'لا تقاطع القدمين عند القطع.',
      ],
      mistakesEn: [
        'All-out sprinting that makes the cuts sloppy.',
        'Rounding around the cones.',
      ],
      mistakesAr: [
        'الركض بأقصى سرعة فيفسد القطع.',
        'الدوران حول الأقماع بدل القطع الحاد.',
      ],
      safetyEn: 'Plant on the outside foot and keep the surface dry.',
      safetyAr: 'اغرس على القدم الخارجية وحافظ على الأرض جافة.',
    ),
    _drill(
      id: 'ag_footfire',
      code: 'f4003',
      name: 'Foot Fire',
      nameAr: 'الخطوات السريعة في المكان',
      description:
          'Chop the feet between two cones to build quickness and stamina.',
      descriptionAr:
          'خطوات قصيرة سريعة بين قمعين لبناء سرعة القدمين والتحمل.',
      position: PositionKeys.athletic,
      category: 'agility',
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Place two cones just outside the feet, slightly wider than the shoulders.',
        'Chop the feet back and forth on the ground; do not kick the heels up.',
        'Pump the arms in time with the feet.',
        'Increase speed as the pattern stays centered between the cones.',
      ],
      instructionsAr: [
        'ضع قمعين خارج القدمين بعرض أكبر قليلاً من الكتفين.',
        'حرّك القدمين ذهاباً وإياباً على الأرض دون ركل الكعب للأعلى.',
        'حرّك الذراعين مع إيقاع القدمين.',
        'زد السرعة مع بقاء الحركة في منتصف القمعين.',
      ],
      mistakesEn: [
        'Running in place with high heels instead of chopping.',
        'Drifting outside the cones.',
      ],
      mistakesAr: [
        'الجري في المكان بالكعب العالي بدل الخطوات القصيرة.',
        'الخروج عن القمعين.',
      ],
      safetyEn: 'Stay on the balls of the feet and keep the knees soft.',
      safetyAr: 'ابقَ على مقدمة القدمين مع ركبتين لينتين.',
    ),
    _drill(
      id: 'ag_box',
      code: 'f4004',
      name: 'Lateral Box Drill',
      nameAr: 'تمرين الصندوق الجانبي',
      description:
          'Shuffle in and out of a one-yard box, then sprint out the front.',
      descriptionAr:
          'انزلاق داخل صندوق ياردة ثم خارجه، وبعدها انطلاق من الأمام.',
      position: PositionKeys.athletic,
      category: 'agility',
      equipmentEn: '4 cones',
      equipmentAr: '4 أقماع',
      instructionsEn: [
        'Set four cones one yard apart in a square.',
        'Start left of the box, shuffle in so both feet enter, then shuffle back out.',
        'Shuffle through to the far side, back to center, then sprint out the front.',
        'Never stop between direction changes; stay low and pump the arms.',
      ],
      instructionsAr: [
        'ضع أربعة أقماع على بعد ياردة في مربع.',
        'ابدأ يسار الصندوق، انزلق للداخل بكلتا القدمين ثم اخرج.',
        'انزلق للجهة الأخرى ثم إلى المنتصف ثم انطلق من الأمام.',
        'لا تتوقف بين تغييرات الاتجاه؛ ابقَ منخفضاً وحرّك الذراعين.',
      ],
      mistakesEn: [
        'Stopping inside the box.',
        'Crossing the feet on the shuffle.',
      ],
      mistakesAr: [
        'التوقف داخل الصندوق.',
        'تقاطع القدمين أثناء الانزلاق.',
      ],
      safetyEn: 'Keep the box small until the pattern is automatic.',
      safetyAr: 'أبقِ الصندوق صغيراً حتى يصبح المسار تلقائياً.',
    ),

    // --- CONDITIONING (bundled) ---
    _drill(
      id: 'cd_highknees',
      code: 'f5001',
      name: 'High Knees',
      nameAr: 'رفع الركبتين',
      description:
          'Drive the knees to the chest over a short course to raise the heart rate.',
      descriptionAr:
          'رفع الركبتين إلى الصدر على مسار قصير لرفع نبض القلب.',
      position: PositionKeys.athletic,
      category: 'warmup',
      durationSeconds: 30,
      restSeconds: 15,
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Mark a start and a finish five to ten yards apart.',
        'Jog while driving each knee to at least 90 degrees.',
        'Chest up, eyes forward, arms pumping.',
        'Touch the ground only briefly before switching legs.',
      ],
      instructionsAr: [
        'حدد بداية ونهاية على بعد 5 إلى 10 ياردات.',
        'اركض مع رفع كل ركبة إلى 90 درجة على الأقل.',
        'الصدر مرفوع، العينان للأمام، والذراعان تتحركان.',
        'لامس الأرض لحظة قصيرة ثم بدّل الساق.',
      ],
      mistakesEn: [
        'Leaning back and swinging the knees low.',
        'Doing the drill already exhausted.',
      ],
      mistakesAr: [
        'الميل للخلف ورفع الركبة بشكل منخفض.',
        'أداء التمرين في حالة إرهاق شديد.',
      ],
      safetyEn: 'Land softly; this is a warmup, not a race.',
      safetyAr: 'اهبط بلطف؛ هذا إحماء وليس سباقاً.',
    ),
    _drill(
      id: 'cd_lunges',
      code: 'f5002',
      name: 'Walking Lunges',
      nameAr: 'الطعنات المتحركة',
      description:
          'Long walking lunges to load the quads, glutes, and core.',
      descriptionAr:
          'طعنات طويلة متحركة لتحميل الفخذين والأرداف والجذع.',
      position: PositionKeys.athletic,
      category: 'warmup',
      durationSeconds: 40,
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Step into a lunge with the front thigh near parallel and the back knee hovering.',
        'Opposite arm forward on each step.',
        'Push through the front heel and switch legs until the finish cone.',
        'Keep both knees tracking straight, never collapsing inward.',
      ],
      instructionsAr: [
        'اخطُ في طعنة بحيث يقترب الفخذ الأمامي من التوازي وتبقى الركبة الخلفية معلّقة.',
        'الذراع المعاكسة للأمام مع كل خطوة.',
        'ادفع بكعب القدم الأمامية وبدّل الساقين حتى قمع النهاية.',
        'اجعل الركبتين في مسار مستقيم دون انهيار للداخل.',
      ],
      mistakesEn: [
        'The back knee slamming the ground.',
        'Knees caving inward.',
      ],
      mistakesAr: [
        'اصطدام الركبة الخلفية بالأرض.',
        'انهيار الركبتين للداخل.',
      ],
      safetyEn: 'Start slow and never let the front knee collapse.',
      safetyAr: 'ابدأ ببطء ولا تدع الركبة الأمامية تنهار.',
    ),
    _drill(
      id: 'cd_buttkicks',
      code: 'f5003',
      name: 'Butt Kicks',
      nameAr: 'ركل الكعب للخلف',
      description:
          'Kick the heels to the glutes to open the quads before speed work.',
      descriptionAr:
          'ركل الكعب إلى الأرداف لفتح عضلة الفخذ الأمامية قبل تمارين السرعة.',
      position: PositionKeys.athletic,
      category: 'warmup',
      durationSeconds: 30,
      restSeconds: 15,
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Run with an upright chest and eyes up.',
        'Drive each heel all the way to the glute.',
        'Pump the arms; this is a full stride, not a shuffle.',
        'Favor complete range of motion over racing the cone.',
      ],
      instructionsAr: [
        'اركض والصدر مستقيم والعينان للأمام.',
        'أوصل كل كعب إلى الأرداف بالكامل.',
        'حرّك الذراعين؛ هذه خطوة كاملة وليست انزلاقاً.',
        'اهتم باكتمال الحركة قبل السرعة إلى القمع.',
      ],
      mistakesEn: [
        'Tiny heel lifts that do not stretch the quad.',
        'Hunching the shoulders.',
      ],
      mistakesAr: [
        'رفع الكعب قليلاً دون إطالة الفخذ.',
        'تقويس الكتفين.',
      ],
      safetyEn: 'Technique first, then speed.',
      safetyAr: 'التكنيك أولاً ثم السرعة.',
    ),
    _drill(
      id: 'cd_quicksteps',
      code: 'f5004',
      name: 'Quick Steps',
      nameAr: 'الخطوات الخاطفة',
      description:
          'Short chopping steps from cone to cone to train fast feet.',
      descriptionAr:
          'خطوات قصيرة خاطفة من قمع إلى قمع لتدريب سرعة القدمين.',
      position: PositionKeys.athletic,
      category: 'warmup',
      durationSeconds: 25,
      restSeconds: 20,
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Athletic stance: knees bent, weight on the balls of the feet, eyes up.',
        'Take the smallest, fastest steps you can while pumping the arms.',
        'Travel all the way through the finish cone.',
        'Stay snappy; this is cardio and foot speed together.',
      ],
      instructionsAr: [
        'وقفة رياضية: ركبتان مثنيتان، الوزن على مقدمة القدمين، العينان للأمام.',
        'خذ أصغر وأسرع خطوات ممكنة مع تحريك الذراعين.',
        'أكمل حتى قمع النهاية.',
        'أبقِ الحركة حادة؛ هذا تحمل وسرعة قدمين معاً.',
      ],
      mistakesEn: [
        'Long strides that kill the chop.',
        'Dropping the eyes to the feet.',
      ],
      mistakesAr: [
        'خطوات طويلة تلغي التقطيع السريع.',
        'النظر إلى القدمين.',
      ],
      safetyEn: 'Keep the surface dry and land on the balls of the feet.',
      safetyAr: 'حافظ على الأرض جافة واهبط على مقدمة القدمين.',
    ),
    _drill(
      id: 'cd_sumo',
      code: 'f5005',
      name: 'Sumo Squats',
      nameAr: 'سكوات السومو',
      description:
          'Wide-stance squats with 45-degree toes to load the inner thighs and glutes.',
      descriptionAr:
          'سكوات بقاعدة واسعة وأصابع بزاوية 45 درجة لتحميل الفخذ الداخلي والأرداف.',
      position: PositionKeys.athletic,
      category: 'warmup',
      durationSeconds: 40,
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Step wide, toes out about 45 degrees.',
        'Sit the hips down until they are near parallel, core tight.',
        'Press through the heels back to stance, then rotate and repeat toward the finish.',
        'Keep the knees stacked over the toes.',
      ],
      instructionsAr: [
        'اتخذ خطوة واسعة مع فتح الأصابع بنحو 45 درجة.',
        'اخفض الوركين حتى يقتربا من التوازي مع شد الجذع.',
        'ادفع بالكعبين للوقوف ثم كرر حتى النهاية.',
        'أبقِ الركبتين فوق الأصابع.',
      ],
      mistakesEn: [
        'Knees collapsing inward.',
        'Rising onto the toes.',
      ],
      mistakesAr: [
        'انهيار الركبتين للداخل.',
        'الارتفاع على أصابع القدم.',
      ],
      safetyEn: 'Do not bounce at the bottom; control the sit.',
      safetyAr: 'لا ترتد في الأسفل؛ سيطر على الهبوط.',
    ),
    _drill(
      id: 'cd_karaoke',
      code: 'f5006',
      name: 'Karaoke',
      nameAr: 'تمرين الكاريوكي',
      description:
          'Crossover steps sideways to open the hips and sharpen lateral feet.',
      descriptionAr:
          'خطوات تقاطع جانبية لفتح الوركين وشحذ القدمين.',
      position: PositionKeys.athletic,
      category: 'warmup',
      durationSeconds: 30,
      restSeconds: 15,
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Face sideways with the lead foot toward the finish.',
        'Cross the trail foot in front, then behind, rotating the hips each time.',
        'Arms out for balance; core tight.',
        'Repeat both directions and add speed only after the pattern is clean.',
      ],
      instructionsAr: [
        'قف جانبياً والقدم الأمامية نحو النهاية.',
        'قاطع بالقدم الخلفية من الأمام ثم من الخلف مع دوران الوركين في كل مرة.',
        'الذراعان مفتوحتان للتوازن والجذع مشدود.',
        'كرر الاتجاهين وزِد السرعة فقط بعد إتقان الشكل.',
      ],
      mistakesEn: [
        'Skipping the hip turn.',
        'Looking down at the feet.',
      ],
      mistakesAr: [
        'تجاهل دوران الوركين.',
        'النظر إلى القدمين.',
      ],
      safetyEn: 'Start slow; this drill is easy to trip on when rushed.',
      safetyAr: 'ابدأ ببطء؛ هذا التمرين سهل التعثر عند الاستعجال.',
    ),
    _drill(
      id: 'cd_scoop',
      code: 'f5007',
      name: 'High Knees + Scoop',
      nameAr: 'رفع الركبة مع الإطالة',
      description:
          'Walk a high-knee pull then scoop the grass for a hamstring stretch.',
      descriptionAr:
          'امشِ مع سحب الركبة ثم امسك الأرض بجانب القدم لإطالة الفخذ الخلفي.',
      position: PositionKeys.athletic,
      category: 'warmup',
      durationSeconds: 45,
      equipmentEn: '2 cones',
      equipmentAr: 'قمعان',
      instructionsEn: [
        'Walk, pulling one knee to the chest with both hands.',
        'Plant that heel with the toe up, then scoop the grass on both sides of the foot.',
        'Keep the planted leg straight for a full hamstring stretch.',
        'Switch sides all the way to the finish cone.',
      ],
      instructionsAr: [
        'امشِ مع سحب ركبة واحدة إلى الصدر بكلتا اليدين.',
        'ازرع الكعب والأصابع للأعلى ثم امسح الأرض على جانبي القدم.',
        'أبقِ الساق المزروعة مستقيمة لإطالة كاملة.',
        'بدّل الجانبين حتى قمع النهاية.',
      ],
      mistakesEn: [
        'Rushing the scoop and losing balance.',
        'Bending the planted knee.',
      ],
      mistakesAr: [
        'الاستعجال في الإطالة وفقدان التوازن.',
        'ثني الركبة المزروعة.',
      ],
      safetyEn: 'Hold a knee and shin if balance is hard; do not force the fold.',
      safetyAr: 'أمسك الركبة والساق إن صعب التوازن ولا تجبر الانحناء.',
    ),

    // --- FLAG PULLING ---
    _drill(
      id: 'fg_tunnel',
      code: 'f6001',
      name: 'Tunnel Flag Pull',
      nameAr: 'سحب العلم من النفق',
      description:
          'Stationary pullers use the inside hand only while a ball-carrier runs the tunnel.',
      descriptionAr:
          'يسحب الواقفون العلم باليد الداخلية فقط بينما يمر حامل الكرة عبر النفق.',
      position: PositionKeys.cb,
      category: 'flag_pulling',
      durationSeconds: 40,
      restSeconds: 20,
      equipmentEn: 'Flag belts',
      equipmentAr: 'أحزمة أعلام',
      instructionsEn: [
        'Form two parallel lines of pullers facing the same way, about five feet apart.',
        'The ball-carrier sprints the tunnel; pullers stay planted.',
        'Use only the inside hand and rip the flag at the belt base, straight down.',
        'Eyes on the flags, not the runner’s face.',
      ],
      instructionsAr: [
        'كوّن صفين متوازيين من الساحبين في نفس الاتجاه، على بعد نحو خمسة أقدام.',
        'ينطلق حامل الكرة عبر النفق؛ الساحبون يبقون ثابتين.',
        'استخدم اليد الداخلية فقط واسحب العلم من قاعدة الحزام للأسفل.',
        'العينان على الأعلام وليس على وجه العدّاء.',
      ],
      mistakesEn: [
        'Turning the body to cheat with the outside hand.',
        'Grabbing the middle of the flag instead of the clip.',
      ],
      mistakesAr: [
        'لف الجسم لاستخدام اليد الخارجية.',
        'الإمساك بمنتصف العلم بدل القاعدة.',
      ],
      safetyEn: 'No wrapping the runner; flags only.',
      safetyAr: 'ممنوع احتضان العدّاء؛ الأعلام فقط.',
    ),
    _drill(
      id: 'fg_zigzag',
      code: 'f6002',
      name: 'Zigzag Flag Pull',
      nameAr: 'سحب العلم المتعرج',
      description:
          'Break down at each staggered player and rip both flags with two hands.',
      descriptionAr:
          'تباطأ عند كل لاعب متعرج واسحب العلمين بكلتا اليدين.',
      position: PositionKeys.cb,
      category: 'flag_pulling',
      durationSeconds: 45,
      restSeconds: 20,
      equipmentEn: 'Flag belts',
      equipmentAr: 'أحزمة أعلام',
      instructionsEn: [
        'Stagger two lines of stationary teammates about five yards apart, hands on hips.',
        'Sprint to the first, break down, square up, and pull both flags.',
        'Sprint to the next staggered player and repeat until the end.',
        'Sink the hips and chop the feet as you arrive.',
      ],
      instructionsAr: [
        'رتّب صفين متعرجين من الزملاء الثابتين على بعد نحو خمس ياردات، اليدان على الخصر.',
        'انطلق إلى الأول، تباطأ، واجه، واسحب العلمين.',
        'انطلق إلى التالي وكرر حتى النهاية.',
        'اخفض الوركين وقطّع الخطوات عند الوصول.',
      ],
      mistakesEn: [
        'Lunging without breaking down.',
        'Reaching with one hand for one flag.',
      ],
      mistakesAr: [
        'الاندفاع دون تباطؤ.',
        'التمدد بيد واحدة لعلم واحد.',
      ],
      safetyEn: 'Stay low; do not dive at the waist.',
      safetyAr: 'ابقَ منخفضاً ولا تغطس نحو الخصر.',
    ),
    _drill(
      id: 'fg_cone',
      code: 'f6003',
      name: 'Cone 1-on-1 Flag Pull',
      nameAr: 'سحب العلم واحد ضد واحد',
      description:
          'Two players sprint around a cone square and meet for a live flag pull.',
      descriptionAr:
          'ينطلق لاعبان حول مربع أقماع ويلتقيان في سحب علم مباشر.',
      position: PositionKeys.lb,
      category: 'flag_pulling',
      durationSeconds: 40,
      restSeconds: 25,
      equipmentEn: '4 cones and flag belts',
      equipmentAr: '4 أقماع وأحزمة أعلام',
      instructionsEn: [
        'Make a ten-yard square. Ball-carrier at one corner, defender at the opposite corner.',
        'Both sprint around the cone in front of them, then meet in the middle.',
        'The defender squares up and rips both flags; the runner may juke or spin.',
        'Shrink the square for younger players or add a second defender for a harder rep.',
      ],
      instructionsAr: [
        'كوّن مربعاً من عشر ياردات. حامل الكرة في ركن والمدافع في الركن المقابل.',
        'ينطلق الاثنان حول القمع أمامهما ثم يلتقيان في المنتصف.',
        'يواجه المدافع ويسحب العلمين؛ يجوز للعدّاء المراوغة أو الدوران.',
        'صغّر المربع للمبتدئين أو أضف مدافعاً ثانياً لزيادة الصعوبة.',
      ],
      mistakesEn: [
        'Overrunning the ball-carrier.',
        'Flag guarding by the runner.',
      ],
      mistakesAr: [
        'تجاوز حامل الكرة دون تباطؤ.',
        'حماية العلم بطريقة غير قانونية من العدّاء.',
      ],
      safetyEn: 'No wrapping or pushing; flags and space only.',
      safetyAr: 'ممنوع الإمساك أو الدفع؛ الأعلام والمساحة فقط.',
    ),

    // --- FUNDAMENTALS (bundled) ---
    _drill(
      id: 'fun_throw',
      code: 'f7001',
      name: 'How to Throw a Football',
      nameAr: 'كيف ترمي كرة القدم الأمريكية',
      description:
          'Laces grip, high slot, step to the target, and a full follow-through spiral.',
      descriptionAr:
          'قبضة الخيوط، رفع الذراع، خطوة نحو الهدف، ومتابعة كاملة لدوران الكرة.',
      position: PositionKeys.athletic,
      category: 'throwing',
      durationSeconds: 50,
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Laces on top, thumb under the ball, two to four fingers on the laces.',
        'Bring the ball to the ear, not a sidearm slot.',
        'Step with the opposite foot toward the target, then throw through.',
        'Snap the wrist down on release; fingertips leave last. Short throws release nearer the ear; deep balls a bit farther back.',
      ],
      instructionsAr: [
        'الخيوط للأعلى، الإبهام أسفل الكرة، وإصبعان إلى أربعة على الخيوط.',
        'ارفع الكرة إلى الأذن وليس من الجانب.',
        'اخطُ بالقدم المعاكسة نحو الهدف ثم ارْمِ حتى نهاية الحركة.',
        'اثنِ المعصم للأسفل عند الإطلاق؛ أطراف الأصابع آخر ما يلمس الكرة. الرميات القصيرة أقرب للأذن والعميقة أبعد قليلاً للخلف.',
      ],
      mistakesEn: [
        'Sidearm throws that stress the shoulder.',
        'Stopping the arm at the ball like a broken golf swing.',
      ],
      mistakesAr: [
        'الرمي الجانبي الذي يجهد الكتف.',
        'إيقاف الذراع عند الكرة كضربة غولف ناقصة.',
      ],
      safetyEn: 'Start with short throws. Do not chase distance until the spiral is consistent.',
      safetyAr: 'ابدأ برميات قصيرة ولا تسعَ للمسافة حتى يثبت الدوران.',
    ),
    _drill(
      id: 'fun_snap',
      code: 'f8000',
      name: 'How to Snap a Football',
      nameAr: 'كيف تسلّم الكرة من الوسط',
      description:
          'Square or staggered stance, one or two hands, under-center placement or shotgun shot.',
      descriptionAr:
          'وقفة مربعة أو متقدمة، بيد أو يدين، تسليم تحت المركز أو قذف شوتغن.',
      position: PositionKeys.athletic,
      category: 'blocking',
      durationSeconds: 50,
      equipmentEn: 'Football',
      equipmentAr: 'كرة قدم أمريكية',
      instructionsEn: [
        'Feet outside the shoulders, knees bent, head behind the ball so you are not offside.',
        'One-hand or two-hand grip; two hands press the palms into the ball for a tighter spiral.',
        'On hike, carry the ball through the legs into the quarterback’s hands — a placement, not a toss.',
        'For shotgun, look back between the legs and shoot the ball five to ten yards with a full follow-through.',
      ],
      instructionsAr: [
        'القدمان خارج الكتفين، الركبتان مثنيتان، والرأس خلف الكرة حتى لا تكون متسللاً.',
        'قبضة بيد أو يدين؛ اليدان تضغطان على الكرة لدوران أوضح.',
        'عند الإشارة مرّر الكرة بين الساقين إلى يدي صانع الألعاب — وضع وليس رمياً.',
        'في الشوتغن انظر للخلف بين الساقين واقذف الكرة خمس إلى عشر ياردات مع متابعة كاملة.',
      ],
      mistakesEn: [
        'The head crossing the line before the snap.',
        'A weak follow-through on shotgun snaps.',
      ],
      mistakesAr: [
        'تجاوز الرأس لخط البداية قبل التسليم.',
        'متابعة ضعيفة في تسليم الشوتغن.',
      ],
      safetyEn: 'Keep the knees bent so you can block or release after the snap.',
      safetyAr: 'أبقِ الركبتين مثنيتين حتى تستطيع الحماية أو الانطلاق بعد التسليم.',
    ),
  ];

  static List<ExerciseModel> getFiltered({
    required String format,
    required String position,
    required String level,
    String category = 'all',
  }) {
    final related = relatedPositions(position);
    return catalog.where((e) {
      final matchFormat = e.format == 'both' ||
          e.format == format ||
          (format == FormatKeys.flag && e.format != FormatKeys.tackle) ||
          (format == FormatKeys.tackle && e.format != FormatKeys.flag);

      final matchPosition = e.targetPosition == 'all' ||
          e.targetPosition == PositionKeys.athletic ||
          related.contains(e.targetPosition);

      final matchLevel = e.skillLevel == 'all' || e.skillLevel == level;
      final matchCategory = category == 'all' || e.category == category;
      return matchFormat && matchPosition && matchLevel && matchCategory;
    }).toList();
  }

  static ExerciseModel _drill({
    required String id,
    required String code,
    required String name,
    required String nameAr,
    required String description,
    required String descriptionAr,
    required String position,
    required String category,
    required String equipmentEn,
    required String equipmentAr,
    required List<String> instructionsEn,
    required List<String> instructionsAr,
    required List<String> mistakesEn,
    required List<String> mistakesAr,
    required String safetyEn,
    required String safetyAr,
    String format = 'both',
    String level = 'all',
    int sets = 4,
    int reps = 4,
    int durationSeconds = 45,
    int restSeconds = 25,
  }) {
    return ExerciseModel(
      id: id,
      name: name,
      nameAr: nameAr,
      description: description,
      descriptionAr: descriptionAr,
      format: format,
      targetPosition: position,
      skillLevel: level,
      category: category,
      sets: sets,
      reps: reps,
      durationSeconds: durationSeconds,
      restSeconds: restSeconds,
      equipmentEn: equipmentEn,
      equipmentAr: equipmentAr,
      instructionsEn: instructionsEn,
      instructionsAr: instructionsAr,
      commonMistakesEn: mistakesEn,
      commonMistakesAr: mistakesAr,
      safetyNotesEn: safetyEn,
      safetyNotesAr: safetyAr,
      videoAsset: videoPath(code),
    );
  }
}
