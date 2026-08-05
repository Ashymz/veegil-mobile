import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  String? _localError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  Future<void> _signUp() async {
    final phone = _digitsOnly(_phone.text);
    final password = _password.text;
    final name = _name.text.trim();

    if (phone.isEmpty) {
      setState(() => _localError = 'Enter a phone number (digits only).');
      return;
    }
    if (password.length < 8 || password.length > 128) {
      setState(() => _localError = 'Password must be 8–128 characters.');
      return;
    }

    setState(() => _localError = null);
    final nav = Navigator.of(context);
    final auth = context.read<AuthProvider>();
    final ok = await auth.signup(
      phoneNumber: phone,
      password: password,
      name: name.isEmpty ? null : name,
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _localError = auth.lastError ?? 'Sign up failed.');
      return;
    }
    if (nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Join Veegil',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your phone number is your account number.',
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Full name (optional)'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '08011112222',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _password,
                obscureText: _obscure,
                style: GoogleFonts.poppins(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Password (8–128 characters)',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                ),
              ),
              if (_localError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _localError!,
                  style: GoogleFonts.poppins(fontSize: 13, color: AppColors.red),
                ),
              ],
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Sign Up',
                isLoading: auth.isBusy,
                onPressed: auth.isBusy ? null : _signUp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
