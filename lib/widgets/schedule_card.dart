import 'package:flutter/material.dart';
import '../models/schedule_model.dart';
import '../theme/app_theme.dart';

class ScheduleCard extends StatelessWidget {
  final FastBoatSchedule schedule;
  final bool isFeatured;
  final VoidCallback onBookPressed;
  final VoidCallback? onEditPressed;
  final VoidCallback? onDeletePressed;

  const ScheduleCard({
    super.key,
    required this.schedule,
    this.isFeatured = false,
    required this.onBookPressed,
    this.onEditPressed,
    this.onDeletePressed,
  });

  String _estimatedArrivalTime() {
    final parts = schedule.departureTime.split(':');
    final hour = int.tryParse(parts[0]) ?? 7;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final totalMins = hour * 60 + minute + 45;
    final arrH = (totalMins ~/ 60) % 24;
    final arrM = totalMins % 60;
    return '${arrH.toString().padLeft(2, '0')}:${arrM.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isDarkSurface =
        isFeatured || Theme.of(context).brightness == Brightness.dark;
    final bool isFull = schedule.remainingSeats <= 0;
    final bool isLow =
        schedule.remainingSeats > 0 && schedule.remainingSeats <= 5;

    final Color bgColor = isFeatured
        ? AppColors.obsidian
        : (Theme.of(context).brightness == Brightness.dark
            ? AppColors.obsidianSoft
            : Colors.white);
    final Color fgColor = isDarkSurface ? Colors.white : AppColors.obsidian;
    final Color mutedColor =
        isDarkSurface ? const Color(0xFF9FB3A7) : AppColors.textMuted;

    final Color seatColor = isFull
        ? AppColors.danger
        : isLow
            ? AppColors.warning
            : (isDarkSurface ? AppColors.mintAccent : AppColors.success);

    final double occupancyRatio = schedule.totalCapacity > 0
        ? (schedule.remainingSeats / schedule.totalCapacity).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isFeatured
              ? AppColors.obsidian
              : (isFull
                  ? colorScheme.error.withValues(alpha: 0.45)
                  : colorScheme.outlineVariant),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.obsidian.withValues(alpha: isFeatured ? 0.16 : 0.04),
            blurRadius: isFeatured ? 18 : 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Boat Badge + Name + Admin Menu
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDarkSurface
                        ? Colors.white.withValues(alpha: 0.12)
                        : AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.directions_boat_filled_rounded,
                        size: 13,
                        color: isDarkSurface
                            ? AppColors.mintAccent
                            : AppColors.obsidian,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isFeatured ? 'Tercepat' : 'Fast Boat',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDarkSurface
                              ? AppColors.mintAccent
                              : AppColors.obsidian,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    schedule.boatName,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: fgColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onEditPressed != null || onDeletePressed != null)
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      size: 20,
                      color: mutedColor,
                    ),
                    padding: EdgeInsets.zero,
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEditPressed?.call();
                      } else if (value == 'delete') {
                        onDeletePressed?.call();
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Ubah Jadwal'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: colorScheme.error,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Hapus Jadwal',
                              style: TextStyle(color: colorScheme.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Middle Row: Departure Time — Boat Dotted Line — Arrival Time
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.departureTime,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: fgColor,
                        letterSpacing: -0.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      schedule.origin,
                      style: TextStyle(
                        fontSize: 12,
                        color: mutedColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppColors.mintAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1.5,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                color: mutedColor.withValues(alpha: 0.35),
                              ),
                            ),
                            Icon(
                              Icons.directions_boat_rounded,
                              size: 16,
                              color: isDarkSurface
                                  ? AppColors.mintAccent
                                  : AppColors.obsidian,
                            ),
                            Expanded(
                              child: Container(
                                height: 1.5,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                color: mutedColor.withValues(alpha: 0.35),
                              ),
                            ),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isDarkSurface
                                    ? Colors.white
                                    : AppColors.obsidian,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '~45 mnt',
                          style: TextStyle(
                            fontSize: 10,
                            color: mutedColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _estimatedArrivalTime(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: fgColor,
                        letterSpacing: -0.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      schedule.destination,
                      style: TextStyle(
                        fontSize: 12,
                        color: mutedColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Bottom Row: Seat Availability + CTA Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDarkSurface
                    ? Colors.white.withValues(alpha: 0.1)
                    : AppColors.subtleFill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.event_seat_rounded,
                              size: 14,
                              color: seatColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isFull
                                  ? 'Kursi Habis'
                                  : '${schedule.remainingSeats}/${schedule.totalCapacity} Kursi Tersedia',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: seatColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: occupancyRatio,
                            minHeight: 4,
                            backgroundColor: isDarkSurface
                                ? Colors.white.withValues(alpha: 0.12)
                                : colorScheme.outlineVariant,
                            valueColor: AlwaysStoppedAnimation<Color>(seatColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  FilledButton(
                    onPressed: isFull ? null : onBookPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: isDarkSurface
                          ? AppColors.santoriniSky
                          : AppColors.santoriniDeep,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          mutedColor.withValues(alpha: 0.2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(isFull ? 'Penuh' : 'Pesan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
