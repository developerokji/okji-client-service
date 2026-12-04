import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/TransactionModel.dart';
import 'package:okji/Screens/Transactions/TransactionDetail/transactionDetailBloc.dart';
import 'package:shimmer/shimmer.dart';

class TransactionDetail extends StatefulWidget {
  final int transactionId;
  const TransactionDetail({super.key, required this.transactionId});

  @override
  State<TransactionDetail> createState() => _TransactionDetailState();
}

class _TransactionDetailState extends State<TransactionDetail> {
  // ─── Fields ───────────────────────────────────────────────
  final TransactionDetailBloc _bloc = TransactionDetailBloc();
  bool isLoading = true;
  TransactionModel? transaction;

  // ─── Lifecycle ────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _bloc.add(TransactionDetailLoadEvent(widget.transactionId));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  // ─── Helpers ──────────────────────────────────────────────
  String _formatDate(String raw) {
    if (raw.isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw);
      const months = [
        '',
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
      return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  String _formatTime(String raw) {
    if (raw.isEmpty) return '—';
    try {
      final dt = DateTime.parse(raw);
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final min = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$min $period';
    } catch (_) {
      return raw;
    }
  }

  String _paymentModeLabel(String? mode) {
    if (mode == null || mode.isEmpty) return 'Online';
    switch (mode.toLowerCase()) {
      case 'upi':
        return 'UPI';
      case 'netbanking':
        return 'Net Banking';
      case 'card':
      case 'credit_card':
        return 'Credit Card';
      case 'debit_card':
        return 'Debit Card';
      case 'wallet':
        return 'Wallet';
      case 'cash':
        return 'Cash on Service';
      default:
        return mode.toUpperCase();
    }
  }

  void _copyToClipboard(String label, String value) {
    if (value.isEmpty || value == '—') return;
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: textDark,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          '$label copied to clipboard',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 12 / Constant.getTextScale(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _bloc,
      child: BlocListener<TransactionDetailBloc, TransactionDetailState>(
        listener: (context, state) {
          if (state is TransactionDetailLoadingState) {
            setState(() => isLoading = true);
          } else if (state is TransactionDetailLoadedState) {
            setState(() {
              isLoading = false;
              transaction = state.transaction;
            });
          } else if (state is TransactionDetailErrorState) {
            setState(() => isLoading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Something went wrong. Please try again.'),
              ),
            );
          }
        },
        child: BlocBuilder<TransactionDetailBloc, TransactionDetailState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: bgColor,
              body: isLoading
                  ? _buildShimmer()
                  : (transaction == null
                        ? _buildEmptyState()
                        : _buildContent()),
            );
          },
        ),
      ),
    );
  }

  // ─── Shimmer ──────────────────────────────────────────────
  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(height: 280, color: Colors.white),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 240,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'Transaction not found',
            style: GoogleFonts.poppins(
              fontSize: 16 / Constant.getTextScale(context),
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: appRedContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Go Back',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Content ──────────────────────────────────────────────
  Widget _buildContent() {
    final txn = transaction!;
    final status = txn.paymentStatus.toLowerCase();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Hero header
                _buildStatusHeader(txn, status),

                const SizedBox(height: 16),

                // Payment details card
                _buildPaymentDetailsCard(txn),

                const SizedBox(height: 16),

                // Timeline card
                _buildTimelineCard(txn, status),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // Bottom buttons (for failed/pending)
        if (status == 'failed' || status == 'pending') _buildBottomBar(),
      ],
    );
  }

  // ─── Widget 1: Status Header ──────────────────────────────
  Widget _buildStatusHeader(TransactionModel txn, String status) {
    Color headerBg;
    Color iconBg;
    Color iconColor;
    IconData headerIcon;
    String statusLabel;
    String statusMessage;
    Color statusBadgeBg;
    Color statusBadgeText;
    Color statusDot;

    final double displayAmount = txn.finalPayment > 0
        ? txn.finalPayment
        : txn.amount;

    if (status == 'success' || status == 'completed') {
      headerBg = txnDetailSuccessHeaderBg;
      iconBg = txnDetailSuccessIconBg;
      iconColor = txnDetailSuccessIconColor;
      headerIcon = Icons.check_rounded;
      statusLabel = 'Payment Successful';
      statusMessage = 'Your payment was processed successfully.';
      statusBadgeBg = txnDetailSuccessBadgeBg;
      statusBadgeText = txnDetailSuccessBadgeText;
      statusDot = txnDetailSuccessBadgeDot;
    } else if (status == 'failed') {
      headerBg = txnDetailFailedHeaderBg;
      iconBg = txnDetailFailedIconBg;
      iconColor = txnDetailFailedIconColor;
      headerIcon = Icons.close_rounded;
      statusLabel = 'Payment Failed';
      statusMessage = txn.error?.isNotEmpty == true
          ? txn.error!
          : 'Your payment could not be processed.';
      statusBadgeBg = txnDetailFailedBadgeBg;
      statusBadgeText = txnDetailFailedBadgeText;
      statusDot = txnDetailFailedBadgeDot;
    } else {
      // pending
      headerBg = txnDetailPendingHeaderBg;
      iconBg = txnDetailPendingIconBg;
      iconColor = txnDetailPendingIconColor;
      headerIcon = Icons.access_time_rounded;
      statusLabel = 'Payment Pending';
      statusMessage = 'Your transaction is being processed.';
      statusBadgeBg = txnDetailPendingBadgeBg;
      statusBadgeText = txnDetailPendingBadgeText;
      statusDot = txnDetailPendingBadgeDot;
    }

    return Container(
      width: double.infinity,
      color: headerBg,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          child: Column(
            children: [
              // App bar row
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Payment Receipt',
                    style: GoogleFonts.poppins(
                      fontSize: 17 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Icon circle
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: iconColor.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
                child: Icon(headerIcon, color: iconColor, size: 32),
              ),

              const SizedBox(height: 12),

              Text(
                'Amount Paid',
                style: GoogleFonts.poppins(
                  fontSize: 12 / Constant.getTextScale(context),
                  color: Colors.white70,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                '₹${displayAmount.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontSize: 34 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 12),

              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBadgeBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusDot.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusDot,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 12 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: statusBadgeText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Text(
                statusMessage,
                style: GoogleFonts.poppins(
                  fontSize: 11 / Constant.getTextScale(context),
                  color: statusBadgeText.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Widget 2: Payment Details Card ───────────────────────
  Widget _buildPaymentDetailsCard(TransactionModel txn) {
    final double displayAmount = txn.finalPayment > 0
        ? txn.finalPayment
        : txn.amount;

    final String packageTitle = txn.paymentFor.isNotEmpty
        ? txn.paymentFor.toUpperCase()
        : (txn.subscriptionId > 0
              ? 'SUBSCRIPTION'
              : (txn.bookingsId > 0 ? 'BOOKING' : 'SERVICE PAYMENT'));

    final String displayTxnId = txn.transactionId.isNotEmpty
        ? txn.transactionId
        : '#${txn.id}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Text(
                'TRANSACTION DETAILS',
                style: GoogleFonts.poppins(
                  fontSize: 11 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: textGrey,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            _divider(),
            _detailRow('Package', packageTitle, isBold: true),
            _divider(),
            _detailRow('Price', '₹${displayAmount.toStringAsFixed(0)}'),
            if (txn.visitingFee > 0) ...[
              _divider(),
              _detailRow(
                'Visiting Fee',
                '₹${txn.visitingFee.toStringAsFixed(0)}',
              ),
            ],
            if (txn.platformFee > 0) ...[
              _divider(),
              _detailRow(
                'Platform Fee',
                '₹${txn.platformFee.toStringAsFixed(0)}',
              ),
            ],
            if (txn.subscriptionId > 0) ...[
              _divider(),
              _detailRow('Subscription ID', '#${txn.subscriptionId}'),
            ],
            if (txn.bookingsId > 0) ...[
              _divider(),
              _detailRow('Booking ID', '#${txn.bookingsId}'),
            ],
            if (txn.email != null && txn.email!.isNotEmpty) ...[
              _divider(),
              _detailRow('Email', txn.email!),
            ],
            if (txn.phone != null && txn.phone!.isNotEmpty) ...[
              _divider(),
              _detailRow('Phone', txn.phone!),
            ],
            if (txn.createdAt.isNotEmpty) ...[
              _divider(),
              _detailRow('Payment Date', _formatDate(txn.createdAt)),
              _divider(),
              _detailRow('Payment Time', _formatTime(txn.createdAt)),
            ],
            if (txn.paymentMode != null && txn.paymentMode!.isNotEmpty) ...[
              _divider(),
              _detailRow('Payment Mode', _paymentModeLabel(txn.paymentMode)),
            ],
            _divider(),
            _detailRow(
              'Transaction ID',
              displayTxnId,
              isMonospace: true,
              smallText: true,
              canCopy: true,
            ),
            if (txn.gatewayOrderId.isNotEmpty) ...[
              _divider(),
              _detailRow(
                'Gateway Order ID',
                txn.gatewayOrderId,
                isMonospace: true,
                smallText: true,
                canCopy: true,
              ),
            ],
            if (txn.paymentStatus.isNotEmpty) ...[
              _divider(),
              _detailRow(
                'Payment Status',
                txn.paymentStatus.toUpperCase(),
                isBold: true,
                statusColor: txn.paymentStatus.toLowerCase() == 'success'
                    ? txnSuccessText
                    : (txn.paymentStatus.toLowerCase() == 'failed'
                          ? txnFailedText
                          : txnPendingText),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    bool isBold = false,
    bool isMonospace = false,
    bool smallText = false,
    bool canCopy = false,
    Color? statusColor,
  }) {
    return InkWell(
      onTap: canCopy ? () => _copyToClipboard(label, value) : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13 / Constant.getTextScale(context),
                color: textGrey,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: isMonospace
                          ? GoogleFonts.robotoMono(
                              fontSize:
                                  (smallText ? 11 : 13) /
                                  Constant.getTextScale(context),
                              color: textDark,
                              fontWeight: FontWeight.w500,
                            )
                          : GoogleFonts.poppins(
                              fontSize:
                                  (smallText ? 11 : 13) /
                                  Constant.getTextScale(context),
                              color:
                                  statusColor ??
                                  (isBold ? appRedContainer : textDark),
                              fontWeight: isBold
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                    ),
                  ),
                  if (canCopy) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.copy_rounded, size: 14, color: textGrey),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() =>
      Divider(height: 1, color: borderColor, indent: 16, endIndent: 16);

  // ─── Widget 3: Timeline Card ──────────────────────────────
  Widget _buildTimelineCard(TransactionModel txn, String status) {
    final String step1Time = txn.createdAt.isNotEmpty
        ? _formatTime(txn.createdAt)
        : 'Completed';
    final String step2Time = txn.createdAt.isNotEmpty
        ? _formatTime(txn.createdAt)
        : 'Completed';
    final String step3Time = txn.updatedAt.isNotEmpty
        ? _formatDate(txn.updatedAt)
        : (txn.createdAt.isNotEmpty ? _formatDate(txn.createdAt) : 'Completed');

    final List<_TimelineStep> steps;

    if (status == 'success' || status == 'completed') {
      steps = [
        _TimelineStep('Initiated', step1Time, _StepStatus.done),
        _TimelineStep('Processing', step2Time, _StepStatus.done),
        _TimelineStep('Completed', step3Time, _StepStatus.done),
      ];
    } else if (status == 'failed') {
      steps = [
        _TimelineStep('Initiated', step1Time, _StepStatus.done),
        _TimelineStep('Processing', step2Time, _StepStatus.done),
        _TimelineStep('Failed', step3Time, _StepStatus.failed),
      ];
    } else {
      // pending
      steps = [
        _TimelineStep('Initiated', step1Time, _StepStatus.done),
        _TimelineStep('Processing', null, _StepStatus.pending),
        _TimelineStep('Awaiting', null, _StepStatus.pending),
      ];
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'TRANSACTION TIMELINE',
                style: GoogleFonts.poppins(
                  fontSize: 11 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: textGrey,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: List.generate(steps.length, (i) {
                  final isLast = i == steps.length - 1;
                  return _buildTimelineItem(steps[i], isLast);
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(_TimelineStep step, bool isLast) {
    Color dotColor;
    Color lineColor;
    Color textColor;
    Widget dotChild;

    switch (step.status) {
      case _StepStatus.done:
        dotColor = txnSuccessText;
        lineColor = txnSuccessDot;
        textColor = textDark;
        dotChild = const Icon(Icons.check, color: Colors.white, size: 12);
        break;
      case _StepStatus.failed:
        dotColor = txnFailedText;
        lineColor = txnFailedDot;
        textColor = txnFailedText;
        dotChild = const Icon(Icons.close, color: Colors.white, size: 12);
        break;
      case _StepStatus.pending:
        dotColor = txnTimelinePendingDot;
        lineColor = txnTimelinePendingLine;
        textColor = textGrey;
        dotChild = const SizedBox.shrink();
        break;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dot + connector line
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
                child: Center(child: dotChild),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: lineColor,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          // Label + time
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    step.label,
                    style: GoogleFonts.poppins(
                      fontSize: 13 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  Text(
                    step.time ?? '—',
                    style: GoogleFonts.poppins(
                      fontSize: 12 / Constant.getTextScale(context),
                      color: step.time != null
                          ? textGrey
                          : txnTimelinePendingDot,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Bottom Bar ───────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                if (transaction != null) {
                  final text =
                      'Transaction ${transaction!.transactionId}: ₹${transaction!.finalPayment.toStringAsFixed(0)} - ${transaction!.paymentStatus.toUpperCase()}';
                  _copyToClipboard('Transaction Info', text);
                }
              },
              icon: const Icon(Icons.ios_share_outlined, size: 18),
              label: Text(
                'Share',
                style: GoogleFonts.poppins(
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: textDark,
                side: const BorderSide(color: borderColor, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                if (transaction != null) {
                  _copyToClipboard(
                    'Transaction ID',
                    transaction!.transactionId,
                  );
                }
              },
              icon: const Icon(
                Icons.copy_rounded,
                size: 18,
                color: Colors.white,
              ),
              label: Text(
                'Copy ID',
                style: GoogleFonts.poppins(
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: appRedContainer,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Timeline Helpers ──────────────────────────────────────────

enum _StepStatus { done, failed, pending }

class _TimelineStep {
  final String label;
  final String? time;
  final _StepStatus status;
  _TimelineStep(this.label, this.time, this.status);
}
