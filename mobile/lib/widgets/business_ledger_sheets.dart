import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/business_finance_models.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';
import 'package:moneymap_mobile/services/business_ledger_service.dart';

Future<void> showAddBusinessRecordSheet({
  required BuildContext context,
  required BusinessLedgerController ledger,
  required String profileId,
  required String currencyCode,
  BusinessRecordType? initialType,
  String? initialCategory,
}) async {
  final formKey = GlobalKey<FormState>();
  final assetController = TextEditingController();
  final qtyController = TextEditingController();
  final amountController = TextEditingController();
  final notesController = TextEditingController();

  var selectedType = initialType ?? BusinessRecordType.stockBuy;
  var selectedCategory = initialCategory ??
      businessCategories
          .firstWhere(
            (c) => c.defaultType == selectedType,
            orElse: () => businessCategories.first,
          )
          .name;
  var selectedDateTime = DateTime.now();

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
                          'Add Business / Investment Record',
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
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final opt in [
                          (type: BusinessRecordType.stockBuy, label: 'Stock Buy'),
                          (type: BusinessRecordType.stockSell, label: 'Stock Sell'),
                          (type: BusinessRecordType.sipInvest, label: 'Fund SIP'),
                          (type: BusinessRecordType.capitalInvest, label: 'Outer Invest'),
                          (type: BusinessRecordType.teamExpense, label: 'Team Record'),
                          (type: BusinessRecordType.revenue, label: 'Revenue In'),
                        ])
                          ChoiceChip(
                            label: Text(
                              opt.label,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: selectedType == opt.type,
                            onSelected: (_) {
                              final matchingCat = businessCategories.firstWhere(
                                (c) => c.defaultType == opt.type,
                                orElse: () => businessCategories.first,
                              );
                              setModalState(() {
                                selectedType = opt.type;
                                selectedCategory = matchingCat.name;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: businessCategories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.name,
                              child: Text(c.name, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        final match = businessCategories.firstWhere(
                          (c) => c.name == val,
                          orElse: () => businessCategories.first,
                        );
                        setModalState(() {
                          selectedCategory = val;
                          selectedType = match.defaultType;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: assetController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: selectedType == BusinessRecordType.teamExpense
                            ? 'Team Member / Vendor / Role'
                            : 'Stock, Fund SIP, or Investment Place',
                        hintText: selectedType == BusinessRecordType.teamExpense
                            ? 'e.g. Rahul - Designer Payroll'
                            : 'e.g. RELIANCE, Nifty 50 Index SIP, Zerodha',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter stock, fund, or team detail'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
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
                              if (minor <= 0) return 'Enter valid amount';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: qtyController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Units / Qty',
                              hintText: 'e.g. 10 qty',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: notesController,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Notes (Optional)',
                              hintText: 'e.g. Long-term SIP, Q4 payroll',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final pickedDate = await showDatePicker(
                              context: ctx,
                              initialDate: selectedDateTime,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (pickedDate == null || !ctx.mounted) return;
                            final pickedTime = await showTimePicker(
                              context: ctx,
                              initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                            );
                            if (!ctx.mounted) return;
                            setModalState(() {
                              selectedDateTime = DateTime(
                                pickedDate.year,
                                pickedDate.month,
                                pickedDate.day,
                                pickedTime?.hour ?? selectedDateTime.hour,
                                pickedTime?.minute ?? selectedDateTime.minute,
                              );
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.schedule_rounded, size: 16),
                          label: Text(
                            DateFormat('dd MMM').format(selectedDateTime),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final minor = parseAmountToMinor(
                          amountController.text,
                          minorUnit: currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
                        );
                        await ledger.addRecord(
                          profileId: profileId,
                          type: selectedType,
                          category: selectedCategory,
                          assetOrParty: assetController.text,
                          amountMinor: minor,
                          quantityLabel: qtyController.text,
                          date: selectedDateTime,
                          notes: notesController.text,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save Business Record'),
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
    assetController.dispose();
    qtyController.dispose();
    amountController.dispose();
    notesController.dispose();
  });
}

Future<void> showBusinessBudgetDialog({
  required BuildContext context,
  required BusinessLedgerController ledger,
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
      title: const Text('Business Outer Expense Target'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set an optional monthly target in $currencyCode for stocks, SIPs, outer investments, and team expenses.',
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
              labelText: 'Monthly Target ($currencyCode)',
              hintText: 'e.g. 100000',
            ),
          ),
        ],
      ),
      actions: [
        if (current != null)
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(-1),
            child: const Text('Clear'),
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
