import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/business_finance_models.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';
import 'package:moneymap_mobile/services/business_ledger_service.dart';

class BusinessRecordsScreen extends StatefulWidget {
  final BusinessLedgerController ledger;
  final String profileId;
  final String currencyCode;

  const BusinessRecordsScreen({
    super.key,
    required this.ledger,
    required this.profileId,
    required this.currencyCode,
  });

  @override
  State<BusinessRecordsScreen> createState() => _BusinessRecordsScreenState();
}

class _BusinessRecordsScreenState extends State<BusinessRecordsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _assetController = TextEditingController();
  final _qtyController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  BusinessRecordType _type = BusinessRecordType.stockBuy;
  String _category = businessCategories.first.name;
  DateTime _recordDateTime = DateTime.now();

  @override
  void dispose() {
    _assetController.dispose();
    _qtyController.dispose();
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

    await widget.ledger.addRecord(
      profileId: widget.profileId,
      type: _type,
      category: _category,
      assetOrParty: _assetController.text,
      amountMinor: minor,
      quantityLabel: _qtyController.text,
      date: _recordDateTime,
      notes: _notesController.text,
    );

    _assetController.clear();
    _qtyController.clear();
    _amountController.clear();
    _notesController.clear();
    setState(() {
      _selectedMonth = DateTime(_recordDateTime.year, _recordDateTime.month);
      _recordDateTime = DateTime.now();
    });
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business / Team record saved.')),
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
          'Business & Team Records',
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

          var investedOut = 0;
          var inflow = 0;
          var teamOut = 0;
          for (final tx in monthlyRecords) {
            if (tx.isInflow) {
              inflow += tx.amountMinor;
            } else if (tx.type == BusinessRecordType.teamExpense) {
              teamOut += tx.amountMinor;
            } else {
              investedOut += tx.amountMinor;
            }
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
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
                            child: _BizSummaryTile(
                              label: 'Stocks & SIP Out',
                              value: formatMinorCurrency(investedOut, currency),
                              color: p.purple,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _BizSummaryTile(
                              label: 'Sell / Revenue In',
                              value: formatMinorCurrency(inflow, currency),
                              color: p.emerald,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _BizSummaryTile(
                              label: 'Team Costs',
                              value: formatMinorCurrency(teamOut, currency),
                              color: p.negative,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Add New Business / Team Record Box
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Add Investment / Team Record',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: p.primaryText,
                          ),
                        ),
                        const SizedBox(height: 10),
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
                                label: Text(opt.label, style: const TextStyle(fontSize: 12)),
                                selected: _type == opt.type,
                                onSelected: (_) {
                                  final match = businessCategories.firstWhere(
                                    (c) => c.defaultType == opt.type,
                                    orElse: () => businessCategories.first,
                                  );
                                  setState(() {
                                    _type = opt.type;
                                    _category = match.name;
                                  });
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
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
                            setState(() {
                              _category = val;
                              _type = match.defaultType;
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _assetController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: _type == BusinessRecordType.teamExpense
                                ? 'Team Member / Vendor / Role'
                                : 'Stock, Fund SIP, or Investment Place',
                            hintText: _type == BusinessRecordType.teamExpense
                                ? 'e.g. Ankit - Marketing Team'
                                : 'e.g. TCS, Parag Parikh Flexi Cap SIP',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter stock, fund, or team detail'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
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
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _qtyController,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Units / Qty',
                                  hintText: '10 qty',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _notesController,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  labelText: 'Notes (Optional)',
                                  hintText: 'e.g. Entry price, SIP installment',
                                ),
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
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ),
                          ],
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

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Business & Team Log (${monthlyRecords.length})',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: p.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (monthlyRecords.isEmpty)
                        Text(
                          'No business or team records for ${DateFormat('MMMM yyyy').format(_selectedMonth)} yet.',
                          style: TextStyle(fontSize: 13, color: p.secondaryText),
                        )
                      else
                        for (final tx in monthlyRecords)
                          _BusinessRecordTile(
                            tx: tx,
                            currency: currency,
                            palette: p,
                            onDelete: () => widget.ledger.deleteRecord(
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

class _BizSummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _BizSummaryTile({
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
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessRecordTile extends StatelessWidget {
  final BusinessTransaction tx;
  final String currency;
  final MoneyMapPalette palette;
  final VoidCallback onDelete;

  const _BusinessRecordTile({
    required this.tx,
    required this.currency,
    required this.palette,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = tx.isInflow
        ? palette.emerald
        : (tx.type == BusinessRecordType.teamExpense
            ? palette.negative
            : palette.purple);
    final tag = switch (tx.type) {
      BusinessRecordType.stockBuy => 'Stock Buy',
      BusinessRecordType.stockSell => 'Stock Sell',
      BusinessRecordType.sipInvest => 'Fund SIP',
      BusinessRecordType.capitalInvest => 'Outer Invest',
      BusinessRecordType.teamExpense => 'Team',
      BusinessRecordType.revenue => 'Revenue In',
    };
    final sign = tx.isInflow ? '+' : '-';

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
                  '$tag: ${tx.assetOrParty}${tx.quantityLabel.isNotEmpty ? " (${tx.quantityLabel})" : ""}',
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
