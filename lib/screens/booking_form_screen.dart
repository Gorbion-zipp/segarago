import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/booking_model.dart';
import '../models/schedule_model.dart';
import '../providers/booking_provider.dart';
import '../services/booking_calculator.dart';
import '../theme/app_theme.dart';
import 'ticket_detail_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final BookingProvider provider;
  final FastBoatSchedule initialSchedule;
  final DateTime? initialDate;

  const BookingFormScreen({
    super.key,
    required this.provider,
    required this.initialSchedule,
    this.initialDate,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _identityController = TextEditingController();

  late DateTime _departureDate;
  late FastBoatSchedule _selectedDeparture;
  FastBoatSchedule? _selectedReturn;
  TripType _tripType = TripType.oneWay;
  PassengerOrigin _passengerOrigin = PassengerOrigin.domestic;
  int _adultCount = 1;
  int _childCount = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _departureDate = widget.initialDate ?? DateTime(now.year, now.month, now.day + 1);
    _selectedDeparture = widget.provider.findScheduleById(
          widget.initialSchedule.id,
        ) ??
        widget.initialSchedule;

    final user = widget.provider.currentUser;
    if (user != null) {
      _nameController.text = user.fullName;
      _identityController.text = user.identityNumber;
      _passengerOrigin = user.origin;
    }

    _syncDefaultReturnSchedule();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _identityController.dispose();
    super.dispose();
  }

  void _syncDefaultReturnSchedule() {
    final returnOptions = widget.provider.returnSchedulesFor(_selectedDeparture);
    if (returnOptions.isEmpty) {
      _selectedReturn = null;
      return;
    }
    if (_selectedReturn == null ||
        !returnOptions.any((s) => s.id == _selectedReturn!.id)) {
      _selectedReturn = returnOptions.first;
    } else {
      _selectedReturn =
          widget.provider.findScheduleById(_selectedReturn!.id) ??
              returnOptions.first;
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _departureDate.isBefore(today) ? today : _departureDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _departureDate = picked);
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    final int totalPassengers = _adultCount + _childCount;
    if (totalPassengers < 1) {
      _showWarningDialog('Jumlah penumpang minimal 1 orang.');
      return;
    }

    final result = await widget.provider.createBooking(
      passengerName: _nameController.text,
      identityNumber: _identityController.text.trim(),
      departureDate: _departureDate,
      departureSchedule: _selectedDeparture,
      returnSchedule: _tripType == TripType.roundTrip ? _selectedReturn : null,
      tripType: _tripType,
      passengerOrigin: _passengerOrigin,
      adultCount: _adultCount,
      childCount: _childCount,
    );

    if (!mounted) return;

    if (!result.isSuccess || result.booking == null) {
      _showWarningDialog(result.message);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: const Color(0xFF00796B),
      ),
    );

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TicketDetailScreen(
          provider: widget.provider,
          bookingCode: result.booking!.bookingCode,
        ),
      ),
    );
  }

  void _showWarningDialog(String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Pemesanan Ditolak'),
          ],
        ),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0277BD),
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allSchedules = widget.provider.schedules;
    final returnOptions = widget.provider.returnSchedulesFor(_selectedDeparture);
    final breakdown = BookingCalculator.calculatePrice(
      origin: _passengerOrigin,
      adultCount: _adultCount,
      childCount: _childCount,
      tripType: _tripType,
    );

    final int totalSeatsNeeded = _adultCount + _childCount;
    final bool departureInsufficient =
        _selectedDeparture.remainingSeats < totalSeatsNeeded;
    final bool returnInsufficient = _tripType == TripType.roundTrip &&
        (_selectedReturn == null ||
            _selectedReturn!.remainingSeats < totalSeatsNeeded);

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Pemesanan Tiket'),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      BookingCalculator.formatRupiah(breakdown.finalTotal),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      '$totalSeatsNeeded Tiket (${_tripType.label})',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: _submitBooking,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.santoriniDeep,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Pesan Tiket',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionCard(
              title: 'Data Pemesan & Tanggal',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nama Pemesan *',
                      hintText: 'Masukkan nama lengkap pemesan',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama pemesan wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Tanggal Keberangkatan',
                        prefixIcon: const Icon(Icons.calendar_month_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('EEEE, dd MMM yyyy')
                                .format(_departureDate),
                            style: const TextStyle(fontSize: 14),
                          ),
                          const Text(
                            'Ubah',
                            style: TextStyle(
                              color: Color(0xFF0277BD),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'Jadwal & Jenis Perjalanan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDeparture.id,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Jadwal Keberangkatan',
                      prefixIcon:
                          const Icon(Icons.directions_boat_filled_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: allSchedules.map((s) {
                      return DropdownMenuItem<String>(
                        value: s.id,
                        child: Text(
                          '${s.departureTime} • ${s.routeLabel} (${s.boatName}) [Sisa: ${s.remainingSeats}]',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      );
                    }).toList(),
                    onChanged: (id) {
                      if (id == null) return;
                      final found = widget.provider.findScheduleById(id);
                      if (found != null) {
                        setState(() {
                          _selectedDeparture = found;
                          _syncDefaultReturnSchedule();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jenis Perjalanan',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<TripType>(
                    segments: TripType.values
                        .map(
                          (type) => ButtonSegment<TripType>(
                            value: type,
                            label: Text(
                              type == TripType.roundTrip
                                  ? '${type.label} (-10%)'
                                  : type.label,
                            ),
                          ),
                        )
                        .toList(),
                    selected: {_tripType},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _tripType = selection.first;
                        _syncDefaultReturnSchedule();
                      });
                    },
                  ),
                  if (_tripType == TripType.roundTrip) ...[
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedReturn?.id,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Jadwal Kepulangan',
                        prefixIcon: const Icon(Icons.u_turn_left_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: returnOptions.map((s) {
                        return DropdownMenuItem<String>(
                          value: s.id,
                          child: Text(
                            '${s.departureTime} • ${s.routeLabel} (${s.boatName}) [Sisa: ${s.remainingSeats}]',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        final found = widget.provider.findScheduleById(id);
                        if (found != null) {
                          setState(() => _selectedReturn = found);
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'Penumpang',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Asal Penumpang (Terverifikasi dari Akun)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0277BD).withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF0277BD).withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: Color(0xFF00796B),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _passengerOrigin == PassengerOrigin.domestic
                                    ? 'Domestik — Rp200.000 / dewasa'
                                    : 'Asing — Rp300.000 / dewasa',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF0D2B45),
                                ),
                              ),
                              Text(
                                '${_passengerOrigin == PassengerOrigin.domestic ? "NIK (KTP)" : "No. Paspor"}: ${_identityController.text}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildCounterRow(
                    title: 'Dewasa',
                    subtitle:
                        BookingCalculator.formatRupiah(breakdown.adultUnitPrice),
                    count: _adultCount,
                    onDecrement: _adultCount > 0 && (_adultCount + _childCount) > 1
                        ? () => setState(() => _adultCount--)
                        : null,
                    onIncrement: () => setState(() => _adultCount++),
                  ),
                  const Divider(height: 16),
                  _buildCounterRow(
                    title: 'Anak (2–11 tahun)',
                    subtitle:
                        '${BookingCalculator.formatRupiah(breakdown.childUnitPrice)} (50%)',
                    count: _childCount,
                    onDecrement: _childCount > 0 && (_adultCount + _childCount) > 1
                        ? () => setState(() => _childCount--)
                        : null,
                    onIncrement: () => setState(() => _childCount++),
                  ),
                ],
              ),
            ),
            if (departureInsufficient || returnInsufficient) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: Colors.red.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        departureInsufficient
                            ? 'Sisa kursi berangkat (${_selectedDeparture.remainingSeats}) tidak mencukupi untuk $totalSeatsNeeded penumpang!'
                            : 'Sisa kursi kepulangan (${_selectedReturn?.remainingSeats ?? 0}) tidak mencukupi untuk $totalSeatsNeeded penumpang!',
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'Rincian Harga Real-Time',
              child: Column(
                children: [
                  _buildPriceRow(
                    'Dewasa ($_adultCount x ${BookingCalculator.formatRupiah(breakdown.adultUnitPrice)})',
                    BookingCalculator.formatRupiah(breakdown.adultSubtotal),
                  ),
                  const SizedBox(height: 6),
                  _buildPriceRow(
                    'Anak ($_childCount x ${BookingCalculator.formatRupiah(breakdown.childUnitPrice)})',
                    BookingCalculator.formatRupiah(breakdown.childSubtotal),
                  ),
                  if (_tripType == TripType.roundTrip) ...[
                    const SizedBox(height: 6),
                    _buildPriceRow(
                      'Subtotal Sekali Jalan',
                      BookingCalculator.formatRupiah(breakdown.oneWayTotal),
                    ),
                    const SizedBox(height: 6),
                    _buildPriceRow(
                      'Pulang Pergi (x2)',
                      BookingCalculator.formatRupiah(
                        breakdown.roundTripGrossTotal,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildPriceRow(
                      'Diskon Pulang Pergi (10%)',
                      '- ${BookingCalculator.formatRupiah(breakdown.discountAmount)}',
                      valueColor: const Color(0xFF00796B),
                    ),
                  ],
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Bayar',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF0D2B45),
                        ),
                      ),
                      Text(
                        BookingCalculator.formatRupiah(breakdown.finalTotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF0277BD),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildCounterRow({
    required String title,
    required String subtitle,
    required int count,
    required VoidCallback? onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          onPressed: onDecrement,
          icon: const Icon(Icons.remove, size: 18),
          visualDensity: VisualDensity.compact,
        ),
        SizedBox(
          width: 34,
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        IconButton.outlined(
          onPressed: onIncrement,
          icon: const Icon(Icons.add, size: 18),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {Color? valueColor}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
