enum TripType {
  oneWay('Sekali Jalan'),
  roundTrip('Pulang Pergi');

  final String label;
  const TripType(this.label);
}

enum PassengerOrigin {
  domestic('Domestik'),
  foreign('Asing');

  final String label;
  const PassengerOrigin(this.label);
}

enum TicketStatus {
  active('AKTIF'),
  cancelled('DIBATALKAN');

  final String label;
  const TicketStatus(this.label);
}

class BookingModel {
  final String bookingCode;
  final String userId;
  final String passengerName;
  final String identityNumber;
  final DateTime departureDate;
  final String departureScheduleId;
  final String departureBoatName;
  final String departureRoute;
  final String departureTime;
  final String? returnScheduleId;
  final String? returnBoatName;
  final String? returnRoute;
  final String? returnTime;
  final TripType tripType;
  final PassengerOrigin passengerOrigin;
  final int adultCount;
  final int childCount;
  final int totalPrice;
  final TicketStatus status;
  final int refundAmount;
  final int refundPercentage;
  final DateTime createdAt;
  final DateTime? cancelledAt;

  const BookingModel({
    required this.bookingCode,
    this.userId = 'guest',
    required this.passengerName,
    this.identityNumber = '-',
    required this.departureDate,
    required this.departureScheduleId,
    required this.departureBoatName,
    required this.departureRoute,
    required this.departureTime,
    this.returnScheduleId,
    this.returnBoatName,
    this.returnRoute,
    this.returnTime,
    required this.tripType,
    required this.passengerOrigin,
    required this.adultCount,
    required this.childCount,
    required this.totalPrice,
    required this.status,
    this.refundAmount = 0,
    this.refundPercentage = 0,
    required this.createdAt,
    this.cancelledAt,
  });

  int get totalPassengers => adultCount + childCount;

  DateTime get departureDateTime {
    final parts = departureTime.split(':');
    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(
      departureDate.year,
      departureDate.month,
      departureDate.day,
      hour,
      minute,
    );
  }

  BookingModel copyWith({
    String? bookingCode,
    String? userId,
    String? passengerName,
    String? identityNumber,
    DateTime? departureDate,
    String? departureScheduleId,
    String? departureBoatName,
    String? departureRoute,
    String? departureTime,
    String? returnScheduleId,
    String? returnBoatName,
    String? returnRoute,
    String? returnTime,
    TripType? tripType,
    PassengerOrigin? passengerOrigin,
    int? adultCount,
    int? childCount,
    int? totalPrice,
    TicketStatus? status,
    int? refundAmount,
    int? refundPercentage,
    DateTime? createdAt,
    DateTime? cancelledAt,
  }) {
    return BookingModel(
      bookingCode: bookingCode ?? this.bookingCode,
      userId: userId ?? this.userId,
      passengerName: passengerName ?? this.passengerName,
      identityNumber: identityNumber ?? this.identityNumber,
      departureDate: departureDate ?? this.departureDate,
      departureScheduleId: departureScheduleId ?? this.departureScheduleId,
      departureBoatName: departureBoatName ?? this.departureBoatName,
      departureRoute: departureRoute ?? this.departureRoute,
      departureTime: departureTime ?? this.departureTime,
      returnScheduleId: returnScheduleId ?? this.returnScheduleId,
      returnBoatName: returnBoatName ?? this.returnBoatName,
      returnRoute: returnRoute ?? this.returnRoute,
      returnTime: returnTime ?? this.returnTime,
      tripType: tripType ?? this.tripType,
      passengerOrigin: passengerOrigin ?? this.passengerOrigin,
      adultCount: adultCount ?? this.adultCount,
      childCount: childCount ?? this.childCount,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      refundAmount: refundAmount ?? this.refundAmount,
      refundPercentage: refundPercentage ?? this.refundPercentage,
      createdAt: createdAt ?? this.createdAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingCode': bookingCode,
      'userId': userId,
      'passengerName': passengerName,
      'identityNumber': identityNumber,
      'departureDate': departureDate.toIso8601String(),
      'departureScheduleId': departureScheduleId,
      'departureBoatName': departureBoatName,
      'departureRoute': departureRoute,
      'departureTime': departureTime,
      'returnScheduleId': returnScheduleId,
      'returnBoatName': returnBoatName,
      'returnRoute': returnRoute,
      'returnTime': returnTime,
      'tripType': tripType.name,
      'passengerOrigin': passengerOrigin.name,
      'adultCount': adultCount,
      'childCount': childCount,
      'totalPrice': totalPrice,
      'status': status.name,
      'refundAmount': refundAmount,
      'refundPercentage': refundPercentage,
      'createdAt': createdAt.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
    };
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingCode: json['bookingCode'] as String,
      userId: (json['userId'] as String?) ?? 'guest',
      passengerName: json['passengerName'] as String,
      identityNumber: (json['identityNumber'] as String?) ?? '-',
      departureDate: DateTime.parse(json['departureDate'] as String),
      departureScheduleId: json['departureScheduleId'] as String,
      departureBoatName: json['departureBoatName'] as String,
      departureRoute: json['departureRoute'] as String,
      departureTime: json['departureTime'] as String,
      returnScheduleId: json['returnScheduleId'] as String?,
      returnBoatName: json['returnBoatName'] as String?,
      returnRoute: json['returnRoute'] as String?,
      returnTime: json['returnTime'] as String?,
      tripType: TripType.values.byName(json['tripType'] as String),
      passengerOrigin:
          PassengerOrigin.values.byName(json['passengerOrigin'] as String),
      adultCount: json['adultCount'] as int,
      childCount: json['childCount'] as int,
      totalPrice: json['totalPrice'] as int,
      status: TicketStatus.values.byName(json['status'] as String),
      refundAmount: (json['refundAmount'] as int?) ?? 0,
      refundPercentage: (json['refundPercentage'] as int?) ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      cancelledAt: json['cancelledAt'] != null
          ? DateTime.parse(json['cancelledAt'] as String)
          : null,
    );
  }
}
