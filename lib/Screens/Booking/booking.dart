import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/BookingModel.dart';
import 'package:okji/Screens/Booking/BookingDetails/bookingDetails.dart';
import 'package:okji/Screens/Booking/bookingBoc.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';

class Booking extends StatefulWidget {
  const Booking({super.key});

  @override
  State<Booking> createState() => _BookingState();
}

class _BookingState extends State<Booking> {
  BookingBloc bookingBloc = BookingBloc();
  bool isLoading = false;
  List<BookingModel> bookingsModel = [];

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    bookingBloc.add(BookingLoadEvent());
  }

  @override
  void dispose() {
    bookingBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => bookingBloc,
      child: BlocListener<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingLoadingState) {
            setState(() => isLoading = true);
          }
          if (state is BookingLoadedState) {
            setState(() {
              isLoading = false;
              bookingsModel = state.bookingsModel;
            });
          }
          if (state is BookingErrorState) {
            setState(() => isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Something went wrong. Please try again.',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
                backgroundColor: primaryRed,
              ),
            );
          }
        },
        child: BlocBuilder<BookingBloc, BookingState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: bgColor,
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _buildSearchBar(),
                    const SizedBox(height: 16),
                    Expanded(child: _buildBody()),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Header ───────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MY',
            style: GoogleFonts.poppins(
              fontSize: 12 / Constant.getTextScale(context),
              color: textGrey,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
          Text(
            'Bookings',
            style: GoogleFonts.poppins(
              fontSize: 24 / Constant.getTextScale(context),
              color: textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Search Bar ───────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Row(
          children: [
            const Icon(Icons.search, color: textGrey),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search by ID, partner, or service...',
                  hintStyle: GoogleFonts.poppins(
                    color: textGrey,
                    fontSize: 14 / Constant.getTextScale(context),
                  ),
                  border: InputBorder.none,
                ),
                onChanged: (val) {
                  setState(() {
                    searchQuery = val;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Body ───────────────────
  Widget _buildBody() {
    if (isLoading) {
      return ListView.builder(
        itemCount: 5,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) => _buildShimmer(),
      );
    }

    List<BookingModel> filtered = bookingsModel.where((b) {
      bool matchesSearch =
          b.bookingOrderId.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (b.clientName ?? '').toLowerCase().contains(
            searchQuery.toLowerCase(),
          );
      return matchesSearch;
    }).toList();

    return RefreshIndicator(
      color: primaryRed,
      backgroundColor: Colors.white,
      onRefresh: () async {
        bookingBloc.add(BookingLoadEvent());
      },
      child: filtered.isEmpty
          ? LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: _buildEmptyState(),
                ),
              ),
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: filtered.length,
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
              itemBuilder: (context, index) => _buildCard(filtered[index]),
            ),
    );
  }

  // ─── Card ───────────────────
  Widget _buildCard(BookingModel booking) {
    final bool isPaid = booking.customerPayment.toLowerCase() == 'received';
    final bool isCancelled = booking.workStatus.toLowerCase() == 'cancel';
    String name = (booking.acceptedPartnerName != null &&
            booking.acceptedPartnerName!.trim().isNotEmpty)
        ? booking.acceptedPartnerName!
        : isCancelled
            ? 'Booking Cancelled'
            : isPaid
                ? 'Finding Partner...'
                : 'Payment Pending';
    String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    // Status Colors
    Color statusBg;
    Color statusText;
    Color statusDot;

    switch (booking.workStatus.toLowerCase()) {
      case 'scheduled':
        statusBg = statusScheduledBg;
        statusText = statusScheduledText;
        statusDot = statusScheduledDot;
        break;
      case 'active':
        statusBg = statusActiveBg;
        statusText = statusActiveText;
        statusDot = statusActiveDot;
        break;
      case 'completed':
        statusBg = statusCompletedBg;
        statusText = statusCompletedText;
        statusDot = statusCompletedDot;
        break;
      case 'cancelled':
        statusBg = statusCancelledBg;
        statusText = statusCancelledText;
        statusDot = statusCancelledDot;
        break;
      default:
        statusBg = statusCompletedBg;
        statusText = statusCompletedText;
        statusDot = statusCompletedDot;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageTransition(
            type: PageTransitionType.fade,
            child: BookingDetails(booking: booking.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: primaryRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: GoogleFonts.poppins(
                  color: primaryRed,
                  fontSize: 20 / Constant.getTextScale(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.poppins(
                            color: textDark,
                            fontSize: 15 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: statusDot,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              booking.workStatus.isNotEmpty
                                  ? booking.workStatus[0].toUpperCase() +
                                        booking.workStatus.substring(1)
                                  : 'Unknown',
                              style: GoogleFonts.poppins(
                                color: statusText,
                                fontSize: 11 / Constant.getTextScale(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.bookingOrderId,
                    style: GoogleFonts.poppins(
                      color: textGrey.withValues(alpha: 0.8),
                      fontSize: 12 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Date & Time
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: textGrey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            booking.workDate,
                            style: GoogleFonts.poppins(
                              color: textGrey,
                              fontSize: 13 / Constant.getTextScale(context),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.access_time, size: 14, color: textGrey),
                          const SizedBox(width: 4),
                          Text(
                            booking.workTime,
                            style: GoogleFonts.poppins(
                              color: textGrey,
                              fontSize: 13 / Constant.getTextScale(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Bottom Row (Service Name & Price)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Service Details',
                          style: GoogleFonts.poppins(
                            color: textGrey,
                            fontSize: 13 / Constant.getTextScale(context),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '₹${booking.total.toInt()}',
                            style: GoogleFonts.poppins(
                              color: textDark,
                              fontSize: 16 / Constant.getTextScale(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: primaryRed.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right,
                              color: primaryRed,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ───────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "No bookings found",
            style: GoogleFonts.poppins(
              color: Colors.grey.shade600,
              fontSize: 14 / Constant.getTextScale(context),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Shimmer ───────────────────
  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
