import 'package:byte_trading_mobile/feature/learn/learn_progress.dart';
import 'package:byte_trading_mobile/feature/learn/learn_screen.dart';
import 'package:byte_trading_mobile/feature/learn/lesson.dart';
import 'package:byte_trading_mobile/feature/learn/lesson_screen.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<LearnProgress> _progress([List<String> done = const []]) async {
  SharedPreferences.setMockInitialValues({'learn_done': done});
  return LearnProgress(await SharedPreferences.getInstance());
}

Widget _app(Widget home) => CupertinoApp.router(
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  routerConfig: GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/:any(.*)',
        builder: (_, state) => Text('route ${state.uri}'),
      ),
    ],
  ),
);

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 9000);
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('a lesson needs right answers and the task', (tester) async {
    _tall(tester);
    final progress = await _progress();
    await tester.pumpWidget(
      _app(LessonScreen(lesson: Lesson.basics, progress: progress)),
    );
    await tester.tap(find.text('Cho FPT vay tiền'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa đúng, thử chọn lại.'), findsOneWidget);

    await tester.tap(find.text('Sở hữu một phần nhỏ của công ty FPT'));
    await tester.tap(
      find.text('Sàn HOSE nhìn chung tăng, từng mã có thể khác'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chưa đúng, thử chọn lại.'), findsNothing);
    expect(progress.quizDone(Lesson.basics), isTrue);
    expect(find.text('Bài tiếp theo'), findsNothing);

    await tester.tap(find.text('Làm ngay'));
    await tester.pumpAndSettle();
    expect(find.text('route /indexes/VNINDEX'), findsOneWidget);
    expect(progress.isDone(Lesson.basics), isTrue);
    expect(progress.next, Lesson.prices);
  });

  testWidgets('the last task waits for a real virtual trade', (tester) async {
    _tall(tester);
    final progress = await _progress(['quiz:practice']);
    await tester.pumpWidget(
      _app(LessonScreen(lesson: Lesson.practice, progress: progress)),
    );
    await tester.tap(find.text('Làm ngay'));
    await tester.pumpAndSettle();
    expect(find.text('route /portfolio'), findsOneWidget);
    expect(progress.taskDone(Lesson.practice), isFalse);
  });

  testWidgets('the list shows saved progress', (tester) async {
    _tall(tester);
    final progress = await _progress([
      'quiz:basics',
      'task:basics',
      'quiz:prices',
    ]);
    await tester.pumpWidget(_app(LearnScreen(progress: progress)));
    await tester.pumpAndSettle();
    expect(find.text('Đã xong 1/6 bài'), findsOneWidget);
    expect(find.text('Còn phần làm thử'), findsOneWidget);
  });

  test('every question has three options and a valid answer', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      for (final lesson in Lesson.values) {
        for (final question in lesson.questions) {
          expect(question.options(l10n).toSet(), hasLength(3));
          expect(question.answer, inInclusiveRange(0, 2));
        }
      }
    }
  });
}
