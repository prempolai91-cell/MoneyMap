import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';
import 'package:moneymap_mobile/services/personal_ledger_service.dart';

class MyRecordsScreen extends StatefulWidget {
  final PersonalLedgerController ledger;
  final String profileId;
  final String currencyCode;

  const MyRecordsScreen({
    super.key,
    required this.ledger,
    required this.profileId,
    required this.currencyCode,
  });

  @override
  State<MyRecordsScreen> createState() => _MyRecordsScreenState();
}

class _MyRecordsScreenState extends State<MyRecordsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _whereController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  PersonalRecordType _type = PersonalRecordType.expense;
  String _category = personalCategories.first.name;
  DateTime _recordDateTime = DateTime.now();

  @override
  void dispose() {
    _whereController.dispose();
    _customCategoryController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _recordDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_recordDateTime),
    );
    if (!mounted) return;

    setState(() {
      _recordDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _recordDateTime.hour,
        pickedTime?.minute ?? _recordDateTime.minute,
      );
    });
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;
    final minor = parseAmountToMinor(
      _amountController.text,
      minorUnit: widget.currencyCode.toUpperCase() == 'JPY' ? 0 : 2,
    );
    final customCat = _customCategoryController.text.trim();
    final finalCategory = (_category == 'Other Expense' && customCat.isNotEmpty)
        ? customCat
        : _category;

    await widget.ledger.addTransaction(
      profileId: widget.profileId,
      type: _type,
      category: finalCategory,
      spentWhere: _whereController.text,
      amountMinor: minor,
      date: _recordDateTime,
      notes: _notesController.text,
    );

    _whereController.clear();
    _customCategoryController.clear();
    _amountController.clear();
    _notesController.clear();
    setState(() {
      _selectedMonth = DateTime(_recordDateTime.year, _recordDateTime.month);
      _recordDateTime = DateTime.now();
    });
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record saved with date & time.')),
      );
    }
  }

  void _shiftMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final currency = widget.currencyCode;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Profile',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'My Records',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: p.border),
        ),
      ),
      body: AnimatedBuilder(
        animation: widget.ledger,
        builder: (context, _) {
          final monthlyRecords = widget.ledger.records
              .where(
                (tx) =>
                    tx.date.year == _selectedMonth.year &&
                    tx.date.month == _selectedMonth.month,
              )
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          var moneyIn = 0;
          var moneyOut = 0;
          var savings = 0;
          for (final tx in monthlyRecords) {
            switch (tx.type) {
              case PersonalRecordType.income:
                moneyIn += tx.amountMinor;
              case PersonalRecordType.expense:
                moneyOut += tx.amountMinor;
              case PersonalRecordType.savings:
                savings += tx.amountMinor;
            }
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
              // Month Selector + Monthly Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _shiftMonth(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          Text(
                            DateFormat('MMMM yyyy').format(_selectedMonth),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: p.primaryText,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _shiftMonth(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryMiniTile(
                              label: 'Money Came In',
                              value: formatMinorCurrency(moneyIn, currency),
                              color: p.emerald,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _SummaryMiniTile(
                              label: 'Money Went Out',
                              value: formatMinorCurrency(moneyOut, currency),
                              color: p.negative,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _SummaryMiniTile(
                              label: 'Savings',
                              value: formatMinorCurrency(savings, currency),
                              color: p.purple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Add New Record Box + Save Button
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Add New Record',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: p.primaryText,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SegmentedButton<PersonalRecordType>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: PersonalRecordType.expense,
                              label: Text('Spent (Out)'),
                            ),
                            ButtonSegment(
                              value: PersonalRecordType.income,
                              label: Text('Received (In)'),
                            ),
                            ButtonSegment(
                              value: PersonalRecordType.savings,
                              label: Text('Savings'),
                            ),
                          ],
                          selected: {_type},
                          onSelectionChanged: (sel) => setState(() => _type = sel.first),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                          items: personalCategories
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.name,
                                  child: Text(c.name, overflow: TextOverflow.ellipsis),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            final match = personalCategories.firstWhere(
                              (c) => c.name == val,
                              orElse: () => personalCategories.first,
                            );
                            setState(() {
                              _category = val;
                              _type = match.defaultType;
                            });
                          },
                        ),
                        if (_category == 'Other Expense') ...[
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _customCategoryController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Custom Expense Type (Optional)',
                              hintText: 'e.g. Tuition, Gift, Repair, Travel',
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _whereController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: _type == PersonalRecordType.income
                                ? 'Where Money Came From'
                                : 'Where Money Went / Spent On',
                            hintText: _type == PersonalRecordType.income
                                ? 'e.g. Monthly Salary, Client Payment'
                                : 'e.g. DMart Groceries, Rent to Owner',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter where money came from or went'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _amountController,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: 'Amount ($currency)',
                                  hintText: '0.00',
                                ),
                                validator: (v) {
                                  final minor = parseAmountToMinor(
                                    v ?? '',
                                    minorUnit: currency.toUpperCase() == 'JPY' ? 0 : 2,
                                  );
                                  if (minor <= 0) return 'Enter valid amount';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: _pickDateTime,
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
                                DateFormat('dd MMM, hh:mm a').format(_recordDateTime),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _notesController,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Details / Notes (Optional)',
                            hintText: 'e.g. Paid via UPI, bill no, purpose',
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: _saveRecord,
                          icon: const Icon(Icons.save_rounded),
                          label: const Text('Save Record'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Detailed Monthly Records List
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detailed Transactions (${monthlyRecords.length})',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (monthlyRecords.isEmpty)
                        Text(
                          'No records for ${DateFormat('MMMM yyyy').format(_selectedMonth)} yet.',
                          style: TextStyle(fontSize: 13, color: p.secondaryText),
                        )
                      else
                        for (final tx in monthlyRecords)
                          _DetailedRecordTile(
                            tx: tx,
                            currency: currency,
                            palette: p,
                            onDelete: () => widget.ledger.deleteTransaction(
                              profileId: widget.profileId,
                              transactionId: tx.id,
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryMiniTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryMiniTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, color: p.secondaryText),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailedRecordTile extends StatelessWidget {
  final PersonalTransaction tx;
  final String currency;
  final MoneyMapPalette palette;
  final VoidCallback onDelete;

  const _DetailedRecordTile({
    required this.tx,
    required this.currency,
    required this.palette,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == PersonalRecordType.income;
    final isSavings = tx.type == PersonalRecordType.savings;
    final color = isIncome
        ? palette.emerald
        : (isSavings ? palette.purple : palette.negative);
    final directionLabel = isIncome
        ? 'Money From'
        : (isSavings ? 'Saved In' : 'Money To');
    final sign = isIncome ? '+' : (isSavings ? '' : '-');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.elevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(
              isIncome
                  ? Icons.south_west_rounded
                  : (isSavings ? Icons.savings_outlined : Icons.north_east_rounded),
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
                  '$directionLabel: ${tx.spentWhere}',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: palette.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx.category} · ${DateFormat('dd MMM yyyy · hh:mm a').format(tx.date)}',
                  style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                ),
                if (tx.notes.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    tx.notes,
                    style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$sign${formatMinorCurrency(tx.amountMinor, currency)}',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              IconButton(
                tooltip: 'Delete record',
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.only(top: 4),
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: palette.secondaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
