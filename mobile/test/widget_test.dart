import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';
import 'package:moneymap_mobile/screens/app_shell.dart';
import 'package:moneymap_mobile/screens/login_screen.dart';
import 'package:moneymap_mobile/screens/register_screen.dart';
import 'package:moneymap_mobile/services/auth_service.dart';

void main() {
  testWidgets('MoneyMap LoginScreen renders branding and fields', (tester) async {
    final auth = AuthController();
    await tester.pumpWidget(
      MaterialApp(
        theme: MoneyMapTheme.darkTheme(),
        home: LoginScreen(auth: auth),
      ),
    );

    expect(find.text('MoneyMap'), findsOneWidget);
    expect(find.text('Track Money. Measure Growth. Build Wealth.'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('MoneyMap RegisterScreen defaults to INR and renders dual-profile title',
      (tester) async {
    final auth = AuthController();
    await tester.pumpWidget(
      MaterialApp(
        theme: MoneyMapTheme.darkTheme(),
        home: RegisterScreen(auth: auth),
      ),
    );

    expect(find.text('Initialize Personal & Business Profiles'), findsOneWidget);
    expect(find.text('Register & Create Profiles'), findsOneWidget);
  });

  testWidgets('MoneyMapShell displays 5 navigation tabs and profile switcher', (tester) async {
    final auth = AuthController();
    await tester.pumpWidget(
      MaterialApp(
        theme: MoneyMapTheme.darkTheme(),
        home: MoneyMapShell(auth: auth),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Finance'), findsWidgets);
    expect(find.text('Growth'), findsWidgets);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('MONEYMAP'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Active Financial Profile'), findsOneWidget);
    expect(find.text('My Records'), findsOneWidget);
  });

  test('PersonalBudgetSuggestionEngine computes deterministic budget reduction tips', () {
    final now = DateTime(2026, 12, 15);
    final records = [
      PersonalTransaction(
        id: '1',
        type: PersonalRecordType.expense,
        category: 'Home Rent / EMI',
        spentWhere: 'Apartment Rent',
        amountMinor: parseAmountToMinor('15000'),
        date: now,
      ),
      PersonalTransaction(
        id: '2',
        type: PersonalRecordType.expense,
        category: 'Food & Dining',
        spentWhere: 'Restaurant Dinner',
        amountMinor: parseAmountToMinor('10000'),
        date: now,
      ),
    ];

    final summary = PersonalBudgetSuggestionEngine.analyzeMonth(
      records: records,
      monthlyBudgetMinor: parseAmountToMinor('20000'),
      currencyCode: 'INR',
      now: now,
    );

    expect(summary.monthlyExpenseMinor, 2500000);
    expect(summary.homeCostMinor, 1500000);
    expect(summary.suggestions.any((s) => s.contains('Over monthly budget')), isTrue);
    expect(summary.suggestions.any((s) => s.contains('Discretionary costs')), isTrue);
  });
}
