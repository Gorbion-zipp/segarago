import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../providers/booking_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/ticket_card.dart';
import 'ticket_detail_screen.dart';

class MyTicketsScreen extends StatelessWidget {
  final BookingProvider provider;
  final VoidCallback onBookNowPressed;

  const MyTicketsScreen({
    super.key,
    required this.provider,
    required this.onBookNowPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bookings = provider.bookings;
    final colorScheme = Theme.of(context).colorScheme;

    if (bookings.isEmpty) {
      return EmptyStateView(
        icon: Icons.confirmation_number_outlined,
        title: 'Belum Ada Tiket',
        description:
            'Pesan tiket fast boat dari halaman Jadwal Kapal untuk melihat e-ticket dan kode QR Anda di sini.',
        actionLabel: 'Lihat Jadwal Kapal',
        onAction: onBookNowPressed,
      );
    }

    final activeCount =
        bookings.where((b) => b.status == TicketStatus.active).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Riwayat: ${bookings.length} tiket',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Aktif: $activeCount',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...bookings.map(
          (booking) => TicketCard(
            booking: booking,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TicketDetailScreen(
                    provider: provider,
                    bookingCode: booking.bookingCode,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
