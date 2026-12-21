import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';
import 'package:moneymap_mobile/services/personal_ledger_service.dart';

Future<void> showAddPersonalTransactionSheet({
  required BuildContext context,
  required PersonalLedgerController ledger,
  required String profileId,
  required String currencyCode,
  String? initialCategory,
}) async {
  final formKey = GlobalKey<FormState>();
  final whereController = TextEditingController();
  final customCategoryController = TextEditingController();
  final amountController = TextEditingController();
  final notesController = TextEditingController();

  var selectedCategory = initialCategory ?? personalCategories.first.name;
  final initialOpt = personalCategories.firstWhere(
    (c) => c.name == selectedCategory,
    orElse: () => personalCategories.first,
  );
  var selectedType = initialOpt.defaultType;
  var selectedDate = DateTime.now();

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
                          'Add Personal Record',
                          style: TextStyle(
                            fontSize: 18,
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
                    const SizedBox(height: 8),
                    SegmentedButton<PersonalRecordType>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: PersonalRecordType.expense,
                          label: Text('Expense'),
                        ),
                        ButtonSegment(
                          value: PersonalRecordType.income,
                          label: Text('Income'),
                        ),
                        ButtonSegment(
                          value: PersonalRecordType.savings,
                          label: Text('Savings'),
                        ),
                      ],
                      selected: {selectedType},
                      onSelectionChanged: (sel) {
                        setModalState(() => selectedType = sel.first);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Home / Personal Category',
                      ),
                      items: personalCategories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.name,
                              child: Text(
                                c.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        final match = personalCategories.firstWhere(
                          (c) => c.name == val,
                          orElse: () => personalCategories.first,
                        );
                        setModalState(() {
                          selectedCategory = val;
                          selectedType = match.defaultType;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    if (selectedCategory == 'Other Expense') ...[
                      TextFormField(
                        controller: customCategoryController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Custom Expense Type (Optional)',
                          hintText: 'e.g. Tuition, Gift, Pet Care, Travel',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: whereController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Where / What Was Paid',
                        hintText: 'e.g. Electricity Bill, BigBasket, House Rent',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter where or what money was spent on'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Amount ($currencyCode)',
                              hintText: '0.00',
                            ),
                            validator: (v) {
                              final minor = parseAmountToMinor(
                                v ?? '',
                                minorUnit: currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
                              );
                              if (minor <= 0) return 'Enter a valid amount';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) {
                              setModalState(() => selectedDate = picked);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(DateFormat('dd MMM').format(selectedDate)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Memory Notes (Optional)',
                        hintText: 'e.g. Paid via UPI for October meter reading',
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final minor = parseAmountToMinor(
                          amountController.text,
                          minorUnit: currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
                        );
                        final customCat = customCategoryController.text.trim();
                        final finalCategory =
                            (selectedCategory == 'Other Expense' && customCat.isNotEmpty)
                                ? customCat
                                : selectedCategory;
                        await ledger.addTransaction(
                          profileId: profileId,
                          type: selectedType,
                          category: finalCategory,
                          spentWhere: whereController.text,
                          amountMinor: minor,
                          date: selectedDate,
                          notes: notesController.text,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save Personal Record'),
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
    whereController.dispose();
    customCategoryController.dispose();
    amountController.dispose();
    notesController.dispose();
  });
}

Future<void> showMonthlyBudgetDialog({
  required BuildContext context,
  required PersonalLedgerController ledger,
  required String profileId,
  required String currencyCode,
}) async {
  final current = ledger.monthlyBudgetMinor;
  final controller = TextEditingController(
    text: current != null && current > 0
        ? (currencyCode.toUpperCase() == 'JPY'
            ? current.toString()
            : (current / 100).toStringAsFixed(0))
        : '',
  );

  final result = await showDialog<int?>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Monthly Expense Budget (Optional)'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set an optional monthly spending limit in $currencyCode to get deterministic budget tracking and spending-reduction tips.',
            style: TextStyle(
              fontSize: 13,
              color: MoneyMapPalette.of(ctx).secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Monthly Limit ($currencyCode)',
              hintText: 'e.g. 25000',
            ),
          ),
        ],
      ),
      actions: [
        if (current != null)
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(-1),
            child: const Text('Clear Budget'),
          ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final minor = parseAmountToMinor(
              controller.text,
              minorUnit: currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
            );
            Navigator.of(ctx).pop(minor);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    controller.dispose();
  });

  if (result == null) return;
  if (result < 0) {
    await ledger.setMonthlyBudget(profileId: profileId, budgetMinor: null);
  } else if (result > 0) {
    await ledger.setMonthlyBudget(profileId: profileId, budgetMinor: result);
  }
}
