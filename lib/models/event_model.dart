

class EventModel {
  final int id;
  final String title;
  final String? description;
  final String? startDate;
  final String? startTime;
  final String? endDate;
  final String? endTime;
  final String? location;
  final int bookingsCount;
  final int totalSeats;
  final int confirmedBookings;
  final int pendingBookings;
  final List<EventBookingModel> bookings;

  EventModel({
    required this.id,
    required this.title,
    this.description,
    this.startDate,
    this.startTime,
    this.endDate,
    this.endTime,
    this.location,
    this.bookingsCount = 0,
    this.totalSeats = 0,
    this.confirmedBookings = 0,
    this.pendingBookings = 0,
    this.bookings = const [],
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      startDate: json['start_date'],
      startTime: json['start_time'],
      endDate: json['end_date'],
      endTime: json['end_time'],
      location: json['location'],
      bookingsCount: int.tryParse(json['bookings_count']?.toString() ?? '') ?? 0,
      totalSeats: int.tryParse(json['total_seats']?.toString() ?? '') ?? 0,
      confirmedBookings: int.tryParse(json['confirmed_bookings']?.toString() ?? '') ?? 0,
      pendingBookings: int.tryParse(json['pending_bookings']?.toString() ?? '') ?? 0,
      bookings: (json['bookings'] as List? ?? [])
          .map((b) => EventBookingModel.fromJson(b))
          .toList(),
    );
  }
}

class EventBookingModel {
  final int id;
  final String? reference;
  final String? attendee;
  final String? attendeeEmail;
  final int seats;
  final String status;
  final String? createdAt;
  final EventModel? event;

  EventBookingModel({
    required this.id,
    this.reference,
    this.attendee,
    this.attendeeEmail,
    this.seats = 1,
    required this.status,
    this.createdAt,
    this.event,
  });

  factory EventBookingModel.fromJson(Map<String, dynamic> json) {
    return EventBookingModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      reference: json['reference'],
      attendee: json['attendee'] ?? json['user']?['name'],
      attendeeEmail: json['attendee_email'] ?? json['user']?['email'],
      seats: int.tryParse(json['seats']?.toString() ?? '') ?? 1,
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'],
      event: json['event'] != null ? EventModel.fromJson(json['event']) : null,
    );
  }
}
