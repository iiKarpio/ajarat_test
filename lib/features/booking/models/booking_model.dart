import '../../home/models/apartment_model.dart';

class Booking {
  final int id;
  final String startDate;
  final String endDate;
  final String status; // 'active', 'cancelled', 'finished'
  final Apartment? apartment;

  Booking({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.apartment,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      status: json['status'],
      apartment: json['apartment'] != null
          ? Apartment.fromJson(json['apartment'])
          : null,
    );
  }

  // إذا rating موجود هذا يعني أن الحجز تم تقييمه
  bool get hasRating => apartment?.rating != null;
}
