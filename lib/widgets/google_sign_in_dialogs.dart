import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../theme/app_theme.dart';

class GoogleAccountSelection {
  final String fullName;
  final String email;

  const GoogleAccountSelection({
    required this.fullName,
    required this.email,
  });
}

class CompleteIdentityResult {
  final PassengerOrigin origin;
  final String identityNumber;

  const CompleteIdentityResult({
    required this.origin,
    required this.identityNumber,
  });
}

class GoogleLogoBadge extends StatelessWidget {
  final double size;

  const GoogleLogoBadge({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      alignment: Alignment.center,
      child: Text(
        'G',
        style: TextStyle(
          fontSize: size * 0.68,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF4285F4),
          height: 1,
        ),
      ),
    );
  }
}

Future<GoogleAccountSelection?> showGoogleAccountPickerDialog(
  BuildContext context, {
  String title = 'Pilih Akun Google',
  String subtitle =
      'Mode Demo (Offline-Safe) • Siap dihubungkan ke Firebase / Google OAuth asli.',
}) async {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  bool useCustom = false;

  const presets = [
    GoogleAccountSelection(
      fullName: 'Yoga Pradnya',
      email: 'yoga.pradnya@gmail.com',
    ),
    GoogleAccountSelection(
      fullName: 'Elena Vance',
      email: 'elena.vance@gmail.com',
    ),
  ];

  final result = await showDialog<GoogleAccountSelection>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const GoogleLogoBadge(size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              ...presets.map(
                (account) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => Navigator.of(ctx).pop(account),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(ctx).colorScheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                Theme.of(ctx).colorScheme.primaryContainer,
                            child: Text(
                              account.fullName[0],
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Theme.of(ctx)
                                    .colorScheme
                                    .onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  account.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  account.email,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(ctx)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(height: 20),
              if (!useCustom)
                TextButton.icon(
                  onPressed: () => setState(() => useCustom = true),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Gunakan email Google lain'),
                )
              else
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                          hintText: 'Contoh: Made Santosa',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Google',
                          hintText: 'nama@gmail.com',
                        ),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Masukkan email yang valid'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              Navigator.of(ctx).pop(
                                GoogleAccountSelection(
                                  fullName: nameController.text.trim(),
                                  email: emailController.text.trim(),
                                ),
                              );
                            }
                          },
                          child: const Text('Lanjutkan'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
        ],
      ),
    ),
  );

  nameController.dispose();
  emailController.dispose();
  return result;
}

Future<CompleteIdentityResult?> showCompleteIdentityDialog(
  BuildContext context, {
  required String fullName,
  required String email,
}) async {
  final formKey = GlobalKey<FormState>();
  final idController = TextEditingController();
  PassengerOrigin origin = PassengerOrigin.domestic;

  final result = await showDialog<CompleteIdentityResult>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Lengkapi Identitas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Halo $fullName ($email). Karena ini pertama kali masuk dengan Google, silakan lengkapi identitas untuk verifikasi tarif.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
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
                  selected: {origin},
                  onSelectionChanged: (sel) {
                    setState(() {
                      origin = sel.first;
                      idController.clear();
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: idController,
                  keyboardType: origin == PassengerOrigin.domestic
                      ? TextInputType.number
                      : TextInputType.text,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: origin == PassengerOrigin.domestic
                        ? 'NIK KTP (16 digit)'
                        : 'Nomor Paspor (6–12 karakter)',
                    hintText: origin == PassengerOrigin.domestic
                        ? 'Contoh: 5171012345670001'
                        : 'Contoh: US9876543',
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                  validator: (v) {
                    final val = (v ?? '').trim().toUpperCase();
                    if (origin == PassengerOrigin.domestic) {
                      if (!RegExp(r'^\d{16}$').hasMatch(val)) {
                        return 'NIK wajib 16 digit angka';
                      }
                    } else {
                      if (!RegExp(r'^[A-Z0-9]{6,12}$').hasMatch(val)) {
                        return 'No. Paspor 6–12 huruf/angka';
                      }
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(
                  CompleteIdentityResult(
                    origin: origin,
                    identityNumber: idController.text.trim().toUpperCase(),
                  ),
                );
              }
            },
            child: const Text('Simpan & Masuk'),
          ),
        ],
      ),
    ),
  );

  idController.dispose();
  return result;
}
