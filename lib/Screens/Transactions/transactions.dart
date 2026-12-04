import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/TransactionModel.dart';
import 'package:okji/Screens/Transactions/TransactionDetail/transactionDetail.dart';
import 'package:okji/Screens/Transactions/transactionsBloc.dart';
import 'package:shimmer/shimmer.dart';

class Transactions extends StatefulWidget {
  const Transactions({super.key});

  @override
  State<Transactions> createState() => _TransactionsState();
}

class _TransactionsState extends State<Transactions> {
  TransactionsBloc transactionsBloc = TransactionsBloc();

  bool isLoading = false;
  List<TransactionModel> transactions = [];
  String selectedTab = 'All';
  String searchQuery = '';

  final List<String> tabs = ['All', 'Success', 'Failed', 'Pending'];

  @override
  void initState() {
    super.initState();
    transactionsBloc.add(TransactionsLoadEvent());
  }

  @override
  void dispose() {
    transactionsBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => transactionsBloc,
      child: BlocListener<TransactionsBloc, TransactionsState>(
        listener: (context, state) {
          if (state is TransactionsLoadingState) {
            setState(() => isLoading = true);
          }
          if (state is TransactionsLoadedState) {
            setState(() {
              isLoading = false;
              transactions = state.transactions;
            });
          }
          if (state is TransactionsErrorState) {
            setState(() => isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Something went wrong. Please try again.',
                  style: GoogleFonts.poppins(color: cardBg),
                ),
                backgroundColor: primaryRed,
              ),
            );
          }
        },
        child: BlocBuilder<TransactionsBloc, TransactionsState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: bgColor,
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _buildSearchBar(),
                    _buildTabs(),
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Transactions',
            style: GoogleFonts.poppins(
              fontSize: 24 / Constant.getTextScale(context),
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              padding: const EdgeInsets.all(10),
              child: Icon(
                Icons.notifications_outlined,
                size: 20,
                color: textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Search Bar ───────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(Icons.search, color: textGrey, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search by ID or package...',
                  hintStyle: GoogleFonts.poppins(
                    color: textGrey,
                    fontSize: 13 / Constant.getTextScale(context),
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                style: GoogleFonts.poppins(
                  color: textDark,
                  fontSize: 13 / Constant.getTextScale(context),
                ),
                onChanged: (val) => setState(() => searchQuery = val),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Tabs ───────────────────
  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 0, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            final isSelected = selectedTab == tab;
            return GestureDetector(
              onTap: () => setState(() => selectedTab = tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? primaryRed : cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? primaryRed : borderColor,
                  ),
                ),
                child: Row(
                  children: [
                    if (tab != 'All') ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? cardBg : _tabDotColor(tab),
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      tab,
                      style: GoogleFonts.poppins(
                        fontSize: 13 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: isSelected ? cardBg : textDark,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _tabDotColor(String tab) {
    switch (tab) {
      case 'Success':
        return txnSuccessDot;
      case 'Failed':
        return txnFailedDot;
      case 'Pending':
        return txnPendingDot;
      default:
        return textGrey;
    }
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

    final filtered = transactions.where((txn) {
      final status = txn.paymentStatus.toLowerCase();
      final matchesTab =
          selectedTab == 'All' ||
          (selectedTab == 'Success' && status == 'success') ||
          (selectedTab == 'Failed' && status == 'failed') ||
          (selectedTab == 'Pending' && status == 'pending');

      final matchesSearch =
          txn.transactionId.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (txn.paymentMode ?? '').toLowerCase().contains(
            searchQuery.toLowerCase(),
          );

      return matchesTab && matchesSearch;
    }).toList();

    if (filtered.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            '${filtered.length} transaction${filtered.length == 1 ? '' : 's'}',
            style: GoogleFonts.poppins(
              fontSize: 12 / Constant.getTextScale(context),
              color: textGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filtered.length,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
            itemBuilder: (context, index) => _buildCard(filtered[index]),
          ),
        ),
      ],
    );
  }

  // ─── Shimmer ───────────────────
  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: borderColor,
      highlightColor: cardBg,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        height: 76,
      ),
    );
  }

  // ─── Card ───────────────────
  Widget _buildCard(TransactionModel txn) {
    final status = txn.paymentStatus.toLowerCase();

    Color statusBg;
    Color statusTextColor;
    Color statusDot;
    IconData statusIcon;

    switch (status) {
      case 'success':
        statusBg = txnSuccessBg;
        statusTextColor = txnSuccessText;
        statusDot = txnSuccessDot;
        statusIcon = Icons.check_circle_outline_rounded;
        break;
      case 'failed':
        statusBg = txnFailedBg;
        statusTextColor = txnFailedText;
        statusDot = txnFailedDot;
        statusIcon = Icons.cancel_outlined;
        break;
      case 'pending':
        statusBg = txnPendingBg;
        statusTextColor = txnPendingText;
        statusDot = txnPendingDot;
        statusIcon = Icons.schedule_rounded;
        break;
      default:
        statusBg = statusCompletedBg;
        statusTextColor = statusCompletedText;
        statusDot = statusCompletedDot;
        statusIcon = Icons.info_outline;
    }

    String formattedDate = '';
    try {
      final dt = DateTime.parse(txn.createdAt);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      formattedDate =
          '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      formattedDate = txn.createdAt;
    }

    final displayStatus = txn.paymentStatus.isNotEmpty
        ? txn.paymentStatus[0].toUpperCase() + txn.paymentStatus.substring(1)
        : 'Unknown';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TransactionDetail(transactionId: txn.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // ─── Status Icon ───
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(statusIcon, color: statusDot, size: 22),
                ),

                const SizedBox(width: 12),

                // ─── Info (payment method removed to avoid overlap) ───
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        txn.transactionId.isNotEmpty
                            ? txn.transactionId
                            : '#${txn.id}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 12,
                            color: textGrey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            formattedDate,
                            style: GoogleFonts.poppins(
                              fontSize: 11 / Constant.getTextScale(context),
                              color: textGrey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // ─── Status (top) + Amount (below) ───
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        displayStatus,
                        style: GoogleFonts.poppins(
                          fontSize: 10 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w600,
                          color: statusTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '₹${txn.finalPayment.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontSize: 15 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: textGrey, size: 18),
              ],
            ),
          ),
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
          Icon(Icons.receipt_long_outlined, size: 56, color: textGrey),
          const SizedBox(height: 12),
          Text(
            'No transactions found',
            style: GoogleFonts.poppins(
              fontSize: 15 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
              color: textGrey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try adjusting your filter or search',
            style: GoogleFonts.poppins(
              fontSize: 12 / Constant.getTextScale(context),
              color: textGrey,
            ),
          ),
        ],
      ),
    );
  }
}
