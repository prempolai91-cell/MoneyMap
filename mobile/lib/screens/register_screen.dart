import 'package:flutter/material.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/auth_models.dart';
import 'package:moneymap_mobile/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  final AuthController auth;

  const RegisterScreen({super.key, required this.auth});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _businessNameController = TextEditingController();
  String _currency = 'INR';
  bool _submitting = false;
  String? _error;

  List<CurrencyModel> _currencies = const [
    CurrencyModel(code: 'INR', name: 'Indian Rupee', symbol: '₹', minorUnit: 2, isActive: true),
    CurrencyModel(code: 'USD', name: 'US Dollar', symbol: '\$', minorUnit: 2, isActive: true),
    CurrencyModel(code: 'EUR', name: 'Euro', symbol: '€', minorUnit: 2, isActive: true),
    CurrencyModel(code: 'GBP', name: 'British Pound', symbol: '£', minorUnit: 2, isActive: true),
    CurrencyModel(code: 'AED', name: 'UAE Dirham', symbol: 'د.إ', minorUnit: 2, isActive: true),
    CurrencyModel(code: 'JPY', name: 'Japanese Yen', symbol: '¥', minorUnit: 0, isActive: true),
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrencies();
  }

  Future<void> _loadCurrencies() async {
    try {
      final fetched = await widget.auth.fetchCurrencies();
      if (mounted && fetched.isNotEmpty) {
        setState(() => _currencies = fetched);
      }
    } catch (_) {
      // Keep baseline ISO 4217 currencies if offline
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _businessNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.auth.register(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        baseCurrency: _currency,
        businessName: _businessNameController.text,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (err) {
      setState(() {
        _error = err.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Create MoneyMap Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Initialize Personal & Business Profiles',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: p.primaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Both isolated ledgers are created automatically.',
                          style: TextStyle(color: p.secondaryText, fontSize: 13),
                        ),
                        const SizedBox(height: 18),
                        if (_error != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.negative.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: p.negative.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(color: p.negative),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Full Name'),
                          validator: (v) =>
                              (v == null || v.trim().length < 2) ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email Address'),
                          validator: (v) =>
                              (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password (8+ chars, upper, lower, digit)',
                          ),
                          validator: (v) =>
                              (v == null || v.length < 8) ? 'Minimum 8 characters' : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _currency,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Default Base Currency'),
                          items: _currencies
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c.code,
                                  child: Text(
                                    '${c.code} (${c.symbol}) — ${c.name}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _currency = val);
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _businessNameController,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) {
                            if (!_submitting) _submit();
                          },
                          decoration: const InputDecoration(
                            labelText: 'Business Name (Optional)',
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MoneyMapColors.emeraldAccent,
                            foregroundColor: const Color(0xFF062116),
                          ),
                          child: _submitting
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Register & Create Profiles'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
