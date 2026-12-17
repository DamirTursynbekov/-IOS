class Booking {
  Booking({
    required this.id,
    required this.hotel,
    required this.arrival,
    required this.departure,
    required this.guests,
    required this.nightly,
    this.cancelled = false,
  }) {
    if (id.isEmpty ||
        hotel.isEmpty ||
        nights < 1 ||
        guests < 1 ||
        guests > 4 ||
        !nightly.isFinite ||
        nightly <= 0) {
      throw const FormatException('Invalid reservation');
    }
  }
  final String id, hotel;
  final DateTime arrival, departure;
  final int guests;
  final double nightly;
  final bool cancelled;
  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  int get nights => _day(departure).difference(_day(arrival)).inDays;
  int get rooms => (guests + 1) ~/ 2;
  double get total => nights * rooms * nightly;
  Map<String, dynamic> toJson() => {
    'id': id,
    'hotel': hotel,
    'arrival': arrival.toIso8601String(),
    'departure': departure.toIso8601String(),
    'guests': guests,
    'nightly': nightly,
    'cancelled': cancelled,
  };
  factory Booking.fromJson(Map<String, dynamic> json) {
    final first = DateTime.tryParse('${json['arrival']}');
    final last = DateTime.tryParse('${json['departure']}');
    if (first == null ||
        last == null ||
        json['id'] is! String ||
        json['hotel'] is! String ||
        json['guests'] is! int ||
        json['nightly'] is! num ||
        json['cancelled'] is! bool) {
      throw const FormatException('Unreadable reservation');
    }
    return Booking(
      id: json['id'] as String,
      hotel: json['hotel'] as String,
      arrival: first,
      departure: last,
      guests: json['guests'] as int,
      nightly: (json['nightly'] as num).toDouble(),
      cancelled: json['cancelled'] as bool,
    );
  }
}
