import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:moneymap_mobile/models/personal_finance_models.dart';

class PersonalLedgerController extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  String? _loadedProfileId;
  List<PersonalTransaction> _records = const [];
  int? _monthlyBudgetMinor;
  int? _manualNetWorthMinor;
  int? _manualMonthlyIncomeMinor;

  List<PersonalTransaction> get records => _records;
  int? get monthlyBudgetMinor => _monthlyBudgetMinor;
  int? get manualNetWorthMinor => _manualNetWorthMinor;
  int? get manualMonthlyIncomeMinor => _manualMonthlyIncomeMinor;

  String _recordsKey(String profileId) => 'moneymap_personal_tx_$profileId';
  String _budgetKey(String profileId) => 'moneymap_personal_budget_$profileId';
  String _netWorthKey(String profileId) => 'moneymap_personal_networth_$profileId';
  String _incomeKey(String profileId) => 'moneymap_personal_income_$profileId';

  Future<void> ensureLoaded(String? profileId) async {
    if (profileId == null || profileId.isEmpty) {
      if (_loadedProfileId != null) {
        _loadedProfileId = null;
        _records = const [];
        _monthlyBudgetMinor = null;
        _manualNetWorthMinor = null;
        _manualMonthlyIncomeMinor = null;
        notifyListeners();
      }
      return;
    }
    if (_loadedProfileId == profileId) return;
    _loadedProfileId = profileId;

    try {
      final results = await Future.wait([
        _storage.read(key: _recordsKey(profileId)),
        _storage.read(key: _budgetKey(profileId)),
        _storage.read(key: _netWorthKey(profileId)),
        _storage.read(key: _incomeKey(profileId)),
      ]);
      final rawRecords = results[0];
      final rawBudget = results[1];
      final rawNetWorth = results[2];
      final rawIncome = results[3];

      if (rawRecords != null && rawRecords.isNotEmpty) {
        final decoded = jsonDecode(rawRecords);
        if (decoded is List) {
          _records = decoded
              .whereType<Map>()
              .map((m) => PersonalTransaction.fromJson(Map<String, dynamic>.from(m)))
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
        } else {
          _records = const [];
        }
      } else {
        _records = const [];
      }

      _monthlyBudgetMinor =
          (rawBudget != null && rawBudget.isNotEmpty) ? int.tryParse(rawBudget) : null;
      _manualNetWorthMinor =
          (rawNetWorth != null && rawNetWorth.isNotEmpty) ? int.tryParse(rawNetWorth) : null;
      _manualMonthlyIncomeMinor =
          (rawIncome != null && rawIncome.isNotEmpty) ? int.tryParse(rawIncome) : null;
    } catch (_) {
      _records = const [];
      _monthlyBudgetMinor = null;
      _manualNetWorthMinor = null;
      _manualMonthlyIncomeMinor = null;
    }
    notifyListeners();
  }

  Future<void> addTransaction({
    required String profileId,
    required PersonalRecordType type,
    required String category,
    required String spentWhere,
    required int amountMinor,
    required DateTime date,
    String notes = '',
  }) async {
    await ensureLoaded(profileId);
    final tx = PersonalTransaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      category: category,
      spentWhere: spentWhere.trim(),
      amountMinor: amountMinor,
      date: date,
      notes: notes.trim(),
    );
    _records = [tx, ..._records]..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _persistRecords(profileId);
  }

  Future<void> deleteTransaction({
    required String profileId,
    required String transactionId,
  }) async {
    await ensureLoaded(profileId);
    _records = _records.where((tx) => tx.id != transactionId).toList();
    notifyListeners();
    await _persistRecords(profileId);
  }

  Future<void> setMonthlyBudget({
    required String profileId,
    required int? budgetMinor,
  }) async {
    await ensureLoaded(profileId);
    _monthlyBudgetMinor = (budgetMinor != null && budgetMinor > 0) ? budgetMinor : null;
    notifyListeners();
    try {
      if (_monthlyBudgetMinor == null) {
        await _storage.delete(key: _budgetKey(profileId));
      } else {
        await _storage.write(
          key: _budgetKey(profileId),
          value: _monthlyBudgetMinor.toString(),
        );
      }
    } catch (_) {}
  }

  Future<void> setManualNetWorth({
    required String profileId,
    required int? netWorthMinor,
  }) async {
    await ensureLoaded(profileId);
    _manualNetWorthMinor = (netWorthMinor != null && netWorthMinor >= 0) ? netWorthMinor : null;
    notifyListeners();
    try {
      if (_manualNetWorthMinor == null) {
        await _storage.delete(key: _netWorthKey(profileId));
      } else {
        await _storage.write(
          key: _netWorthKey(profileId),
          value: _manualNetWorthMinor.toString(),
        );
      }
    } catch (_) {}
  }

  Future<void> setManualMonthlyIncome({
    required String profileId,
    required int? incomeMinor,
  }) async {
    await ensureLoaded(profileId);
    _manualMonthlyIncomeMinor = (incomeMinor != null && incomeMinor > 0) ? incomeMinor : null;
    notifyListeners();
    try {
      if (_manualMonthlyIncomeMinor == null) {
        await _storage.delete(key: _incomeKey(profileId));
      } else {
        await _storage.write(
          key: _incomeKey(profileId),
          value: _manualMonthlyIncomeMinor.toString(),
        );
      }
    } catch (_) {}
  }

  Future<void> _persistRecords(String profileId) async {
    try {
      final encoded = jsonEncode(_records.map((e) => e.toJson()).toList());
      await _storage.write(key: _recordsKey(profileId), value: encoded);
    } catch (_) {}
  }
}
