import 'package:byte_trading_mobile/core/di/service_locator.dart';
import 'package:byte_trading_mobile/feature/overview/news_screen.dart';
import 'package:byte_trading_mobile/feature/overview/overview_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo extends OverviewRepository {
  _FakeRepo() : super(Dio());

  final pages = <int>[];

  @override
  Future<List<NewsItem>> fetchNews({int limit = 20, int page = 0}) async {
    pages.add(page);
    final count = page == 0 ? limit : 5;
    return [
      for (var i = 0; i < count; i++)
        NewsItem(title: 'News $page-$i', link: 'https://x/$page/$i'),
    ];
  }

  @override
  Future<List<CalendarEvent>> fetchCalendar() async => const [];
}

void main() {
  late _FakeRepo repo;

  setUp(() {
    repo = _FakeRepo();
    getIt.registerSingleton<OverviewRepository>(repo);
  });

  tearDown(getIt.reset);

  testWidgets('loads the next page on scroll and keeps the tabs on screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CupertinoApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NewsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.pages, [0]);

    // Stop 300px short of the end: the next page must already be requested.
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent - 300);
    await tester.pumpAndSettle();
    expect(repo.pages, [0, 1]);

    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }

    // The short second page ends pagination.
    expect(repo.pages, [0, 1]);
    expect(find.text('News 1-4'), findsOneWidget);

    final calendarTab = find.text('Economic calendar');
    expect(calendarTab.hitTestable(), findsOneWidget);
    await tester.tap(calendarTab);
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet.'), findsOneWidget);
  });
}
