import 'dart:math' as math;

import 'package:moneymap_mobile/models/personal_finance_models.dart';

enum BusinessRecordType {
  stockBuy,
  stockSell,
  sipInvest,
  capitalInvest,
  teamExpense,
  revenue,
}

class BusinessCategoryOption {
  final String name;
  final BusinessRecordType defaultType;

  const BusinessCategoryOption({
    required this.name,
    required this.defaultType,
  });
}

const List<BusinessCategoryOption> businessCategories = [
  BusinessCategoryOption(
    name: 'Stocks & Equities',
    defaultType: BusinessRecordType.stockBuy,
  ),
  BusinessCategoryOption(
    name: 'Stock Profit / Sell',
    defaultType: BusinessRecordType.stockSell,
  ),
  BusinessCategoryOption(
    name: 'Mutual Fund SIP',
    defaultType: BusinessRecordType.sipInvest,
  ),
  BusinessCategoryOption(
    name: 'ETF & Index Funds',
    defaultType: BusinessRecordType.sipInvest,
  ),
  BusinessCategoryOption(
    name: 'Outer Capital Investment',
    defaultType: BusinessRecordType.capitalInvest,
  ),
  BusinessCategoryOption(
    name: 'Team Salary & Payroll',
    defaultType: BusinessRecordType.teamExpense,
  ),
  BusinessCategoryOption(
    name: 'Team Operations & Tools',
    defaultType: BusinessRecordType.teamExpense,
  ),
  BusinessCategoryOption(
    name: 'Business Revenue / Profit',
    defaultType: BusinessRecordType.revenue,
  ),
  BusinessCategoryOption(
    name: 'Other Outer Expense',
    defaultType: BusinessRecordType.capitalInvest,
  ),
];

class BusinessTransaction {
  final String id;
  final BusinessRecordType type;
  final String category;
  final String assetOrParty;
  final int amountMinor;
  final String quantityLabel;
  final DateTime date;
  final String notes;

  const BusinessTransaction({
    required this.id,
    required this.type,
    required this.category,
    required this.assetOrParty,
    required this.amountMinor,
    this.quantityLabel = '',
    required this.date,
    this.notes = '',
  });

  bool get isInflow =>
      type == BusinessRecordType.stockSell || type == BusinessRecordType.revenue;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'category': category,
        'asset_or_party': assetOrParty,
        'amount_minor': amountMinor,
        'quantity_label': quantityLabel,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory BusinessTransaction.fromJson(Map<String, dynamic> json) {
    final typeName = json['type']?.toString() ?? 'stockBuy';
    final parsedType = BusinessRecordType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => BusinessRecordType.stockBuy,
    );
    return BusinessTransaction(
      id: json['id']?.toString() ?? '',
      type: parsedType,
      category: json['category']?.toString() ?? 'Stocks & Equities',
      assetOrParty: json['asset_or_party']?.toString() ?? '',
      amountMinor: (json['amount_minor'] as num?)?.toInt() ?? 0,
      quantityLabel: json['quantity_label']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      notes: json['notes']?.toString() ?? '',
    );
  }
}

class BusinessPortfolioSummary {
  final int monthlyRevenueMinor;
  final int monthlyOuterOutflowMinor;
  final int stockBuyMinor;
  final int stockSellMinor;
  final int sipInvestMinor;
  final int capitalInvestMinor;
  final int teamExpenseMinor;
  final Map<String, int> outflowByCategoryMinor;
  final List<String> suggestions;

  const BusinessPortfolioSummary({
    required this.monthlyRevenueMinor,
    required this.monthlyOuterOutflowMinor,
    required this.stockBuyMinor,
    required this.stockSellMinor,
    required this.sipInvestMinor,
    required this.capitalInvestMinor,
    required this.teamExpenseMinor,
    required this.outflowByCategoryMinor,
    required this.suggestions,
  });
}

class BusinessStrategyEngine {
  /// Deterministic rule-based analysis for Business stocks, SIPs, outer investments,
  /// and team records (transparent formulas, zero AI).
  static BusinessPortfolioSummary analyzeMonth({
    required List<BusinessTransaction> records,
    required int? monthlyBudgetMinor,
    required int? manualMonthlyRevenueMinor,
    required String currencyCode,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    var revenue = 0;
    var stockBuy = 0;
    var stockSell = 0;
    var sip = 0;
    var capitalInvest = 0;
    var team = 0;
    final byCategory = <String, int>{};
    final byAsset = <String, int>{};

    for (final tx in records) {
      if (tx.date.year != current.year || tx.date.month != current.month) {
        continue;
      }
      switch (tx.type) {
        case BusinessRecordType.revenue:
          revenue += tx.amountMinor;
        case BusinessRecordType.stockSell:
          stockSell += tx.amountMinor;
        case BusinessRecordType.stockBuy:
          stockBuy += tx.amountMinor;
          byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amountMinor;
          byAsset[tx.assetOrParty] = (byAsset[tx.assetOrParty] ?? 0) + tx.amountMinor;
        case BusinessRecordType.sipInvest:
          sip += tx.amountMinor;
          byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amountMinor;
          byAsset[tx.assetOrParty] = (byAsset[tx.assetOrParty] ?? 0) + tx.amountMinor;
        case BusinessRecordType.capitalInvest:
          capitalInvest += tx.amountMinor;
          byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amountMinor;
        case BusinessRecordType.teamExpense:
          team += tx.amountMinor;
          byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amountMinor;
      }
    }

    final totalOutflow = stockBuy + sip + capitalInvest + team;
    final totalInvested = stockBuy + sip + capitalInvest;
    final effectiveRevenue = (manualMonthlyRevenueMinor ?? 0) + revenue;

    final sortedEntries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sortedMap = {for (final e in sortedEntries) e.key: e.value};

    final suggestions = <String>[];

    if (totalOutflow == 0 && stockSell == 0) {
      suggestions.add(
        'Buy / Invest Rule: Allocate surplus across Nifty 50 / Index Mutual Fund SIPs (40%), Blue-Chip Stocks (40%), and Liquid Reserve (20%).',
      );
      suggestions.add(
        'Add Stock Buys, Sells, Fund SIPs, or Team Records below to track concentration and rebalance rules automatically.',
      );
    } else {
      // 1. Where to Buy / Fund SIP rule
      if (sip == 0 && totalInvested > 0) {
        suggestions.add(
          'Fund SIP Rule: 0% in Mutual Fund SIPs this month. Shifting 30% (${formatMinorCurrency((totalInvested * 30) ~/ 100, currencyCode)}) into an Index / Flexi-Cap SIP lowers volatility.',
        );
      } else if (stockBuy > 0 && sip > 0) {
        final sipShare = ((sip * 100) / (stockBuy + sip)).round();
        if (sipShare < 30) {
          suggestions.add(
            'Buy / SIP Balance: SIPs are $sipShare% vs Stocks ${100 - sipShare}%. Increase monthly Index SIP contributions to reach a 35–40% core cushion.',
          );
        } else {
          suggestions.add(
            'Balanced Core: $sipShare% in Mutual Fund SIPs and ${100 - sipShare}% in direct Stocks — keep periodic SIP discipline active.',
          );
        }
      }

      // 2. Where to Sell / Concentration rule
      if (byAsset.isNotEmpty && totalInvested > 0) {
        final topAsset = byAsset.entries.reduce((a, b) => a.value >= b.value ? a : b);
        final sharePct = ((topAsset.value * 100) / totalInvested).round();
        if (sharePct > 40 && byAsset.length > 1) {
          final trimMinor = topAsset.value - ((totalInvested * 35) ~/ 100);
          suggestions.add(
            'Sell / Rebalance Rule: "${topAsset.key}" is $sharePct% of invested capital. Consider trimming ${formatMinorCurrency(math.max(0, trimMinor), currencyCode)} to cap single-asset risk at 35%.',
          );
        }
      }
      if (stockSell > 0) {
        suggestions.add(
          'Realized Stock Sell: ${formatMinorCurrency(stockSell, currencyCode)} booked this month — park 20% for taxes and redeploy surplus into Index SIPs.',
        );
      }

      // 3. Team & Outer Expense rule
      if (team > 0 && effectiveRevenue > 0) {
        final teamPct = ((team * 100) / effectiveRevenue).round();
        suggestions.add(
          'Team Cost Ratio: Team records (${formatMinorCurrency(team, currencyCode)}) are $teamPct% of monthly revenue${teamPct > 45 ? " — review vendor/team utilization to protect margins." : " (healthy margin)."}',
        );
      } else if (monthlyBudgetMinor != null && monthlyBudgetMinor > 0) {
        final usedPct = ((totalOutflow * 100) / monthlyBudgetMinor).round();
        suggestions.add(
          'Outer Expense Budget: $usedPct% used (${formatMinorCurrency(totalOutflow, currencyCode)} of ${formatMinorCurrency(monthlyBudgetMinor, currencyCode)}).',
        );
      }
    }

    return BusinessPortfolioSummary(
      monthlyRevenueMinor: revenue,
      monthlyOuterOutflowMinor: totalOutflow,
      stockBuyMinor: stockBuy,
      stockSellMinor: stockSell,
      sipInvestMinor: sip,
      capitalInvestMinor: capitalInvest,
      teamExpenseMinor: team,
      outflowByCategoryMinor: sortedMap,
      suggestions: suggestions,
    );
  }

  static PersonalScoreResult evaluateScore({
    required List<BusinessTransaction> records,
    required BusinessPortfolioSummary summary,
    required int? manualNetWorthMinor,
    required int? manualMonthlyRevenueMinor,
    required int? monthlyBudgetMinor,
  }) {
    final effectiveRevenue =
        (manualMonthlyRevenueMinor ?? 0) + summary.monthlyRevenueMinor + summary.stockSellMinor;
    final effectiveOutflow = summary.monthlyOuterOutflowMinor;
    final effectiveNetWorth =
        (manualNetWorthMinor ?? 0) + summary.monthlyRevenueMinor + summary.stockSellMinor - effectiveOutflow;

    if (effectiveRevenue <= 0 &&
        effectiveOutflow <= 0 &&
        manualNetWorthMinor == null &&
        records.isEmpty) {
      return const PersonalScoreResult(
        score: null,
        rankLabel: 'Business',
        confidenceLabel: 'Low (0 records)',
        components: [
          ScoreComponentDetail(label: 'Profitability', weightPct: 25, score: 0, detail: 'Set revenue or log inflows to score'),
          ScoreComponentDetail(label: 'Cash Flow', weightPct: 20, score: 0, detail: 'Track inflows vs outer/team outflows'),
          ScoreComponentDetail(label: 'Expense Control', weightPct: 15, score: 0, detail: 'Log stocks, SIPs & team expenses'),
          ScoreComponentDetail(label: 'Debt Management', weightPct: 15, score: 100, detail: 'No business debt penalties recorded'),
          ScoreComponentDetail(label: 'Financial Consistency', weightPct: 15, score: 0, detail: '0 business/team records logged'),
          ScoreComponentDetail(label: 'Business Goals', weightPct: 10, score: 0, detail: 'Log SIP or set monthly target'),
        ],
      );
    }

    // 1. Profitability (25%)
    double profitScore;
    String profitDetail;
    if (effectiveRevenue > 0) {
      final netMargin = (effectiveRevenue - effectiveOutflow) / effectiveRevenue;
      profitScore = ((netMargin / 0.25) * 100.0).clamp(0.0, 100.0);
      profitDetail = '${(netMargin * 100).round()}% net margin (target 25%)';
    } else if (effectiveNetWorth > 0 && effectiveOutflow == 0) {
      profitScore = 65.0;
      profitDetail = 'Positive capital reserve with zero outflow';
    } else {
      profitScore = 25.0;
      profitDetail = 'Set Monthly Revenue in Profile to score profitability';
    }

    // 2. Cash Flow (20%)
    final cashFlowScore = effectiveRevenue >= effectiveOutflow ? 90.0 : 40.0;
    final cashFlowDetail = effectiveRevenue >= effectiveOutflow
        ? 'Positive cash inflow vs outer & team costs'
        : 'Outflows exceed monthly revenue';

    // 3. Expense Control (15%)
    double expenseScore;
    String expenseDetail;
    if (monthlyBudgetMinor != null && monthlyBudgetMinor > 0) {
      expenseScore = effectiveOutflow <= monthlyBudgetMinor
          ? 100.0 - ((effectiveOutflow / monthlyBudgetMinor) * 20.0)
          : math.max(0.0, 80.0 - (((effectiveOutflow - monthlyBudgetMinor) / monthlyBudgetMinor) * 100.0));
      expenseDetail = '${((effectiveOutflow * 100) / monthlyBudgetMinor).round()}% of monthly target used';
    } else {
      expenseScore = effectiveRevenue > 0
          ? (100.0 - ((effectiveOutflow / effectiveRevenue) * 70.0)).clamp(0.0, 100.0)
          : 55.0;
      expenseDetail = 'Set optional target to track outer/team cap';
    }

    // 4. Debt Management (15%)
    const debtScore = 100.0;
    const debtDetail = 'No business debt penalties recorded';

    // 5. Financial Consistency (15%)
    final consistencyScore = math.min(100.0, records.length * 15.0 + (manualNetWorthMinor != null ? 25.0 : 0.0));
    final consistencyDetail = '${records.length} stock/SIP/team records logged';

    // 6. Business Goals (10%)
    final hasSip = summary.sipInvestMinor > 0;
    final hasStocks = (summary.stockBuyMinor + summary.capitalInvestMinor) > 0;
    final goalsScore = (hasSip && hasStocks) ? 95.0 : (hasSip || hasStocks ? 70.0 : 40.0);
    final goalsDetail = hasSip
        ? 'Active Mutual Fund SIP & investment tracking'
        : 'Add a Fund SIP or outer investment record';

    final total = ((profitScore * 0.25) +
            (cashFlowScore * 0.20) +
            (expenseScore * 0.15) +
            (debtScore * 0.15) +
            (consistencyScore * 0.15) +
            (goalsScore * 0.10))
        .clamp(0.0, 100.0);

    final rounded = total.round();
    final rank = switch (rounded) {
      <= 20 => 'Beginner',
      <= 40 => 'Learner',
      <= 60 => 'Builder',
      <= 80 => 'Achiever',
      _ => 'Financial Master',
    };

    final confidence = records.length >= 10
        ? 'High (${records.length} records)'
        : records.length >= 3
            ? 'Medium (${records.length} records)'
            : records.isNotEmpty
                ? 'Provisional (${records.length} records)'
                : 'Business (Profile set)';

    return PersonalScoreResult(
      score: total,
      rankLabel: rank,
      confidenceLabel: confidence,
      components: [
        ScoreComponentDetail(label: 'Profitability', weightPct: 25, score: profitScore.round(), detail: profitDetail),
        ScoreComponentDetail(label: 'Cash Flow', weightPct: 20, score: cashFlowScore.round(), detail: cashFlowDetail),
        ScoreComponentDetail(label: 'Expense Control', weightPct: 15, score: expenseScore.round(), detail: expenseDetail),
        ScoreComponentDetail(label: 'Debt Management', weightPct: 15, score: debtScore.round(), detail: debtDetail),
        ScoreComponentDetail(label: 'Financial Consistency', weightPct: 15, score: consistencyScore.round(), detail: consistencyDetail),
        ScoreComponentDetail(label: 'Business Goals', weightPct: 10, score: goalsScore.round(), detail: goalsDetail),
      ],
    );
  }
}
