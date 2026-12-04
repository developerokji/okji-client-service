// import 'package:equatable/equatable.dart';
//
// class BookingModel extends Equatable {
//   final int id;
//   final String bookingOrderId;
//   final int clientId;
//   final String? clientName;
//   final String? clientPhone;
//   final String? clientEmail;
//   final String workDate;
//   final String workTime;
//   final int locationId;
//   final String? locationName;
//   final double subTotal;
//   final double visitingFee;
//   final double platformFee;
//   final double total;
//   final String workStatus;
//   final String customerPayment;
//   final String partnerPayment;
//   final String createdAt;
//
//   const BookingModel({
//     required this.id,
//     required this.bookingOrderId,
//     required this.clientId,
//     this.clientName,
//     this.clientPhone,
//     this.clientEmail,
//     required this.workDate,
//     required this.workTime,
//     required this.locationId,
//     this.locationName,
//     required this.subTotal,
//     required this.visitingFee,
//     required this.platformFee,
//     required this.total,
//     required this.workStatus,
//     required this.customerPayment,
//     required this.partnerPayment,
//     required this.createdAt,
//   });
//
//   factory BookingModel.fromJson(Map<String, dynamic> json) {
//     return BookingModel(
//       id: json['id'] ?? 0,
//       bookingOrderId: json['bookingOrderId'] ?? "",
//       clientId: json['clientId'] ?? 0,
//       clientName: json['clientName'],
//       clientPhone: json['clientPhone'],
//       clientEmail: json['clientEmail'],
//       workDate: json['workDate'] ?? "",
//       workTime: json['workTime'] ?? "",
//       locationId: json['locationId'] ?? 0,
//       locationName: json['locationName'],
//       subTotal: (json['subTotal'] ?? 0).toDouble(),
//       visitingFee: (json['visitingFee'] ?? 0).toDouble(),
//       platformFee: (json['platformFee'] ?? 0).toDouble(),
//       total: (json['total'] ?? 0).toDouble(),
//       workStatus: json['workStatus'] ?? "",
//       customerPayment: json['customerPayment'] ?? "",
//       partnerPayment: json['partnerPayment'] ?? "",
//       createdAt: json['createdAt'] ?? "",
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       "id": id,
//       "bookingOrderId": bookingOrderId,
//       "clientId": clientId,
//       "clientName": clientName,
//       "clientPhone": clientPhone,
//       "clientEmail": clientEmail,
//       "workDate": workDate,
//       "workTime": workTime,
//       "locationId": locationId,
//       "locationName": locationName,
//       "subTotal": subTotal,
//       "visitingFee": visitingFee,
//       "platformFee": platformFee,
//       "total": total,
//       "workStatus": workStatus,
//       "customerPayment": customerPayment,
//       "partnerPayment": partnerPayment,
//       "createdAt": createdAt,
//     };
//   }
//
//   BookingModel copyWith({
//     int? id,
//     String? bookingOrderId,
//     int? clientId,
//     String? clientName,
//     String? clientPhone,
//     String? clientEmail,
//     String? workDate,
//     String? workTime,
//     int? locationId,
//     String? locationName,
//     double? subTotal,
//     double? visitingFee,
//     double? platformFee,
//     double? total,
//     String? workStatus,
//     String? customerPayment,
//     String? partnerPayment,
//     String? createdAt,
//   }) {
//     return BookingModel(
//       id: id ?? this.id,
//       bookingOrderId: bookingOrderId ?? this.bookingOrderId,
//       clientId: clientId ?? this.clientId,
//       clientName: clientName ?? this.clientName,
//       clientPhone: clientPhone ?? this.clientPhone,
//       clientEmail: clientEmail ?? this.clientEmail,
//       workDate: workDate ?? this.workDate,
//       workTime: workTime ?? this.workTime,
//       locationId: locationId ?? this.locationId,
//       locationName: locationName ?? this.locationName,
//       subTotal: subTotal ?? this.subTotal,
//       visitingFee: visitingFee ?? this.visitingFee,
//       platformFee: platformFee ?? this.platformFee,
//       total: total ?? this.total,
//       workStatus: workStatus ?? this.workStatus,
//       customerPayment: customerPayment ?? this.customerPayment,
//       partnerPayment: partnerPayment ?? this.partnerPayment,
//       createdAt: createdAt ?? this.createdAt,
//     );
//   }
//
//   @override
//   List<Object?> get props => [
//     id,
//     bookingOrderId,
//     clientId,
//     clientName,
//     clientPhone,
//     clientEmail,
//     workDate,
//     workTime,
//     locationId,
//     locationName,
//     subTotal,
//     visitingFee,
//     platformFee,
//     total,
//     workStatus,
//     customerPayment,
//     partnerPayment,
//     createdAt,
//   ];
// }

import 'package:equatable/equatable.dart';

class BookingModel extends Equatable {
  final int id;
  final int cartId;
  final String bookingOrderId;

  final int clientId;
  final String? clientName;
  final String? clientPhone;
  final String? clientEmail;

  final int acceptedPartnerId;
  final String? acceptedPartnerName;
  final String? acceptedPartnerPhone;
  final String? acceptedAt;

  final String workDate;
  final String workTime;

  final int locationId;
  final String? pincode;

  final double subTotal;
  final double visitingFee;
  final double platformFee;
  final double total;

  final String workStatus;
  final String customerPayment;
  final String partnerPayment;

  final String? cancellationReason;
  final String? cancelledBy;
  final String? cancelledAt;

  final String? secondaryName;
  final String? fullAddress;
  final String? latitude;
  final String? longitude;

  final String createdAt;

  const BookingModel({
    required this.id,
    required this.cartId,
    required this.bookingOrderId,
    required this.clientId,
    this.clientName,
    this.clientPhone,
    this.clientEmail,
    required this.acceptedPartnerId,
    this.acceptedPartnerName,
    this.acceptedPartnerPhone,
    this.acceptedAt,
    required this.workDate,
    required this.workTime,
    required this.locationId,
    this.pincode,
    required this.subTotal,
    required this.visitingFee,
    required this.platformFee,
    required this.total,
    required this.workStatus,
    required this.customerPayment,
    required this.partnerPayment,
    this.cancellationReason,
    this.cancelledBy,
    this.cancelledAt,
    this.secondaryName,
    this.fullAddress,
    this.latitude,
    this.longitude,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] ?? 0,

      cartId: json['cartId'] ?? 0,

      bookingOrderId: json['bookingOrderId'] ?? "",

      clientId: json['clientId'] ?? 0,
      clientName: json['clientName'],
      clientPhone: json['clientPhone'],
      clientEmail: json['clientEmail'],

      acceptedPartnerId: json['acceptedPartnerId'] ?? 0,
      acceptedPartnerName: json['acceptedPartnerName'],
      acceptedPartnerPhone: json['acceptedPartnerPhone'],
      acceptedAt: json['acceptedAt'],

      workDate: json['workDate'] ?? "",
      workTime: json['workTime'] ?? "",

      locationId: json['locationId'] ?? 0,
      pincode: json['pincode'],

      subTotal: (json['subTotal'] ?? 0).toDouble(),
      visitingFee: (json['visitingFee'] ?? 0).toDouble(),
      platformFee: (json['platformFee'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),

      workStatus: json['workStatus'] ?? "",
      customerPayment: json['customerPayment'] ?? "",
      partnerPayment: json['partnerPayment'] ?? "",

      cancellationReason: json['cancellationReason'],
      cancelledBy: json['cancelledBy'],
      cancelledAt: json['cancelledAt'],

      secondaryName: json['secondaryName'],
      fullAddress: json['fullAddress'],
      latitude: json['latitude'],
      longitude: json['longitude'],

      createdAt: json['createdAt'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "cartId": cartId,
      "bookingOrderId": bookingOrderId,

      "clientId": clientId,
      "clientName": clientName,
      "clientPhone": clientPhone,
      "clientEmail": clientEmail,

      "acceptedPartnerId": acceptedPartnerId,
      "acceptedPartnerName": acceptedPartnerName,
      "acceptedPartnerPhone": acceptedPartnerPhone,
      "acceptedAt": acceptedAt,

      "workDate": workDate,
      "workTime": workTime,

      "locationId": locationId,
      "pincode": pincode,

      "subTotal": subTotal,
      "visitingFee": visitingFee,
      "platformFee": platformFee,
      "total": total,

      "workStatus": workStatus,
      "customerPayment": customerPayment,
      "partnerPayment": partnerPayment,

      "cancellationReason": cancellationReason,
      "cancelledBy": cancelledBy,
      "cancelledAt": cancelledAt,

      "secondaryName": secondaryName,
      "fullAddress": fullAddress,
      "latitude": latitude,
      "longitude": longitude,

      "createdAt": createdAt,
    };
  }

  BookingModel copyWith({
    int? id,
    int? cartId,
    String? bookingOrderId,

    int? clientId,
    String? clientName,
    String? clientPhone,
    String? clientEmail,

    int? acceptedPartnerId,
    String? acceptedPartnerName,
    String? acceptedPartnerPhone,
    String? acceptedAt,

    String? workDate,
    String? workTime,

    int? locationId,
    String? pincode,

    double? subTotal,
    double? visitingFee,
    double? platformFee,
    double? total,

    String? workStatus,
    String? customerPayment,
    String? partnerPayment,

    String? cancellationReason,
    String? cancelledBy,
    String? cancelledAt,

    String? secondaryName,
    String? fullAddress,
    String? latitude,
    String? longitude,

    String? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      bookingOrderId: bookingOrderId ?? this.bookingOrderId,

      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientEmail: clientEmail ?? this.clientEmail,

      acceptedPartnerId: acceptedPartnerId ?? this.acceptedPartnerId,
      acceptedPartnerName: acceptedPartnerName ?? this.acceptedPartnerName,
      acceptedPartnerPhone: acceptedPartnerPhone ?? this.acceptedPartnerPhone,
      acceptedAt: acceptedAt ?? this.acceptedAt,

      workDate: workDate ?? this.workDate,
      workTime: workTime ?? this.workTime,

      locationId: locationId ?? this.locationId,
      pincode: pincode ?? this.pincode,

      subTotal: subTotal ?? this.subTotal,
      visitingFee: visitingFee ?? this.visitingFee,
      platformFee: platformFee ?? this.platformFee,
      total: total ?? this.total,

      workStatus: workStatus ?? this.workStatus,
      customerPayment: customerPayment ?? this.customerPayment,
      partnerPayment: partnerPayment ?? this.partnerPayment,

      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledBy: cancelledBy ?? this.cancelledBy,
      cancelledAt: cancelledAt ?? this.cancelledAt,

      secondaryName: secondaryName ?? this.secondaryName,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,

      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    cartId,
    bookingOrderId,

    clientId,
    clientName,
    clientPhone,
    clientEmail,

    acceptedPartnerId,
    acceptedPartnerName,
    acceptedPartnerPhone,
    acceptedAt,

    workDate,
    workTime,

    locationId,
    pincode,

    subTotal,
    visitingFee,
    platformFee,
    total,

    workStatus,
    customerPayment,
    partnerPayment,

    cancellationReason,
    cancelledBy,
    cancelledAt,

    secondaryName,
    fullAddress,
    latitude,
    longitude,

    createdAt,
  ];
}
