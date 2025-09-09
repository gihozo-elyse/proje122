class Trip {
  int? id;
  final String fromLocation;
  final String toLocation;
  final String company;
  final String time;
  final int seatsAvailable;

  Trip({
    this.id,
    required this.fromLocation,
    required this.toLocation,
    required this.company,
    required this.time,
    required this.seatsAvailable,
  });

  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'from_location': fromLocation,
      'to_location': toLocation,
      'company': company,
      'time': time,
      'seats_available': seatsAvailable,
    };
  }

  
  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'],
      fromLocation: map['from_location'],
      toLocation: map['to_location'],
      company: map['company'],
      time: map['time'],
      seatsAvailable: map['seats_available'],
    );
  }
}
