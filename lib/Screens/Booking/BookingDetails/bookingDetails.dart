import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/api.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/BookingDetailsModel.dart';
import 'package:okji/Screens/Booking/BookingDetails/bookingDetailsBoc.dart';
import 'package:okji/CashfreeService/cashfreeService.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class BookingDetails extends StatefulWidget {
  final int booking;

  const BookingDetails({super.key, required this.booking});

  @override
  State<BookingDetails> createState() => _BookingDetailsState();
}

class _BookingDetailsState extends State<BookingDetails> {
  final BookingDetailsBloc bookingDetailsBloc = BookingDetailsBloc();

  bool isLoading = false;
  bool isVerifying = false;
  BookingDetailsModel bookingDetails = BookingDetailsModel.object();

  String cancelStatus = 'cancel';

  @override
  void initState() {
    super.initState();
    bookingDetailsBloc.add(BookingDetailsLoadEvent(widget.booking));
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    String cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '').trim();
    if (cleanPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Partner phone number is not available',
            style: GoogleFonts.poppins(
              fontSize: 14 / Constant.getTextScale(context),
            ),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final Uri launchUri = Uri.parse('tel:$cleanPhone');

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri, mode: LaunchMode.platformDefault);
      } else {
        await launchUrl(
          launchUri,
          mode: LaunchMode.externalNonBrowserApplication,
        );
      }
    } catch (e) {
      try {
        await launchUrl(launchUri);
      } catch (err) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Could not launch dialer for $cleanPhone',
                style: GoogleFonts.poppins(
                  fontSize: 14 / Constant.getTextScale(context),
                ),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => bookingDetailsBloc,
      child: BlocListener<BookingDetailsBloc, BookingDetailsState>(
        listener: (context, state) {
          if (state is BookingDetailsLoadingState) {
            setState(() => isLoading = true);
          }

          if (state is BookingDetailsLoadedState) {
            setState(() {
              isLoading = false;
              bookingDetails = state.bookingDetails;
            });
          }

          if (state is PaymentSessionLoadedState) {
            setState(() => isLoading = false);

            CashfreeService.openPayment(
              session: state.paymentSession,
              // ─── Called on ANY SDK outcome: SUCCESS / PENDING / USER_DROPPED / FAILED ───
              onAnyResult: (orderId) {
                bookingDetailsBloc.add(VerifyPaymentEvent(orderId));
              },
            );
          }

          // ─── Verify Payment States ────────────────────────────────
          if (state is VerifyPaymentLoadingState) {
            setState(() => isVerifying = true);
          }

          if (state is PaymentVerifiedState) {
            setState(() => isVerifying = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Payment confirmed! Nearby partners have been notified.',
                  style: GoogleFonts.poppins(
                    fontSize: 14 / Constant.getTextScale(context),
                    color: Colors.white,
                  ),
                ),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
              ),
            );
            bookingDetailsBloc.add(BookingDetailsLoadEvent(widget.booking));
          }

          if (state is BookingRefundSuccessState) {
            setState(() {
              isLoading = false;
              isVerifying = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Booking cancelled and refund initiated successfully.',
                  style: GoogleFonts.poppins(
                    fontSize: 14 / Constant.getTextScale(context),
                    color: Colors.white,
                  ),
                ),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
              ),
            );
          }

          if (state is PaymentVerifyErrorState) {
            setState(() {
              isLoading = false;
              isVerifying = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: GoogleFonts.poppins(
                    fontSize: 14 / Constant.getTextScale(context),
                    color: Colors.white,
                  ),
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
            bookingDetailsBloc.add(BookingDetailsLoadEvent(widget.booking));
          }
        },
        child: Scaffold(
          backgroundColor: bgColor,
          bottomNavigationBar: isLoading || isVerifying ? null : bottomButton(),
          body: SafeArea(
            child: isLoading || isVerifying
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: primaryRed),
                        const SizedBox(height: 16),
                        Text(
                          isVerifying ? 'Confirming payment...' : 'Loading...',
                          style: GoogleFonts.poppins(
                            fontSize: 14 / Constant.getTextScale(context),
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                        child: headerWidget(context),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              partnerBox(),
                              const SizedBox(height: 14),
                              addressBox(),
                              const SizedBox(height: 22),
                              sectionTitle("SERVICE DETAILS"),
                              const SizedBox(height: 12),
                              servicesCard(),
                              const SizedBox(height: 22),
                              paymentSummary(),
                              if (bookingDetails.canViewReceipt) ...[
                                const SizedBox(height: 18),
                                billReceiptCard(),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget headerWidget(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cardBg,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor),
            ),
            child: const Icon(Icons.chevron_left, size: 24, color: textDark),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "BOOKING",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: textGrey,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "Order Details",
              style: GoogleFonts.dmSerifDisplay(fontSize: 22, color: textDark),
            ),
          ],
        ),
      ],
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: textGrey,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget partnerBox() {
    final bool hasPartner = bookingDetails.acceptedPartnerId > 0 &&
        (bookingDetails.acceptedPartnerName ?? '').trim().isNotEmpty;
    final bool isPaid =
        bookingDetails.customerPayment.toLowerCase() == 'received';
    final bool isCancelled =
        bookingDetails.workStatus.toLowerCase() == 'cancel';

    final String partnerName = hasPartner
        ? bookingDetails.acceptedPartnerName!
        : isCancelled
            ? "Booking Cancelled"
            : isPaid
                ? "Assigning Partner..."
                : "Awaiting Payment";
    final String initial = partnerName.trim().isNotEmpty
        ? partnerName.trim()[0].toUpperCase()
        : "P";
    final String partnerPhone =
        hasPartner ? bookingDetails.acceptedPartnerPhone : '';
    final String partnerSubtitle = hasPartner
        ? partnerPhone
        : isCancelled
            ? (bookingDetails.cancellationReason ?? 'Cancelled')
            : isPaid
                ? "Partners notified • Waiting for acceptance"
                : "Complete payment to notify nearby partners";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: primaryRed,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: GoogleFonts.poppins(
                      fontSize: 18 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "PARTNER",
                      style: GoogleFonts.poppins(
                        fontSize: 11 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w800,
                        color: textGrey,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      partnerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 16 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    if (partnerSubtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        partnerSubtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: textGrey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasPartner && partnerPhone.isNotEmpty)
                InkWell(
                  onTap: () => _makePhoneCall(partnerPhone),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xffFEE2E2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.phone_in_talk_rounded,
                          color: primaryRed,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Call",
                          style: GoogleFonts.poppins(
                            fontSize: 12 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w800,
                            color: primaryRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: borderColor, height: 1, thickness: 1),
          const SizedBox(height: 14),
          scheduleRow(),
        ],
      ),
    );
  }

  Widget addressBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xffFDF0F0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: primaryRed,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Customer Location",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: textGrey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  bookingDetails.fullAddress ?? "Location not available",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget scheduleRow() {
    return Row(
      children: [
        Expanded(
          child: scheduleItem(
            icon: Icons.calendar_today_outlined,
            value: formatDate(bookingDetails.workDate),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: scheduleItem(
            icon: Icons.access_time_rounded,
            value: formatTime(bookingDetails.workTime),
          ),
        ),
      ],
    );
  }

  Widget scheduleItem({required IconData icon, required String value}) {
    return Row(
      children: [
        Icon(icon, color: primaryRed, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget servicesCard() {
    if (bookingDetails.items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: const Text(
          "No service found",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textGrey,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bookingDetails.items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = bookingDetails.items[index];

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: item.serviceImagePath != null
                    ? CachedNetworkImage(
                        imageUrl: item.serviceImagePath!,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => imagePlaceHolder(index),
                        errorWidget: (_, __, ___) => imagePlaceHolder(index),
                      )
                    : imagePlaceHolder(index),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.serviceName ?? "Unknown Service",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Qty: ${item.qty}   Price: ₹${item.price}",
                      style: GoogleFonts.poppins(
                        fontSize: 13 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w400,
                        color: textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                "₹${item.price}",
                style: GoogleFonts.poppins(
                  fontSize: 15 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                  color: textDark,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget imagePlaceHolder(int index) {
    final List<Color> bgColors = [
      const Color(0xffFFF7ED),
      const Color(0xffEFF6FF),
      const Color(0xffFDF2F8),
      const Color(0xffF3F4F6),
    ];
    final List<IconData> icons = [
      Icons.electric_bolt_rounded,
      Icons.cyclone_rounded,
      Icons.palette_outlined,
      Icons.receipt_long_rounded,
    ];
    final List<Color> iconColors = [
      const Color(0xffF97316),
      const Color(0xff3B82F6),
      const Color(0xffEC4899),
      const Color(0xff6B7280),
    ];

    final colorBg = bgColors[index % bgColors.length];
    final iconData = icons[index % icons.length];
    final iconColor = iconColors[index % iconColors.length];

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colorBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(iconData, color: iconColor, size: 22),
    );
  }

  Widget paymentSummary() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xff121212),
            child: const Text(
              "PRICE BREAKDOWN",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xff8E8D8A),
                letterSpacing: 0.8,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                paymentRow("Subtotal", bookingDetails.subTotal),
                if (bookingDetails.visitingFee > 0) ...[
                  const SizedBox(height: 12),
                  paymentRow("Visiting Charge", bookingDetails.visitingFee),
                ],
                if (bookingDetails.platformFee > 0) ...[
                  const SizedBox(height: 12),
                  paymentRow("Platform Charge", bookingDetails.platformFee),
                ],
                if (bookingDetails.visitingFee > 0 ||
                    bookingDetails.platformFee > 0) ...[
                  const SizedBox(height: 12),
                  const Divider(color: borderColor, thickness: 1),
                  const SizedBox(height: 12),
                  paymentRow("Total", bookingDetails.total, isTotal: true),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _previewBillReceipt() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final previewUrl =
        '${AppConstants.appApiLink}/bookings/${widget.booking}/receipt/preview?token=${Uri.encodeComponent(token)}';

    if (!mounted) return;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (request.url.contains('/receipt/download')) {
              _downloadBillReceiptPdf();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(previewUrl));

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            title: Text(
              'Bill Receipt',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: textDark,
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: _downloadBillReceiptPdf,
                icon: const Icon(Icons.download_rounded, color: primaryRed, size: 18),
                label: Text(
                  'Download PDF',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: primaryRed,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(child: WebViewWidget(controller: controller)),
        ),
      ),
    );
  }

  Future<void> _downloadBillReceiptPdf() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final downloadUrl = Uri.parse(
      '${AppConstants.appApiLink}/bookings/${widget.booking}/receipt/download?token=${Uri.encodeComponent(token)}',
    );
    try {
      await launchUrl(downloadUrl, mode: LaunchMode.externalApplication);
    } catch (_) {
      await launchUrl(downloadUrl);
    }
  }

  Widget billReceiptCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xffFDF0F0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: primaryRed,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "BILL RECEIPT & INVOICE",
                      style: GoogleFonts.poppins(
                        fontSize: 11 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w800,
                        color: textGrey,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Preview or download your official PDF receipt",
                      style: GoogleFonts.poppins(
                        fontSize: 12.5 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _previewBillReceipt,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textDark,
                    side: const BorderSide(color: borderColor, width: 1.4),
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 18, color: textDark),
                  label: Text(
                    "Preview",
                    style: GoogleFonts.poppins(
                      fontSize: 12.5 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                      color: textDark,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _downloadBillReceiptPdf,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryRed,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 18, color: Colors.white),
                  label: Text(
                    "Download PDF",
                    style: GoogleFonts.poppins(
                      fontSize: 12.5 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget paymentRow(String title, double amount, {bool isTotal = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: (isTotal ? 15 : 14) / Constant.getTextScale(context),
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: isTotal ? textDark : textGrey,
            ),
          ),
        ),
        Text(
          "₹${formatAmount(amount)}",
          style: GoogleFonts.poppins(
            fontSize: (isTotal ? 16 : 14) / Constant.getTextScale(context),
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: textDark,
          ),
        ),
      ],
    );
  }

  Widget bottomButton() {
    final String cleanWorkStatus = bookingDetails.workStatus
        .toLowerCase()
        .replaceAll(RegExp(r'[\s_-]'), '');

    final String cleanPaymentStatus = bookingDetails.customerPayment
        .toLowerCase()
        .replaceAll(RegExp(r'[\s_-]'), '');

    final bool isPaid = cleanPaymentStatus == 'received';
    final bool isCancelledOrClosed =
        cleanWorkStatus == 'cancel' || cleanWorkStatus == 'close';

    final bool isPaymentClickable = !isPaid && !isCancelledOrClosed;
    final bool isCancelClickable =
        !isCancelledOrClosed &&
        ['paymentpending', 'pending', 'review', 'active'].contains(
          cleanWorkStatus,
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(color: bgColor),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPaymentClickable
                      ? primaryRed
                      : isPaid
                          ? Colors.green.shade600
                          : Colors.grey.shade300,
                  disabledBackgroundColor: isPaid
                      ? Colors.green.shade600
                      : Colors.grey.shade300,
                  minimumSize: const Size(double.infinity, 50),
                  elevation: isPaymentClickable ? 4 : 0,
                  shadowColor: isPaymentClickable
                      ? primaryRed.withValues(alpha: 0.25)
                      : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: isPaymentClickable
                    ? () {
                        bookingDetailsBloc.add(PaymentEvent(widget.booking));
                      }
                    : null,
                child: Text(
                  isPaid
                      ? "Paid (₹${formatAmount(bookingDetails.total)})"
                      : "Pay / Retry (₹${formatAmount(bookingDetails.total)})",
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    color: (isPaymentClickable || isPaid)
                        ? Colors.white
                        : Colors.grey.shade600,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCancelClickable
                      ? Colors.white
                      : Colors.grey.shade100,
                  disabledBackgroundColor: Colors.grey.shade100,
                  minimumSize: const Size(double.infinity, 50),
                  elevation: 0,
                  side: BorderSide(
                    color: isCancelClickable
                        ? primaryRed
                        : Colors.grey.shade300,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: isCancelClickable
                    ? () {
                        if (isPaid) {
                          bookingDetailsBloc.add(
                            RefundBookingPaymentEvent(
                              widget.booking,
                              'Cancelled and refund requested by customer',
                            ),
                          );
                        } else {
                          bookingDetailsBloc.add(
                            BookingDetailsCancelEvent(
                              widget.booking,
                              cancelStatus,
                            ),
                          );
                        }
                      }
                    : null,
                child: Text(
                  isPaid ? "Cancel & Refund" : "Cancel Booking",
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    color: isCancelClickable
                        ? primaryRed
                        : Colors.grey.shade400,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String formatAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(1);
  }

  String formatDate(String date) {
    if (date.isEmpty) return "29 Jul 2026";

    try {
      final DateTime parsedDate = DateTime.parse(date);
      final List<String> months = [
        "Jan",
        "Feb",
        "Mar",
        "Apr",
        "May",
        "Jun",
        "Jul",
        "Aug",
        "Sep",
        "Oct",
        "Nov",
        "Dec",
      ];

      return "${parsedDate.day} ${months[parsedDate.month - 1]} ${parsedDate.year}";
    } catch (e) {
      return date;
    }
  }

  String formatTime(String time) {
    if (time.isEmpty) return "10:00 AM";

    try {
      final parts = time.split(":");
      int hour = int.parse(parts[0]);
      final minute = parts[1];

      final period = hour >= 12 ? "PM" : "AM";
      hour = hour % 12;
      if (hour == 0) hour = 12;

      return "$hour:$minute $period";
    } catch (e) {
      return time;
    }
  }
}
