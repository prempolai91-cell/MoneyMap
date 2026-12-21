import 'dart:math' as math;

enum PersonalRecordType {
  expense,
  income,
  savings,
}

class PersonalCategoryOption {
  final String name;
  final PersonalRecordType defaultType;
  final bool isHomeCost;
  final bool isDiscretionary;

  const PersonalCategoryOption({
    required this.name,
    required this.defaultType,
    this.isHomeCost = false,
    this.isDiscretionary = false,
  });
}

const List<PersonalCategoryOption> personalCategories = [
  PersonalCategoryOption(
    name: 'Home Rent / EMI',
    defaultType: PersonalRecordType.expense,
    isHomeCost: true,
  ),
  PersonalCategoryOption(
    name: 'Electricity & Water',
    defaultType: PersonalRecordType.expense,
    isHomeCost: true,
  ),
  PersonalCategoryOption(
    name: 'Groceries & Kitchen',
    defaultType: PersonalRecordType.expense,
    isHomeCost: true,
  ),
  PersonalCategoryOption(
    name: 'Internet & Mobile',
    defaultType: PersonalRecordType.expense,
    isHomeCost: true,
  ),
  PersonalCategoryOption(
    name: 'Home Maintenance',
    defaultType: PersonalRecordType.expense,
    isHomeCost: true,
  ),
  PersonalCategoryOption(
    name: 'Domestic Help & Gas',
    defaultType: PersonalRecordType.expense,
    isHomeCost: true,
  ),
  PersonalCategoryOption(
    name: 'Food & Dining',
    defaultType: PersonalRecordType.expense,
    isDiscretionary: true,
  ),
  PersonalCategoryOption(
    name: 'Transportation',
    defaultType: PersonalRecordType.expense,
  ),
  PersonalCategoryOption(
    name: 'Healthcare',
    defaultType: PersonalRecordType.expense,
  ),
  PersonalCategoryOption(
    name: 'Education',
    defaultType: PersonalRecordType.expense,
  ),
  PersonalCategoryOption(
    name: 'Shopping & Entertainment',
    defaultType: PersonalRecordType.expense,
    isDiscretionary: true,
  ),
  PersonalCategoryOption(
    name: 'Salary / Income',
    defaultType: PersonalRecordType.income,
  ),
  PersonalCategoryOption(
    name: 'Freelance / Other Income',
    defaultType: PersonalRecordType.income,
  ),
  PersonalCategoryOption(
    name: 'Savings Contribution',
    defaultType: PersonalRecordType.savings,
  ),
  PersonalCategoryOption(
    name: 'Other Expense',
    defaultType: PersonalRecordType.expense,
    isDiscretionary: true,
  ),
];

class PersonalTransaction {
  final String id;
  final PersonalRecordType type;
  final String category;
  final String spentWhere;
  final int amountMinor;
  final DateTime date;
  final String notes;

  const PersonalTransaction({
    required this.id,
    required this.type,
    required this.category,
    required this.spentWhere,
    required this.amountMinor,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'category': category,
        'spent_where': spentWhere,
        'amount_minor': amountMinor,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory PersonalTransaction.fromJson(Map<String, dynamic> json) {
    final typeName = json['type']?.toString() ?? 'expense';
    final parsedType = PersonalRecordType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => PersonalRecordType.expense,
    );
    return PersonalTransaction(
      id: json['id']?.toString() ?? '',
      type: parsedType,
      category: json['category']?.toString() ?? 'Other Expense',
      spentWhere: json['spent_where']?.toString() ?? '',
      amountMinor: (json['amount_minor'] as num?)?.toInt() ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      notes: json['notes']?.toString() ?? '',
    );
  }
}

int parseAmountToMinor(String input, {int minorUnit = 2}) {
  final cleaned = input.trim().replaceAll(',', '');
  if (cleaned.isEmpty) return 0;
  final parts = cleaned.split('.');
  if (parts.length > 2) return 0;
  final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]) ?? 0;
  if (whole < 0) return 0;
  if (minorUnit == 0) return whole;
  var fracStr = parts.length == 2 ? parts[1] : '';
  if (fracStr.length > minorUnit) {
    fracStr = fracStr.substring(0, minorUnit);
  } else {
    fracStr = fracStr.padRight(minorUnit, '0');
  }
  final frac = int.tryParse(fracStr) ?? 0;
  final scale = math.pow(10, minorUnit).toInt();
  return (whole * scale) + frac;
}

String formatMinorCurrency(int amountMinor, String currencyCode) {
  final upper = currencyCode.toUpperCase();
  final symbol = switch (upper) {
    'INR' => '₹',
    'USD' => '\$',
    'EUR' => '€',
    'GBP' => '£',
    'AED' => 'د.إ ',
    'JPY' => '¥',
    _ => '$upper ',
  };
  if (upper == 'JPY') {
    return '$symbol$amountMinor';
  }
  final negative = amountMinor < 0;
  final absVal = amountMinor.abs();
  final whole = absVal ~/ 100;
  final cents = (absVal % 100).toString().padLeft(2, '0');
  final wholeStr = _formatIndianOrGrouped(whole, upper == 'INR');
  return '${negative ? "-" : ""}$symbol$wholeStr.$cents';
}

String _formatIndianOrGrouped(int value, bool indianGrouping) {
  final s = value.toString();
  if (s.length <= 3) return s;
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final step = indianGrouping ? 2 : 3;
  final parts = <String>[];
  while (rest.length > step) {
    parts.insert(0, rest.substring(rest.length - step));
    rest = rest.substring(0, rest.length - step);
  }
  if (rest.isNotEmpty) {
    parts.insert(0, rest);
  }
  return '${parts.join(",")},$last3';
}

class PersonalBudgetSummary {
  final int monthlyIncomeMinor;
  final int monthlyExpenseMinor;
  final int monthlySavingsMinor;
  final int homeCostMinor;
  final Map<String, int> expenseByCategoryMinor;
  final List<String> suggestions;

  const PersonalBudgetSummary({
    required this.monthlyIncomeMinor,
    required this.monthlyExpenseMinor,
    required this.monthlySavingsMinor,
    required this.homeCostMinor,
    required this.expenseByCategoryMinor,
    required this.suggestions,
  });
}

class PersonalBudgetSuggestionEngine {
  static PersonalBudgetSummary analyzeMonth({
    required List<PersonalTransaction> records,
    required int? monthlyBudgetMinor,
    required String currencyCode,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    var income = 0;
    var expense = 0;
    var savings = 0;
    var homeCost = 0;
    final byCategory = <String, int>{};

    final homeNames = personalCategories
        .where((c) => c.isHomeCost)
        .map((c) => c.name)
        .toSet();
    final discretionaryNames = personalCategories
        .where((c) => c.isDiscretionary)
        .map((c) => c.name)
        .toSet();

    for (final tx in records) {
      if (tx.date.year != current.year || tx.date.month != current.month) {
        continue;
      }
      switch (tx.type) {
        case PersonalRecordType.income:
          income += tx.amountMinor;
        case PersonalRecordType.savings:
          savings += tx.amountMinor;
        case PersonalRecordType.expense:
          expense += tx.amountMinor;
          byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amountMinor;
          if (homeNames.contains(tx.category)) {
            homeCost += tx.amountMinor;
          }
      }
    }

    final sortedEntries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sortedMap = {for (final e in sortedEntries) e.key: e.value};

    final suggestions = <String>[];

    if (expense == 0) {
      suggestions.add(
        'Record your home costs (rent, utilities, groceries) and daily spending to see deterministic budget tips.',
      );
      return PersonalBudgetSummary(
        monthlyIncomeMinor: income,
        monthlyExpenseMinor: expense,
        monthlySavingsMinor: savings,
        homeCostMinor: homeCost,
        expenseByCategoryMinor: sortedMap,
        suggestions: suggestions,
      );
    }

    final topCategory = sortedEntries.first;
    final topSharePct = ((topCategory.value * 100) / expense).round();
    final cut20Minor = (topCategory.value * 20) ~/ 100;

    if (monthlyBudgetMinor != null && monthlyBudgetMinor > 0) {
      final usedPct = ((expense * 100) / monthlyBudgetMinor).round();
      final daysInMonth = DateTime(current.year, current.month + 1, 0).day;
      final remainingDays = math.max(1, daysInMonth - current.day + 1);

      if (expense > monthlyBudgetMinor) {
        final overMinor = expense - monthlyBudgetMinor;
        suggestions.add(
          'Over monthly budget by ${formatMinorCurrency(overMinor, currencyCode)} ($usedPct% used). Trimming ${topCategory.key} by 20% saves ${formatMinorCurrency(cut20Minor, currencyCode)}/mo.',
        );
      } else if (usedPct >= 80) {
        final remainingMinor = monthlyBudgetMinor - expense;
        final dailyCapMinor = remainingMinor ~/ remainingDays;
        suggestions.add(
          '$usedPct% of monthly budget used. Limit spending to ${formatMinorCurrency(dailyCapMinor, currencyCode)}/day for the next $remainingDays days to stay under budget.',
        );
      } else {
        final remainingMinor = monthlyBudgetMinor - expense;
        final dailyCapMinor = remainingMinor ~/ remainingDays;
        suggestions.add(
          'On track ($usedPct% of budget used). Safe daily allowance: ${formatMinorCurrency(dailyCapMinor, currencyCode)}/day; moving 10% of ${topCategory.key} to savings adds ${formatMinorCurrency((topCategory.value * 10) ~/ 100, currencyCode)}.',
        );
      }
    } else {
      suggestions.add(
        'Set an optional Monthly Expense Budget to track daily spending limits automatically.',
      );
    }

    suggestions.add(
      'Highest cost: ${topCategory.key} (${formatMinorCurrency(topCategory.value, currencyCode)}, $topSharePct% of monthly expenses).',
    );

    var discretionaryTotal = 0;
    for (final entry in sortedEntries) {
      if (discretionaryNames.contains(entry.key)) {
        discretionaryTotal += entry.value;
      }
    }
    if (discretionaryTotal > 0) {
      final discPct = ((discretionaryTotal * 100) / expense).round();
      if (discPct >= 25) {
        final save15 = (discretionaryTotal * 15) ~/ 100;
        suggestions.add(
          'Discretionary costs (Dining, Shopping & Entertainment) are $discPct% of spending. A 15% reduction frees ${formatMinorCurrency(save15, currencyCode)}/mo.',
        );
      }
    }

    return PersonalBudgetSummary(
      monthlyIncomeMinor: income,
      monthlyExpenseMinor: expense,
      monthlySavingsMinor: savings,
      homeCostMinor: homeCost,
      expenseByCategoryMinor: sortedMap,
      suggestions: suggestions,
    );
  }
}

class ScoreComponentDetail {
  final String label;
  final int weightPct;
  final int score;
  final String detail;

  const ScoreComponentDetail({
    required this.label,
    required this.weightPct,
    required this.score,
    required this.detail,
  });
}

class PersonalScoreResult {
  final double? score;
  final String rankLabel;
  final String confidenceLabel;
  final List<ScoreComponentDetail> components;

  const PersonalScoreResult({
    required this.score,
    required this.rankLabel,
    required this.confidenceLabel,
    this.components = const [],
  });
}

class PersonalFinancialScoreEngine {
  /// Deterministic 0–100 Personal Financial Score based on manual net worth,
  /// monthly income, monthly expenses, optional budget, and recorded history.
  static PersonalScoreResult evaluate({
    required List<PersonalTransaction> records,
    required PersonalBudgetSummary summary,
    required int? manualNetWorthMinor,
    required int? manualMonthlyIncomeMinor,
    required int? monthlyBudgetMinor,
  }) {
    final effectiveIncomeMinor =
        (manualMonthlyIncomeMinor ?? 0) + summary.monthlyIncomeMinor;
    final effectiveExpenseMinor = summary.monthlyExpenseMinor;
    final effectiveNetWorthMinor =
        (manualNetWorthMinor ?? 0) + summary.monthlyIncomeMinor - effectiveExpenseMinor;

    if (effectiveIncomeMinor <= 0 &&
        effectiveExpenseMinor <= 0 &&
        manualNetWorthMinor == null &&
        records.isEmpty) {
      return const PersonalScoreResult(
        score: null,
        rankLabel: 'Provisional',
        confidenceLabel: 'Low (0 records)',
        components: [
          ScoreComponentDetail(label: 'Savings Behavior', weightPct: 25, score: 0, detail: 'Set income or record savings to score'),
          ScoreComponentDetail(label: 'Expense Management', weightPct: 20, score: 0, detail: 'Record monthly expenses to evaluate'),
          ScoreComponentDetail(label: 'Debt Management', weightPct: 20, score: 100, detail: 'No debt recorded (no penalty)'),
          ScoreComponentDetail(label: 'Financial Consistency', weightPct: 15, score: 0, detail: '0 records logged this month'),
          ScoreComponentDetail(label: 'Goal Achievement', weightPct: 10, score: 0, detail: 'Set optional budget or savings target'),
          ScoreComponentDetail(label: 'Asset Growth', weightPct: 10, score: 0, detail: 'Set Personal Net Worth in Profile'),
        ],
      );
    }

    // 1. Savings Behavior (25%)
    double savingsScore;
    String savingsDetail;
    if (effectiveIncomeMinor > 0) {
      final surplus = math.max(0, effectiveIncomeMinor - effectiveExpenseMinor) +
          summary.monthlySavingsMinor;
      final rate = surplus / effectiveIncomeMinor;
      savingsScore = math.min(100.0, (rate / 0.20) * 100.0);
      savingsDetail = '${(rate * 100).round()}% savings rate (target 20%)';
    } else if (effectiveNetWorthMinor > 0 && effectiveExpenseMinor == 0) {
      savingsScore = 60.0;
      savingsDetail = 'Positive cash reserve with zero spending';
    } else {
      savingsScore = 0.0;
      savingsDetail = 'Add monthly income in Profile to score savings rate';
    }

    // 2. Expense Management (20%)
    double expenseScore;
    String expenseDetail;
    if (monthlyBudgetMinor != null && monthlyBudgetMinor > 0) {
      if (effectiveExpenseMinor <= monthlyBudgetMinor) {
        expenseScore = 100.0 - ((effectiveExpenseMinor / monthlyBudgetMinor) * 20.0);
        final usedPct = ((effectiveExpenseMinor * 100) / monthlyBudgetMinor).round();
        expenseDetail = '$usedPct% of monthly budget used (on track)';
      } else {
        final overRatio = (effectiveExpenseMinor - monthlyBudgetMinor) / monthlyBudgetMinor;
        expenseScore = math.max(0.0, 80.0 - (overRatio * 100.0));
        expenseDetail = 'Over monthly budget by ${((overRatio) * 100).round()}%';
      }
    } else if (effectiveIncomeMinor > 0) {
      final ratio = effectiveExpenseMinor / effectiveIncomeMinor;
      expenseScore = (100.0 - (ratio * 80.0)).clamp(0.0, 100.0);
      expenseDetail = '${(ratio * 100).round()}% of monthly income spent';
    } else {
      expenseScore = effectiveExpenseMinor == 0 ? 70.0 : 40.0;
      expenseDetail = 'Set budget or income for tighter control';
    }

    // 3. Debt Management (20%) — neutral/healthy when no debt is recorded
    const debtScore = 100.0;
    const debtDetail = 'No personal debt penalties recorded';

    // 4. Financial Consistency (15%)
    final consistencyScore = math.min(100.0, records.length * 15.0 + (manualNetWorthMinor != null ? 25.0 : 0.0));
    final consistencyDetail = '${records.length} personal records logged';

    // 5. Goal Achievement (10%)
    final goalScore = (monthlyBudgetMinor != null && effectiveExpenseMinor <= monthlyBudgetMinor)
        ? 90.0
        : (summary.monthlySavingsMinor > 0 ? 75.0 : 45.0);
    final goalDetail = monthlyBudgetMinor != null
        ? (effectiveExpenseMinor <= monthlyBudgetMinor ? 'Staying within monthly budget' : 'Reduce spending to meet budget')
        : 'Set optional budget to track targets';

    // 6. Asset Growth (10%)
    final assetScore = effectiveNetWorthMinor > 0 ? 85.0 : 30.0;
    final assetDetail = effectiveNetWorthMinor > 0
        ? 'Positive net worth / cash reserve'
        : 'Add cash in hand / net worth in Profile';

    final total = ((savingsScore * 0.25) +
            (expenseScore * 0.20) +
            (debtScore * 0.20) +
            (consistencyScore * 0.15) +
            (goalScore * 0.10) +
            (assetScore * 0.10))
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
                : 'Provisional (Profile set)';

    return PersonalScoreResult(
      score: total,
      rankLabel: rank,
      confidenceLabel: confidence,
      components: [
        ScoreComponentDetail(label: 'Savings Behavior', weightPct: 25, score: savingsScore.round(), detail: savingsDetail),
        ScoreComponentDetail(label: 'Expense Management', weightPct: 20, score: expenseScore.round(), detail: expenseDetail),
        ScoreComponentDetail(label: 'Debt Management', weightPct: 20, score: debtScore.round(), detail: debtDetail),
        ScoreComponentDetail(label: 'Financial Consistency', weightPct: 15, score: consistencyScore.round(), detail: consistencyDetail),
        ScoreComponentDetail(label: 'Goal Achievement', weightPct: 10, score: goalScore.round(), detail: goalDetail),
        ScoreComponentDetail(label: 'Asset Growth', weightPct: 10, score: assetScore.round(), detail: assetDetail),
      ],
    );
  }
}

class FinancialLevelTier {
  final String name;
  final int tierIndex; // 0: Bronze, 1: Silver, 2: Gold, 3: Platinum, 4: Diamond
  final String summary;
  final String nextHint;

  const FinancialLevelTier({
    required this.name,
    required this.tierIndex,
    required this.summary,
    required this.nextHint,
  });
}

class FinancialLevelEvaluator {
  static const List<String> tierNames = [
    'Bronze',
    'Silver',
    'Gold',
    'Platinum',
    'Diamond',
  ];

  static FinancialLevelTier evaluate({
    required double? score,
    required int netWorthMinor,
    required int expenseMinor,
    required int? budgetMinor,
    required String currencyCode,
  }) {
    if (score == null) {
      return const FinancialLevelTier(
        name: 'Bronze',
        tierIndex: 0,
        summary: 'Starter level — add net worth, income, or records to advance',
        nextHint: 'Reach score 26+ with positive net worth to unlock Silver',
      );
    }

    var idx = switch (score.round()) {
      <= 25 => 0,
      <= 50 => 1,
      <= 70 => 2,
      <= 85 => 3,
      _ => 4,
    };

    final overBudget = budgetMinor != null && budgetMinor > 0 && expenseMinor > budgetMinor;
    if (overBudget && idx > 1) {
      idx = 1;
    } else if (netWorthMinor <= 0 && idx > 1) {
      idx = 1;
    }

    final name = tierNames[idx];
    final budgetNote = budgetMinor == null
        ? 'No budget limit set'
        : (overBudget ? 'Over budget' : 'Within budget');
    final summary =
        'Score ${score.round()}/100 · Net Worth ${formatMinorCurrency(netWorthMinor, currencyCode)} · $budgetNote';

    final nextHint = switch (idx) {
      0 => 'Reach score 26+ with positive net worth to unlock Silver',
      1 => overBudget
          ? 'Bring monthly expenses under budget to unlock Gold'
          : (netWorthMinor <= 0
              ? 'Grow positive net worth to unlock Gold'
              : 'Reach score 51+ to unlock Gold'),
      2 => 'Reach score 71+ while staying within budget to unlock Platinum',
      3 => 'Reach score 86+ with strong net worth & budget control for Diamond',
      _ => 'Top Diamond tier achieved — strong net worth & spending discipline',
    };

    return FinancialLevelTier(
      name: name,
      tierIndex: idx,
      summary: summary,
      nextHint: nextHint,
    );
  }
}
