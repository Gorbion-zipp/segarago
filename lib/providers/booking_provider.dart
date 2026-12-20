import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/booking_model.dart';
import '../models/schedule_model.dart';
import '../models/user_model.dart';
import '../services/booking_calculator.dart';
import '../services/google_auth_service.dart';
import '../services/storage_service.dart';

class AuthActionResult {
  final bool isSuccess;
  final String message;
  final bool needsProfile;

  const AuthActionResult({
    required this.isSuccess,
    required this.message,
    this.needsProfile = false,
  });
}

class BookingActionResult {
  final bool isSuccess;
  final String message;
  final BookingModel? booking;

  const BookingActionResult({
    required this.isSuccess,
    required this.message,
    this.booking,
  });
}

class BookingProvider extends ChangeNotifier {
  final StorageService _storageService;
  final Random _random = Random();

  List<FastBoatSchedule> _schedules = [];
  List<BookingModel> _bookings = [];
  List<UserModel> _users = [];
  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  BookingProvider({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  List<FastBoatSchedule> get schedules => List.unmodifiable(_schedules);
  List<BookingModel> get bookings {
    if (_currentUser == null || _currentUser!.isAdmin) {
      return List.unmodifiable(_bookings);
    }
    return List.unmodifiable(
      _bookings.where((b) => b.userId == _currentUser!.id).toList(),
    );
  }

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get activeTicketsCount =>
      bookings.where((b) => b.status == TicketStatus.active).length;

  Future<void> init() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _schedules = await _storageService.loadSchedules();
      _bookings = await _storageService.loadBookings();
      _users = await _storageService.loadUsers();
      final savedUserId = await _storageService.loadCurrentUserId();
      if (savedUserId != null) {
        for (final u in _users) {
          if (u.id == savedUserId) {
            _currentUser = u;
            break;
          }
        }
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat data lokal: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AuthActionResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalizedEmail &&
          user.password == password) {
        _currentUser = user;
        await _storageService.saveCurrentUserId(user.id);
        notifyListeners();
        return AuthActionResult(
          isSuccess: true,
          message: 'Selamat datang kembali, ${user.fullName}!',
        );
      }
    }
    return const AuthActionResult(
      isSuccess: false,
      message: 'Email atau password tidak sesuai.',
    );
  }

  Future<AuthActionResult> register({
    required String fullName,
    required String email,
    required String password,
    required PassengerOrigin origin,
    required String identityNumber,
  }) async {
    final trimmedName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final cleanId = identityNumber.trim().toUpperCase();

    if (trimmedName.isEmpty || normalizedEmail.isEmpty || password.length < 4) {
      return const AuthActionResult(
        isSuccess: false,
        message: 'Lengkapi nama, email, dan password minimal 4 karakter.',
      );
    }

    if (origin == PassengerOrigin.domestic) {
      final nikRegex = RegExp(r'^\d{16}$');
      if (!nikRegex.hasMatch(cleanId)) {
        return const AuthActionResult(
          isSuccess: false,
          message: 'NIK (KTP) Domestik wajib terdiri dari 16 digit angka.',
        );
      }
    } else {
      final passportRegex = RegExp(r'^[A-Z0-9]{6,12}$');
      if (!passportRegex.hasMatch(cleanId)) {
        return const AuthActionResult(
          isSuccess: false,
          message: 'Nomor Paspor wajib 6–12 karakter huruf/angka.',
        );
      }
    }

    if (_users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return const AuthActionResult(
        isSuccess: false,
        message: 'Email sudah terdaftar. Silakan masuk.',
      );
    }

    final newUser = UserModel(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
      fullName: trimmedName,
      email: normalizedEmail,
      password: password,
      origin: origin,
      identityNumber: cleanId,
    );

    _users = [..._users, newUser];
    _currentUser = newUser;
    await _storageService.saveUsers(_users);
    await _storageService.saveCurrentUserId(newUser.id);
    notifyListeners();

    return AuthActionResult(
      isSuccess: true,
      message: 'Akun ${origin.label} berhasil didaftarkan & terverifikasi.',
    );
  }

  Future<void> loginWithDemo(PassengerOrigin origin) async {
    final demoId =
        origin == PassengerOrigin.domestic ? 'USR-DEMO-DOM' : 'USR-DEMO-FOR';
    for (final user in _users) {
      if (user.id == demoId) {
        _currentUser = user;
        await _storageService.saveCurrentUserId(user.id);
        notifyListeners();
        return;
      }
    }
  }

  Future<void> loginAsAdmin() async {
    for (final user in _users) {
      if (user.isAdmin) {
        _currentUser = user;
        await _storageService.saveCurrentUserId(user.id);
        notifyListeners();
        return;
      }
    }
  }

  Future<void> logout() async {
    await GoogleAuthService.signOut();
    _currentUser = null;
    await _storageService.saveCurrentUserId(null);
    notifyListeners();
  }

  UserModel? findUserByGoogleEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized ||
          (user.googleEmail != null &&
              user.googleEmail!.toLowerCase() == normalized)) {
        return user;
      }
    }
    return null;
  }

  Future<AuthActionResult> loginOrRegisterWithGoogle({
    required String fullName,
    required String googleEmail,
    PassengerOrigin? origin,
    String? identityNumber,
  }) async {
    final normalizedEmail = googleEmail.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return const AuthActionResult(
        isSuccess: false,
        message: 'Masukkan email Google yang valid.',
      );
    }

    final existing = findUserByGoogleEmail(normalizedEmail);
    if (existing != null) {
      final updatedUser = existing.isGoogleLinked
          ? existing
          : existing.copyWith(
              isGoogleLinked: true,
              googleEmail: normalizedEmail,
            );
      _users = _users
          .map((u) => u.id == updatedUser.id ? updatedUser : u)
          .toList();
      _currentUser = updatedUser;
      await _storageService.saveUsers(_users);
      await _storageService.saveCurrentUserId(updatedUser.id);
      notifyListeners();
      return AuthActionResult(
        isSuccess: true,
        message: existing.isGoogleLinked
            ? 'Berhasil masuk dengan Google sebagai ${updatedUser.fullName}.'
            : 'Akun Google ditautkan otomatis & masuk sebagai ${updatedUser.fullName}.',
      );
    }

    if (origin == null || identityNumber == null) {
      return const AuthActionResult(
        isSuccess: false,
        needsProfile: true,
        message: 'Lengkapi identitas penumpang terlebih dahulu.',
      );
    }

    final cleanId = identityNumber.trim().toUpperCase();
    if (origin == PassengerOrigin.domestic) {
      if (!RegExp(r'^\d{16}$').hasMatch(cleanId)) {
        return const AuthActionResult(
          isSuccess: false,
          needsProfile: true,
          message: 'NIK (KTP) Domestik wajib terdiri dari 16 digit angka.',
        );
      }
    } else {
      if (!RegExp(r'^[A-Z0-9]{6,12}$').hasMatch(cleanId)) {
        return const AuthActionResult(
          isSuccess: false,
          needsProfile: true,
          message: 'Nomor Paspor wajib 6–12 karakter huruf/angka.',
        );
      }
    }

    final newUser = UserModel(
      id: 'USR-G-${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim().isEmpty ? 'Pengguna Google' : fullName.trim(),
      email: normalizedEmail,
      password: '',
      origin: origin,
      identityNumber: cleanId,
      isGoogleLinked: true,
      googleEmail: normalizedEmail,
    );

    _users = [..._users, newUser];
    _currentUser = newUser;
    await _storageService.saveUsers(_users);
    await _storageService.saveCurrentUserId(newUser.id);
    notifyListeners();

    return AuthActionResult(
      isSuccess: true,
      message: 'Akun Google (${origin.label}) berhasil dibuat & diverifikasi.',
    );
  }

  Future<AuthActionResult> linkGoogleAccount(String googleEmail) async {
    final user = _currentUser;
    if (user == null) {
      return const AuthActionResult(
        isSuccess: false,
        message: 'Belum ada akun yang masuk.',
      );
    }

    final normalized = googleEmail.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      return const AuthActionResult(
        isSuccess: false,
        message: 'Masukkan email Google yang valid.',
      );
    }

    final duplicate = _users.any(
      (u) =>
          u.id != user.id &&
          (u.googleEmail?.toLowerCase() == normalized ||
              u.email.toLowerCase() == normalized),
    );
    if (duplicate) {
      return const AuthActionResult(
        isSuccess: false,
        message: 'Email Google tersebut sudah terhubung ke akun lain.',
      );
    }

    final updated = user.copyWith(
      isGoogleLinked: true,
      googleEmail: normalized,
    );
    _users = _users.map((u) => u.id == updated.id ? updated : u).toList();
    _currentUser = updated;
    await _storageService.saveUsers(_users);
    notifyListeners();

    return AuthActionResult(
      isSuccess: true,
      message: 'Akun Google ($normalized) berhasil ditautkan.',
    );
  }

  Future<AuthActionResult> unlinkGoogleAccount() async {
    final user = _currentUser;
    if (user == null) {
      return const AuthActionResult(
        isSuccess: false,
        message: 'Belum ada akun yang masuk.',
      );
    }
    if (user.password.isEmpty) {
      return const AuthActionResult(
        isSuccess: false,
        message:
            'Akun ini dibuat lewat Google tanpa password lokal, sehingga tidak dapat dilepas.',
      );
    }

    final updated = user.copyWith(
      isGoogleLinked: false,
      clearGoogleEmail: true,
    );
    _users = _users.map((u) => u.id == updated.id ? updated : u).toList();
    _currentUser = updated;
    await _storageService.saveUsers(_users);
    notifyListeners();

    return const AuthActionResult(
      isSuccess: true,
      message: 'Tautan akun Google berhasil dilepas.',
    );
  }

  List<FastBoatSchedule> schedulesFrom(String origin) {
    return _schedules.where((s) => s.origin == origin).toList();
  }

  List<FastBoatSchedule> returnSchedulesFor(FastBoatSchedule departure) {
    return _schedules
        .where(
          (s) =>
              s.origin == departure.destination &&
              s.destination == departure.origin,
        )
        .toList();
  }

  FastBoatSchedule? findScheduleById(String id) {
    for (final s in _schedules) {
      if (s.id == id) return s;
    }
    return null;
  }

  String _generateBookingCode() {
    const chars = '0123456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    String code;
    do {
      final suffix = List.generate(
        4,
        (_) => chars[_random.nextInt(chars.length)],
      ).join();
      code = 'FB-2026$suffix';
    } while (_bookings.any((b) => b.bookingCode == code));
    return code;
  }

  Future<BookingActionResult> createBooking({
    required String passengerName,
    String? identityNumber,
    required DateTime departureDate,
    required FastBoatSchedule departureSchedule,
    FastBoatSchedule? returnSchedule,
    required TripType tripType,
    required PassengerOrigin passengerOrigin,
    required int adultCount,
    required int childCount,
  }) async {
    final trimmedName = passengerName.trim();
    if (trimmedName.isEmpty) {
      return const BookingActionResult(
        isSuccess: false,
        message: 'Nama pemesan wajib diisi.',
      );
    }

    final int totalPassengers = adultCount + childCount;
    if (totalPassengers < 1) {
      return const BookingActionResult(
        isSuccess: false,
        message: 'Minimal jumlah penumpang adalah 1 orang.',
      );
    }

    final latestDeparture =
        findScheduleById(departureSchedule.id) ?? departureSchedule;
    if (latestDeparture.remainingSeats < totalPassengers) {
      return BookingActionResult(
        isSuccess: false,
        message:
            'Pemesanan ditolak! Sisa kursi jadwal keberangkatan (${latestDeparture.boatName} ${latestDeparture.departureTime}) hanya ${latestDeparture.remainingSeats} kursi, sedangkan dibutuhkan $totalPassengers kursi.',
      );
    }

    FastBoatSchedule? latestReturn;
    if (tripType == TripType.roundTrip) {
      if (returnSchedule == null) {
        return const BookingActionResult(
          isSuccess: false,
          message: 'Silakan pilih jadwal kepulangan untuk perjalanan Pulang Pergi.',
        );
      }
      latestReturn = findScheduleById(returnSchedule.id) ?? returnSchedule;
      if (latestReturn.remainingSeats < totalPassengers) {
        return BookingActionResult(
          isSuccess: false,
          message:
              'Pemesanan ditolak! Sisa kursi jadwal kepulangan (${latestReturn.boatName} ${latestReturn.departureTime}) hanya ${latestReturn.remainingSeats} kursi, sedangkan dibutuhkan $totalPassengers kursi.',
        );
      }
    }

    final breakdown = BookingCalculator.calculatePrice(
      origin: passengerOrigin,
      adultCount: adultCount,
      childCount: childCount,
      tripType: tripType,
    );

    final booking = BookingModel(
      bookingCode: _generateBookingCode(),
      userId: _currentUser?.id ?? 'guest',
      passengerName: trimmedName,
      identityNumber:
          identityNumber ?? _currentUser?.identityNumber ?? '-',
      departureDate: departureDate,
      departureScheduleId: latestDeparture.id,
      departureBoatName: latestDeparture.boatName,
      departureRoute: latestDeparture.routeLabel,
      departureTime: latestDeparture.departureTime,
      returnScheduleId: latestReturn?.id,
      returnBoatName: latestReturn?.boatName,
      returnRoute: latestReturn?.routeLabel,
      returnTime: latestReturn?.departureTime,
      tripType: tripType,
      passengerOrigin: passengerOrigin,
      adultCount: adultCount,
      childCount: childCount,
      totalPrice: breakdown.finalTotal,
      status: TicketStatus.active,
      createdAt: DateTime.now(),
    );

    // Update remaining seats real-time
    _schedules = _schedules.map((s) {
      if (s.id == latestDeparture.id) {
        return s.copyWith(remainingSeats: s.remainingSeats - totalPassengers);
      }
      if (latestReturn != null && s.id == latestReturn.id) {
        return s.copyWith(remainingSeats: s.remainingSeats - totalPassengers);
      }
      return s;
    }).toList();

    _bookings = [booking, ..._bookings];

    await _storageService.saveSchedules(_schedules);
    await _storageService.saveBookings(_bookings);
    notifyListeners();

    return BookingActionResult(
      isSuccess: true,
      message: 'Tiket berhasil dipesan dengan kode ${booking.bookingCode}.',
      booking: booking,
    );
  }

  Future<BookingModel?> cancelBooking(String bookingCode) async {
    final index = _bookings.indexWhere((b) => b.bookingCode == bookingCode);
    if (index == -1) return null;

    final target = _bookings[index];
    if (target.status == TicketStatus.cancelled) return target;

    final now = DateTime.now();
    final refund = BookingCalculator.calculateRefund(
      totalPaid: target.totalPrice,
      departureDateTime: target.departureDateTime,
      cancelTime: now,
    );

    final updatedBooking = target.copyWith(
      status: TicketStatus.cancelled,
      refundAmount: refund.refundAmount,
      refundPercentage: refund.refundPercentage,
      cancelledAt: now,
    );

    final seatsToRestore = target.totalPassengers;
    _schedules = _schedules.map((s) {
      if (s.id == target.departureScheduleId ||
          (target.returnScheduleId != null &&
              s.id == target.returnScheduleId)) {
        final restored = s.remainingSeats + seatsToRestore;
        return s.copyWith(
          remainingSeats:
              restored > s.totalCapacity ? s.totalCapacity : restored,
        );
      }
      return s;
    }).toList();

    _bookings = [
      ..._bookings.sublist(0, index),
      updatedBooking,
      ..._bookings.sublist(index + 1),
    ];

    await _storageService.saveSchedules(_schedules);
    await _storageService.saveBookings(_bookings);
    notifyListeners();

    return updatedBooking;
  }

  Future<void> resetDemoData() async {
    _schedules = await _storageService.resetDemoData();
    _bookings = [];
    notifyListeners();
  }

  // --- CRUD Jadwal Kapal ---
  Future<void> addSchedule({
    required String boatName,
    required String origin,
    required String destination,
    required String departureTime,
    required int totalCapacity,
  }) async {
    final newSchedule = FastBoatSchedule(
      id: 'SCH-${DateTime.now().millisecondsSinceEpoch}',
      boatName: boatName.trim(),
      origin: origin,
      destination: destination,
      departureTime: departureTime.trim(),
      totalCapacity: totalCapacity,
      remainingSeats: totalCapacity,
    );
    _schedules = [..._schedules, newSchedule];
    await _storageService.saveSchedules(_schedules);
    notifyListeners();
  }

  Future<void> updateSchedule(FastBoatSchedule updated) async {
    _schedules = _schedules
        .map((s) => s.id == updated.id ? updated : s)
        .toList();
    await _storageService.saveSchedules(_schedules);
    notifyListeners();
  }

  Future<void> deleteSchedule(String scheduleId) async {
    _schedules = _schedules.where((s) => s.id != scheduleId).toList();
    await _storageService.saveSchedules(_schedules);
    notifyListeners();
  }

  // --- Update & Delete Pemesanan Tiket ---
  Future<BookingActionResult> updateBooking({
    required String bookingCode,
    required String passengerName,
    required DateTime departureDate,
    required int adultCount,
    required int childCount,
  }) async {
    final index = _bookings.indexWhere((b) => b.bookingCode == bookingCode);
    if (index == -1) {
      return const BookingActionResult(
        isSuccess: false,
        message: 'Tiket tidak ditemukan.',
      );
    }

    final existing = _bookings[index];
    if (existing.status != TicketStatus.active) {
      return const BookingActionResult(
        isSuccess: false,
        message: 'Tiket yang sudah dibatalkan tidak dapat diubah.',
      );
    }

    final trimmedName = passengerName.trim();
    if (trimmedName.isEmpty) {
      return const BookingActionResult(
        isSuccess: false,
        message: 'Nama pemesan wajib diisi.',
      );
    }

    final newTotalPassengers = adultCount + childCount;
    if (newTotalPassengers < 1) {
      return const BookingActionResult(
        isSuccess: false,
        message: 'Minimal jumlah penumpang adalah 1 orang.',
      );
    }

    final seatDelta = newTotalPassengers - existing.totalPassengers;
    if (seatDelta > 0) {
      final depSch = findScheduleById(existing.departureScheduleId);
      if (depSch != null && depSch.remainingSeats < seatDelta) {
        return BookingActionResult(
          isSuccess: false,
          message:
              'Kursi tambahan tidak mencukupi! Sisa kursi berangkat hanya ${depSch.remainingSeats}.',
        );
      }
      if (existing.returnScheduleId != null) {
        final retSch = findScheduleById(existing.returnScheduleId!);
        if (retSch != null && retSch.remainingSeats < seatDelta) {
          return BookingActionResult(
            isSuccess: false,
            message:
                'Kursi tambahan tidak mencukupi! Sisa kursi kepulangan hanya ${retSch.remainingSeats}.',
          );
        }
      }
    }

    final breakdown = BookingCalculator.calculatePrice(
      origin: existing.passengerOrigin,
      adultCount: adultCount,
      childCount: childCount,
      tripType: existing.tripType,
    );

    final updatedBooking = existing.copyWith(
      passengerName: trimmedName,
      departureDate: departureDate,
      adultCount: adultCount,
      childCount: childCount,
      totalPrice: breakdown.finalTotal,
    );

    if (seatDelta != 0) {
      _schedules = _schedules.map((s) {
        if (s.id == existing.departureScheduleId ||
            (existing.returnScheduleId != null &&
                s.id == existing.returnScheduleId)) {
          final adjusted = (s.remainingSeats - seatDelta)
              .clamp(0, s.totalCapacity);
          return s.copyWith(remainingSeats: adjusted);
        }
        return s;
      }).toList();
      await _storageService.saveSchedules(_schedules);
    }

    _bookings = [
      ..._bookings.sublist(0, index),
      updatedBooking,
      ..._bookings.sublist(index + 1),
    ];
    await _storageService.saveBookings(_bookings);
    notifyListeners();

    return BookingActionResult(
      isSuccess: true,
      message: 'Data pemesanan berhasil diperbarui.',
      booking: updatedBooking,
    );
  }

  Future<void> deleteBooking(String bookingCode) async {
    final index = _bookings.indexWhere((b) => b.bookingCode == bookingCode);
    if (index == -1) return;

    final target = _bookings[index];
    if (target.status == TicketStatus.active) {
      final seatsToRestore = target.totalPassengers;
      _schedules = _schedules.map((s) {
        if (s.id == target.departureScheduleId ||
            (target.returnScheduleId != null &&
                s.id == target.returnScheduleId)) {
          final restored = (s.remainingSeats + seatsToRestore)
              .clamp(0, s.totalCapacity);
          return s.copyWith(remainingSeats: restored);
        }
        return s;
      }).toList();
      await _storageService.saveSchedules(_schedules);
    }

    _bookings = _bookings.where((b) => b.bookingCode != bookingCode).toList();
    await _storageService.saveBookings(_bookings);
    notifyListeners();
  }
}
