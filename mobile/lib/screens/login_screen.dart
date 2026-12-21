import 'dart:async';

import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/screens/register_screen.dart';
import 'package:moneymap_mobile/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final AuthController auth;

  const LoginScreen({super.key, required this.auth});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _submitting = false;
  List<({String email, String password})> _savedAccounts = const [];
  int _selectedSavedIndex = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(widget.auth.warmup());
    unawaited(_loadSavedCredentials());
  }

  Future<void> _loadSavedCredentials() async {
    final saved = await widget.auth.getSavedCredentials();
    if (!mounted) return;
    setState(() {
      _savedAccounts = saved;
      _selectedSavedIndex = 0;
      if (saved.isNotEmpty && _emailController.text.isEmpty) {
        _emailController.text = saved.first.email;
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      await widget.auth.login(
        email: email,
        password: password,
      );
    } catch (err) {
      if (mounted) {
        setState(() {
          _error = err.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _loginWithDeviceLock() async {
    if (_savedAccounts.isEmpty || _submitting) return;
    final selected = _savedAccounts[_selectedSavedIndex.clamp(0, _savedAccounts.length - 1)];
    setState(() {
      _error = null;
    });
    try {
      final supported = await _localAuth.isDeviceSupported();
      if (!supported) {
        if (mounted) {
          setState(() {
            _error = 'No fingerprint or screen lock is configured on this device.';
          });
        }
        return;
      }
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Verify with fingerprint or screen lock to sign in to MoneyMap',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      if (!authenticated || !mounted) return;
      setState(() => _submitting = true);
      await widget.auth.login(
        email: selected.email,
        password: selected.password,
      );
    } catch (err) {
      if (mounted) {
        setState(() {
          _error = err.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _removeSavedAccount(String email) async {
    await widget.auth.removeSavedCredential(email);
    await _loadSavedCredentials();
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: Image.asset(
                                    'assets/images/moneymap_logo.png',
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'MoneyMap',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: p.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              tooltip: p.isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                              onPressed: () => widget.auth.setDarkMode(!widget.auth.isDarkMode),
                              icon: Icon(
                                p.isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                                size: 20,
                                color: p.isDark ? const Color(0xFFF59E0B) : p.purple,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Track Money. Measure Growth. Build Wealth.',
                          style: TextStyle(color: p.secondaryText),
                        ),
                        const SizedBox(height: 24),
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
                          const SizedBox(height: 16),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(labelText: 'Email Address'),
                          validator: (v) =>
                              (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) {
                            if (!_submitting) _submit();
                          },
                          decoration: const InputDecoration(labelText: 'Password'),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Password is required' : null,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          child: _submitting
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Sign In'),
                        ),
                        if (_savedAccounts.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.emerald.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: p.emerald.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.fingerprint, size: 18, color: p.emerald),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: _savedAccounts.length == 1
                                          ? Text(
                                              _savedAccounts.first.email,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: p.primaryText,
                                              ),
                                            )
                                          : DropdownButtonHideUnderline(
                                              child: DropdownButton<int>(
                                                value: _selectedSavedIndex.clamp(
                                                  0,
                                                  _savedAccounts.length - 1,
                                                ),
                                                isDense: true,
                                                isExpanded: true,
                                                items: [
                                                  for (var i = 0; i < _savedAccounts.length; i++)
                                                    DropdownMenuItem(
                                                      value: i,
                                                      child: Text(
                                                        _savedAccounts[i].email,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 12.5,
                                                          fontWeight: FontWeight.w600,
                                                          color: p.primaryText,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                                onChanged: (idx) {
                                                  if (idx != null) {
                                                    setState(() => _selectedSavedIndex = idx);
                                                  }
                                                },
                                              ),
                                            ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove saved login',
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                      onPressed: _submitting
                                          ? null
                                          : () => _removeSavedAccount(
                                                _savedAccounts[_selectedSavedIndex.clamp(
                                                  0,
                                                  _savedAccounts.length - 1,
                                                )]
                                                    .email,
                                              ),
                                      icon: Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: p.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: _submitting ? null : _loginWithDeviceLock,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: p.emerald,
                                    side: BorderSide(color: p.emerald.withValues(alpha: 0.45)),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(Icons.lock_open_rounded, size: 17),
                                  label: const Text(
                                    'Unlock with Fingerprint / Screen Lock',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => RegisterScreen(auth: widget.auth),
                              ),
                            );
                          },
                          child: const Text('Create an account (Personal + Business)'),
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
