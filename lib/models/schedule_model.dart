class FastBoatSchedule {
  final String id;
  final String boatName;
  final String origin;
  final String destination;
  final String departureTime; // Format HH:mm
  final int totalCapacity;
  final int remainingSeats;

  const FastBoatSchedule({
    required this.id,
    required this.boatName,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.totalCapacity,
    required this.remainingSeats,
  });

  String get routeLabel => '$origin -> $destination';

  FastBoatSchedule copyWith({
    String? id,
    String? boatName,
    String? origin,
    String? destination,
    String? departureTime,
    int? totalCapacity,
    int? remainingSeats,
  }) {
    return FastBoatSchedule(
      id: id ?? this.id,
      boatName: boatName ?? this.boatName,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      departureTime: departureTime ?? this.departureTime,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      remainingSeats: remainingSeats ?? this.remainingSeats,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'boatName': boatName,
      'origin': origin,
      'destination': destination,
      'departureTime': departureTime,
      'totalCapacity': totalCapacity,
      'remainingSeats': remainingSeats,
    };
  }

  factory FastBoatSchedule.fromJson(Map<String, dynamic> json) {
    return FastBoatSchedule(
      id: json['id'] as String,
      boatName: json['boatName'] as String,
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      departureTime: json['departureTime'] as String,
      totalCapacity: json['totalCapacity'] as int,
      remainingSeats: json['remainingSeats'] as int,
    );
  }
}
