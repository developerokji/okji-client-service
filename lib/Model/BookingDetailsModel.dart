// import 'package:okji/Model/BookingServiceModel.dart';
//
// class BookingDetailsModel {
//   final int id;
//   final int cartId;
//   final String bookingOrderId;
//   final int clientId;
//   final String clientName;
//   final String clientPhone;
//   final String clientEmail;
//   final int acceptedPartnerId;
//   final String? acceptedPartnerName;
//   final String acceptedPartnerPhone;
//   final String acceptedAt;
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
//   final String? cancellationReason;
//   final String? cancelledBy;
//   final String? cancelledAt;
//   final String createdAt;
//   final List<BookingServiceModel> items;
//
//   BookingDetailsModel({
//     required this.id,
//     required this.cartId,
//     required this.bookingOrderId,
//     required this.clientId,
//     required this.clientName,
//     required this.clientPhone,
//     required this.clientEmail,
//     required this.acceptedPartnerId,
//     this.acceptedPartnerName,
//     required this.acceptedPartnerPhone,
//     required this.acceptedAt,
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
//     this.cancellationReason,
//     this.cancelledBy,
//     this.cancelledAt,
//     required this.createdAt,
//     required this.items,
//   });
//
//   factory BookingDetailsModel.fromJson(Map<String, dynamic> json) {
//     return BookingDetailsModel(
//       id: json['id'] ?? 0,
//       cartId: json['cartId'] ?? 0,
//       bookingOrderId: json['bookingOrderId'] ?? '',
//       clientId: json['clientId'] ?? 0,
//       clientName: json['clientName'] ?? '',
//       clientPhone: json['clientPhone'] ?? '',
//       clientEmail: json['clientEmail'] ?? '',
//       acceptedPartnerId:
//           json['acceptedPartnerId'] ?? json['accepted_partner_id'] ?? 0,
//       acceptedPartnerName:
//           json['acceptedPartnerName']?.toString() ??
//           json['accepted_partner_name']?.toString() ??
//           json['partnerName']?.toString() ??
//           json['partner_name']?.toString() ??
//           (json['acceptedPartner'] is Map
//               ? json['acceptedPartner']['name']?.toString()
//               : null) ??
//           (json['partner'] is Map ? json['partner']['name']?.toString() : null),
//       acceptedPartnerPhone:
//           json['acceptedPartnerPhone']?.toString() ??
//           json['accepted_partner_phone']?.toString() ??
//           json['partnerPhone']?.toString() ??
//           json['partner_phone']?.toString() ??
//           (json['acceptedPartner'] is Map
//               ? json['acceptedPartner']['phone']?.toString()
//               : null) ??
//           (json['partner'] is Map
//               ? json['partner']['phone']?.toString()
//               : null) ??
//           '',
//       acceptedAt: json['acceptedAt'] ?? '',
//       workDate: json['workDate'] ?? '',
//       workTime: json['workTime'] ?? '',
//       locationId: json['locationId'] ?? 0,
//       locationName: json['locationName'],
//       subTotal: (json['subTotal'] ?? 0).toDouble(),
//       visitingFee: (json['visitingFee'] ?? 0).toDouble(),
//       platformFee: (json['platformFee'] ?? 0).toDouble(),
//       total: (json['total'] ?? 0).toDouble(),
//       workStatus: json['workStatus'] ?? '',
//       customerPayment: json['customerPayment'] ?? '',
//       partnerPayment: json['partnerPayment'] ?? '',
//       cancellationReason: json['cancellationReason'],
//       cancelledBy: json['cancelledBy'],
//       cancelledAt: json['cancelledAt'],
//       createdAt: json['createdAt'] ?? '',
//       items: json['items'] == null
//           ? []
//           : List<BookingServiceModel>.from(
//               json['items'].map((x) => BookingServiceModel.fromJson(x)),
//             ),
//     );
//   }
//
//   factory BookingDetailsModel.object() {
//     return BookingDetailsModel(
//       id: 0,
//       cartId: 0,
//       bookingOrderId: '',
//       clientId: 0,
//       clientName: '',
//       clientPhone: '',
//       clientEmail: '',
//       acceptedPartnerId: 0,
//       acceptedPartnerName: null,
//       acceptedPartnerPhone: '',
//       acceptedAt: '',
//       workDate: '',
//       workTime: '',
//       locationId: 0,
//       locationName: null,
//       subTotal: 0,
//       visitingFee: 0,
//       platformFee: 0,
//       total: 0,
//       workStatus: '',
//       customerPayment: '',
//       partnerPayment: '',
//       cancellationReason: null,
//       cancelledBy: null,
//       cancelledAt: null,
//       createdAt: '',
//       items: [],
//     );
//   }
// }

import 'package:okji/Model/BookingServiceModel.dart';

class BookingDetailsModel {
  final int id;
  final int cartId;
  final String bookingOrderId;
  final int clientId;
  final String clientName;
  final String clientPhone;
  final String clientEmail;

  final int acceptedPartnerId;
  final String? acceptedPartnerName;
  final String acceptedPartnerPhone;
  final String acceptedAt;

  final String workDate;
  final String workTime;

  final int locationId;
  final String? locationName;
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
  final bool canViewReceipt;

  final List<BookingServiceModel> items;

  BookingDetailsModel({
    required this.id,
    required this.cartId,
    required this.bookingOrderId,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    required this.clientEmail,
    required this.acceptedPartnerId,
    this.acceptedPartnerName,
    required this.acceptedPartnerPhone,
    required this.acceptedAt,
    required this.workDate,
    required this.workTime,
    required this.locationId,
    this.locationName,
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
    this.canViewReceipt = true,
    required this.items,
  });

  factory BookingDetailsModel.fromJson(Map<String, dynamic> json) {
    return BookingDetailsModel(
      id: json['id'] ?? 0,

      cartId: json['cartId'] ?? 0,

      bookingOrderId: json['bookingOrderId']?.toString() ?? '',

      clientId: json['clientId'] ?? 0,

      clientName: json['clientName']?.toString() ?? '',

      clientPhone: json['clientPhone']?.toString() ?? '',

      clientEmail: json['clientEmail']?.toString() ?? '',

      acceptedPartnerId:
          json['acceptedPartnerId'] ?? json['accepted_partner_id'] ?? 0,

      acceptedPartnerName:
          json['acceptedPartnerName']?.toString() ??
          json['accepted_partner_name']?.toString() ??
          json['partnerName']?.toString() ??
          json['partner_name']?.toString() ??
          (json['acceptedPartner'] is Map
              ? json['acceptedPartner']['name']?.toString()
              : null) ??
          (json['partner'] is Map ? json['partner']['name']?.toString() : null),

      acceptedPartnerPhone:
          json['acceptedPartnerPhone']?.toString() ??
          json['accepted_partner_phone']?.toString() ??
          json['partnerPhone']?.toString() ??
          json['partner_phone']?.toString() ??
          (json['acceptedPartner'] is Map
              ? json['acceptedPartner']['phone']?.toString()
              : null) ??
          (json['partner'] is Map
              ? json['partner']['phone']?.toString()
              : null) ??
          '',

      acceptedAt: json['acceptedAt']?.toString() ?? '',

      workDate: json['workDate']?.toString() ?? '',

      workTime: json['workTime']?.toString() ?? '',

      locationId: json['locationId'] ?? 0,

      locationName: json['locationName']?.toString(),

      pincode: json['pincode']?.toString(),

      subTotal: _toDouble(json['subTotal']),

      visitingFee: _toDouble(json['visitingFee']),

      platformFee: _toDouble(json['platformFee']),

      total: _toDouble(json['total']),

      workStatus: json['workStatus']?.toString() ?? '',

      customerPayment: json['customerPayment']?.toString() ?? '',

      partnerPayment: json['partnerPayment']?.toString() ?? '',

      cancellationReason: json['cancellationReason']?.toString(),

      cancelledBy: json['cancelledBy']?.toString(),

      cancelledAt: json['cancelledAt']?.toString(),

      secondaryName: json['secondaryName']?.toString(),

      fullAddress: json['fullAddress']?.toString(),

      latitude: json['latitude']?.toString(),

      longitude: json['longitude']?.toString(),

      createdAt: json['createdAt']?.toString() ?? '',

      canViewReceipt: json['canViewReceipt'] != false,

      items: json['items'] == null
          ? []
          : (json['items'] as List)
                .map(
                  (item) => BookingServiceModel.fromJson(
                    item as Map<String, dynamic>,
                  ),
                )
                .toList(),
    );
  }

  factory BookingDetailsModel.object() {
    return BookingDetailsModel(
      id: 0,
      cartId: 0,
      bookingOrderId: '',
      clientId: 0,
      clientName: '',
      clientPhone: '',
      clientEmail: '',
      acceptedPartnerId: 0,
      acceptedPartnerName: null,
      acceptedPartnerPhone: '',
      acceptedAt: '',
      workDate: '',
      workTime: '',
      locationId: 0,
      locationName: null,
      pincode: null,
      subTotal: 0,
      visitingFee: 0,
      platformFee: 0,
      total: 0,
      workStatus: '',
      customerPayment: '',
      partnerPayment: '',
      cancellationReason: null,
      cancelledBy: null,
      cancelledAt: null,
      secondaryName: null,
      fullAddress: null,
      latitude: null,
      longitude: null,
      createdAt: '',
      items: [],
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
