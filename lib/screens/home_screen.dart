import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/schedule_model.dart';
import '../providers/booking_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/schedule_card.dart';
import '../widgets/state_views.dart';
import 'booking_form_screen.dart';
import 'my_tickets_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final BookingProvider provider;

  const HomeScreen({super.key, required this.provider});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _selectedRouteFilter = 'Semua';
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day + 1);
  }

  Future<void> _confirmResetDemo() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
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
      await widget.provider.resetDemoData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data demo berhasil direset ke kondisi awal.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _showScheduleFormDialog({FastBoatSchedule? existing}) async {
    final formKey = GlobalKey<FormState>();
    final boatController =
        TextEditingController(text: existing?.boatName ?? '');
    final timeController =
        TextEditingController(text: existing?.departureTime ?? '08:00');
    final capacityController = TextEditingController(
      text: existing != null ? '${existing.totalCapacity}' : '25',
    );
    String route = existing?.routeLabel ?? 'Sanur -> Nusa Penida';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            existing == null ? 'Tambah Jadwal Kapal' : 'Ubah Jadwal Kapal',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: boatController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Kapal *',
                      hintText: 'Contoh: Maruti Express',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama kapal wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: route,
                    decoration: const InputDecoration(labelText: 'Rute'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Sanur -> Nusa Penida',
                        child: Text('Sanur -> Nusa Penida'),
                      ),
                      DropdownMenuItem(
                        value: 'Nusa Penida -> Sanur',
                        child: Text('Nusa Penida -> Sanur'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setDialogState(() => route = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: timeController,
                    decoration: const InputDecoration(
                      labelText: 'Jam Berangkat (HH:mm) *',
                      hintText: 'Contoh: 09:30',
                    ),
                    validator: (v) {
                      if (v == null ||
                          !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$')
                              .hasMatch(v.trim())) {
                        return 'Format jam harus HH:mm (contoh 09:30)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: capacityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Kapasitas Kursi *',
                      hintText: 'Contoh: 25',
                    ),
                    validator: (v) {
                      final cap = int.tryParse(v?.trim() ?? '');
                      if (cap == null || cap < 1 || cap > 200) {
                        return 'Kapasitas harus 1–200 kursi';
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
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final parts = route.split(' -> ');
      final origin = parts[0];
      final destination = parts[1];
      final cap = int.parse(capacityController.text.trim());

      if (existing == null) {
        await widget.provider.addSchedule(
          boatName: boatController.text,
          origin: origin,
          destination: destination,
          departureTime: timeController.text,
          totalCapacity: cap,
        );
      } else {
        final usedSeats = existing.totalCapacity - existing.remainingSeats;
        final newRemaining = (cap - usedSeats).clamp(0, cap);
        await widget.provider.updateSchedule(
          existing.copyWith(
            boatName: boatController.text.trim(),
            origin: origin,
            destination: destination,
            departureTime: timeController.text.trim(),
            totalCapacity: cap,
            remainingSeats: newRemaining,
          ),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              existing == null
                  ? 'Jadwal kapal baru berhasil ditambahkan.'
                  : 'Jadwal kapal berhasil diperbarui.',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }

    boatController.dispose();
    timeController.dispose();
    capacityController.dispose();
  }

  Future<void> _confirmDeleteSchedule(FastBoatSchedule schedule) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jadwal Kapal'),
        content: Text(
          'Yakin ingin menghapus jadwal ${schedule.boatName} (${schedule.departureTime})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.provider.deleteSchedule(schedule.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jadwal kapal dihapus.'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              Icons.directions_boat_filled,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Tentang Aplikasi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SegaraGo — Tiket Fast Boat Sanur ke Nusa Penida',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Aplikasi pemesanan tiket kapal cepat dengan kuota kursi terbatas.',
              style: TextStyle(fontSize: 13),
            ),
            const Divider(height: 24),
            const Text(
              'Identitas Mahasiswa',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Si Ngurah Made Yoga Pradnya Putra',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 2),
            Text(
              'NIM: 2401020060',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _swapRoute() {
    setState(() {
      if (_selectedRouteFilter == 'Sanur -> Nusa Penida') {
        _selectedRouteFilter = 'Nusa Penida -> Sanur';
      } else {
        _selectedRouteFilter = 'Sanur -> Nusa Penida';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final activeCount = widget.provider.activeTicketsCount;
        final isAdmin = widget.provider.isAdmin;

        return Scaffold(
          body: SafeArea(
            child: widget.provider.isLoading
                ? const LoadingStateView()
                : _currentIndex == 0
                    ? _buildScheduleTab()
                    : Column(
                        children: [
                          _buildTopBar(isAdmin, titleOverride: isAdmin ? 'Semua Tiket (Admin)' : 'Tiket Saya'),
                          Expanded(
                            child: MyTicketsScreen(
                              provider: widget.provider,
                              onBookNowPressed: () {
                                setState(() => _currentIndex = 0);
                              },
                            ),
                          ),
                        ],
                      ),
          ),
          floatingActionButton: (_currentIndex == 0 && isAdmin)
              ? FloatingActionButton.extended(
                  onPressed: () => _showScheduleFormDialog(),
                  backgroundColor: AppColors.obsidian,
                  foregroundColor: AppColors.mintAccent,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah Jadwal'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentIndex = index),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.directions_boat_outlined),
                selectedIcon: const Icon(Icons.directions_boat_rounded),
                label: isAdmin ? 'Kelola Jadwal' : 'Jadwal Kapal',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: activeCount > 0,
                  label: Text('$activeCount'),
                  child: const Icon(Icons.confirmation_number_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: activeCount > 0,
                  label: Text('$activeCount'),
                  child: const Icon(Icons.confirmation_number_rounded),
                ),
                label: isAdmin ? 'Semua Tiket' : 'Tiket Saya',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(bool isAdmin, {String? titleOverride}) {
    final user = widget.provider.currentUser;
    final colorScheme = Theme.of(context).colorScheme;
    final String initials = (user?.fullName.isNotEmpty ?? false)
        ? user!.fullName.trim().split(' ').take(2).map((e) => e[0]).join()
        : 'FB';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: isAdmin ? AppColors.obsidian : AppColors.mintSoft,
            child: Text(
              initials.toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: isAdmin ? AppColors.mintAccent : AppColors.obsidian,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleOverride ??
                      (isAdmin ? 'Mode Admin Aktif' : 'Selamat datang,'),
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  user?.fullName ?? 'Si Ngurah Made Yoga Pradnya Putra',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          _CircleIconBtn(
            icon: Icons.info_outline_rounded,
            tooltip: 'Tentang Mahasiswa',
            onTap: _showAboutDialog,
          ),
          const SizedBox(width: 6),
          _CircleIconBtn(
            icon: Icons.restart_alt_rounded,
            tooltip: 'Reset Data Demo',
            onTap: _confirmResetDemo,
          ),
          const SizedBox(width: 6),
          _CircleIconBtn(
            icon: Icons.settings_outlined,
            tooltip: 'Pengaturan',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      SettingsScreen(bookingProvider: widget.provider),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTab() {
    final isAdmin = widget.provider.isAdmin;
    final allSchedules = widget.provider.schedules;
    final filtered = _selectedRouteFilter == 'Semua'
        ? allSchedules
        : allSchedules
            .where((s) => s.routeLabel == _selectedRouteFilter)
            .toList();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOptions = List.generate(
      5,
      (i) => today.add(Duration(days: i)),
    );

    final bool isReturnRoute = _selectedRouteFilter == 'Nusa Penida -> Sanur';

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        _buildTopBar(isAdmin),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAdmin ? 'Kelola Jadwal' : 'Jadwal Kapal Cepat',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'SegaraGo • Tiket Fast Boat Sanur ke Nusa Penida',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),

              // Pill Filter Tabs (like One Way / Round Trip / Archive)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterPill('Semua'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Sanur -> Nusa Penida'),
                    const SizedBox(width: 8),
                    _buildFilterPill('Nusa Penida -> Sanur'),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Route Card with Swap Button (Dribbble Style)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.mintAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 1.5,
                            height: 24,
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            color: AppColors.borderSubtle,
                          ),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dari Pelabuhan',
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                            Text(
                              isReturnRoute ? 'Nusa Penida' : 'Sanur, Bali',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const Divider(height: 16),
                            Text(
                              'Tujuan Pelabuhan',
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                            Text(
                              isReturnRoute ? 'Sanur, Bali' : 'Nusa Penida',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: _swapRoute,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? AppColors.darkCard
                                : AppColors.subtleFill,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant,
                            ),
                          ),
                          child: Icon(
                            Icons.swap_vert_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Horizontal Date Strip (Dribbble Style)
              SizedBox(
                height: 66,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: dateOptions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final date = dateOptions[index];
                    final isSelected = date.year == _selectedDate.year &&
                        date.month == _selectedDate.month &&
                        date.day == _selectedDate.day;
                    return InkWell(
                      onTap: () => setState(() => _selectedDate = date),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 64,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.obsidian
                              : Theme.of(context).cardTheme.color ??
                                  Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.obsidian
                                : Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('dd').format(date),
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              DateFormat('MMM').format(date),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? AppColors.mintAccent
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Keberangkatan Tersedia',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${filtered.length} Jadwal',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: EmptyStateView(
                    icon: Icons.directions_boat_outlined,
                    title: 'Belum Ada Jadwal Kapal',
                    description:
                        'Tambahkan jadwal baru atau reset data demo untuk melihat daftar keberangkatan.',
                  ),
                )
              else
                ...filtered.asMap().entries.map((entry) {
                  final index = entry.key;
                  final schedule = entry.value;
                  return ScheduleCard(
                    schedule: schedule,
                    isFeatured: index == 0,
                    onEditPressed: isAdmin
                        ? () => _showScheduleFormDialog(existing: schedule)
                        : null,
                    onDeletePressed: isAdmin
                        ? () => _confirmDeleteSchedule(schedule)
                        : null,
                    onBookPressed: () async {
                      final booked = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => BookingFormScreen(
                            provider: widget.provider,
                            initialSchedule: schedule,
                            initialDate: _selectedDate,
                          ),
                        ),
                      );
                      if (booked == true && mounted) {
                        setState(() => _currentIndex = 1);
                      }
                    },
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterPill(String label) {
    final bool selected = _selectedRouteFilter == label;
    return InkWell(
      onTap: () => setState(() => _selectedRouteFilter = label),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.obsidian
              : Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? AppColors.obsidian
                : Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color ?? Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Icon(icon, size: 18),
        ),
      ),
    );
  }
}
