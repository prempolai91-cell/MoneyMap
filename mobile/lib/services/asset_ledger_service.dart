import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';

const List<String> assetCategoryOptions = [
  'Bank Accounts',
  'Mutual Funds & Stocks',
  'Gold & Physical Assets',
  'Real Estate',
  'Cash & Fixed Deposits',
  'Business Equipment',
  'Other Assets',
];

class AssetRecord {
  final String id;
  final String category;
  final String name;
  final int currentValueMinor;
  final DateTime addedAt;
  final String notes;

  const AssetRecord({
    required this.id,
    required this.category,
    required this.name,
    required this.currentValueMinor,
    required this.addedAt,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'name': name,
        'current_value_minor': currentValueMinor,
        'added_at': addedAt.toIso8601String(),
        'notes': notes,
      };

  factory AssetRecord.fromJson(Map<String, dynamic> json) {
    return AssetRecord(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Other Assets',
      name: json['name']?.toString() ?? '',
      currentValueMinor: (json['current_value_minor'] as num?)?.toInt() ?? 0,
      addedAt: DateTime.tryParse(json['added_at']?.toString() ?? '') ?? DateTime.now(),
      notes: json['notes']?.toString() ?? '',
    );
  }
}

class AssetLedgerController extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  final Map<String, List<AssetRecord>> _assetsByProfile = {};
  final Set<String> _loadedProfiles = {};

  List<AssetRecord> assetsFor(String profileId) =>
      _assetsByProfile[profileId] ?? const [];

  int totalAssetsMinor(String profileId) {
    var total = 0;
    for (final item in assetsFor(profileId)) {
      total += item.currentValueMinor;
    }
    return total;
  }

  int categoryTotalMinor(String profileId, String category) {
    var total = 0;
    for (final item in assetsFor(profileId)) {
      if (item.category == category) {
        total += item.currentValueMinor;
      }
    }
    return total;
  }

  String _storageKey(String profileId) => 'moneymap_assets_$profileId';

  Future<void> ensureLoaded(String? profileId) async {
    if (profileId == null || profileId.isEmpty) return;
    if (_loadedProfiles.contains(profileId)) return;
    _loadedProfiles.add(profileId);

    try {
      final raw = await _storage.read(key: _storageKey(profileId));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _assetsByProfile[profileId] = decoded
              .whereType<Map>()
              .map((m) => AssetRecord.fromJson(Map<String, dynamic>.from(m)))
              .toList()
            ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
          notifyListeners();
          return;
        }
      }
    } catch (_) {}
    _assetsByProfile[profileId] = const [];
    notifyListeners();
  }

  Future<void> addAsset({
    required String profileId,
    required String category,
    required String name,
    required int currentValueMinor,
    String notes = '',
  }) async {
    await ensureLoaded(profileId);
    final item = AssetRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: category,
      name: name.trim(),
      currentValueMinor: currentValueMinor,
      addedAt: DateTime.now(),
      notes: notes.trim(),
    );
    final next = [item, ...assetsFor(profileId)];
    _assetsByProfile[profileId] = next;
    notifyListeners();
    await _persist(profileId);
  }

  Future<void> deleteAsset({
    required String profileId,
    required String assetId,
  }) async {
    await ensureLoaded(profileId);
    _assetsByProfile[profileId] =
        assetsFor(profileId).where((a) => a.id != assetId).toList();
    notifyListeners();
    await _persist(profileId);
  }

  Future<void> _persist(String profileId) async {
    try {
      final encoded = jsonEncode(
        assetsFor(profileId).map((a) => a.toJson()).toList(),
      );
      await _storage.write(key: _storageKey(profileId), value: encoded);
    } catch (_) {}
  }
}

Future<void> showAddAssetSheet({
  required BuildContext context,
  required AssetLedgerController assetLedger,
  required String profileId,
  required String currencyCode,
  required bool isBusiness,
  String? initialCategory,
}) async {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final customTypeController = TextEditingController();
  final valueController = TextEditingController();
  final notesController = TextEditingController();

  var selectedCategory = initialCategory ?? assetCategoryOptions.first;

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
                          isBusiness ? 'Add Business Asset' : 'Add Personal Asset',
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
                      decoration: const InputDecoration(labelText: 'Asset Category'),
                      items: assetCategoryOptions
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
                    if (selectedCategory == 'Other Assets') ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: customTypeController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Custom Asset Type (Optional)',
                          hintText: 'e.g. Vehicle, Bonds, Crypto, Collectibles',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Asset Name / Account',
                        hintText: 'e.g. HDFC Savings, Nifty 50 Fund, 24K Gold, Flat',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter asset name or account'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: valueController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Current Estimated Value ($currencyCode)',
                        hintText: '0.00',
                      ),
                      validator: (v) {
                        final minor = parseAmountToMinor(
                          v ?? '',
                          minorUnit: currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
                        );
                        if (minor <= 0) return 'Enter a valid value';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        hintText: 'e.g. Account ending 4321, 10g gold coin',
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final minor = parseAmountToMinor(
                          valueController.text,
                          minorUnit: currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
                        );
                        final customCat = customTypeController.text.trim();
                        final finalCat =
                            (selectedCategory == 'Other Assets' && customCat.isNotEmpty)
                                ? customCat
                                : selectedCategory;
                        await assetLedger.addAsset(
                          profileId: profileId,
                          category: finalCat,
                          name: nameController.text,
                          currentValueMinor: minor,
                          notes: notesController.text,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save Asset'),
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
    valueController.dispose();
    notesController.dispose();
  });
}
