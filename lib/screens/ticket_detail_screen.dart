import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/booking_model.dart';
import '../providers/booking_provider.dart';
import '../services/booking_calculator.dart';
import '../theme/app_theme.dart';

class TicketDetailScreen extends StatelessWidget {
  final BookingProvider provider;
  final String bookingCode;

  const TicketDetailScreen({
    super.key,
    required this.provider,
    required this.bookingCode,
  });

  BookingModel? _findBooking() {
    for (final b in provider.bookings) {
      if (b.bookingCode == bookingCode) return b;
    }
    return null;
  }

  Future<void> _showEditBookingDialog(
    BuildContext context,
    BookingModel booking,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: booking.passengerName);
    DateTime selectedDate = booking.departureDate;
    int adults = booking.adultCount;
    int children = booking.childCount;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Ubah Pemesanan Tiket'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama Pemesan *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama pemesan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate:
                            selectedDate.isBefore(today) ? today : selectedDate,
                        firstDate: today,
                        lastDate: today.add(const Duration(days: 90)),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Keberangkatan',
                      ),
                      child: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Dewasa'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: adults > 0 && (adults + children) > 1
                                ? () => setDialogState(() => adults--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$adults', style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: () => setDialogState(() => adults++),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Anak (2–11 th)'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: children > 0 && (adults + children) > 1
                                ? () => setDialogState(() => children--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$children', style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: () => setDialogState(() => children++),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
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

    if (confirmed == true) {
      final res = await provider.updateBooking(
        bookingCode: booking.bookingCode,
        passengerName: nameController.text,
        departureDate: selectedDate,
        adultCount: adults,
        childCount: children,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.message),
            backgroundColor: res.isSuccess ? AppColors.success : AppColors.danger,
          ),
        );
      }
    }

    nameController.dispose();
  }

  Future<void> _confirmDeleteBooking(
    BuildContext context,
    BookingModel booking,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tiket'),
        content: Text(
          booking.status == TicketStatus.active
              ? 'Hapus tiket ${booking.bookingCode}? Kursi yang dipesan akan dikembalikan ke jadwal.'
              : 'Hapus riwayat tiket ${booking.bookingCode} secara permanen?',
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
      await provider.deleteBooking(booking.bookingCode);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tiket berhasil dihapus dari riwayat.'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _confirmCancel(BuildContext context, BookingModel booking) async {
    final now = DateTime.now();
    final refund = BookingCalculator.calculateRefund(
      totalPaid: booking.totalPrice,
      departureDateTime: booking.departureDateTime,
      cancelTime: now,
    );

    final String hoursText = refund.hoursBeforeDeparture < 0
        ? '0 jam (waktu keberangkatan telah lewat)'
        : '${refund.hoursBeforeDeparture.toStringAsFixed(1)} jam';

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: AppColors.danger),
            SizedBox(width: 8),
            Expanded(child: Text('Konfirmasi Pembatalan')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Anda yakin ingin membatalkan tiket ${booking.bookingCode}?',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selisih waktu: $hoursText sebelum berangkat'),
                  const SizedBox(height: 4),
                  Text(
                    'Persentase Refund: ${refund.refundPercentage}%',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nominal Refund: ${BookingCalculator.formatRupiah(refund.refundAmount)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Kursi yang dipesan akan dikembalikan ke kuota jadwal secara otomatis.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Ya, Batalkan Tiket'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final updated = await provider.cancelBooking(booking.bookingCode);
      if (!context.mounted) return;
      if (updated != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tiket dibatalkan. Refund ${updated.refundPercentage}% (${BookingCalculator.formatRupiah(updated.refundAmount)}).',
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final booking = _findBooking();
        if (booking == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail E-Ticket')),
            body: const Center(child: Text('Tiket tidak ditemukan.')),
          );
        }

        final bool isActive = booking.status == TicketStatus.active;
        final bool isAdmin = provider.isAdmin;
        final String formattedDate =
            DateFormat('dd MMM yyyy').format(booking.departureDate);

        return Scaffold(
          backgroundColor: AppColors.obsidian,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                // Top Bar (Dribbble Center Phone Style)
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_left_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'E-Ticket Fast Boat',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (isAdmin)
                      InkWell(
                        onTap: () => _confirmDeleteBooking(context, booking),
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 42),
                  ],
                ),
                const SizedBox(height: 20),

                // Route Header on Dark Obsidian
                Text(
                  '$formattedDate • ${booking.departureTime} WITA',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        booking.departureRoute.replaceAll(' -> ', ' - '),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.mintAccent
                            : AppColors.danger,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        booking.status.label,
                        style: TextStyle(
                          color: isActive ? AppColors.obsidian : Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // White Perforated Boarding Pass Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Penumpang',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              booking.passengerName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.obsidian,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${booking.passengerOrigin == PassengerOrigin.domestic ? "NIK (KTP)" : "No. Paspor"}: ${booking.identityNumber}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Timeline Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${booking.departureTime} WITA',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Text(
                                  '~45 mnt',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.obsidian,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  booking.tripType.label,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.directions_boat_filled_rounded,
                                  size: 16,
                                  color: AppColors.obsidian,
                                ),
                                Expanded(
                                  child: Container(
                                    height: 1.5,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    color: AppColors.borderSubtle,
                                  ),
                                ),
                                Text(
                                  booking.departureBoatName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.obsidian,
                                  ),
                                ),
                              ],
                            ),
                            if (booking.tripType == TripType.roundTrip &&
                                booking.returnRoute != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Kepulangan: ${booking.returnRoute} • ${booking.returnBoatName ?? ''} (${booking.returnTime ?? ''} WITA)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.obsidian,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),

                            // Booking Reference
                            const Text(
                              'Kode Booking',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              booking.bookingCode,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.obsidian,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 3-Column Summary (like Train Car | Train | Seat)
                            Row(
                              children: [
                                Expanded(
                                  child: _TicketMetric(
                                    label: 'Penumpang',
                                    value:
                                        '${booking.adultCount}D ${booking.childCount}A',
                                  ),
                                ),
                                Expanded(
                                  child: _TicketMetric(
                                    label: 'Tipe',
                                    value: booking.passengerOrigin.label,
                                  ),
                                ),
                                Expanded(
                                  child: _TicketMetric(
                                    label: 'Total Harga',
                                    value: BookingCalculator.formatRupiah(
                                      booking.totalPrice,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!isActive) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Tiket Telah Dibatalkan',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Refund (${booking.refundPercentage}%): ${BookingCalculator.formatRupiah(booking.refundAmount)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                    if (booking.cancelledAt != null)
                                      Text(
                                        'Dibatalkan: ${DateFormat('dd MMM yyyy HH:mm').format(booking.cancelledAt!)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.red.shade600,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Perforated tear line with dark obsidian notches
                      _buildTicketTearLine(context, notchColor: AppColors.obsidian),

                      // QR Code Section
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
                        child: Column(
                          children: [
                            QrImageView(
                              data: booking.bookingCode,
                              version: QrVersions.auto,
                              size: 155,
                              backgroundColor: Colors.white,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tunjukkan QR Code & KTP/Paspor asli saat check-in',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (isActive) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (isAdmin) ...[
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: FilledButton.icon(
                              onPressed: () =>
                                  _showEditBookingDialog(context, booking),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Ubah'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmCancel(context, booking),
                            icon: const Icon(Icons.cancel_outlined),
                            label: const Text(
                              'Batalkan Tiket',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade300,
                              side: BorderSide(color: Colors.red.shade400),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTicketTearLine(BuildContext context, {Color? notchColor}) {
    final colorScheme = Theme.of(context).colorScheme;
    final bg = notchColor ?? colorScheme.surface;
    return SizedBox(
      height: 28,
      child: Row(
        children: [
          Container(
            width: 14,
            height: 28,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(14),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dashCount = (constraints.constrainWidth() / 10).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    dashCount,
                    (_) => SizedBox(
                      width: 5,
                      height: 1.5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: 14,
            height: 28,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketMetric extends StatelessWidget {
  final String label;
  final String value;

  const _TicketMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.obsidian,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
