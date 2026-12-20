import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../providers/theme_provider.dart';
import '../services/google_auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/google_sign_in_dialogs.dart';

class SettingsScreen extends StatelessWidget {
  final BookingProvider bookingProvider;

  const SettingsScreen({
    super.key,
    required this.bookingProvider,
  });

  Future<void> _confirmResetDemo(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Data Demo'),
        content: const Text(
          'Kembalikan semua kapasitas kursi jadwal kapal ke awal dan hapus riwayat tiket demo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await bookingProvider.resetDemoData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data demo berhasil direset ke kondisi awal.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleLinkGoogle(BuildContext context) async {
    final googleResult = await GoogleAuthService.signIn();
    if (!context.mounted) return;

    if (googleResult.isCancelled) return;

    String email;
    if (googleResult.isSuccess && googleResult.email != null) {
      email = googleResult.email!;
    } else if (googleResult.isUnavailable) {
      final account = await showGoogleAccountPickerDialog(
        context,
        title: 'Tautkan Akun Google',
        subtitle: googleResult.message ??
            'Pilih akun Google untuk ditautkan agar login berikutnya cukup 1 klik.',
      );
      if (account == null || !context.mounted) return;
      email = account.email;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(googleResult.message ?? 'Gagal menautkan akun Google.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final result = await bookingProvider.linkGoogleAccount(email);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor:
            result.isSuccess ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _handleUnlinkGoogle(BuildContext context) async {
    final result = await bookingProvider.unlinkGoogleAccount();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor:
            result.isSuccess ? AppColors.success : AppColors.danger,
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar Akun'),
        content: const Text('Yakin ingin keluar dari akun saat ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await bookingProvider.logout();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: bookingProvider,
      builder: (context, _) {
        final user = bookingProvider.currentUser;
        final isAdmin = bookingProvider.isAdmin;

        return Scaffold(
          appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null) ...[
            Text('Akun', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: colorScheme.primaryContainer,
                          child: Icon(
                            isAdmin
                                ? Icons.admin_panel_settings_rounded
                                : Icons.person_rounded,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${user.role.label} • ${user.origin.label} (${user.identityNumber})',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                user.email,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const GoogleLogoBadge(size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Akun Google',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                user.isGoogleLinked
                                    ? 'Terhubung: ${user.googleEmail ?? user.email}'
                                    : 'Belum ditautkan',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: user.isGoogleLinked
                                      ? AppColors.success
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: user.isGoogleLinked
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (user.isGoogleLinked)
                          TextButton(
                            onPressed: () => _handleUnlinkGoogle(context),
                            child: Text(
                              'Lepas',
                              style: TextStyle(color: colorScheme.error),
                            ),
                          )
                        else
                          TextButton(
                            onPressed: () => _handleLinkGoogle(context),
                            child: const Text('Tautkan'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmLogout(context),
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Keluar Akun'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colorScheme.error,
                          side: BorderSide(color: colorScheme.error.withValues(alpha: 0.45)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          Text('Tampilan Tema', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: RadioGroup<ThemeMode>(
              groupValue: themeProvider.themeMode,
              onChanged: (mode) {
                if (mode != null) {
                  themeProvider.setThemeMode(mode).catchError((Object error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(error.toString())));
                  });
                }
              },
              child: const Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    secondary: Icon(Icons.brightness_auto_outlined),
                    title: Text('Ikuti Sistem'),
                    subtitle: Text('Otomatis mengikuti tema perangkat'),
                  ),
                  Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    secondary: Icon(Icons.light_mode_outlined),
                    title: Text('Mode Terang'),
                  ),
                  Divider(height: 1),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    secondary: Icon(Icons.dark_mode_outlined),
                    title: Text('Mode Gelap'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text('Aturan Harga Tiket', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: const Column(
              children: [
                ListTile(
                  title: Text('Dewasa Domestik'),
                  trailing: Text(
                    'Rp200.000',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Dewasa Asing'),
                  trailing: Text(
                    'Rp300.000',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Anak (2–11 tahun)'),
                  trailing: Text(
                    '50% Tarif Dewasa',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Diskon Pulang Pergi'),
                  trailing: Text(
                    '10% dari Total',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('Aturan Refund Pembatalan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: const Column(
              children: [
                ListTile(
                  title: Text('>= 24 jam sebelum berangkat'),
                  trailing: Text(
                    '75%',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('6 jam – < 24 jam sebelum berangkat'),
                  trailing: Text(
                    '50%',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('< 6 jam sebelum berangkat'),
                  trailing: Text(
                    '0%',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text('Data & Tentang Aplikasi', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: const Text('Reset Data Demo'),
                  subtitle: const Text('Kembalikan sisa kursi ke awal & hapus tiket'),
                  onTap: () => _confirmResetDemo(context),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.school_outlined),
                  title: Text('Si Ngurah Made Yoga Pradnya Putra'),
                  subtitle: Text('NIM: 2401020060 • Pemrograman Mobile UAS'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
        );
      },
    );
  }
}
