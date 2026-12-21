import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';

class AdvancedCalculatorCard extends StatefulWidget {
  final String currencyCode;

  const AdvancedCalculatorCard({
    super.key,
    required this.currencyCode,
  });

  @override
  State<AdvancedCalculatorCard> createState() => _AdvancedCalculatorCardState();
}

class _AdvancedCalculatorCardState extends State<AdvancedCalculatorCard> {
  int _mode = 0; // 0 = Scientific/Standard, 1 = Financial
  int _finTool = 0; // 0 = SIP, 1 = EMI, 2 = Compound, 3 = GST/Margin

  // Scientific calculator state
  String _expression = '';
  String _displayResult = '0';
  bool _useDegrees = true;
  bool _showScientificKeys = false;
  final List<({String expr, String res})> _history = [];

  // Financial calculator controllers
  final _f1Controller = TextEditingController(text: '5000');
  final _f2Controller = TextEditingController(text: '12');
  final _f3Controller = TextEditingController(text: '10');

  @override
  void dispose() {
    _f1Controller.dispose();
    _f2Controller.dispose();
    _f3Controller.dispose();
    super.dispose();
  }

  void _appendToken(String token) {
    setState(() {
      if (_displayResult == 'Error') _displayResult = '0';
      _expression += token;
      final preview = _tryEvaluate(_expression);
      if (preview != null) {
        _displayResult = preview;
      }
    });
  }

  void _backspace() {
    setState(() {
      if (_expression.isEmpty) return;
      _expression = _expression.substring(0, _expression.length - 1);
      if (_expression.isEmpty) {
        _displayResult = '0';
      } else {
        final preview = _tryEvaluate(_expression);
        if (preview != null) _displayResult = preview;
      }
    });
  }

  void _clearAll() {
    setState(() {
      _expression = '';
      _displayResult = '0';
    });
  }

  void _evaluateFinal() {
    if (_expression.trim().isEmpty) return;
    final res = _tryEvaluate(_expression);
    setState(() {
      if (res == null) {
        _displayResult = 'Error';
      } else {
        _history.insert(0, (expr: _expression, res: res));
        if (_history.length > 5) _history.removeLast();
        _displayResult = res;
        _expression = res;
      }
    });
  }

  String? _tryEvaluate(String raw) {
    try {
      final parser = _MathExpressionParser(raw, useDegrees: _useDegrees);
      final value = parser.parse();
      if (value.isNaN || value.isInfinite) return null;
      if ((value - value.roundToDouble()).abs() < 1e-10 &&
          value.abs() < 1e12) {
        return value.round().toString();
      }
      var formatted = value.toStringAsPrecision(10);
      if (formatted.contains('.') && !formatted.contains('e')) {
        formatted = formatted.replaceFirst(RegExp(r'\.?0+$'), '');
      }
      return formatted;
    } catch (_) {
      return null;
    }
  }

  void _switchFinTool(int idx) {
    setState(() {
      _finTool = idx;
      switch (idx) {
        case 0: // SIP
          _f1Controller.text = '5000';
          _f2Controller.text = '12';
          _f3Controller.text = '10';
        case 1: // EMI
          _f1Controller.text = '500000';
          _f2Controller.text = '9';
          _f3Controller.text = '60';
        case 2: // Compound
          _f1Controller.text = '100000';
          _f2Controller.text = '10';
          _f3Controller.text = '5';
        case 3: // GST / Margin
          _f1Controller.text = '1000';
          _f2Controller.text = '18';
          _f3Controller.text = '20';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calculate_rounded, color: p.purple, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Advanced Calculator',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: p.primaryText,
                    ),
                  ),
                ],
              ),
              SegmentedButton<int>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                segments: const [
                  ButtonSegment(value: 0, label: Text('Math', style: TextStyle(fontSize: 11.5))),
                  ButtonSegment(value: 1, label: Text('Finance', style: TextStyle(fontSize: 11.5))),
                ],
                selected: {_mode},
                onSelectionChanged: (sel) => setState(() => _mode = sel.first),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_mode == 0) _buildMathCalculator(p) else _buildFinancialCalculator(p),
        ],
      ),
    );
  }

  Widget _buildMathCalculator(MoneyMapPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Display screen
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: p.elevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(() => _useDegrees = !_useDegrees),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: p.purple.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _useDegrees ? 'DEG' : 'RAD',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: p.purple,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(
                          () => _showScientificKeys = !_showScientificKeys,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: p.emerald.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _showScientificKeys ? 'Hide Sci' : 'Sci Keys',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: p.emerald,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Text(
                      _expression.isEmpty ? 'Enter expression' : _expression,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: p.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  _displayResult,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: p.primaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_history.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 28,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _history.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, idx) {
                final item = _history[idx];
                return ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    '${item.expr} = ${item.res}',
                    style: TextStyle(fontSize: 10.5, color: p.secondaryText),
                  ),
                  onPressed: () {
                    setState(() {
                      _expression = item.res;
                      _displayResult = item.res;
                    });
                  },
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 10),
        if (_showScientificKeys) ...[
          _keyRow(p, [
            _CalcKey('sin', () => _appendToken('sin('), isFn: true),
            _CalcKey('cos', () => _appendToken('cos('), isFn: true),
            _CalcKey('tan', () => _appendToken('tan('), isFn: true),
            _CalcKey('log', () => _appendToken('log('), isFn: true),
            _CalcKey('ln', () => _appendToken('ln('), isFn: true),
          ]),
          const SizedBox(height: 6),
          _keyRow(p, [
            _CalcKey('√', () => _appendToken('sqrt('), isFn: true),
            _CalcKey('x²', () => _appendToken('^2'), isFn: true),
            _CalcKey('^', () => _appendToken('^'), isFn: true),
            _CalcKey('π', () => _appendToken('pi'), isFn: true),
            _CalcKey('e', () => _appendToken('e'), isFn: true),
          ]),
          const SizedBox(height: 6),
        ],
        _keyRow(p, [
          _CalcKey('C', _clearAll, accent: p.negative),
          _CalcKey('(', () => _appendToken('('), isFn: true),
          _CalcKey(')', () => _appendToken(')'), isFn: true),
          _CalcKey('÷', () => _appendToken('/'), accent: p.purple),
        ]),
        const SizedBox(height: 6),
        _keyRow(p, [
          _CalcKey('7', () => _appendToken('7')),
          _CalcKey('8', () => _appendToken('8')),
          _CalcKey('9', () => _appendToken('9')),
          _CalcKey('×', () => _appendToken('*'), accent: p.purple),
        ]),
        const SizedBox(height: 6),
        _keyRow(p, [
          _CalcKey('4', () => _appendToken('4')),
          _CalcKey('5', () => _appendToken('5')),
          _CalcKey('6', () => _appendToken('6')),
          _CalcKey('−', () => _appendToken('-'), accent: p.purple),
        ]),
        const SizedBox(height: 6),
        _keyRow(p, [
          _CalcKey('1', () => _appendToken('1')),
          _CalcKey('2', () => _appendToken('2')),
          _CalcKey('3', () => _appendToken('3')),
          _CalcKey('+', () => _appendToken('+'), accent: p.purple),
        ]),
        const SizedBox(height: 6),
        _keyRow(p, [
          _CalcKey('%', () => _appendToken('%'), isFn: true),
          _CalcKey('0', () => _appendToken('0')),
          _CalcKey('.', () => _appendToken('.')),
          _CalcKey('⌫', _backspace, isFn: true),
          _CalcKey('=', _evaluateFinal, isEquals: true),
        ]),
      ],
    );
  }

  Widget _keyRow(MoneyMapPalette p, List<_CalcKey> keys) {
    return Row(
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          Expanded(
            child: Material(
              color: keys[i].isEquals
                  ? p.emerald
                  : (keys[i].accent != null
                      ? keys[i].accent!.withValues(alpha: 0.14)
                      : (keys[i].isFn ? p.elevated : (p.isDark ? p.elevated : const Color(0xFFF8FAFC)))),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: keys[i].onTap,
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: keys[i].isEquals ? null : Border.all(color: p.border),
                  ),
                  child: Text(
                    keys[i].label,
                    style: TextStyle(
                      fontSize: keys[i].label.length > 2 ? 12 : 16,
                      fontWeight: FontWeight.w700,
                      color: keys[i].isEquals
                          ? const Color(0xFF062116)
                          : (keys[i].accent ?? p.primaryText),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (i < keys.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }

  Widget _buildFinancialCalculator(MoneyMapPalette p) {
    final currency = widget.currencyCode;
    final v1 = double.tryParse(_f1Controller.text.trim()) ?? 0;
    final v2 = double.tryParse(_f2Controller.text.trim()) ?? 0;
    final v3 = double.tryParse(_f3Controller.text.trim()) ?? 0;

    final isJpy = currency.toUpperCase() == 'JPY';
    String fmt(double amount) {
      final minor = isJpy ? amount.round() : (amount * 100).round();
      return formatMinorCurrency(minor, currency);
    }

    String primaryLabel = '';
    String primaryValue = '';
    String secondaryText = '';

    if (_finTool == 0) {
      // SIP Calculator
      final monthly = math.max(0.0, v1);
      final r = (math.max(0.0, v2) / 100.0) / 12.0;
      final n = math.max(1, (v3 * 12).round());
      final invested = monthly * n;
      final fv = r == 0
          ? invested
          : monthly * ((math.pow(1 + r, n) - 1) / r) * (1 + r);
      final gain = math.max(0.0, fv - invested);
      primaryLabel = 'Estimated SIP Value';
      primaryValue = fmt(fv);
      secondaryText = 'Invested: ${fmt(invested)} · Gain: ${fmt(gain)}';
    } else if (_finTool == 1) {
      // EMI Calculator
      final principal = math.max(0.0, v1);
      final r = (math.max(0.0, v2) / 100.0) / 12.0;
      final n = math.max(1, v3.round());
      final emi = r == 0
          ? (principal / n)
          : (principal * r * math.pow(1 + r, n)) / (math.pow(1 + r, n) - 1);
      final totalPay = emi * n;
      final interest = math.max(0.0, totalPay - principal);
      primaryLabel = 'Monthly EMI';
      primaryValue = fmt(emi);
      secondaryText = 'Total Interest: ${fmt(interest)} · Total: ${fmt(totalPay)}';
    } else if (_finTool == 2) {
      // Compound Interest
      final principal = math.max(0.0, v1);
      final r = math.max(0.0, v2) / 100.0;
      final years = math.max(0.0, v3);
      final amount = principal * math.pow(1 + r, years);
      final interest = math.max(0.0, amount - principal);
      primaryLabel = 'Maturity Amount';
      primaryValue = fmt(amount);
      secondaryText = 'Principal: ${fmt(principal)} · Interest: ${fmt(interest)}';
    } else {
      // GST + Margin Calculator
      final base = math.max(0.0, v1);
      final gstPct = math.max(0.0, v2);
      final marginPct = math.max(0.0, v3);
      final withMargin = base * (1 + marginPct / 100.0);
      final gstAmount = withMargin * (gstPct / 100.0);
      final finalPrice = withMargin + gstAmount;
      primaryLabel = 'Final Selling Price';
      primaryValue = fmt(finalPrice);
      secondaryText =
          'Margin: ${fmt(withMargin - base)} · GST ($gstPct%): ${fmt(gstAmount)}';
    }

    final labels = switch (_finTool) {
      0 => ('Monthly SIP ($currency)', 'Return %/yr', 'Years'),
      1 => ('Loan Amount ($currency)', 'Rate %/yr', 'Months'),
      2 => ('Principal ($currency)', 'Rate %/yr', 'Years'),
      _ => ('Base Cost ($currency)', 'GST %', 'Margin %'),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final tool in const [
                (idx: 0, label: 'SIP'),
                (idx: 1, label: 'Loan EMI'),
                (idx: 2, label: 'Compound'),
                (idx: 3, label: 'GST & Margin'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(tool.label, style: const TextStyle(fontSize: 12)),
                    selected: _finTool == tool.idx,
                    onSelected: (_) => _switchFinTool(tool.idx),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: TextField(
                controller: _f1Controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(isDense: true, labelText: labels.$1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: TextField(
                controller: _f2Controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(isDense: true, labelText: labels.$2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: TextField(
                controller: _f3Controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(isDense: true, labelText: labels.$3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.emerald.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.emerald.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                primaryLabel,
                style: TextStyle(fontSize: 12, color: p.secondaryText),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  primaryValue,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: p.emerald,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                secondaryText,
                style: TextStyle(fontSize: 11.5, color: p.primaryText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CalcKey {
  final String label;
  final VoidCallback onTap;
  final Color? accent;
  final bool isFn;
  final bool isEquals;

  const _CalcKey(
    this.label,
    this.onTap, {
    this.accent,
    this.isFn = false,
    this.isEquals = false,
  });
}

class _MathExpressionParser {
  final String input;
  final bool useDegrees;
  int _pos = 0;

  _MathExpressionParser(this.input, {required this.useDegrees});

  double parse() {
    final value = _parseExpression();
    _skipSpaces();
    if (_pos < input.length) {
      throw const FormatException('Unexpected token');
    }
    return value;
  }

  void _skipSpaces() {
    while (_pos < input.length && input[_pos] == ' ') {
      _pos++;
    }
  }

  double _parseExpression() {
    var left = _parseTerm();
    while (true) {
      _skipSpaces();
      if (_pos < input.length && input[_pos] == '+') {
        _pos++;
        left += _parseTerm();
      } else if (_pos < input.length && input[_pos] == '-') {
        _pos++;
        left -= _parseTerm();
      } else {
        break;
      }
    }
    return left;
  }

  double _parseTerm() {
    var left = _parsePower();
    while (true) {
      _skipSpaces();
      if (_pos < input.length && input[_pos] == '*') {
        _pos++;
        left *= _parsePower();
      } else if (_pos < input.length && input[_pos] == '/') {
        _pos++;
        final right = _parsePower();
        if (right == 0) throw const FormatException('Division by zero');
        left /= right;
      } else {
        break;
      }
    }
    return left;
  }

  double _parsePower() {
    var base = _parseUnary();
    _skipSpaces();
    if (_pos < input.length && input[_pos] == '^') {
      _pos++;
      final exp = _parsePower();
      base = math.pow(base, exp).toDouble();
    }
    return base;
  }

  double _parseUnary() {
    _skipSpaces();
    if (_pos < input.length && input[_pos] == '-') {
      _pos++;
      return -_parseUnary();
    }
    if (_pos < input.length && input[_pos] == '+') {
      _pos++;
      return _parseUnary();
    }
    var val = _parsePrimary();
    _skipSpaces();
    while (_pos < input.length && input[_pos] == '%') {
      _pos++;
      val /= 100.0;
      _skipSpaces();
    }
    return val;
  }

  double _parsePrimary() {
    _skipSpaces();
    if (_pos >= input.length) throw const FormatException('Unexpected end');

    if (input[_pos] == '(') {
      _pos++;
      final val = _parseExpression();
      _skipSpaces();
      if (_pos >= input.length || input[_pos] != ')') {
        throw const FormatException('Missing )');
      }
      _pos++;
      return val;
    }

    // Identifiers / functions / constants
    if (RegExp(r'[a-zA-Z]').hasMatch(input[_pos])) {
      final start = _pos;
      while (_pos < input.length && RegExp(r'[a-zA-Z]').hasMatch(input[_pos])) {
        _pos++;
      }
      final name = input.substring(start, _pos).toLowerCase();
      if (name == 'pi') return math.pi;
      if (name == 'e') return math.e;

      _skipSpaces();
      if (_pos >= input.length || input[_pos] != '(') {
        throw FormatException('Expected ( after $name');
      }
      _pos++;
      final arg = _parseExpression();
      _skipSpaces();
      if (_pos >= input.length || input[_pos] != ')') {
        throw const FormatException('Missing )');
      }
      _pos++;

      final rad = useDegrees ? arg * (math.pi / 180.0) : arg;
      return switch (name) {
        'sin' => math.sin(rad),
        'cos' => math.cos(rad),
        'tan' => math.tan(rad),
        'sqrt' => math.sqrt(arg),
        'log' => math.log(arg) / math.ln10,
        'ln' => math.log(arg),
        _ => throw FormatException('Unknown function $name'),
      };
    }

    // Numbers
    final numStart = _pos;
    var hasDot = false;
    while (_pos < input.length &&
        (RegExp(r'[0-9]').hasMatch(input[_pos]) ||
            (!hasDot && input[_pos] == '.'))) {
      if (input[_pos] == '.') hasDot = true;
      _pos++;
    }
    if (numStart == _pos) {
      throw const FormatException('Expected number');
    }
    return double.parse(input.substring(numStart, _pos));
  }
}
