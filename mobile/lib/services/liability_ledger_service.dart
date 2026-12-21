import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';

const List<String> liabilityCategoryOptions = [
  'Personal Loans',
  'Home Loans',
  'Vehicle Loans',
  'Education Loans',
  'Credit Card Debt',
  'Business Loans',
  'Other Liabilities',
];

class LiabilityRecord {
  final String id;
  final String category;
  final String name;
  final int outstandingMinor;
  final String interestRate;
  final int monthlyRepaymentMinor;
  final DateTime addedAt;
  final String notes;

  const LiabilityRecord({
    required this.id,
    required this.category,
    required this.name,
    required this.outstandingMinor,
    this.interestRate = '',
    this.monthlyRepaymentMinor = 0,
    required this.addedAt,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'name': name,
        'outstanding_minor': outstandingMinor,
        'interest_rate': interestRate,
        'monthly_repayment_minor': monthlyRepaymentMinor,
        'added_at': addedAt.toIso8601String(),
        'notes': notes,
      };

  factory LiabilityRecord.fromJson(Map<String, dynamic> json) {
    return LiabilityRecord(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Other Liabilities',
      name: json['name']?.toString() ?? '',
      outstandingMinor: (json['outstanding_minor'] as num?)?.toInt() ?? 0,
      interestRate: json['interest_rate']?.toString() ?? '',
      monthlyRepaymentMinor: (json['monthly_repayment_minor'] as num?)?.toInt() ?? 0,
      addedAt: DateTime.tryParse(json['added_at']?.toString() ?? '') ?? DateTime.now(),
      notes: json['notes']?.toString() ?? '',
    );
  }
}

class LiabilityLedgerController extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  final Map<String, List<LiabilityRecord>> _liabilitiesByProfile = {};
  final Set<String> _loadedProfiles = {};

  List<LiabilityRecord> liabilitiesFor(String profileId) =>
      _liabilitiesByProfile[profileId] ?? const [];

  int totalLiabilitiesMinor(String profileId) {
    var total = 0;
    for (final item in liabilitiesFor(profileId)) {
      total += item.outstandingMinor;
    }
    return total;
  }

  int categoryTotalMinor(String profileId, String category) {
    var total = 0;
    for (final item in liabilitiesFor(profileId)) {
      if (item.category == category) {
        total += item.outstandingMinor;
      }
    }
    return total;
  }

  String _storageKey(String profileId) => 'moneymap_liabilities_$profileId';

  Future<void> ensureLoaded(String? profileId) async {
    if (profileId == null || profileId.isEmpty) return;
    if (_loadedProfiles.contains(profileId)) return;
    _loadedProfiles.add(profileId);

    try {
      final raw = await _storage.read(key: _storageKey(profileId));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _liabilitiesByProfile[profileId] = decoded
              .whereType<Map>()
              .map((m) => LiabilityRecord.fromJson(Map<String, dynamic>.from(m)))
              .toList()
            ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
          notifyListeners();
          return;
        }
      }
    } catch (_) {}
    _liabilitiesByProfile[profileId] = const [];
    notifyListeners();
  }

  Future<void> addLiability({
    required String profileId,
    required String category,
    required String name,
    required int outstandingMinor,
    String interestRate = '',
    int monthlyRepaymentMinor = 0,
    String notes = '',
  }) async {
    await ensureLoaded(profileId);
    final item = LiabilityRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: category,
      name: name.trim(),
      outstandingMinor: outstandingMinor,
      interestRate: interestRate.trim(),
      monthlyRepaymentMinor: monthlyRepaymentMinor,
      addedAt: DateTime.now(),
      notes: notes.trim(),
    );
    _liabilitiesByProfile[profileId] = [item, ...liabilitiesFor(profileId)];
    notifyListeners();
    await _persist(profileId);
  }

  Future<void> deleteLiability({
    required String profileId,
    required String liabilityId,
  }) async {
    await ensureLoaded(profileId);
    _liabilitiesByProfile[profileId] =
        liabilitiesFor(profileId).where((l) => l.id != liabilityId).toList();
    notifyListeners();
    await _persist(profileId);
  }

  Future<void> _persist(String profileId) async {
    try {
      final encoded = jsonEncode(
        liabilitiesFor(profileId).map((l) => l.toJson()).toList(),
      );
      await _storage.write(key: _storageKey(profileId), value: encoded);
    } catch (_) {}
  }
}

Future<void> showAddLiabilitySheet({
  required BuildContext context,
  required LiabilityLedgerController liabilityLedger,
  required String profileId,
  required String currencyCode,
  required bool isBusiness,
  String? initialCategory,
}) async {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final customTypeController = TextEditingController();
  final balanceController = TextEditingController();
  final rateController = TextEditingController();
  final emiController = TextEditingController();
  final notesController = TextEditingController();

  var selectedCategory = initialCategory ??
      (isBusiness ? 'Business Loans' : liabilityCategoryOptions.first);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final p = MoneyMapPalette.of(ctx);
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isBusiness ? 'Add Business Liability' : 'Add Personal Liability',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: p.primaryText,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Liability Category'),
                      items: liabilityCategoryOptions
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedCategory = val);
                        }
                      },
                    ),
                    if (selectedCategory == 'Other Liabilities') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: customTypeController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Custom Liability Type (Optional)',
                          hintText: 'e.g. Vendor Credit, Family Loan, Lease',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Liability / Lender Name',
                        hintText: 'e.g. HDFC Home Loan, SBI Credit Card, Car EMI',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter liability or lender name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: balanceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Outstanding Balance ($currencyCode)',
                        hintText: '0.00',
                      ),
                      validator: (v) {
                        final minor = parseAmountToMinor(
                          v ?? '',
                          minorUnit: currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
                        );
                        if (minor <= 0) return 'Enter a valid balance';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: rateController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Interest % (Optional)',
                              hintText: 'e.g. 8.5',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: emiController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Monthly EMI ($currencyCode)',
                              hintText: 'Optional',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        hintText: 'e.g. Due on 5th of every month',
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final minorUnit = currencyCode.toUpperCase() == 'JPY' ? 0 : 2;
                        final minor = parseAmountToMinor(
                          balanceController.text,
                          minorUnit: minorUnit,
                        );
                        final emiMinor = parseAmountToMinor(
                          emiController.text,
                          minorUnit: minorUnit,
                        );
                        final customCat = customTypeController.text.trim();
                        final finalCat =
                            (selectedCategory == 'Other Liabilities' && customCat.isNotEmpty)
                                ? customCat
                                : selectedCategory;
                        await liabilityLedger.addLiability(
                          profileId: profileId,
                          category: finalCat,
                          name: nameController.text,
                          outstandingMinor: minor,
                          interestRate: rateController.text,
                          monthlyRepaymentMinor: emiMinor,
                          notes: notesController.text,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save Liability'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    nameController.dispose();
    customTypeController.dispose();
    balanceController.dispose();
    rateController.dispose();
    emiController.dispose();
    notesController.dispose();
  });
}
