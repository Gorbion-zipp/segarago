import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../providers/booking_provider.dart';
import '../services/google_auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/google_sign_in_dialogs.dart';

class AuthScreen extends StatefulWidget {
  final BookingProvider provider;

  const AuthScreen({super.key, required this.provider});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _identityController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  PassengerOrigin _selectedOrigin = PassengerOrigin.domestic;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _identityController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    final googleResult = await GoogleAuthService.signIn();
    if (!mounted) return;

    if (googleResult.isCancelled) return;

    String fullName;
    String email;
    if (googleResult.isSuccess && googleResult.email != null) {
      fullName = googleResult.fullName ?? googleResult.email!.split('@').first;
      email = googleResult.email!;
    } else if (googleResult.isUnavailable) {
      final account = await showGoogleAccountPickerDialog(
        context,
        subtitle: googleResult.message ??
            'Mode Demo (Offline-Safe) karena Google OAuth belum tersedia di platform ini.',
      );
      if (account == null || !mounted) return;
      fullName = account.fullName;
      email = account.email;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(googleResult.message ?? 'Login Google gagal.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    var result = await widget.provider.loginOrRegisterWithGoogle(
      fullName: fullName,
      googleEmail: email,
    );

    if (result.needsProfile && mounted) {
      final identity = await showCompleteIdentityDialog(
        context,
        fullName: fullName,
        email: email,
      );
      if (identity == null || !mounted) return;

      result = await widget.provider.loginOrRegisterWithGoogle(
        fullName: fullName,
        googleEmail: email,
        origin: identity.origin,
        identityNumber: identity.identityNumber,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor:
            result.isSuccess ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final AuthActionResult result;
    if (_isRegisterMode) {
      result = await widget.provider.register(
        fullName: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        origin: _selectedOrigin,
        identityNumber: _identityController.text,
      );
    } else {
      result = await widget.provider.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }

    if (!mounted) return;
    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFF00796B),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: AppTheme.heroCardGradient(brightness),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.2),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'assets/icon/app_icon.jpg',
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'SegaraGo',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Tiket Fast Boat Sanur ke Nusa Penida',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Verifikasi Akun & Identitas Penumpang (KTP / Paspor)',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment<bool>(
                                  value: false,
                                  label: Text('Masuk (Login)'),
                                  icon: Icon(Icons.login_rounded),
                                ),
                                ButtonSegment<bool>(
                                  value: true,
                                  label: Text('Daftar (Sign Up)'),
                                  icon: Icon(Icons.person_add_alt_1_rounded),
                                ),
                              ],
                              selected: {_isRegisterMode},
                              onSelectionChanged: (sel) {
                                setState(() {
                                  _isRegisterMode = sel.first;
                                  _formKey.currentState?.reset();
                                });
                              },
                            ),
                            const SizedBox(height: 18),
                            if (_isRegisterMode) ...[
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  labelText: 'Nama Lengkap Sesuai KTP/Paspor',
                                  prefixIcon: const Icon(Icons.person_outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                validator: (v) {
                                  if (_isRegisterMode &&
                                      (v == null || v.trim().isEmpty)) {
                                    return 'Nama lengkap wajib diisi';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Asal Penumpang (Kewarganegaraan)',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SegmentedButton<PassengerOrigin>(
                                segments: const [
                                  ButtonSegment(
                                    value: PassengerOrigin.domestic,
                                    label: Text('Domestik (KTP)'),
                                  ),
                                  ButtonSegment(
                                    value: PassengerOrigin.foreign,
                                    label: Text('Asing (Paspor)'),
                                  ),
                                ],
                                selected: {_selectedOrigin},
                                onSelectionChanged: (sel) {
                                  setState(() {
                                    _selectedOrigin = sel.first;
                                    _identityController.clear();
                                  });
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _identityController,
                                keyboardType:
                                    _selectedOrigin == PassengerOrigin.domestic
                                        ? TextInputType.number
                                        : TextInputType.text,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: InputDecoration(
                                  labelText:
                                      _selectedOrigin == PassengerOrigin.domestic
                                          ? 'NIK KTP (16 digit)'
                                          : 'Nomor Paspor (6–12 karakter)',
                                  hintText:
                                      _selectedOrigin == PassengerOrigin.domestic
                                          ? 'Contoh: 5171012345670001'
                                          : 'Contoh: US9876543',
                                  prefixIcon: const Icon(Icons.badge_outlined),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                validator: (v) {
                                  if (!_isRegisterMode) return null;
                                  final val = (v ?? '').trim().toUpperCase();
                                  if (_selectedOrigin ==
                                      PassengerOrigin.domestic) {
                                    if (!RegExp(r'^\d{16}$').hasMatch(val)) {
                                      return 'NIK wajib 16 digit angka';
                                    }
                                  } else {
                                    if (!RegExp(r'^[A-Z0-9]{6,12}$')
                                        .hasMatch(val)) {
                                      return 'No. Paspor 6–12 huruf/angka';
                                    }
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                prefixIcon: const Icon(Icons.email_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || !v.contains('@')) {
                                  return 'Masukkan email yang valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () {
                                    setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    );
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.length < 4) {
                                  return 'Password minimal 4 karakter';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: _submit,
                                child: Text(
                                  _isRegisterMode
                                      ? 'Daftar & Verifikasi'
                                      : 'Masuk',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                            if (!_isRegisterMode) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: _handleGoogleSignIn,
                                  icon: const GoogleLogoBadge(size: 20),
                                  label: const Text(
                                    'Lanjutkan dengan Google',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: colorScheme.onSurface,
                                    side: BorderSide(
                                      color: colorScheme.outline,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(height: 28),
                              Text(
                                'Masuk Cepat untuk Pengujian / Demo UAS:',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => widget.provider
                                          .loginWithDemo(
                                              PassengerOrigin.domestic),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: colorScheme.onSurface,
                                        side: BorderSide(
                                          color: colorScheme.outline,
                                        ),
                                      ),
                                      child: const Text(
                                        'Demo Domestik',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => widget.provider
                                          .loginWithDemo(
                                              PassengerOrigin.foreign),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor:
                                            brightness == Brightness.dark
                                                ? AppColors.mintAccent
                                                : AppColors.success,
                                        side: BorderSide(
                                          color: brightness == Brightness.dark
                                              ? AppColors.mintAccent
                                              : AppColors.success,
                                        ),
                                      ),
                                      child: const Text(
                                        'Demo Asing',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: () => widget.provider.loginAsAdmin(),
                                icon: const Icon(
                                  Icons.admin_panel_settings_outlined,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Masuk sebagai Admin (CRUD Jadwal & Tiket)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colorScheme.onSurface,
                                  side: BorderSide(
                                    color: colorScheme.outline,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Si Ngurah Made Yoga Pradnya Putra • NIM: 2401020060',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
