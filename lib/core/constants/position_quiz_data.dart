import 'position_keys.dart';

class PositionQuizQuestion {
  final String questionEn;
  final String questionAr;
  final List<PositionQuizOption> options;

  const PositionQuizQuestion({
    required this.questionEn,
    required this.questionAr,
    required this.options,
  });
}

class PositionQuizOption {
  final String textEn;
  final String textAr;
  final String recommendedPosition;

  const PositionQuizOption({
    required this.textEn,
    required this.textAr,
    required this.recommendedPosition,
  });
}

class PositionQuizData {
  PositionQuizData._();

  static const List<PositionQuizQuestion> questions = [
    PositionQuizQuestion(
      questionEn: 'What is your primary athletic strength on the field?',
      questionAr: 'ما هي قوتك الرياضية الأساسية في الملعب؟',
      options: [
        PositionQuizOption(
          textEn: 'Reading plays & precise throwing accuracy',
          textAr: 'قراءة اللعب والدقة الفائقة في التمرير',
          recommendedPosition: PositionKeys.qb,
        ),
        PositionQuizOption(
          textEn: 'Top-end sprint speed & catching airborne passes',
          textAr: 'السرعة العالية في الانطلاق والتقاط التمريرات',
          recommendedPosition: PositionKeys.wr,
        ),
        PositionQuizOption(
          textEn: 'Quick lateral cuts, ball security & agility',
          textAr: 'القطع الجانبي السريع وحماية الكرة والرشاقة',
          recommendedPosition: PositionKeys.rb,
        ),
        PositionQuizOption(
          textEn: 'Aggressive pass coverage, flag pulling & deflections',
          textAr: 'التغطية الدفاعية القوية وسحب العلم وقطع الكرات',
          recommendedPosition: PositionKeys.cb,
        ),
      ],
    ),
    PositionQuizQuestion(
      questionEn: 'What role do you naturally enjoy during team sports?',
      questionAr: 'ما الدور الذي تستمتع به طبيعياً في الألعاب الجماعية؟',
      options: [
        PositionQuizOption(
          textEn: 'Field General / Leader making calls',
          textAr: 'قائد الفريق صانع القرارات والاستراتيجيات',
          recommendedPosition: PositionKeys.qb,
        ),
        PositionQuizOption(
          textEn: 'Playmaker scoring touchdowns in open field',
          textAr: 'صانع الألعاب الاستعراضي ومسجل نقاط الهبوط',
          recommendedPosition: PositionKeys.wr,
        ),
        PositionQuizOption(
          textEn: 'Defensive Anchor shutting down opponent receivers',
          textAr: 'الجدار الدفاعي الذي يوقف هجمات المنافس',
          recommendedPosition: PositionKeys.lb,
        ),
        PositionQuizOption(
          textEn: 'Speedy Rusher applying non-stop pressure',
          textAr: 'المندفع السريع الذي يمارس الضغط المستمر',
          recommendedPosition: PositionKeys.dl,
        ),
      ],
    ),
  ];
}
