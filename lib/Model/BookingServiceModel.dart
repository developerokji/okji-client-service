class BookingServiceModel {
  final int id;
  final int bookingId;
  final int serviceId;
  final int qty;
  final int price;
  final String createdAt;
  final String updatedAt;
  final String? serviceName;
  final String? serviceImagePath;

  BookingServiceModel({
    required this.id,
    required this.bookingId,
    required this.serviceId,
    required this.qty,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
    this.serviceName,
    this.serviceImagePath,
  });

  factory BookingServiceModel.fromJson(Map<String, dynamic> json) {
    return BookingServiceModel(
      id: json['id'] ?? 0,
      bookingId: json['bookingId'] ?? 0,
      serviceId: json['serviceId'] ?? 0,
      qty: json['qty'] ?? 0,
      price: json['price'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      serviceName: json['serviceName'],
      serviceImagePath: json['serviceImagePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingId': bookingId,
      'serviceId': serviceId,
      'qty': qty,
      'price': price,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'serviceName': serviceName,
      'serviceImagePath': serviceImagePath,
    };
  }

  factory BookingServiceModel.object() {
    return BookingServiceModel(
      id: 0,
      bookingId: 0,
      serviceId: 0,
      qty: 0,
      price: 0,
      createdAt: '',
      updatedAt: '',
      serviceName: null,
      serviceImagePath: null,
    );
  }
}
