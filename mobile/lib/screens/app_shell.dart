import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/auth_models.dart';
import 'package:moneymap_mobile/models/business_finance_models.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';
import 'package:moneymap_mobile/screens/business_records_screen.dart';
import 'package:moneymap_mobile/screens/my_records_screen.dart';
import 'package:moneymap_mobile/services/asset_ledger_service.dart';
import 'package:moneymap_mobile/services/auth_service.dart';
import 'package:moneymap_mobile/services/business_ledger_service.dart';
import 'package:moneymap_mobile/services/community_service.dart';
import 'package:moneymap_mobile/services/liability_ledger_service.dart';
import 'package:moneymap_mobile/services/personal_ledger_service.dart';
import 'package:moneymap_mobile/widgets/advanced_calculator_card.dart';
import 'package:moneymap_mobile/widgets/business_ledger_sheets.dart';
import 'package:moneymap_mobile/widgets/personal_ledger_sheets.dart';
import 'package:moneymap_mobile/widgets/score_ring.dart';

({String whole, String decimal}) _splitZeroCurrency(String code) {
  final upper = code.toUpperCase();
  final symbol = switch (upper) {
    'INR' => '₹',
    'USD' => '\$',
    'EUR' => '€',
    'GBP' => '£',
    'AED' => 'د.إ ',
    'JPY' => '¥',
    _ => '$upper ',
  };
  return (whole: '${symbol}0', decimal: upper == 'JPY' ? '' : '.00');
}

class MoneyMapShell extends StatefulWidget {
  final AuthController auth;

  const MoneyMapShell({super.key, required this.auth});

  @override
  State<MoneyMapShell> createState() => _MoneyMapShellState();
}

class _MoneyMapShellState extends State<MoneyMapShell> {
  int _selectedIndex = 0;
  final PersonalLedgerController _personalLedger = PersonalLedgerController();
  final BusinessLedgerController _businessLedger = BusinessLedgerController();
  final AssetLedgerController _assetLedger = AssetLedgerController();
  final LiabilityLedgerController _liabilityLedger = LiabilityLedgerController();
  final CommunityController _community = CommunityController();

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_syncLedgers);
    _syncLedgers();
  }

  @override
  void didUpdateWidget(covariant MoneyMapShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.auth != widget.auth) {
      oldWidget.auth.removeListener(_syncLedgers);
      widget.auth.addListener(_syncLedgers);
    }
    _syncLedgers();
  }

  void _syncLedgers() {
    _personalLedger.ensureLoaded(widget.auth.personalProfile?.id);
    _businessLedger.ensureLoaded(widget.auth.businessProfile?.id);
    _assetLedger.ensureLoaded(widget.auth.personalProfile?.id);
    _assetLedger.ensureLoaded(widget.auth.businessProfile?.id);
    _liabilityLedger.ensureLoaded(widget.auth.personalProfile?.id);
    _liabilityLedger.ensureLoaded(widget.auth.businessProfile?.id);
    _community.ensureLoaded(widget.auth.user?.id);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_syncLedgers);
    _personalLedger.dispose();
    _businessLedger.dispose();
    _assetLedger.dispose();
    _liabilityLedger.dispose();
    _community.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final user = widget.auth.user;
    final activeProfile = widget.auth.activeProfile;
    final activeType = widget.auth.activeProfileType;
    final isBusiness = activeType == ProfileType.business;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 56,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: p.border),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/moneymap_logo.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 9),
            Text(
              'MONEYMAP',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: p.primaryText,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: OutlinedButton.icon(
                onPressed: () => widget.auth.setDarkMode(!widget.auth.isDarkMode),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: p.isDark ? p.card : const Color(0xFFF8FAFC),
                  foregroundColor: p.primaryText,
                  side: BorderSide(color: p.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: Icon(
                  widget.auth.isDarkMode
                      ? Icons.wb_sunny_rounded
                      : Icons.nightlight_round,
                  size: 15,
                  color: widget.auth.isDarkMode
                      ? const Color(0xFFF59E0B)
                      : p.purple,
                ),
                label: Text(
                  widget.auth.isDarkMode ? 'Light' : 'Dark',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _DotGridPainter(dotColor: p.dotGridColor),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: Listenable.merge([
              _personalLedger,
              _businessLedger,
              _assetLedger,
              _liabilityLedger,
              _community,
            ]),
            builder: (context, _) => IndexedStack(
              index: _selectedIndex,
              children: [
                _HomeTab(
                  auth: widget.auth,
                  userName: user?.fullName ?? '',
                  health: widget.auth.health,
                  activeProfile: activeProfile,
                  isBusiness: isBusiness,
                  personalLedger: _personalLedger,
                  businessLedger: _businessLedger,
                  onRefreshHealth: widget.auth.refreshAll,
                  onNavigateTab: (idx) => setState(() => _selectedIndex = idx),
                ),
                _FinanceTab(
                  activeProfile: activeProfile,
                  isBusiness: isBusiness,
                  personalLedger: _personalLedger,
                  businessLedger: _businessLedger,
                  assetLedger: _assetLedger,
                  liabilityLedger: _liabilityLedger,
                  onRefresh: widget.auth.refreshAll,
                ),
                _GrowthTab(
                  auth: widget.auth,
                  personalLedger: _personalLedger,
                  businessLedger: _businessLedger,
                ),
                _CommunityTab(
                  auth: widget.auth,
                  community: _community,
                  personalLedger: _personalLedger,
                  businessLedger: _businessLedger,
                  assetLedger: _assetLedger,
                  liabilityLedger: _liabilityLedger,
                  onRefresh: widget.auth.refreshAll,
                ),
                _ProfileTab(
                  auth: widget.auth,
                  personalLedger: _personalLedger,
                  businessLedger: _businessLedger,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Finance',
            ),
            NavigationDestination(
              icon: Icon(Icons.trending_up),
              label: 'Growth',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'Community',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  final AuthController auth;
  final String userName;
  final HealthModel? health;
  final FinancialProfileModel? activeProfile;
  final bool isBusiness;
  final PersonalLedgerController personalLedger;
  final BusinessLedgerController businessLedger;
  final Future<void> Function() onRefreshHealth;
  final ValueChanged<int> onNavigateTab;

  const _HomeTab({
    required this.auth,
    required this.userName,
    required this.health,
    required this.activeProfile,
    required this.isBusiness,
    required this.personalLedger,
    required this.businessLedger,
    required this.onRefreshHealth,
    required this.onNavigateTab,
  });

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<({String title, String subtitle, IconData icon, Color color, VoidCallback onTap})>
      _buildSearchResults({
    required MoneyMapPalette p,
    required String currency,
    required String profileId,
    required List<PersonalTransaction> personalRecords,
  }) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    final results =
        <({String title, String subtitle, IconData icon, Color color, VoidCallback onTap})>[];

    // 1. Search recorded Personal transactions
    if (!widget.isBusiness) {
      for (final tx in personalRecords) {
        final dateStr = DateFormat('dd MMM yyyy').format(tx.date).toLowerCase();
        final matches = tx.spentWhere.toLowerCase().contains(q) ||
            tx.category.toLowerCase().contains(q) ||
            tx.notes.toLowerCase().contains(q) ||
            dateStr.contains(q);
        if (matches) {
          final isIncome = tx.type == PersonalRecordType.income;
          results.add((
            title: '${isIncome ? "From" : "To"}: ${tx.spentWhere}',
            subtitle:
                '${tx.category} · ${DateFormat('dd MMM, hh:mm a').format(tx.date)} · ${formatMinorCurrency(tx.amountMinor, currency)}',
            icon: Icons.receipt_long_rounded,
            color: isIncome ? p.emerald : p.negative,
            onTap: () {
              FocusScope.of(context).unfocus();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MyRecordsScreen(
                    ledger: widget.personalLedger,
                    profileId: profileId,
                    currencyCode: currency,
                  ),
                ),
              );
            },
          ));
        }
      }
    }

    // 2. Search Home & Personal categories/services
    if (!widget.isBusiness) {
      for (final cat in personalCategories) {
        if (cat.name.toLowerCase().contains(q)) {
          results.add((
            title: 'Add ${cat.name}',
            subtitle: 'Home & Personal category · Tap to record',
            icon: Icons.add_circle_outline,
            color: p.purple,
            onTap: () {
              FocusScope.of(context).unfocus();
              showAddPersonalTransactionSheet(
                context: context,
                ledger: widget.personalLedger,
                profileId: profileId,
                currencyCode: currency,
                initialCategory: cat.name,
              );
            },
          ));
        }
      }
    }

    // 3. Search App Sections, Tools & Settings
    final appTargets = <({
      String title,
      String subtitle,
      String keywords,
      IconData icon,
      Color color,
      VoidCallback onTap,
    })>[
      (
        title: 'Finance Ledger (Assets & Liabilities)',
        subtitle: 'Open Finance tab',
        keywords: 'finance ledger assets liabilities bank mutual funds gold loans credit card',
        icon: Icons.account_balance_wallet_outlined,
        color: p.emerald,
        onTap: () => widget.onNavigateTab(1),
      ),
      (
        title: 'Growth & Financial Score',
        subtitle: 'View PFS / BFS score breakdown',
        keywords: 'growth score pfs bfs civil cibil rank breakdown',
        icon: Icons.trending_up,
        color: p.purple,
        onTap: () => widget.onNavigateTab(2),
      ),
      (
        title: 'Community & Challenges',
        subtitle: 'Privacy-first challenges and badges',
        keywords: 'community challenges leaderboard badges privacy',
        icon: Icons.people_outline,
        color: p.purple,
        onTap: () => widget.onNavigateTab(3),
      ),
      (
        title: 'My Records (Monthly Log)',
        subtitle: 'Detailed monthly money in/out with date & time',
        keywords: 'my records monthly transactions history date time notes',
        icon: Icons.history_rounded,
        color: p.purple,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MyRecordsScreen(
                ledger: widget.personalLedger,
                profileId: profileId,
                currencyCode: currency,
              ),
            ),
          );
        },
      ),
      if (!widget.isBusiness)
        (
          title: 'Monthly Expense Budget',
          subtitle: 'Set or edit optional monthly spending limit',
          keywords: 'budget monthly limit spending reduction tips suggestions',
          icon: Icons.tune_rounded,
          color: p.emerald,
          onTap: () => showMonthlyBudgetDialog(
            context: context,
            ledger: widget.personalLedger,
            profileId: profileId,
            currencyCode: currency,
          ),
        ),
      (
        title: 'Personal Net Worth & Monthly Income',
        subtitle: 'Set cash in hand, net worth, or monthly income in Profile',
        keywords: 'net worth cash in hand monthly income profile',
        icon: Icons.savings_outlined,
        color: p.emerald,
        onTap: () => widget.onNavigateTab(4),
      ),
      (
        title: 'Fingerprint / Screen Lock Login',
        subtitle: 'Manage biometric quick login in Profile',
        keywords: 'fingerprint screen lock biometric security password login profile',
        icon: Icons.fingerprint,
        color: p.emerald,
        onTap: () => widget.onNavigateTab(4),
      ),
      (
        title: widget.isBusiness
            ? 'Switch to Personal Profile'
            : 'Switch to Business Profile',
        subtitle: 'Switch financial environment',
        keywords: 'switch personal business profile account',
        icon: Icons.swap_horiz_rounded,
        color: p.purple,
        onTap: () => widget.auth.switchProfile(
          widget.isBusiness ? ProfileType.personal : ProfileType.business,
        ),
      ),
      (
        title: widget.auth.isDarkMode
            ? 'Switch to Light Theme'
            : 'Switch to Dark Theme',
        subtitle: 'Toggle Light / Dark appearance',
        keywords: 'theme dark light mode color',
        icon: widget.auth.isDarkMode
            ? Icons.wb_sunny_rounded
            : Icons.nightlight_round,
        color: p.purple,
        onTap: () => widget.auth.setDarkMode(!widget.auth.isDarkMode),
      ),
    ];

    for (final target in appTargets) {
      if (target.title.toLowerCase().contains(q) ||
          target.keywords.contains(q)) {
        results.add((
          title: target.title,
          subtitle: target.subtitle,
          icon: target.icon,
          color: target.color,
          onTap: () {
            FocusScope.of(context).unfocus();
            target.onTap();
          },
        ));
      }
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final userName = widget.userName;
    final activeProfile = widget.activeProfile;
    final isBusiness = widget.isBusiness;
    final personalLedger = widget.personalLedger;
    final onRefreshHealth = widget.onRefreshHealth;
    final onNavigateTab = widget.onNavigateTab;

    final currency = activeProfile?.baseCurrency ?? 'INR';
    final netWorthParts = _splitZeroCurrency(currency);
    final profileId = activeProfile?.id ?? (isBusiness ? 'business' : 'personal');
    final personalRecords = isBusiness ? const <PersonalTransaction>[] : personalLedger.records;
    final businessRecords = isBusiness ? widget.businessLedger.records : const <BusinessTransaction>[];
    final budgetMinor = isBusiness
        ? widget.businessLedger.monthlyBudgetMinor
        : personalLedger.monthlyBudgetMinor;
    final summary = PersonalBudgetSuggestionEngine.analyzeMonth(
      records: personalRecords,
      monthlyBudgetMinor: isBusiness ? null : budgetMinor,
      currencyCode: currency,
    );
    final bizSummary = BusinessStrategyEngine.analyzeMonth(
      records: businessRecords,
      monthlyBudgetMinor: isBusiness ? budgetMinor : null,
      manualMonthlyRevenueMinor: isBusiness ? widget.businessLedger.manualMonthlyRevenueMinor : null,
      currencyCode: currency,
    );
    final manualNetWorthMinor = isBusiness
        ? widget.businessLedger.manualNetWorthMinor
        : personalLedger.manualNetWorthMinor;
    final manualIncomeMinor = isBusiness
        ? widget.businessLedger.manualMonthlyRevenueMinor
        : personalLedger.manualMonthlyIncomeMinor;
    final effectiveIncomeMinor = isBusiness
        ? (manualIncomeMinor ?? 0) + bizSummary.monthlyRevenueMinor + bizSummary.stockSellMinor
        : (manualIncomeMinor ?? 0) + summary.monthlyIncomeMinor;
    final effectiveExpenseMinor = isBusiness
        ? bizSummary.monthlyOuterOutflowMinor
        : summary.monthlyExpenseMinor;
    final effectiveNetWorthMinor = isBusiness
        ? (manualNetWorthMinor ?? 0) +
            bizSummary.monthlyRevenueMinor +
            bizSummary.stockSellMinor -
            bizSummary.monthlyOuterOutflowMinor
        : (manualNetWorthMinor ?? 0) + summary.monthlyIncomeMinor - summary.monthlyExpenseMinor;
    final scoreResult = isBusiness
        ? BusinessStrategyEngine.evaluateScore(
            records: businessRecords,
            summary: bizSummary,
            manualNetWorthMinor: manualNetWorthMinor,
            manualMonthlyRevenueMinor: manualIncomeMinor,
            monthlyBudgetMinor: budgetMinor,
          )
        : PersonalFinancialScoreEngine.evaluate(
            records: personalRecords,
            summary: summary,
            manualNetWorthMinor: manualNetWorthMinor,
            manualMonthlyIncomeMinor: manualIncomeMinor,
            monthlyBudgetMinor: budgetMinor,
          );
    final incomeLabel = formatMinorCurrency(effectiveIncomeMinor, currency);
    final expenseLabel = formatMinorCurrency(effectiveExpenseMinor, currency);
    final hasCustomNetWorth = manualNetWorthMinor != null ||
        effectiveIncomeMinor != 0 ||
        effectiveExpenseMinor != 0;
    final searchResults = _buildSearchResults(
      p: p,
      currency: currency,
      profileId: profileId,
      personalRecords: personalRecords,
    );

    return RefreshIndicator(
      color: p.purple,
      backgroundColor: p.card,
      onRefresh: onRefreshHealth,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        cacheExtent: 700,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
        // Top Universal Search Bar
        Container(
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border),
            boxShadow: p.isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _query = val),
            decoration: InputDecoration(
              hintText: 'Search transactions, home costs, score, budget, profile...',
              hintStyle: TextStyle(fontSize: 13, color: p.secondaryText),
              prefixIcon: Icon(Icons.search_rounded, color: p.purple, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: Icon(Icons.close_rounded, size: 18, color: p.secondaryText),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
          ),
        ),
        if (_query.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: searchResults.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        'No matching results for "$_query".',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: p.secondaryText),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
                          child: Text(
                            'Search Results (${searchResults.length})',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: p.secondaryText,
                            ),
                          ),
                        ),
                        for (final item in searchResults.take(8))
                          ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: item.color.withValues(alpha: 0.14),
                              child: Icon(item.icon, size: 16, color: item.color),
                            ),
                            title: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: p.primaryText,
                              ),
                            ),
                            subtitle: Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: p.secondaryText,
                            ),
                            onTap: item.onTap,
                          ),
                      ],
                    ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        // Hero Net Worth Card
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.border),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.isDark
                  ? const [Color(0xFF17213B), Color(0xFF10182C)]
                  : const [Color(0xFFFFFFFF), Color(0xFFEEF4FF)],
            ),
            boxShadow: p.isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: -10,
                  bottom: 24,
                  width: 190,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _ContourLinesPainter(
                        lineColor: p.isDark
                            ? p.emerald.withValues(alpha: 0.12)
                            : const Color(0xFFCBD5E1).withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                isBusiness ? 'Business Net Worth' : 'Personal Net Worth',
                                style: TextStyle(
                                  color: p.primaryText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Icon(Icons.info_outline, size: 15, color: p.secondaryText),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (hasCustomNetWorth)
                        Text(
                          formatMinorCurrency(effectiveNetWorthMinor, currency),
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: p.primaryText,
                            letterSpacing: -0.5,
                          ),
                        )
                      else
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: netWorthParts.whole,
                                style: TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  color: p.primaryText,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              if (netWorthParts.decimal.isNotEmpty)
                                TextSpan(
                                  text: netWorthParts.decimal,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: p.secondaryText,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.emerald.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: p.emerald.withValues(alpha: 0.30)),
                        ),
                        child: Text(
                          '↗ 0.0% this month · Provisional',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.emerald,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Divider(height: 1, color: p.border),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: onRefreshHealth,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Last synced: Just now · ',
                                    style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                                  ),
                                  Text(
                                    'Refresh',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.emerald,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(Icons.refresh, size: 13, color: p.emerald),
                                ],
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => onNavigateTab(1),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              side: BorderSide(color: p.border),
                              backgroundColor: p.card,
                              foregroundColor: p.primaryText,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 14),
                            label: const Text(
                              'Add Account',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Monthly Income + Monthly Expenses Row
        Row(
          children: [
            Expanded(
              child: _MetricSparkCard(
                title: isBusiness ? 'Monthly Revenue' : 'Monthly Income',
                amount: incomeLabel,
                badgeText: isBusiness
                    ? (manualIncomeMinor != null
                        ? 'Profile + ${businessRecords.where((r) => r.isInflow).length} inflows'
                        : '${businessRecords.where((r) => r.isInflow).length} inflows')
                    : (manualIncomeMinor != null
                        ? 'Profile + ${personalRecords.where((r) => r.type == PersonalRecordType.income).length} records'
                        : '${personalRecords.where((r) => r.type == PersonalRecordType.income).length} income records'),
                accent: p.emerald,
                bgColors: p.isDark
                    ? [p.emerald.withValues(alpha: 0.14), p.card]
                    : [const Color(0xFFECFDF5), const Color(0xFFFFFFFF)],
                borderColor: p.emerald.withValues(alpha: p.isDark ? 0.35 : 0.25),
                icon: Icons.north_east_rounded,
                points: const [0.22, 0.30, 0.26, 0.55, 0.48, 0.78],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricSparkCard(
                title: isBusiness ? 'Outer & Team Costs' : 'Monthly Expenses',
                amount: expenseLabel,
                badgeText: isBusiness
                    ? '${businessRecords.where((r) => !r.isInflow).length} invest/team records'
                    : '${personalRecords.where((r) => r.type == PersonalRecordType.expense).length} transactions',
                accent: p.negative,
                bgColors: p.isDark
                    ? [p.negative.withValues(alpha: 0.14), p.card]
                    : [const Color(0xFFFFF1F2), const Color(0xFFFFFFFF)],
                borderColor: p.negative.withValues(alpha: p.isDark ? 0.35 : 0.25),
                icon: Icons.south_east_rounded,
                points: const [0.75, 0.42, 0.56, 0.34, 0.40, 0.22],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (!isBusiness) ...[
          _PersonalServicesAndBudgetCard(
            currency: currency,
            profileId: profileId,
            ledger: personalLedger,
            summary: summary,
          ),
          const SizedBox(height: 12),
        ] else ...[
          _BusinessServicesAndStrategyCard(
            currency: currency,
            profileId: profileId,
            ledger: widget.businessLedger,
            summary: bizSummary,
          ),
          const SizedBox(height: 12),
        ],

        // Personal / Business Financial Score Card
        ScoreRingCard(
          title: isBusiness ? 'Business Financial Score' : 'Personal Financial Score',
          score: scoreResult.score,
          rankLabel: scoreResult.rankLabel,
          confidenceLabel: scoreResult.confidenceLabel,
          isBusiness: isBusiness,
        ),
        const SizedBox(height: 12),
        FinancialLevelCard(
          tier: FinancialLevelEvaluator.evaluate(
            score: scoreResult.score,
            netWorthMinor: effectiveNetWorthMinor,
            expenseMinor: effectiveExpenseMinor,
            budgetMinor: budgetMinor,
            currencyCode: currency,
          ),
          isBusiness: isBusiness,
        ),
        const SizedBox(height: 12),

        // Recent Transactions Card
        Container(
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.border),
            boxShadow: p.isDark
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: p.primaryText,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onNavigateTab(1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'See All',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: p.emerald,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(Icons.arrow_forward, size: 14, color: p.emerald),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (!isBusiness && personalRecords.isNotEmpty) ...[
                for (final tx in personalRecords.take(4))
                  _PersonalTxRow(
                    tx: tx,
                    currency: currency,
                    palette: p,
                    onDelete: () => personalLedger.deleteTransaction(
                      profileId: profileId,
                      transactionId: tx.id,
                    ),
                  ),
                const SizedBox(height: 12),
              ] else if (isBusiness && businessRecords.isNotEmpty) ...[
                for (final tx in businessRecords.take(4))
                  _BusinessTxRow(
                    tx: tx,
                    currency: currency,
                    palette: p,
                    onDelete: () => widget.businessLedger.deleteRecord(
                      profileId: profileId,
                      transactionId: tx.id,
                    ),
                  ),
                const SizedBox(height: 12),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            p.purple.withValues(alpha: 0.16),
                            p.emerald.withValues(alpha: 0.14),
                          ],
                        ),
                        border: Border.all(color: p.purple.withValues(alpha: 0.25)),
                      ),
                      child: Icon(Icons.layers_rounded, color: p.purple, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, $userName',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: p.primaryText,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isBusiness
                                ? 'Business manual ledger ready — no entries yet'
                                : 'Tap + Add Record to memorize where you spend money',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: p.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              _StageStepChip(label: 'Stage 1', done: true, palette: p),
                              _StageStepChip(label: 'Stage 2', done: true, palette: p),
                              _StageStepChip(label: 'Stage 3', done: true, palette: p),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              if (!isBusiness) ...[
                OutlinedButton.icon(
                  onPressed: () => showAddPersonalTransactionSheet(
                    context: context,
                    ledger: personalLedger,
                    profileId: profileId,
                    currencyCode: currency,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Home / Personal Expense'),
                ),
                const SizedBox(height: 10),
              ] else ...[
                OutlinedButton.icon(
                  onPressed: () => showAddBusinessRecordSheet(
                    context: context,
                    ledger: widget.businessLedger,
                    profileId: profileId,
                    currencyCode: currency,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Add Stock, SIP or Team Record'),
                ),
                const SizedBox(height: 10),
              ],
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [p.purple, p.emerald],
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onNavigateTab(1),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'View Finance Ledger',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 17, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AdvancedCalculatorCard(currencyCode: currency),
      ],
      ),
    );
  }
}

class _StageStepChip extends StatelessWidget {
  final String label;
  final bool done;
  final MoneyMapPalette palette;

  const _StageStepChip({
    required this.label,
    required this.done,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: done ? palette.emerald : palette.secondaryText,
          ),
        ),
        const SizedBox(width: 3),
        Icon(
          done ? Icons.check_rounded : Icons.lock_outline_rounded,
          size: 13,
          color: done ? palette.emerald : palette.secondaryText,
        ),
      ],
    );
  }
}

class _MetricSparkCard extends StatelessWidget {
  final String title;
  final String amount;
  final String badgeText;
  final Color accent;
  final List<Color> bgColors;
  final Color borderColor;
  final IconData icon;
  final List<double> points;

  const _MetricSparkCard({
    required this.title,
    required this.amount,
    required this.badgeText,
    required this.accent,
    required this.bgColors,
    required this.borderColor,
    required this.icon,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgColors,
        ),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 15),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: p.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: p.primaryText,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withValues(alpha: 0.28)),
                  ),
                  child: Text(
                    badgeText,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 42,
                height: 18,
                child: CustomPaint(
                  painter: _SparklinePainter(color: accent, points: points),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final Color color;
  final List<double> points;

  _SparklinePainter({required this.color, required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final y = size.height - (points[i].clamp(0.0, 1.0) * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);

    final lastX = size.width;
    final lastY = size.height - (points.last.clamp(0.0, 1.0) * size.height);
    canvas.drawCircle(
      Offset(lastX, lastY),
      2.6,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.points != points;
}

class _DotGridPainter extends CustomPainter {
  final Color dotColor;

  _DotGridPainter({required this.dotColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    const step = 24.0;
    for (double x = 12; x < size.width; x += step) {
      for (double y = 12; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}

class _ContourLinesPainter extends CustomPainter {
  final Color lineColor;

  _ContourLinesPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 1; i <= 5; i++) {
      final path = Path()
        ..moveTo(size.width * 0.1 * i, 0)
        ..quadraticBezierTo(
          size.width * (0.25 + i * 0.08),
          size.height * 0.45,
          size.width,
          size.height * (0.2 + i * 0.14),
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ContourLinesPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

class _PersonalServicesAndBudgetCard extends StatefulWidget {
  final String currency;
  final String profileId;
  final PersonalLedgerController ledger;
  final PersonalBudgetSummary summary;

  const _PersonalServicesAndBudgetCard({
    required this.currency,
    required this.profileId,
    required this.ledger,
    required this.summary,
  });

  @override
  State<_PersonalServicesAndBudgetCard> createState() =>
      _PersonalServicesAndBudgetCardState();
}

class _PersonalServicesAndBudgetCardState
    extends State<_PersonalServicesAndBudgetCard> {
  final _placeController = TextEditingController();
  final _customTypeController = TextEditingController();
  final _amountController = TextEditingController();

  static const _quickHomeServices = [
    (label: 'Home Rent', category: 'Home Rent / EMI', icon: Icons.home_outlined),
    (label: 'Utilities', category: 'Electricity & Water', icon: Icons.bolt_outlined),
    (label: 'Groceries', category: 'Groceries & Kitchen', icon: Icons.shopping_basket_outlined),
    (label: 'Internet', category: 'Internet & Mobile', icon: Icons.wifi),
    (label: 'Maintenance', category: 'Home Maintenance', icon: Icons.build_outlined),
    (label: 'Domestic Help', category: 'Domestic Help & Gas', icon: Icons.cleaning_services_outlined),
    (label: 'Food & Dining', category: 'Food & Dining', icon: Icons.restaurant_outlined),
    (label: 'Transport', category: 'Transportation', icon: Icons.directions_car_outlined),
    (label: 'Healthcare', category: 'Healthcare', icon: Icons.medical_services_outlined),
    (label: 'Other / Extra', category: 'Other Expense', icon: Icons.add_box_outlined),
  ];

  @override
  void dispose() {
    _placeController.dispose();
    _customTypeController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveQuickExtraExpense() async {
    final place = _placeController.text.trim();
    final minor = parseAmountToMinor(
      _amountController.text,
      minorUnit: widget.currency.toUpperCase() == 'JPY' ? 0 : 2,
    );
    if (place.isEmpty || minor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a spending place and valid amount.'),
        ),
      );
      return;
    }
    final customType = _customTypeController.text.trim();
    await widget.ledger.addTransaction(
      profileId: widget.profileId,
      type: PersonalRecordType.expense,
      category: customType.isNotEmpty ? customType : 'Other Expense',
      spentWhere: place,
      amountMinor: minor,
      date: DateTime.now(),
    );
    _placeController.clear();
    _customTypeController.clear();
    _amountController.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved spending at "$place"')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final currency = widget.currency;
    final profileId = widget.profileId;
    final ledger = widget.ledger;
    final summary = widget.summary;
    final budgetMinor = ledger.monthlyBudgetMinor;
    final hasBudget = budgetMinor != null && budgetMinor > 0;
    final ratio = hasBudget
        ? (summary.monthlyExpenseMinor / budgetMinor).clamp(0.0, 1.0)
        : 0.0;
    final overBudget = hasBudget && summary.monthlyExpenseMinor > budgetMinor;

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Home & Personal Services',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: p.primaryText,
                      ),
                    ),
                    Text(
                      'Tap any service to record & memorize where you spend',
                      style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => showMonthlyBudgetDialog(
                  context: context,
                  ledger: ledger,
                  profileId: profileId,
                  currencyCode: currency,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(color: p.purple.withValues(alpha: 0.45)),
                  foregroundColor: p.purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.tune_rounded, size: 14),
                label: Text(
                  hasBudget ? 'Edit Budget' : 'Monthly Budget',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final svc in _quickHomeServices)
                ActionChip(
                  avatar: Icon(svc.icon, size: 15, color: p.purple),
                  label: Text(
                    svc.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: p.primaryText,
                    ),
                  ),
                  backgroundColor: p.elevated,
                  side: BorderSide(color: p.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onPressed: () => showAddPersonalTransactionSheet(
                    context: context,
                    ledger: ledger,
                    profileId: profileId,
                    currencyCode: currency,
                    initialCategory: svc.category,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Quick Add Any Extra Expense / Spending Place',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _placeController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    isDense: true,
                    labelText: 'Spending Place / Purpose',
                    hintText: 'e.g. Local Shop, Tuition, Gift, Coffee',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _customTypeController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          isDense: true,
                          labelText: 'Type (Optional)',
                          hintText: 'e.g. Extra, Travel',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _saveQuickExtraExpense(),
                        decoration: const InputDecoration(
                          isDense: true,
                          labelText: 'Amount',
                          hintText: '0',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _saveQuickExtraExpense,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: const Icon(Icons.add_task_rounded, size: 17),
                  label: const Text(
                    'Save Extra Expense Record',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: p.border),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  hasBudget
                      ? 'Monthly Budget: ${formatMinorCurrency(budgetMinor, currency)}'
                      : 'Monthly Budget: Not Set (Optional)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                Text(
                  'Home Costs: ${formatMinorCurrency(summary.homeCostMinor, currency)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.emerald,
                  ),
                ),
              ],
            ),
          ),
          if (hasBudget) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: p.elevated,
              color: overBudget ? p.negative : p.emerald,
            ),
            const SizedBox(height: 6),
            Text(
              overBudget
                  ? 'Spent ${formatMinorCurrency(summary.monthlyExpenseMinor, currency)} (exceeded by ${formatMinorCurrency(summary.monthlyExpenseMinor - budgetMinor, currency)})'
                  : 'Spent ${formatMinorCurrency(summary.monthlyExpenseMinor, currency)} · Remaining ${formatMinorCurrency(budgetMinor - summary.monthlyExpenseMinor, currency)}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: overBudget ? p.negative : p.secondaryText,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.purple.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.purple.withValues(alpha: 0.22)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calculate_outlined, size: 16, color: p.purple),
                    const SizedBox(width: 6),
                    Text(
                      'Budget & Spending Reduction Tips',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final tip in summary.suggestions)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• ', style: TextStyle(color: p.purple, fontWeight: FontWeight.w700)),
                        Expanded(
                          child: Text(
                            tip,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              color: p.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalTxRow extends StatelessWidget {
  final PersonalTransaction tx;
  final String currency;
  final MoneyMapPalette palette;
  final VoidCallback onDelete;

  const _PersonalTxRow({
    required this.tx,
    required this.currency,
    required this.palette,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == PersonalRecordType.income;
    final isSavings = tx.type == PersonalRecordType.savings;
    final amountColor = isIncome
        ? palette.emerald
        : (isSavings ? palette.purple : palette.negative);
    final prefix = isIncome ? '+' : (isSavings ? '• ' : '-');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: amountColor.withValues(alpha: 0.14),
            child: Icon(
              isIncome
                  ? Icons.arrow_downward_rounded
                  : (isSavings ? Icons.savings_outlined : Icons.receipt_long_rounded),
              size: 17,
              color: amountColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.spentWhere,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: palette.primaryText,
                  ),
                ),
                Text(
                  '${tx.category} · ${DateFormat('dd MMM').format(tx.date)}${tx.notes.isNotEmpty ? " · ${tx.notes}" : ""}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$prefix${formatMinorCurrency(tx.amountMinor, currency)}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: amountColor,
            ),
          ),
          IconButton(
            tooltip: 'Delete record',
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.only(left: 6),
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, size: 16, color: palette.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _BusinessServicesAndStrategyCard extends StatefulWidget {
  final String currency;
  final String profileId;
  final BusinessLedgerController ledger;
  final BusinessPortfolioSummary summary;

  const _BusinessServicesAndStrategyCard({
    required this.currency,
    required this.profileId,
    required this.ledger,
    required this.summary,
  });

  @override
  State<_BusinessServicesAndStrategyCard> createState() =>
      _BusinessServicesAndStrategyCardState();
}

class _BusinessServicesAndStrategyCardState
    extends State<_BusinessServicesAndStrategyCard> {
  final _assetController = TextEditingController();
  final _qtyController = TextEditingController();
  final _amountController = TextEditingController();
  BusinessRecordType _quickType = BusinessRecordType.stockBuy;

  static const _quickBizServices = [
    (label: 'Buy Stock', type: BusinessRecordType.stockBuy, icon: Icons.candlestick_chart_outlined),
    (label: 'Sell Stock', type: BusinessRecordType.stockSell, icon: Icons.sell_outlined),
    (label: 'Fund SIP', type: BusinessRecordType.sipInvest, icon: Icons.auto_graph_rounded),
    (label: 'Outer Invest', type: BusinessRecordType.capitalInvest, icon: Icons.account_balance_outlined),
    (label: 'Team Record', type: BusinessRecordType.teamExpense, icon: Icons.groups_outlined),
    (label: 'Revenue In', type: BusinessRecordType.revenue, icon: Icons.trending_up_rounded),
  ];

  @override
  void dispose() {
    _assetController.dispose();
    _qtyController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveQuickBizRecord() async {
    final asset = _assetController.text.trim();
    final minor = parseAmountToMinor(
      _amountController.text,
      minorUnit: widget.currency.toUpperCase() == 'JPY' ? 0 : 2,
    );
    if (asset.isEmpty || minor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter stock, fund, or team member and a valid amount.'),
        ),
      );
      return;
    }
    final matchingCat = businessCategories.firstWhere(
      (c) => c.defaultType == _quickType,
      orElse: () => businessCategories.first,
    );
    await widget.ledger.addRecord(
      profileId: widget.profileId,
      type: _quickType,
      category: matchingCat.name,
      assetOrParty: asset,
      amountMinor: minor,
      quantityLabel: _qtyController.text.trim(),
      date: DateTime.now(),
    );
    _assetController.clear();
    _qtyController.clear();
    _amountController.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved business record: $asset')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final currency = widget.currency;
    final summary = widget.summary;
    final budgetMinor = widget.ledger.monthlyBudgetMinor;
    final hasBudget = budgetMinor != null && budgetMinor > 0;

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Investments, SIP & Team Tracker',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: p.primaryText,
                      ),
                    ),
                    Text(
                      'Track outer investments, stocks, fund SIPs & team records',
                      style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => showBusinessBudgetDialog(
                  context: context,
                  ledger: widget.ledger,
                  profileId: widget.profileId,
                  currencyCode: currency,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: BorderSide(color: p.emerald.withValues(alpha: 0.45)),
                  foregroundColor: p.emerald,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.tune_rounded, size: 14),
                label: Text(
                  hasBudget ? 'Edit Target' : 'Target',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final svc in _quickBizServices)
                ActionChip(
                  avatar: Icon(svc.icon, size: 15, color: p.emerald),
                  label: Text(
                    svc.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: p.primaryText,
                    ),
                  ),
                  backgroundColor: p.elevated,
                  side: BorderSide(color: p.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onPressed: () => showAddBusinessRecordSheet(
                    context: context,
                    ledger: widget.ledger,
                    profileId: widget.profileId,
                    currencyCode: currency,
                    initialType: svc.type,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Quick Add Stock, SIP, Investment or Team Record',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final opt in [
                        (type: BusinessRecordType.stockBuy, label: 'Stock Buy'),
                        (type: BusinessRecordType.stockSell, label: 'Stock Sell'),
                        (type: BusinessRecordType.sipInvest, label: 'Fund SIP'),
                        (type: BusinessRecordType.teamExpense, label: 'Team'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(opt.label, style: const TextStyle(fontSize: 11)),
                            selected: _quickType == opt.type,
                            onSelected: (_) => setState(() => _quickType = opt.type),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _assetController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: _quickType == BusinessRecordType.teamExpense
                        ? 'Team Member / Vendor'
                        : 'Stock / Mutual Fund / Investment',
                    hintText: _quickType == BusinessRecordType.teamExpense
                        ? 'e.g. Ankit - Payroll'
                        : 'e.g. TCS, Nifty 50 SIP',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _qtyController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          isDense: true,
                          labelText: 'Qty / Note',
                          hintText: '10 qty',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _saveQuickBizRecord(),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: 'Amount ($currency)',
                          hintText: '0',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _saveQuickBizRecord,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.emerald,
                    foregroundColor: const Color(0xFF062116),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  icon: const Icon(Icons.add_task_rounded, size: 17),
                  label: const Text(
                    'Save Business / Team Record',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.emerald.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.emerald.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_graph_rounded, size: 16, color: p.emerald),
                    const SizedBox(width: 6),
                    Text(
                      'Buy, Sell, Invest & Fund SIP Rules',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final tip in summary.suggestions)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• ', style: TextStyle(color: p.emerald, fontWeight: FontWeight.w700)),
                        Expanded(
                          child: Text(
                            tip,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              color: p.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessTxRow extends StatelessWidget {
  final BusinessTransaction tx;
  final String currency;
  final MoneyMapPalette palette;
  final VoidCallback onDelete;

  const _BusinessTxRow({
    required this.tx,
    required this.currency,
    required this.palette,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = tx.isInflow
        ? palette.emerald
        : (tx.type == BusinessRecordType.teamExpense ? palette.negative : palette.purple);
    final prefix = tx.isInflow ? '+' : '-';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(
              tx.type == BusinessRecordType.teamExpense
                  ? Icons.groups_outlined
                  : (tx.isInflow ? Icons.trending_up : Icons.candlestick_chart_outlined),
              size: 17,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${tx.assetOrParty}${tx.quantityLabel.isNotEmpty ? " (${tx.quantityLabel})" : ""}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: palette.primaryText,
                  ),
                ),
                Text(
                  '${tx.category} · ${DateFormat('dd MMM, hh:mm a').format(tx.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$prefix${formatMinorCurrency(tx.amountMinor, currency)}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          IconButton(
            tooltip: 'Delete record',
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.only(left: 6),
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, size: 16, color: palette.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _FinanceTab extends StatefulWidget {
  final FinancialProfileModel? activeProfile;
  final bool isBusiness;
  final PersonalLedgerController personalLedger;
  final BusinessLedgerController businessLedger;
  final AssetLedgerController assetLedger;
  final LiabilityLedgerController liabilityLedger;
  final Future<void> Function() onRefresh;

  const _FinanceTab({
    required this.activeProfile,
    required this.isBusiness,
    required this.personalLedger,
    required this.businessLedger,
    required this.assetLedger,
    required this.liabilityLedger,
    required this.onRefresh,
  });

  @override
  State<_FinanceTab> createState() => _FinanceTabState();
}

class _FinanceTabState extends State<_FinanceTab> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final currency = widget.activeProfile?.baseCurrency ?? 'INR';
    final profileId = widget.activeProfile?.id ?? (widget.isBusiness ? 'business' : 'personal');
    final records = widget.isBusiness
        ? const <PersonalTransaction>[]
        : widget.personalLedger.records;
    final bizRecords = widget.isBusiness
        ? widget.businessLedger.records
        : const <BusinessTransaction>[];
    final summary = PersonalBudgetSuggestionEngine.analyzeMonth(
      records: records,
      monthlyBudgetMinor: widget.isBusiness ? null : widget.personalLedger.monthlyBudgetMinor,
      currencyCode: currency,
    );
    final bizSummary = BusinessStrategyEngine.analyzeMonth(
      records: bizRecords,
      monthlyBudgetMinor: widget.isBusiness ? widget.businessLedger.monthlyBudgetMinor : null,
      manualMonthlyRevenueMinor: widget.isBusiness ? widget.businessLedger.manualMonthlyRevenueMinor : null,
      currencyCode: currency,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            colors: [p.purple, p.emerald],
          ),
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () {
            if (widget.isBusiness) {
              showAddBusinessRecordSheet(
                context: context,
                ledger: widget.businessLedger,
                profileId: profileId,
                currencyCode: currency,
              );
            } else {
              showAddPersonalTransactionSheet(
                context: context,
                ledger: widget.personalLedger,
                profileId: profileId,
                currencyCode: currency,
              );
            }
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(
            widget.isBusiness ? 'Add Stock / Team Record' : 'Add Expense / Record',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: p.purple,
        backgroundColor: p.card,
        onRefresh: widget.onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
          if (widget.isBusiness) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Investments, Stocks, SIP & Team Log',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (bizRecords.isEmpty)
                      Text(
                        'No business investment or team records yet. Tap "Add Stock / Team Record" below to start tracking.',
                        style: TextStyle(fontSize: 13, color: p.secondaryText),
                      )
                    else
                      for (final tx in bizRecords)
                        _BusinessTxRow(
                          tx: tx,
                          currency: currency,
                          palette: p,
                          onDelete: () => widget.businessLedger.deleteRecord(
                            profileId: profileId,
                            transactionId: tx.id,
                          ),
                        ),
                  ],
                ),
              ),
            ),
            if (bizSummary.outflowByCategoryMinor.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Business Allocation',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final entry in bizSummary.outflowByCategoryMinor.entries) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.key, style: TextStyle(fontSize: 13, color: p.primaryText)),
                            Text(
                              formatMinorCurrency(entry.value, currency),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: p.purple,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
          ],
          if (!widget.isBusiness) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recorded Spending & Memory',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (records.isEmpty)
                      Text(
                        'No personal entries yet. Tap "Add Expense / Record" below to save where and what you spent money on.',
                        style: TextStyle(fontSize: 13, color: p.secondaryText),
                      )
                    else ...[
                      for (final tx in records)
                        _PersonalTxRow(
                          tx: tx,
                          currency: currency,
                          palette: p,
                          onDelete: () => widget.personalLedger.deleteTransaction(
                            profileId: profileId,
                            transactionId: tx.id,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            if (summary.expenseByCategoryMinor.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Category Breakdown',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final entry in summary.expenseByCategoryMinor.entries) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.key, style: TextStyle(fontSize: 13, color: p.primaryText)),
                            Text(
                              formatMinorCurrency(entry.value, currency),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: p.negative,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
          ],
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('Assets')),
              ButtonSegment(value: 1, label: Text('Liabilities')),
            ],
            selected: {_segment},
            onSelectionChanged: (sel) => setState(() => _segment = sel.first),
          ),
          const SizedBox(height: 14),
          if (_segment == 0) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Total Assets: ${formatMinorCurrency(widget.assetLedger.totalAssetsMinor(profileId), currency)}',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: p.primaryText,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => showAddAssetSheet(
                            context: context,
                            assetLedger: widget.assetLedger,
                            profileId: profileId,
                            currencyCode: currency,
                            isBusiness: widget.isBusiness,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            side: BorderSide(color: p.purple.withValues(alpha: 0.45)),
                            foregroundColor: p.purple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 15),
                          label: const Text(
                            'Add Asset',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _LedgerSlotTile(
                      icon: Icons.account_balance,
                      title: 'Bank Accounts',
                      subtitle: 'Tap to add bank balance',
                      value: formatMinorCurrency(
                        widget.assetLedger.categoryTotalMinor(profileId, 'Bank Accounts'),
                        currency,
                      ),
                      onTap: () => showAddAssetSheet(
                        context: context,
                        assetLedger: widget.assetLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Bank Accounts',
                      ),
                    ),
                    _LedgerSlotTile(
                      icon: Icons.show_chart,
                      title: 'Mutual Funds & Stocks',
                      subtitle: 'Tap to add holdings',
                      value: formatMinorCurrency(
                        widget.assetLedger.categoryTotalMinor(profileId, 'Mutual Funds & Stocks'),
                        currency,
                      ),
                      onTap: () => showAddAssetSheet(
                        context: context,
                        assetLedger: widget.assetLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Mutual Funds & Stocks',
                      ),
                    ),
                    _LedgerSlotTile(
                      icon: Icons.diamond_outlined,
                      title: 'Gold & Physical Assets',
                      subtitle: 'Tap to add gold / valuables',
                      value: formatMinorCurrency(
                        widget.assetLedger.categoryTotalMinor(profileId, 'Gold & Physical Assets'),
                        currency,
                      ),
                      onTap: () => showAddAssetSheet(
                        context: context,
                        assetLedger: widget.assetLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Gold & Physical Assets',
                      ),
                    ),
                    _LedgerSlotTile(
                      icon: Icons.home_work_outlined,
                      title: 'Real Estate',
                      subtitle: 'Tap to add property / land',
                      value: formatMinorCurrency(
                        widget.assetLedger.categoryTotalMinor(profileId, 'Real Estate'),
                        currency,
                      ),
                      onTap: () => showAddAssetSheet(
                        context: context,
                        assetLedger: widget.assetLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Real Estate',
                      ),
                    ),
                    _LedgerSlotTile(
                      icon: Icons.savings_outlined,
                      title: 'Cash & Fixed Deposits',
                      subtitle: 'Tap to add cash / FD',
                      value: formatMinorCurrency(
                        widget.assetLedger.categoryTotalMinor(profileId, 'Cash & Fixed Deposits'),
                        currency,
                      ),
                      onTap: () => showAddAssetSheet(
                        context: context,
                        assetLedger: widget.assetLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Cash & Fixed Deposits',
                      ),
                    ),
                    if (widget.isBusiness)
                      _LedgerSlotTile(
                        icon: Icons.precision_manufacturing_outlined,
                        title: 'Business Equipment',
                        subtitle: 'Tap to add equipment / inventory',
                        value: formatMinorCurrency(
                          widget.assetLedger.categoryTotalMinor(profileId, 'Business Equipment'),
                          currency,
                        ),
                        onTap: () => showAddAssetSheet(
                          context: context,
                          assetLedger: widget.assetLedger,
                          profileId: profileId,
                          currencyCode: currency,
                          isBusiness: widget.isBusiness,
                          initialCategory: 'Business Equipment',
                        ),
                      ),
                    _LedgerSlotTile(
                      icon: Icons.add_box_outlined,
                      title: 'Other Assets',
                      subtitle: 'Tap to add any custom asset',
                      value: formatMinorCurrency(
                        widget.assetLedger.categoryTotalMinor(profileId, 'Other Assets'),
                        currency,
                      ),
                      onTap: () => showAddAssetSheet(
                        context: context,
                        assetLedger: widget.assetLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Other Assets',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.assetLedger.assetsFor(profileId).isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isBusiness ? 'Saved Business Assets' : 'Saved Personal Assets',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final asset in widget.assetLedger.assetsFor(profileId))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: p.emerald.withValues(alpha: 0.14),
                            child: Icon(Icons.account_balance_wallet_outlined, size: 18, color: p.emerald),
                          ),
                          title: Text(
                            asset.name,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: p.primaryText,
                            ),
                          ),
                          subtitle: Text(
                            '${asset.category}${asset.notes.isNotEmpty ? " · ${asset.notes}" : ""}',
                            style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatMinorCurrency(asset.currentValueMinor, currency),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.emerald,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete asset',
                                icon: Icon(Icons.delete_outline, size: 17, color: p.secondaryText),
                                onPressed: () => widget.assetLedger.deleteAsset(
                                  profileId: profileId,
                                  assetId: asset.id,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
          if (_segment == 1) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Total Liabilities: ${formatMinorCurrency(widget.liabilityLedger.totalLiabilitiesMinor(profileId), currency)}',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: p.primaryText,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => showAddLiabilitySheet(
                            context: context,
                            liabilityLedger: widget.liabilityLedger,
                            profileId: profileId,
                            currencyCode: currency,
                            isBusiness: widget.isBusiness,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            side: BorderSide(color: p.negative.withValues(alpha: 0.45)),
                            foregroundColor: p.negative,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 15),
                          label: const Text(
                            'Add Liability',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (!widget.isBusiness) ...[
                      _LedgerSlotTile(
                        icon: Icons.person_outline,
                        title: 'Personal Loans',
                        subtitle: 'Tap to add personal loan',
                        value: formatMinorCurrency(
                          widget.liabilityLedger.categoryTotalMinor(profileId, 'Personal Loans'),
                          currency,
                        ),
                        onTap: () => showAddLiabilitySheet(
                          context: context,
                          liabilityLedger: widget.liabilityLedger,
                          profileId: profileId,
                          currencyCode: currency,
                          isBusiness: widget.isBusiness,
                          initialCategory: 'Personal Loans',
                        ),
                      ),
                      _LedgerSlotTile(
                        icon: Icons.home_outlined,
                        title: 'Home Loans',
                        subtitle: 'Tap to add home loan',
                        value: formatMinorCurrency(
                          widget.liabilityLedger.categoryTotalMinor(profileId, 'Home Loans'),
                          currency,
                        ),
                        onTap: () => showAddLiabilitySheet(
                          context: context,
                          liabilityLedger: widget.liabilityLedger,
                          profileId: profileId,
                          currencyCode: currency,
                          isBusiness: widget.isBusiness,
                          initialCategory: 'Home Loans',
                        ),
                      ),
                      _LedgerSlotTile(
                        icon: Icons.directions_car_outlined,
                        title: 'Vehicle Loans',
                        subtitle: 'Tap to add vehicle loan',
                        value: formatMinorCurrency(
                          widget.liabilityLedger.categoryTotalMinor(profileId, 'Vehicle Loans'),
                          currency,
                        ),
                        onTap: () => showAddLiabilitySheet(
                          context: context,
                          liabilityLedger: widget.liabilityLedger,
                          profileId: profileId,
                          currencyCode: currency,
                          isBusiness: widget.isBusiness,
                          initialCategory: 'Vehicle Loans',
                        ),
                      ),
                      _LedgerSlotTile(
                        icon: Icons.school_outlined,
                        title: 'Education Loans',
                        subtitle: 'Tap to add education loan',
                        value: formatMinorCurrency(
                          widget.liabilityLedger.categoryTotalMinor(profileId, 'Education Loans'),
                          currency,
                        ),
                        onTap: () => showAddLiabilitySheet(
                          context: context,
                          liabilityLedger: widget.liabilityLedger,
                          profileId: profileId,
                          currencyCode: currency,
                          isBusiness: widget.isBusiness,
                          initialCategory: 'Education Loans',
                        ),
                      ),
                    ] else
                      _LedgerSlotTile(
                        icon: Icons.business_center_outlined,
                        title: 'Business Loans',
                        subtitle: 'Tap to add business loan',
                        value: formatMinorCurrency(
                          widget.liabilityLedger.categoryTotalMinor(profileId, 'Business Loans'),
                          currency,
                        ),
                        onTap: () => showAddLiabilitySheet(
                          context: context,
                          liabilityLedger: widget.liabilityLedger,
                          profileId: profileId,
                          currencyCode: currency,
                          isBusiness: widget.isBusiness,
                          initialCategory: 'Business Loans',
                        ),
                      ),
                    _LedgerSlotTile(
                      icon: Icons.credit_card,
                      title: 'Credit Card Debt',
                      subtitle: 'Tap to add card balance',
                      value: formatMinorCurrency(
                        widget.liabilityLedger.categoryTotalMinor(profileId, 'Credit Card Debt'),
                        currency,
                      ),
                      onTap: () => showAddLiabilitySheet(
                        context: context,
                        liabilityLedger: widget.liabilityLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Credit Card Debt',
                      ),
                    ),
                    _LedgerSlotTile(
                      icon: Icons.add_box_outlined,
                      title: 'Other Liabilities',
                      subtitle: 'Tap to add any custom liability',
                      value: formatMinorCurrency(
                        widget.liabilityLedger.categoryTotalMinor(profileId, 'Other Liabilities'),
                        currency,
                      ),
                      onTap: () => showAddLiabilitySheet(
                        context: context,
                        liabilityLedger: widget.liabilityLedger,
                        profileId: profileId,
                        currencyCode: currency,
                        isBusiness: widget.isBusiness,
                        initialCategory: 'Other Liabilities',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.liabilityLedger.liabilitiesFor(profileId).isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isBusiness ? 'Saved Business Liabilities' : 'Saved Personal Liabilities',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final item in widget.liabilityLedger.liabilitiesFor(profileId))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: p.negative.withValues(alpha: 0.14),
                            child: Icon(Icons.credit_score_outlined, size: 18, color: p.negative),
                          ),
                          title: Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: p.primaryText,
                            ),
                          ),
                          subtitle: Text(
                            '${item.category}${item.interestRate.isNotEmpty ? " · ${item.interestRate}%" : ""}${item.monthlyRepaymentMinor > 0 ? " · EMI ${formatMinorCurrency(item.monthlyRepaymentMinor, currency)}" : ""}${item.notes.isNotEmpty ? " · ${item.notes}" : ""}',
                            style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatMinorCurrency(item.outstandingMinor, currency),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.negative,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete liability',
                                icon: Icon(Icons.delete_outline, size: 17, color: p.secondaryText),
                                onPressed: () => widget.liabilityLedger.deleteLiability(
                                  profileId: profileId,
                                  liabilityId: item.id,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
        ),
      ),
    );
  }
}

class _LedgerSlotTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final VoidCallback? onTap;

  const _LedgerSlotTile({
    required this.icon,
    required this.title,
    this.subtitle = 'Manual · Stage 3',
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: p.purple.withValues(alpha: 0.12),
        child: Icon(icon, size: 18, color: p.purple),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: p.primaryText),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: p.secondaryText),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.w700, color: p.secondaryText),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.add_circle_outline, size: 16, color: p.purple),
          ],
        ],
      ),
    );
  }
}

class _GrowthTab extends StatelessWidget {
  final AuthController auth;
  final PersonalLedgerController personalLedger;
  final BusinessLedgerController businessLedger;

  const _GrowthTab({
    required this.auth,
    required this.personalLedger,
    required this.businessLedger,
  });

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final isBusiness = auth.activeProfileType == ProfileType.business;
    final personalCurrency = auth.personalProfile?.baseCurrency ?? 'INR';
    final businessCurrency = auth.businessProfile?.baseCurrency ?? 'INR';
    final personalSummary = PersonalBudgetSuggestionEngine.analyzeMonth(
      records: personalLedger.records,
      monthlyBudgetMinor: personalLedger.monthlyBudgetMinor,
      currencyCode: personalCurrency,
    );
    final personalScore = PersonalFinancialScoreEngine.evaluate(
      records: personalLedger.records,
      summary: personalSummary,
      manualNetWorthMinor: personalLedger.manualNetWorthMinor,
      manualMonthlyIncomeMinor: personalLedger.manualMonthlyIncomeMinor,
      monthlyBudgetMinor: personalLedger.monthlyBudgetMinor,
    );
    final bizSummary = BusinessStrategyEngine.analyzeMonth(
      records: businessLedger.records,
      monthlyBudgetMinor: businessLedger.monthlyBudgetMinor,
      manualMonthlyRevenueMinor: businessLedger.manualMonthlyRevenueMinor,
      currencyCode: businessCurrency,
    );
    final bizScore = BusinessStrategyEngine.evaluateScore(
      records: businessLedger.records,
      summary: bizSummary,
      manualNetWorthMinor: businessLedger.manualNetWorthMinor,
      manualMonthlyRevenueMinor: businessLedger.manualMonthlyRevenueMinor,
      monthlyBudgetMinor: businessLedger.monthlyBudgetMinor,
    );
    final activeScore = isBusiness ? bizScore : personalScore;
    final activeCurrency = isBusiness ? businessCurrency : personalCurrency;
    final activeProfileId = isBusiness
        ? (auth.businessProfile?.id ?? 'business')
        : (auth.personalProfile?.id ?? 'personal');

    final effectiveInflow = isBusiness
        ? (businessLedger.manualMonthlyRevenueMinor ?? 0) +
            bizSummary.monthlyRevenueMinor +
            bizSummary.stockSellMinor
        : (personalLedger.manualMonthlyIncomeMinor ?? 0) +
            personalSummary.monthlyIncomeMinor;
    final effectiveOutflow = isBusiness
        ? bizSummary.monthlyOuterOutflowMinor
        : personalSummary.monthlyExpenseMinor;
    final effectiveNetWorth = isBusiness
        ? (businessLedger.manualNetWorthMinor ?? 0) +
            bizSummary.monthlyRevenueMinor +
            bizSummary.stockSellMinor -
            bizSummary.monthlyOuterOutflowMinor
        : (personalLedger.manualNetWorthMinor ?? 0) +
            personalSummary.monthlyIncomeMinor -
            personalSummary.monthlyExpenseMinor;
    final activeBudget = isBusiness
        ? businessLedger.monthlyBudgetMinor
        : personalLedger.monthlyBudgetMinor;

    final savingsRatePct = effectiveInflow > 0
        ? (((effectiveInflow - effectiveOutflow) * 100) / effectiveInflow).round()
        : 0;
    final expenseRatioPct = effectiveInflow > 0
        ? ((effectiveOutflow * 100) / effectiveInflow).round()
        : 0;

    return RefreshIndicator(
      color: p.purple,
      backgroundColor: p.card,
      onRefresh: auth.refreshAll,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
        ScoreRingCard(
          title: isBusiness ? 'Business Financial Score' : 'Personal Financial Score',
          score: activeScore.score,
          rankLabel: activeScore.rankLabel,
          confidenceLabel: activeScore.confidenceLabel,
          isBusiness: isBusiness,
        ),
        const SizedBox(height: 12),
        FinancialLevelCard(
          tier: FinancialLevelEvaluator.evaluate(
            score: activeScore.score,
            netWorthMinor: effectiveNetWorth,
            expenseMinor: effectiveOutflow,
            budgetMinor: activeBudget,
            currencyCode: activeCurrency,
          ),
          isBusiness: isBusiness,
        ),
        const SizedBox(height: 12),

        // Personal vs Business Score Switcher Row
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => auth.switchProfile(ProfileType.personal),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: !isBusiness ? p.purple : p.border,
                      width: !isBusiness ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Personal Score',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.secondaryText,
                            ),
                          ),
                          if (!isBusiness) _PillBadge(label: 'Active', color: p.purple),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        personalScore.score == null
                            ? '— /100'
                            : '${personalScore.score!.round()} /100',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: p.purple,
                        ),
                      ),
                      Text(
                        personalScore.rankLabel,
                        style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => auth.switchProfile(ProfileType.business),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isBusiness ? p.emerald : p.border,
                      width: isBusiness ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Business Score',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.secondaryText,
                            ),
                          ),
                          if (isBusiness) _PillBadge(label: 'Active', color: p.emerald),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        bizScore.score == null
                            ? '— /100'
                            : '${bizScore.score!.round()} /100',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: p.emerald,
                        ),
                      ),
                      Text(
                        bizScore.rankLabel,
                        style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Financial Conditions & Health Ratios Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Financial Conditions (${isBusiness ? "Business" : "Personal"})',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ConditionTile(
                        label: isBusiness ? 'Net Margin' : 'Savings Rate',
                        value: effectiveInflow > 0 ? '$savingsRatePct%' : 'Not Set',
                        status: effectiveInflow <= 0
                            ? 'Set in Profile'
                            : (savingsRatePct >= 20 ? 'Healthy' : 'Low'),
                        color: savingsRatePct >= 20 ? p.emerald : p.purple,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ConditionTile(
                        label: isBusiness ? 'Outflow Ratio' : 'Expense Ratio',
                        value: effectiveInflow > 0 ? '$expenseRatioPct%' : '—',
                        status: effectiveInflow <= 0
                            ? 'Needs Income'
                            : (expenseRatioPct <= 70 ? 'Controlled' : 'High Spend'),
                        color: expenseRatioPct > 80 ? p.negative : p.emerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ConditionTile(
                        label: isBusiness ? 'Capital / Worth' : 'Net Worth',
                        value: formatMinorCurrency(effectiveNetWorth, activeCurrency),
                        status: effectiveNetWorth > 0 ? 'Positive' : 'Set in Profile',
                        color: effectiveNetWorth > 0 ? p.emerald : p.purple,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          if (isBusiness) {
                            showBusinessBudgetDialog(
                              context: context,
                              ledger: businessLedger,
                              profileId: activeProfileId,
                              currencyCode: activeCurrency,
                            );
                          } else {
                            showMonthlyBudgetDialog(
                              context: context,
                              ledger: personalLedger,
                              profileId: activeProfileId,
                              currencyCode: activeCurrency,
                            );
                          }
                        },
                        child: _ConditionTile(
                          label: isBusiness ? 'Monthly Target' : 'Monthly Budget',
                          value: activeBudget != null
                              ? formatMinorCurrency(activeBudget, activeCurrency)
                              : 'Tap to Set',
                          status: activeBudget == null
                              ? 'Optional'
                              : (effectiveOutflow <= activeBudget ? 'On Track' : 'Exceeded'),
                          color: (activeBudget != null && effectiveOutflow > activeBudget)
                              ? p.negative
                              : p.purple,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Full 6-Component Score Breakdown Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Full Score Breakdown (${isBusiness ? "Business" : "Personal"})',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: p.primaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  'Transparent 100-point formula · Never a credit bureau score',
                  style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                ),
                const SizedBox(height: 14),
                for (final comp in activeScore.components) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${comp.label} (${comp.weightPct}%)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: p.primaryText,
                          ),
                        ),
                      ),
                      Text(
                        '${comp.score}/100',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: comp.score >= 70
                              ? p.emerald
                              : (comp.score >= 40 ? p.purple : p.negative),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: (comp.score / 100).clamp(0.0, 1.0),
                    backgroundColor: p.elevated,
                    color: comp.score >= 70
                        ? p.emerald
                        : (comp.score >= 40 ? p.purple : p.negative),
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    comp.detail,
                    style: TextStyle(fontSize: 11, color: p.secondaryText),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Rank Roadmap Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rank Roadmap',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tier in const [
                      (name: 'Beginner', range: '0–20'),
                      (name: 'Learner', range: '21–40'),
                      (name: 'Builder', range: '41–60'),
                      (name: 'Achiever', range: '61–80'),
                      (name: 'Financial Master', range: '81–100'),
                    ])
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: activeScore.rankLabel == tier.name
                              ? (isBusiness ? p.emerald : p.purple).withValues(alpha: 0.16)
                              : p.elevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: activeScore.rankLabel == tier.name
                                ? (isBusiness ? p.emerald : p.purple)
                                : p.border,
                          ),
                        ),
                        child: Text(
                          '${tier.name} (${tier.range})',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: activeScore.rankLabel == tier.name
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: activeScore.rankLabel == tier.name
                                ? (isBusiness ? p.emerald : p.purple)
                                : p.secondaryText,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Serviceable Quick Actions
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  if (isBusiness) {
                    showAddBusinessRecordSheet(
                      context: context,
                      ledger: businessLedger,
                      profileId: activeProfileId,
                      currencyCode: activeCurrency,
                    );
                  } else {
                    showAddPersonalTransactionSheet(
                      context: context,
                      ledger: personalLedger,
                      profileId: activeProfileId,
                      currencyCode: activeCurrency,
                    );
                  }
                },
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Add Record'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => isBusiness
                          ? BusinessRecordsScreen(
                              ledger: businessLedger,
                              profileId: activeProfileId,
                              currencyCode: activeCurrency,
                            )
                          : MyRecordsScreen(
                              ledger: personalLedger,
                              profileId: activeProfileId,
                              currencyCode: activeCurrency,
                            ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.receipt_long_rounded, size: 18),
                label: const Text('Monthly Log'),
              ),
            ),
          ],
        ),
      ],
      ),
    );
  }
}

class _ConditionTile extends StatelessWidget {
  final String label;
  final String value;
  final String status;
  final Color color;

  const _ConditionTile({
    required this.label,
    required this.value,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, color: p.secondaryText),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: p.primaryText,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _PillBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

class _CommunityTab extends StatefulWidget {
  final AuthController auth;
  final CommunityController community;
  final PersonalLedgerController personalLedger;
  final BusinessLedgerController businessLedger;
  final AssetLedgerController assetLedger;
  final LiabilityLedgerController liabilityLedger;
  final Future<void> Function() onRefresh;

  const _CommunityTab({
    required this.auth,
    required this.community,
    required this.personalLedger,
    required this.businessLedger,
    required this.assetLedger,
    required this.liabilityLedger,
    required this.onRefresh,
  });

  @override
  State<_CommunityTab> createState() => _CommunityTabState();
}

class _CommunityTabState extends State<_CommunityTab> {
  Future<void> _editPublicProfile() async {
    final userId = widget.auth.user?.id ?? 'user';
    final controller = TextEditingController(text: widget.community.publicUsername);
    var enabled = widget.community.publicProfileEnabled;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Community Privacy Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable Public Profile'),
                subtitle: const Text('Only your username, badges & points are shown'),
                value: enabled,
                onChanged: (v) => setModalState(() => enabled = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Public Username',
                  hintText: 'e.g. wealth_builder_01',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    final username = controller.text.trim();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });

    if (saved == true) {
      await widget.community.updatePrivacy(
        userId: userId,
        enabled: enabled,
        username: username,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final user = widget.auth.user;
    final userId = user?.id ?? 'user';
    final personalId = widget.auth.personalProfile?.id ?? 'personal';
    final businessId = widget.auth.businessProfile?.id ?? 'business';

    final personalRecords = widget.personalLedger.records;
    final bizRecords = widget.businessLedger.records;
    final totalRecords = personalRecords.length + bizRecords.length;
    final hasAssetsOrLiab = widget.assetLedger.assetsFor(personalId).isNotEmpty ||
        widget.assetLedger.assetsFor(businessId).isNotEmpty ||
        widget.liabilityLedger.liabilitiesFor(personalId).isNotEmpty ||
        widget.liabilityLedger.liabilitiesFor(businessId).isNotEmpty;

    final personalSummary = PersonalBudgetSuggestionEngine.analyzeMonth(
      records: personalRecords,
      monthlyBudgetMinor: widget.personalLedger.monthlyBudgetMinor,
      currencyCode: widget.auth.personalProfile?.baseCurrency ?? 'INR',
    );
    final bizSummary = BusinessStrategyEngine.analyzeMonth(
      records: bizRecords,
      monthlyBudgetMinor: widget.businessLedger.monthlyBudgetMinor,
      manualMonthlyRevenueMinor: widget.businessLedger.manualMonthlyRevenueMinor,
      currencyCode: widget.auth.businessProfile?.baseCurrency ?? 'INR',
    );

    final underBudget = widget.personalLedger.monthlyBudgetMinor != null &&
        personalSummary.monthlyExpenseMinor <= widget.personalLedger.monthlyBudgetMinor!;
    final hasSavingsOrSip = personalSummary.monthlySavingsMinor > 0 ||
        bizSummary.sipInvestMinor > 0 ||
        personalRecords.any((r) => r.type == PersonalRecordType.savings);

    final badges = [
      AchievementBadge(
        id: 'first_record',
        title: 'First Financial Record',
        description: 'Log your first personal, business, asset, or liability entry',
        points: 50,
        unlocked: totalRecords > 0 || hasAssetsOrLiab,
      ),
      AchievementBadge(
        id: 'first_savings',
        title: 'Savings & SIP Starter',
        description: 'Record a savings contribution or Mutual Fund SIP',
        points: 75,
        unlocked: hasSavingsOrSip,
      ),
      AchievementBadge(
        id: 'discipline_7',
        title: '7-Day Discipline',
        description: 'Record at least 7 tracked entries',
        points: 100,
        unlocked: totalRecords >= 7,
      ),
      AchievementBadge(
        id: 'budget_keeper',
        title: 'Budget Keeper',
        description: 'Set a monthly budget and stay within your limit',
        points: 100,
        unlocked: underBudget,
      ),
      AchievementBadge(
        id: 'asset_builder',
        title: 'Balance Sheet Builder',
        description: 'Track an asset or liability in Finance',
        points: 75,
        unlocked: hasAssetsOrLiab,
      ),
      AchievementBadge(
        id: 'business_growth',
        title: 'Business Growth',
        description: 'Track a Stock, SIP, or Team record in Business mode',
        points: 75,
        unlocked: bizRecords.isNotEmpty,
      ),
    ];

    var earnedPoints = 0;
    for (final b in badges) {
      if (b.unlocked) earnedPoints += b.points;
    }

    final isPublic = widget.community.publicProfileEnabled;
    final displayHandle = widget.community.publicUsername.isNotEmpty
        ? '@${widget.community.publicUsername}'
        : (user?.fullName ?? 'MoneyMap Member');

    return RefreshIndicator(
      color: p.purple,
      backgroundColor: p.card,
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // Privacy & Public Profile Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isPublic ? Icons.public_rounded : Icons.lock_outline_rounded,
                            color: isPublic ? p.emerald : p.purple,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Community & Privacy',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: p.primaryText,
                            ),
                          ),
                        ],
                      ),
                      _PillBadge(
                        label: isPublic ? 'Public Opt-In' : 'Private (Default)',
                        color: isPublic ? p.emerald : p.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPublic
                        ? 'Public Handle: $displayHandle · Only challenge points and earned badges are visible.'
                        : 'Your profile is private by default. Private balances, income, expenses, debt, and net worth are never exposed.',
                    style: TextStyle(fontSize: 12.5, color: p.secondaryText, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Challenge Points',
                            style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                          ),
                          Text(
                            '$earnedPoints pts',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: p.emerald,
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: _editPublicProfile,
                        icon: const Icon(Icons.tune_rounded, size: 16),
                        label: Text(isPublic ? 'Edit Public Profile' : 'Opt In / Edit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Weekly & Monthly Challenges Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly & Monthly Challenges',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: p.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Join deterministic discipline challenges to earn points',
                    style: TextStyle(fontSize: 12, color: p.secondaryText),
                  ),
                  const SizedBox(height: 12),
                  for (final ch in communityChallenges) ...[
                    Builder(
                      builder: (context) {
                        final joined = widget.community.joinedChallenges.contains(ch.id);
                        final progress = switch (ch.id) {
                          'weekly_7day_log' => (totalRecords / 7).clamp(0.0, 1.0),
                          'monthly_under_budget' => underBudget ? 1.0 : 0.0,
                          'monthly_sip_savings' => hasSavingsOrSip ? 1.0 : 0.0,
                          _ => hasAssetsOrLiab ? 1.0 : 0.0,
                        };
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.elevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: joined ? p.emerald.withValues(alpha: 0.5) : p.border,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      ch.title,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.primaryText,
                                      ),
                                    ),
                                  ),
                                  _PillBadge(
                                    label: '${ch.cadence} · +${ch.points} pts',
                                    color: p.purple,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ch.description,
                                style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 6,
                                      borderRadius: BorderRadius.circular(999),
                                      backgroundColor: p.card,
                                      color: progress >= 1.0 ? p.emerald : p.purple,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  TextButton(
                                    onPressed: () => widget.community.toggleChallenge(
                                      userId: userId,
                                      challengeId: ch.id,
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      joined
                                          ? (progress >= 1.0 ? 'Completed ✓' : 'Joined')
                                          : 'Join',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: joined ? p.emerald : p.purple,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Achievement Badges Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Achievement Badges (${badges.where((b) => b.unlocked).length}/${badges.length})',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: p.primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final badge in badges)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: (badge.unlocked ? p.emerald : p.secondaryText)
                            .withValues(alpha: 0.14),
                        child: Icon(
                          badge.unlocked
                              ? Icons.emoji_events_rounded
                              : Icons.lock_outline_rounded,
                          size: 18,
                          color: badge.unlocked ? p.emerald : p.secondaryText,
                        ),
                      ),
                      title: Text(
                        badge.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      subtitle: Text(
                        badge.description,
                        style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                      ),
                      trailing: _PillBadge(
                        label: badge.unlocked ? '+${badge.points} pts' : 'Locked',
                        color: badge.unlocked ? p.emerald : p.secondaryText,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Privacy-Safe Leaderboard Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Privacy-Safe Leaderboard',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: p.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!isPublic)
                    Text(
                      'Enable Public Profile above to appear on the community leaderboard using only your username and challenge points.',
                      style: TextStyle(fontSize: 12.5, color: p.secondaryText),
                    )
                  else ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: p.emerald.withValues(alpha: 0.16),
                        child: Text(
                          '#1',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: p.emerald,
                          ),
                        ),
                      ),
                      title: Text(
                        displayHandle,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      subtitle: Text(
                        '${badges.where((b) => b.unlocked).length} badges · Private balances hidden',
                        style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                      ),
                      trailing: Text(
                        '$earnedPoints pts',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: p.emerald,
                        ),
                      ),
                    ),
                    Text(
                      'Global multi-user rankings sync when Stage 8 community server endpoints are connected.',
                      style: TextStyle(fontSize: 11, color: p.secondaryText),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatefulWidget {
  final AuthController auth;
  final PersonalLedgerController personalLedger;
  final BusinessLedgerController businessLedger;

  const _ProfileTab({
    required this.auth,
    required this.personalLedger,
    required this.businessLedger,
  });

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final TextEditingController _netWorthController = TextEditingController();
  final TextEditingController _monthlyIncomeController = TextEditingController();
  final TextEditingController _bizNetWorthController = TextEditingController();
  final TextEditingController _bizRevenueController = TextEditingController();
  bool _quickLoginEnabled = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _syncQuickLoginState();
    _syncManualFinanceInputs();
  }

  @override
  void dispose() {
    _netWorthController.dispose();
    _monthlyIncomeController.dispose();
    _bizNetWorthController.dispose();
    _bizRevenueController.dispose();
    super.dispose();
  }

  void _syncManualFinanceInputs() {
    final currency = widget.auth.personalProfile?.baseCurrency ??
        widget.auth.user?.settings?.defaultCurrency ??
        'INR';
    final isJpy = currency.toUpperCase() == 'JPY';
    final nw = widget.personalLedger.manualNetWorthMinor;
    final inc = widget.personalLedger.manualMonthlyIncomeMinor;
    if (nw != null) {
      _netWorthController.text = isJpy ? nw.toString() : (nw / 100).toStringAsFixed(0);
    }
    if (inc != null) {
      _monthlyIncomeController.text = isJpy ? inc.toString() : (inc / 100).toStringAsFixed(0);
    }

    final bizCurrency = widget.auth.businessProfile?.baseCurrency ??
        widget.auth.user?.settings?.defaultCurrency ??
        'INR';
    final isBizJpy = bizCurrency.toUpperCase() == 'JPY';
    final bnw = widget.businessLedger.manualNetWorthMinor;
    final brev = widget.businessLedger.manualMonthlyRevenueMinor;
    if (bnw != null) {
      _bizNetWorthController.text = isBizJpy ? bnw.toString() : (bnw / 100).toStringAsFixed(0);
    }
    if (brev != null) {
      _bizRevenueController.text = isBizJpy ? brev.toString() : (brev / 100).toStringAsFixed(0);
    }
  }

  Future<void> _saveManualBusinessInputs() async {
    final business = widget.auth.businessProfile;
    final profileId = business?.id ?? 'business';
    final currency = business?.baseCurrency ??
        widget.auth.user?.settings?.defaultCurrency ??
        'INR';
    final minorUnit = currency.toUpperCase() == 'JPY' ? 0 : 2;

    final nwText = _bizNetWorthController.text.trim();
    final revText = _bizRevenueController.text.trim();

    final nwMinor = nwText.isEmpty ? null : parseAmountToMinor(nwText, minorUnit: minorUnit);
    final revMinor = revText.isEmpty ? null : parseAmountToMinor(revText, minorUnit: minorUnit);

    await widget.businessLedger.setManualNetWorth(
      profileId: profileId,
      netWorthMinor: nwMinor,
    );
    await widget.businessLedger.setManualMonthlyRevenue(
      profileId: profileId,
      revenueMinor: revMinor,
    );

    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Business Net Worth & Monthly Revenue updated.'),
        ),
      );
    }
  }

  Future<void> _saveManualNetWorthAndIncome() async {
    final personal = widget.auth.personalProfile;
    final profileId = personal?.id ?? 'personal';
    final currency = personal?.baseCurrency ??
        widget.auth.user?.settings?.defaultCurrency ??
        'INR';
    final minorUnit = currency.toUpperCase() == 'JPY' ? 0 : 2;

    final nwText = _netWorthController.text.trim();
    final incText = _monthlyIncomeController.text.trim();

    final nwMinor = nwText.isEmpty ? null : parseAmountToMinor(nwText, minorUnit: minorUnit);
    final incMinor = incText.isEmpty ? null : parseAmountToMinor(incText, minorUnit: minorUnit);

    await widget.personalLedger.setManualNetWorth(
      profileId: profileId,
      netWorthMinor: nwMinor,
    );
    await widget.personalLedger.setManualMonthlyIncome(
      profileId: profileId,
      incomeMinor: incMinor,
    );

    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Personal Net Worth & Monthly Income updated.'),
        ),
      );
    }
  }

  Future<void> _syncQuickLoginState() async {
    final email = widget.auth.user?.email.trim().toLowerCase();
    if (email == null || email.isEmpty) return;
    final saved = await widget.auth.getSavedCredentials();
    if (!mounted) return;
    setState(() {
      _quickLoginEnabled = saved.any((c) => c.email.toLowerCase() == email);
    });
  }

  Future<void> _toggleQuickLogin(bool enable) async {
    final email = widget.auth.user?.email.trim();
    if (email == null || email.isEmpty || _busy) return;

    if (!enable) {
      setState(() => _busy = true);
      await widget.auth.removeSavedCredential(email);
      if (mounted) {
        setState(() {
          _quickLoginEnabled = false;
          _busy = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fingerprint / Screen Lock login disabled.')),
        );
      }
      return;
    }

    setState(() => _busy = true);
    try {
      final supported = await _localAuth.isDeviceSupported();
      if (!supported) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Set up a fingerprint or screen lock in Android Settings first.'),
            ),
          );
        }
        return;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Verify fingerprint or screen lock to enable Quick Login',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      if (!authenticated || !mounted) return;

      String? password = widget.auth.sessionPassword;
      if (password == null || password.isEmpty) {
        password = await _askPasswordDialog(email);
      }
      if (password == null || password.isEmpty) return;

      await widget.auth.saveLoginCredential(email: email, password: password);
      if (mounted) {
        setState(() => _quickLoginEnabled = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fingerprint / Screen Lock login enabled for $email')),
        );
      }
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not enable Quick Login: $err')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPasswordDialog(String email) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Account Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter password once for $email to save it encrypted on this device.',
              style: TextStyle(fontSize: 13, color: MoneyMapPalette.of(ctx).secondaryText),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final user = widget.auth.user;
    final personal = widget.auth.personalProfile;
    final business = widget.auth.businessProfile;
    final isBusiness = widget.auth.activeProfileType == ProfileType.business;
    final personalCurrency = personal?.baseCurrency ?? 'INR';
    final businessCurrency = business?.baseCurrency ?? 'INR';

    final personalSummary = PersonalBudgetSuggestionEngine.analyzeMonth(
      records: widget.personalLedger.records,
      monthlyBudgetMinor: widget.personalLedger.monthlyBudgetMinor,
      currencyCode: personalCurrency,
    );
    final personalScore = PersonalFinancialScoreEngine.evaluate(
      records: widget.personalLedger.records,
      summary: personalSummary,
      manualNetWorthMinor: widget.personalLedger.manualNetWorthMinor,
      manualMonthlyIncomeMinor: widget.personalLedger.manualMonthlyIncomeMinor,
      monthlyBudgetMinor: widget.personalLedger.monthlyBudgetMinor,
    );
    final bizSummary = BusinessStrategyEngine.analyzeMonth(
      records: widget.businessLedger.records,
      monthlyBudgetMinor: widget.businessLedger.monthlyBudgetMinor,
      manualMonthlyRevenueMinor: widget.businessLedger.manualMonthlyRevenueMinor,
      currencyCode: businessCurrency,
    );
    final bizScore = BusinessStrategyEngine.evaluateScore(
      records: widget.businessLedger.records,
      summary: bizSummary,
      manualNetWorthMinor: widget.businessLedger.manualNetWorthMinor,
      manualMonthlyRevenueMinor: widget.businessLedger.manualMonthlyRevenueMinor,
      monthlyBudgetMinor: widget.businessLedger.monthlyBudgetMinor,
    );
    final activeScore = isBusiness ? bizScore : personalScore;
    final activeNetWorth = isBusiness
        ? (widget.businessLedger.manualNetWorthMinor ?? 0) +
            bizSummary.monthlyRevenueMinor +
            bizSummary.stockSellMinor -
            bizSummary.monthlyOuterOutflowMinor
        : (widget.personalLedger.manualNetWorthMinor ?? 0) +
            personalSummary.monthlyIncomeMinor -
            personalSummary.monthlyExpenseMinor;
    final activeLevel = FinancialLevelEvaluator.evaluate(
      score: activeScore.score,
      netWorthMinor: activeNetWorth,
      expenseMinor: isBusiness
          ? bizSummary.monthlyOuterOutflowMinor
          : personalSummary.monthlyExpenseMinor,
      budgetMinor: isBusiness
          ? widget.businessLedger.monthlyBudgetMinor
          : widget.personalLedger.monthlyBudgetMinor,
      currencyCode: isBusiness ? businessCurrency : personalCurrency,
    );

    return RefreshIndicator(
      color: p.purple,
      backgroundColor: p.card,
      onRefresh: () async {
        await widget.auth.refreshAll();
        await _syncQuickLoginState();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account Overview',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.primaryText),
                ),
                const SizedBox(height: 10),
                Text(
                  user?.fullName ?? '',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: p.primaryText),
                ),
                const SizedBox(height: 4),
                Text(user?.email ?? '', style: TextStyle(color: p.secondaryText)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _PillBadge(
                      label: activeScore.score == null
                          ? '${isBusiness ? "Business" : "Personal"} Score: —/100'
                          : '${isBusiness ? "Business" : "Personal"} Score: ${activeScore.score!.round()}/100 · ${activeScore.rankLabel}',
                      color: isBusiness ? p.emerald : p.purple,
                    ),
                    _PillBadge(
                      label: '${activeLevel.name} Level',
                      color: p.emerald,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Personal Net Worth & Monthly Income',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter cash in hand / net worth and monthly income to update Home & Personal Score',
                  style: TextStyle(fontSize: 12, color: p.secondaryText),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _netWorthController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText:
                        'Personal Net Worth / Cash in Hand (${personal?.baseCurrency ?? "INR"})',
                    hintText: 'e.g. 50000',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _monthlyIncomeController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _saveManualNetWorthAndIncome(),
                  decoration: InputDecoration(
                    labelText:
                        'Monthly Income (${personal?.baseCurrency ?? "INR"})',
                    hintText: 'e.g. 40000',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _saveManualNetWorthAndIncome,
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Save Personal Net Worth & Income'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Business Net Worth & Monthly Revenue',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Set business capital / cash and monthly revenue for Business Home & Score',
                  style: TextStyle(fontSize: 12, color: p.secondaryText),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bizNetWorthController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText:
                        'Business Net Worth / Capital (${business?.baseCurrency ?? "INR"})',
                    hintText: 'e.g. 250000',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _bizRevenueController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _saveManualBusinessInputs(),
                  decoration: InputDecoration(
                    labelText:
                        'Monthly Revenue (${business?.baseCurrency ?? "INR"})',
                    hintText: 'e.g. 120000',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _saveManualBusinessInputs,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.emerald,
                    foregroundColor: const Color(0xFF062116),
                  ),
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Save Business Net Worth & Revenue'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            onTap: () {
              final profileId = business?.id ?? 'business';
              final currency = business?.baseCurrency ??
                  user?.settings?.defaultCurrency ??
                  'INR';
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BusinessRecordsScreen(
                    ledger: widget.businessLedger,
                    profileId: profileId,
                    currencyCode: currency,
                  ),
                ),
              );
            },
            leading: CircleAvatar(
              backgroundColor: p.emerald.withValues(alpha: 0.14),
              child: Icon(Icons.candlestick_chart_outlined, color: p.emerald),
            ),
            title: Text(
              'Business & Team Records',
              style: TextStyle(fontWeight: FontWeight.w700, color: p.primaryText),
            ),
            subtitle: Text(
              'Stocks, SIPs, outer investments & team log (${widget.businessLedger.records.length} saved)',
              style: TextStyle(fontSize: 12, color: p.secondaryText),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: p.secondaryText),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            onTap: () {
              final profileId = personal?.id ?? 'personal';
              final currency = personal?.baseCurrency ??
                  user?.settings?.defaultCurrency ??
                  'INR';
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MyRecordsScreen(
                    ledger: widget.personalLedger,
                    profileId: profileId,
                    currencyCode: currency,
                  ),
                ),
              );
            },
            leading: CircleAvatar(
              backgroundColor: p.purple.withValues(alpha: 0.14),
              child: Icon(Icons.receipt_long_rounded, color: p.purple),
            ),
            title: Text(
              'My Records',
              style: TextStyle(fontWeight: FontWeight.w700, color: p.primaryText),
            ),
            subtitle: Text(
              'Monthly money in/out, expenses & date-time log (${widget.personalLedger.records.length} saved)',
              style: TextStyle(fontSize: 12, color: p.secondaryText),
            ),
            trailing: Icon(Icons.chevron_right_rounded, color: p.secondaryText),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            value: _quickLoginEnabled,
            onChanged: _busy ? null : _toggleQuickLogin,
            secondary: Icon(Icons.fingerprint, color: p.emerald),
            title: Text(
              'Fingerprint / Screen Lock Login',
              style: TextStyle(fontWeight: FontWeight.w600, color: p.primaryText),
            ),
            subtitle: Text(
              _quickLoginEnabled
                  ? 'Saved encrypted for ${user?.email ?? "this account"}'
                  : 'Save email & password encrypted for quick unlock on login',
              style: TextStyle(fontSize: 12.5, color: p.secondaryText),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Active Financial Profile',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: p.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Switch between isolated Personal and Business environments',
                  style: TextStyle(fontSize: 12, color: p.secondaryText),
                ),
                const SizedBox(height: 12),
                SegmentedButton<ProfileType>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ProfileType.personal,
                      icon: Icon(Icons.person_outline, size: 18),
                      label: Text('Personal'),
                    ),
                    ButtonSegment(
                      value: ProfileType.business,
                      icon: Icon(Icons.business_center_outlined, size: 18),
                      label: Text('Business'),
                    ),
                  ],
                  selected: {widget.auth.activeProfileType},
                  onSelectionChanged: (sel) {
                    widget.auth.switchProfile(sel.first);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (personal != null)
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: widget.auth.activeProfileType == ProfileType.personal
                    ? p.purple
                    : p.border,
                width: widget.auth.activeProfileType == ProfileType.personal ? 1.5 : 1,
              ),
            ),
            child: ListTile(
              onTap: () => widget.auth.switchProfile(ProfileType.personal),
              leading: Icon(Icons.person, color: p.purple),
              title: Text(personal.name, style: TextStyle(color: p.primaryText)),
              subtitle: Text(
                'Personal Profile · ${personal.baseCurrency} · ID ${personal.id.substring(0, 8)}...',
                style: TextStyle(color: p.secondaryText),
              ),
              trailing: widget.auth.activeProfileType == ProfileType.personal
                  ? _PillBadge(label: 'Active', color: p.purple)
                  : null,
            ),
          ),
        const SizedBox(height: 8),
        if (business != null)
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: widget.auth.activeProfileType == ProfileType.business
                    ? p.emerald
                    : p.border,
                width: widget.auth.activeProfileType == ProfileType.business ? 1.5 : 1,
              ),
            ),
            child: ListTile(
              onTap: () => widget.auth.switchProfile(ProfileType.business),
              leading: Icon(Icons.business_center, color: p.emerald),
              title: Text(business.businessName ?? business.name, style: TextStyle(color: p.primaryText)),
              subtitle: Text(
                'Business Profile · ${business.baseCurrency} · ID ${business.id.substring(0, 8)}...',
                style: TextStyle(color: p.secondaryText),
              ),
              trailing: widget.auth.activeProfileType == ProfileType.business
                  ? _PillBadge(label: 'Active', color: p.emerald)
                  : null,
            ),
          ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: widget.auth.logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
      ],
      ),
    );
  }
}
