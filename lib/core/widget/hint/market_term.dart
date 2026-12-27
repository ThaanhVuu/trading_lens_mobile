import 'package:byte_trading_mobile/l10n/app_localizations.dart';

enum TermGroup { basics, prices, value, tools }

/// Thuật ngữ được giải thích bằng lời thường, cho người chưa từng mua cổ phiếu.
enum MarketTerm {
  stock(TermGroup.basics),
  exchange(TermGroup.basics),
  marketIndex(TermGroup.basics),
  session(TermGroup.basics),
  volume(TermGroup.basics),
  risk(TermGroup.basics),
  priceLimits(TermGroup.prices),
  candle(TermGroup.prices),
  breadth(TermGroup.prices),
  foreign(TermGroup.prices),
  heatmap(TermGroup.prices),
  pe(TermGroup.value),
  pb(TermGroup.value),
  roe(TermGroup.value),
  eps(TermGroup.value),
  bvps(TermGroup.value),
  marketCap(TermGroup.value),
  dividend(TermGroup.value),
  signal(TermGroup.tools),
  forecast(TermGroup.tools),
  ranking(TermGroup.tools),
  performance(TermGroup.tools),
  practice(TermGroup.tools);

  const MarketTerm(this.group);

  final TermGroup group;

  String title(AppLocalizations l10n) => switch (this) {
    stock => l10n.termStockTitle,
    exchange => l10n.termExchangeTitle,
    marketIndex => l10n.termMarketIndexTitle,
    session => l10n.termSessionTitle,
    volume => l10n.termVolumeTitle,
    risk => l10n.termRiskTitle,
    priceLimits => l10n.termPriceLimitsTitle,
    candle => l10n.termCandleTitle,
    breadth => l10n.termBreadthTitle,
    foreign => l10n.termForeignTitle,
    heatmap => l10n.termHeatmapTitle,
    pe => l10n.termPeTitle,
    pb => l10n.termPbTitle,
    roe => l10n.termRoeTitle,
    eps => l10n.termEpsTitle,
    bvps => l10n.termBvpsTitle,
    marketCap => l10n.termMarketCapTitle,
    dividend => l10n.termDividendTitle,
    signal => l10n.termSignalTitle,
    forecast => l10n.termForecastTitle,
    ranking => l10n.termRankingTitle,
    performance => l10n.termPerformanceTitle,
    practice => l10n.termPracticeTitle,
  };

  String body(AppLocalizations l10n) => switch (this) {
    stock => l10n.termStockBody,
    exchange => l10n.termExchangeBody,
    marketIndex => l10n.termMarketIndexBody,
    session => l10n.termSessionBody,
    volume => l10n.termVolumeBody,
    risk => l10n.termRiskBody,
    priceLimits => l10n.termPriceLimitsBody,
    candle => l10n.termCandleBody,
    breadth => l10n.termBreadthBody,
    foreign => l10n.termForeignBody,
    heatmap => l10n.termHeatmapBody,
    pe => l10n.termPeBody,
    pb => l10n.termPbBody,
    roe => l10n.termRoeBody,
    eps => l10n.termEpsBody,
    bvps => l10n.termBvpsBody,
    marketCap => l10n.termMarketCapBody,
    dividend => l10n.termDividendBody,
    signal => l10n.termSignalBody,
    forecast => l10n.termForecastBody,
    ranking => l10n.termRankingBody,
    performance => l10n.termPerformanceBody,
    practice => l10n.termPracticeBody,
  };
}
