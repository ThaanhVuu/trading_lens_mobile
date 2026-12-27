import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.answer,
    required this.text,
    required this.options,
    required this.why,
  });

  /// Vị trí đáp án đúng trong [options].
  final int answer;
  final String Function(AppLocalizations l10n) text;
  final List<String> Function(AppLocalizations l10n) options;
  final String Function(AppLocalizations l10n) why;
}

/// Các bài học, theo thứ tự nên học. Tên enum được lưu vào tiến độ nên đừng đổi.
enum Lesson {
  basics(
    terms: [
      MarketTerm.stock,
      MarketTerm.exchange,
      MarketTerm.marketIndex,
      MarketTerm.session,
    ],
    answers: (1, 2),
  ),
  prices(
    terms: [
      MarketTerm.priceLimits,
      MarketTerm.volume,
      MarketTerm.breadth,
      MarketTerm.foreign,
    ],
    answers: (0, 1),
  ),
  chart(terms: [MarketTerm.candle, MarketTerm.signal], answers: (0, 2)),
  value(
    terms: [MarketTerm.eps, MarketTerm.pe, MarketTerm.pb, MarketTerm.roe],
    answers: (1, 0),
  ),
  risk(
    terms: [MarketTerm.risk, MarketTerm.dividend, MarketTerm.forecast],
    answers: (2, 0),
  ),
  practice(
    terms: [MarketTerm.practice, MarketTerm.performance],
    answers: (2, 1),
    taskDoneOnOpen: false,
  );

  const Lesson({
    required this.terms,
    required this.answers,
    this.taskDoneOnOpen = true,
  });

  final List<MarketTerm> terms;
  final (int, int) answers;

  /// False khi bài đòi làm thật, chứ mở màn hình ra thì chưa tính.
  final bool taskDoneOnOpen;

  String title(AppLocalizations l10n) => switch (this) {
    basics => l10n.lessonBasicsTitle,
    prices => l10n.lessonPricesTitle,
    chart => l10n.lessonChartTitle,
    value => l10n.lessonValueTitle,
    risk => l10n.lessonRiskTitle,
    practice => l10n.lessonPracticeTitle,
  };

  String task(AppLocalizations l10n) => switch (this) {
    basics => l10n.lessonBasicsTask,
    prices => l10n.lessonPricesTask,
    chart => l10n.lessonChartTask,
    value => l10n.lessonValueTask,
    risk => l10n.lessonRiskTask,
    practice => l10n.lessonPracticeTask,
  };

  String get taskRoute => switch (this) {
    basics => '/indexes/VNINDEX',
    prices => '/stocks/FPT',
    chart => '/stocks/VNM',
    value => AppRouter.assistantFor('FPT'),
    risk => '/forecast-accuracy?market=stock',
    practice => AppRouter.portfolio,
  };

  List<QuizQuestion> get questions => switch (this) {
    basics => [
      QuizQuestion(
        answer: answers.$1,
        text: (l10n) => l10n.lessonBasicsQ1,
        options: (l10n) => [
          l10n.lessonBasicsQ1A,
          l10n.lessonBasicsQ1B,
          l10n.lessonBasicsQ1C,
        ],
        why: (l10n) => l10n.lessonBasicsQ1Why,
      ),
      QuizQuestion(
        answer: answers.$2,
        text: (l10n) => l10n.lessonBasicsQ2,
        options: (l10n) => [
          l10n.lessonBasicsQ2A,
          l10n.lessonBasicsQ2B,
          l10n.lessonBasicsQ2C,
        ],
        why: (l10n) => l10n.lessonBasicsQ2Why,
      ),
    ],
    prices => [
      QuizQuestion(
        answer: answers.$1,
        text: (l10n) => l10n.lessonPricesQ1,
        options: (l10n) => [
          l10n.lessonPricesQ1A,
          l10n.lessonPricesQ1B,
          l10n.lessonPricesQ1C,
        ],
        why: (l10n) => l10n.lessonPricesQ1Why,
      ),
      QuizQuestion(
        answer: answers.$2,
        text: (l10n) => l10n.lessonPricesQ2,
        options: (l10n) => [
          l10n.lessonPricesQ2A,
          l10n.lessonPricesQ2B,
          l10n.lessonPricesQ2C,
        ],
        why: (l10n) => l10n.lessonPricesQ2Why,
      ),
    ],
    chart => [
      QuizQuestion(
        answer: answers.$1,
        text: (l10n) => l10n.lessonChartQ1,
        options: (l10n) => [
          l10n.lessonChartQ1A,
          l10n.lessonChartQ1B,
          l10n.lessonChartQ1C,
        ],
        why: (l10n) => l10n.lessonChartQ1Why,
      ),
      QuizQuestion(
        answer: answers.$2,
        text: (l10n) => l10n.lessonChartQ2,
        options: (l10n) => [
          l10n.lessonChartQ2A,
          l10n.lessonChartQ2B,
          l10n.lessonChartQ2C,
        ],
        why: (l10n) => l10n.lessonChartQ2Why,
      ),
    ],
    value => [
      QuizQuestion(
        answer: answers.$1,
        text: (l10n) => l10n.lessonValueQ1,
        options: (l10n) => [
          l10n.lessonValueQ1A,
          l10n.lessonValueQ1B,
          l10n.lessonValueQ1C,
        ],
        why: (l10n) => l10n.lessonValueQ1Why,
      ),
      QuizQuestion(
        answer: answers.$2,
        text: (l10n) => l10n.lessonValueQ2,
        options: (l10n) => [
          l10n.lessonValueQ2A,
          l10n.lessonValueQ2B,
          l10n.lessonValueQ2C,
        ],
        why: (l10n) => l10n.lessonValueQ2Why,
      ),
    ],
    risk => [
      QuizQuestion(
        answer: answers.$1,
        text: (l10n) => l10n.lessonRiskQ1,
        options: (l10n) => [
          l10n.lessonRiskQ1A,
          l10n.lessonRiskQ1B,
          l10n.lessonRiskQ1C,
        ],
        why: (l10n) => l10n.lessonRiskQ1Why,
      ),
      QuizQuestion(
        answer: answers.$2,
        text: (l10n) => l10n.lessonRiskQ2,
        options: (l10n) => [
          l10n.lessonRiskQ2A,
          l10n.lessonRiskQ2B,
          l10n.lessonRiskQ2C,
        ],
        why: (l10n) => l10n.lessonRiskQ2Why,
      ),
    ],
    practice => [
      QuizQuestion(
        answer: answers.$1,
        text: (l10n) => l10n.lessonPracticeQ1,
        options: (l10n) => [
          l10n.lessonPracticeQ1A,
          l10n.lessonPracticeQ1B,
          l10n.lessonPracticeQ1C,
        ],
        why: (l10n) => l10n.lessonPracticeQ1Why,
      ),
      QuizQuestion(
        answer: answers.$2,
        text: (l10n) => l10n.lessonPracticeQ2,
        options: (l10n) => [
          l10n.lessonPracticeQ2A,
          l10n.lessonPracticeQ2B,
          l10n.lessonPracticeQ2C,
        ],
        why: (l10n) => l10n.lessonPracticeQ2Why,
      ),
    ],
  };
}
