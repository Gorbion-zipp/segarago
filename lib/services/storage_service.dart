import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking_model.dart';
import '../models/schedule_model.dart';
import '../models/user_model.dart';

class StorageService {
  static const String _schedulesKey = 'fastboat_schedules_v1';
  static const String _bookingsKey = 'fastboat_bookings_v1';
  static const String _usersKey = 'fastboat_users_v1';
  static const String _currentUserIdKey = 'fastboat_current_user_id_v1';

  static List<UserModel> defaultDemoUsers() {
    return const [
      UserModel(
        id: 'USR-DEMO-DOM',
        fullName: 'Si Ngurah Made Yoga Pradnya Putra',
        email: 'yoga@demo.id',
        password: '123456',
        role: UserRole.passenger,
        origin: PassengerOrigin.domestic,
        identityNumber: '5171012345670001',
      ),
      UserModel(
        id: 'USR-DEMO-FOR',
        fullName: 'Alex Mercer',
        email: 'alex@demo.id',
        password: '123456',
        role: UserRole.passenger,
        origin: PassengerOrigin.foreign,
        identityNumber: 'US9876543',
      ),
      UserModel(
        id: 'USR-ADMIN',
        fullName: 'Admin Pelabuhan Sanur',
        email: 'admin@fastboat.id',
        password: 'admin123',
        role: UserRole.admin,
        origin: PassengerOrigin.domestic,
        identityNumber: 'ADMIN-SANUR',
      ),
    ];
  }

  static List<FastBoatSchedule> defaultSchedules() {
    return const [
      FastBoatSchedule(
        id: 'SCH-SNP-01',
        boatName: 'Maruti Express',
        origin: 'Sanur',
        destination: 'Nusa Penida',
        departureTime: '07:30',
        totalCapacity: 25,
        remainingSeats: 25,
      ),
      FastBoatSchedule(
        id: 'SCH-SNP-02',
        boatName: 'Semabu Hills Fast Boat',
        origin: 'Sanur',
        destination: 'Nusa Penida',
        departureTime: '08:30',
        totalCapacity: 30,
        remainingSeats: 30,
      ),
      FastBoatSchedule(
        id: 'SCH-SNP-03',
        boatName: 'Angel Billabong Cruise',
        origin: 'Sanur',
        destination: 'Nusa Penida',
        departureTime: '10:00',
        totalCapacity: 20,
        remainingSeats: 20,
      ),
      FastBoatSchedule(
        id: 'SCH-SNP-04',
        boatName: 'Axe Stone Fast Boat',
        origin: 'Sanur',
        destination: 'Nusa Penida',
        departureTime: '13:30',
        totalCapacity: 24,
        remainingSeats: 24,
      ),
      FastBoatSchedule(
        id: 'SCH-SNP-05',
        boatName: 'Ganggari Express',
        origin: 'Sanur',
        destination: 'Nusa Penida',
        departureTime: '15:30',
        totalCapacity: 20,
        remainingSeats: 20,
      ),
      FastBoatSchedule(
        id: 'SCH-NPS-01',
        boatName: 'Maruti Express',
        origin: 'Nusa Penida',
        destination: 'Sanur',
        departureTime: '09:00',
        totalCapacity: 25,
        remainingSeats: 25,
      ),
      FastBoatSchedule(
        id: 'SCH-NPS-02',
        boatName: 'Semabu Hills Fast Boat',
        origin: 'Nusa Penida',
        destination: 'Sanur',
        departureTime: '11:30',
        totalCapacity: 30,
        remainingSeats: 30,
      ),
      FastBoatSchedule(
        id: 'SCH-NPS-03',
        boatName: 'Angel Billabong Cruise',
        origin: 'Nusa Penida',
        destination: 'Sanur',
        departureTime: '14:30',
        totalCapacity: 20,
        remainingSeats: 20,
      ),
      FastBoatSchedule(
        id: 'SCH-NPS-04',
        boatName: 'Axe Stone Fast Boat',
        origin: 'Nusa Penida',
        destination: 'Sanur',
        departureTime: '16:30',
        totalCapacity: 24,
        remainingSeats: 24,
      ),
      FastBoatSchedule(
        id: 'SCH-NPS-05',
        boatName: 'Ganggari Express',
        origin: 'Nusa Penida',
        destination: 'Sanur',
        departureTime: '17:15',
        totalCapacity: 20,
        remainingSeats: 20,
      ),
    ];
  }

  Future<List<FastBoatSchedule>> loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_schedulesKey);
    if (raw == null || raw.isEmpty) {
      final defaults = defaultSchedules();
      await saveSchedules(defaults);
      return defaults;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => FastBoatSchedule.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      final defaults = defaultSchedules();
      await saveSchedules(defaults);
      return defaults;
    }
  }

  Future<void> saveSchedules(List<FastBoatSchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(schedules.map((e) => e.toJson()).toList());
    await prefs.setString(_schedulesKey, encoded);
  }

  Future<List<BookingModel>> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bookingsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => BookingModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookings(List<BookingModel> bookings) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(bookings.map((e) => e.toJson()).toList());
    await prefs.setString(_bookingsKey, encoded);
  }

  Future<List<FastBoatSchedule>> resetDemoData() async {
    final defaults = defaultSchedules();
    await saveSchedules(defaults);
    await saveBookings([]);
    return defaults;
  }

  Future<List<UserModel>> loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) {
      final defaults = defaultDemoUsers();
      await saveUsers(defaults);
      return defaults;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final users = decoded
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
      if (users.isEmpty) {
        final defaults = defaultDemoUsers();
        await saveUsers(defaults);
        return defaults;
      }
      if (!users.any((u) => u.id == 'USR-ADMIN')) {
        final admin = defaultDemoUsers().firstWhere((u) => u.id == 'USR-ADMIN');
        final updated = [...users, admin];
        await saveUsers(updated);
        return updated;
      }
      return users;
    } catch (_) {
      final defaults = defaultDemoUsers();
      await saveUsers(defaults);
      return defaults;
    }
  }

  Future<void> saveUsers(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(users.map((e) => e.toJson()).toList());
    await prefs.setString(_usersKey, encoded);
  }

  Future<String?> loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  Future<void> saveCurrentUserId(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (userId == null) {
      await prefs.remove(_currentUserIdKey);
    } else {
      await prefs.setString(_currentUserIdKey, userId);
    }
  }
}
