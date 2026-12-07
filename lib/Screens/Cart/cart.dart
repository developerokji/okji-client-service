import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/CartAddressModel.dart';
import 'package:okji/Model/CartItemModel.dart';
import 'package:okji/Model/CartModel.dart';
import 'package:okji/Model/CartSummaryModel.dart';
import 'package:okji/Model/DatesModel.dart';
import 'package:okji/Model/SlotModel.dart';
import 'package:okji/Screens/Address/address.dart';
import 'package:okji/Screens/Booking/BookingDetails/bookingDetails.dart';
import 'package:okji/Screens/BottomNavBar/bottomNavBar.dart';
import 'package:okji/Screens/Cart/cartBloc.dart';
import 'package:okji/CashfreeService/cashfreeService.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';

class Cart extends StatefulWidget {
  const Cart({super.key});

  @override
  State<Cart> createState() => _CartState();
}

class _CartState extends State<Cart> {
  final CartBloc _cartBloc = CartBloc();

  bool isLoading = false;
  bool isBottomLoading = false;
  bool isCreateBookingLoading = false;

  CartModel cartModel = CartModel.object();
  List<CartItemModel> cartItemsModel = [];
  CartSummaryModel cartSummaryModel = CartSummaryModel.object();
  DefaultAddressModel defaultAddressModel = DefaultAddressModel.object();

  List<DateModel> dateModel = [];
  List<AvailableSlotModel> slotsModel = [];

  int selectedDateIndex = 0;
  int selectedTimeIndex = -1;
  String selectedWorkDate = '';
  String slotTime = '';
  int currentCartId = 0;

  @override
  void initState() {
    super.initState();
    _cartBloc.add(CartLoadEvent());
  }

  @override
  void dispose() {
    _cartBloc.close();
    super.dispose();
  }

  void _navigateToAddress(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const Address()),
    ).then((_) {
      _cartBloc.add(CartLoadEvent());
    });
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: appRedContainer,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Build Method ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _cartBloc,
      child: BlocListener<CartBloc, CartState>(
        listener: (context, state) {
          if (state is CartLoadingState) {
            setState(() => isLoading = true);
          }

          if (state is CartLoadedState) {
            setState(() {
              isLoading = false;
              cartModel = state.cartModel;
              cartItemsModel = state.cartItemsModel;
              cartSummaryModel = state.cartSummaryModel;
              defaultAddressModel = state.defaultAddressModel;
              currentCartId = cartModel.id;
            });
          }

          if (state is CartDeleteServiceSuccessState ||
              state is CartDeleteSuccessState ||
              state is CartUpdateSuccessState) {
            setState(() => isLoading = false);
            _cartBloc.add(CartLoadEvent());
          }

          if (state is CartDeleteServiceErrorState ||
              state is CartDeleteErrorState ||
              state is CartUpdateErrorState) {
            setState(() => isLoading = false);
            _showErrorSnackBar(
              context,
              "Something went wrong. Please try again.",
            );
          }

          if (state is CartDatesLoadingState) {
            setState(() => isBottomLoading = true);
          }

          if (state is CartDatesLoadedState) {
            setState(() {
              isBottomLoading = false;
              dateModel = state.dateModel;
              selectedDateIndex = 0;
              selectedTimeIndex = -1;
              selectedWorkDate = '';
              slotTime = '';
              slotsModel.clear();

              if (dateModel.isNotEmpty) {
                selectedWorkDate = dateModel[0].date;
                _cartBloc.add(SlotsEvent(currentCartId, selectedWorkDate));
              }
            });

            _showSelectSlotBottomSheet(context);
          }

          if (state is CartDatesErrorState) {
            setState(() => isBottomLoading = false);
            _showErrorSnackBar(context, state.error);
          }

          if (state is CartSlotsLoadedState) {
            setState(() {
              slotsModel = state.slotModel;
              if (slotsModel.isNotEmpty) {
                selectedTimeIndex = 0;
                slotTime = slotsModel[0].workTime;
              } else {
                selectedTimeIndex = -1;
                slotTime = '';
              }
            });
          }

          if (state is CartSlotsErrorState) {
            setState(() {
              selectedTimeIndex = -1;
              slotTime = '';
              slotsModel.clear();
            });
          }

          if (state is CreateBookingPaymentSessionState) {
            setState(() => isLoading = false);
            CashfreeService.openPayment(
              session: state.paymentSession,
              onAnyResult: (orderId) {
                _cartBloc.add(CartVerifyPaymentEvent(state.bookingId, orderId));
              },
            );
          }

          if (state is CartVerifyPaymentLoadingState) {
            setState(() => isLoading = true);
          }

          if (state is CreateBookingSuccessState) {
            setState(() => isLoading = false);
            _showSuccessPopup(context);
          }

          if (state is CartPaymentFailedState) {
            setState(() => isLoading = false);
            _showPaymentFailedDialog(context, state.bookingId, state.reason);
          }
        },
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: bgColor,
              appBar: _buildHeader(context),
              body: SafeArea(child: _buildBody(context)),
              bottomNavigationBar: (isLoading || cartItemsModel.isEmpty)
                  ? null
                  : _buildBottomBar(context),
            );
          },
        ),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildHeader(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight + 8),
      child: Container(
        color: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: borderGrey1),
                      ),
                      child: const Icon(
                        Icons.chevron_left,
                        color: textDark,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'My Cart',
                    style: GoogleFonts.poppins(
                      color: textDark,
                      fontSize: 20 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (cartItemsModel.isNotEmpty && !isLoading)
                GestureDetector(
                  onTap: () {
                    _cartBloc.add(CartDeleteCartEvent());
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: appRedContainer.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.delete_sweep_outlined,
                          size: 16,
                          color: appRedContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Clear",
                          style: GoogleFonts.poppins(
                            color: appRedContainer,
                            fontSize: 12 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Body ──────────────────────────────────────────────────────────────────

  Widget _buildBody(BuildContext context) {
    if (isLoading) {
      return _buildShimmer(context);
    }

    if (cartItemsModel.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAddressCard(context),
            const SizedBox(height: 12),
            _buildEmptyState(context),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAddressCard(context),
          const SizedBox(height: 12),
          _buildCartList(context),
          const SizedBox(height: 16),
          _buildBillDetailsCard(context),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ─── Address Card ──────────────────────────────────────────────────────────

  Widget _buildAddressCard(BuildContext context) {
    final bool hasAddress =
        defaultAddressModel.id != 0 ||
        defaultAddressModel.address.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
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
      child: hasAddress
          ? _buildAddressDetails(context)
          : _buildNoAddressContent(context),
    );
  }

  Widget _buildNoAddressContent(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: primaryRed.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.add_location_alt_outlined,
            color: primaryRed,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "No Address Added",
                style: GoogleFonts.poppins(
                  fontSize: 14 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                  color: textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Add delivery address to place order",
                style: GoogleFonts.poppins(
                  fontSize: 12 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w400,
                  color: textGrey,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _navigateToAddress(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: appRedContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, color: Colors.white, size: 15),
                const SizedBox(width: 4),
                Text(
                  "Add address",
                  style: GoogleFonts.poppins(
                    fontSize: 12 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressDetails(BuildContext context) {
    final List<String> addressParts = [
      if (defaultAddressModel.houseFlat.trim().isNotEmpty)
        defaultAddressModel.houseFlat.trim(),
      if (defaultAddressModel.landmark.trim().isNotEmpty)
        defaultAddressModel.landmark.trim(),
      if (defaultAddressModel.address.trim().isNotEmpty)
        defaultAddressModel.address.trim(),
      if (defaultAddressModel.city.trim().isNotEmpty)
        defaultAddressModel.city.trim(),
      if (defaultAddressModel.state.trim().isNotEmpty)
        defaultAddressModel.state.trim(),
    ];

    final String addressText = addressParts.join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: primaryRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: primaryRed,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        (defaultAddressModel.tag.isNotEmpty
                                ? defaultAddressModel.tag
                                : "Delivery Address")
                            .toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 11 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w700,
                          color: primaryRed,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (defaultAddressModel.pincode.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    "(${defaultAddressModel.pincode})",
                    style: GoogleFonts.poppins(
                      fontSize: 12 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w500,
                      color: textGrey,
                    ),
                  ),
                ],
              ],
            ),
            GestureDetector(
              onTap: () => _navigateToAddress(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderGrey1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_location_alt_outlined,
                      color: primaryRed,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "Change address",
                      style: GoogleFonts.poppins(
                        fontSize: 12 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: primaryRed,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (defaultAddressModel.secondaryName.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            defaultAddressModel.secondaryName,
            style: GoogleFonts.poppins(
              fontSize: 13 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
              color: textDark,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          addressText,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 13 / Constant.getTextScale(context),
            fontWeight: FontWeight.w400,
            color: grayScaleText,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ─── Cart Items List ───────────────────────────────────────────────────────

  Widget _buildCartList(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Selected Services (${cartItemsModel.length})",
                style: GoogleFonts.poppins(
                  fontSize: 15 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ListView.separated(
            itemCount: cartItemsModel.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildCartItemCard(context, cartItemsModel[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(BuildContext context, CartItemModel item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 70,
              height: 70,
              color: bgColor,
              child: item.service.image.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: item.service.image,
                      fit: BoxFit.cover,
                      memCacheWidth: 140,
                      memCacheHeight: 140,
                      placeholder: (context, url) => Container(
                        color: borderGrey1,
                        child: const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: primaryRed,
                            ),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => const Icon(
                        Icons.broken_image_outlined,
                        color: textGrey,
                        size: 24,
                      ),
                    )
                  : const Icon(Icons.image_outlined, color: textGrey, size: 24),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.service.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14 / Constant.getTextScale(context),
                    color: textDark,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "₹${item.service.salePrice > 0 ? item.service.salePrice.toStringAsFixed(0) : item.service.price.toStringAsFixed(0)}",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 15 / Constant.getTextScale(context),
                    color: textDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  _cartBloc.add(CartDeleteServiceEvent(item.id));
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: primaryRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: primaryRed,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border.all(color: borderGrey1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (item.qty == 1) {
                          _cartBloc.add(CartDeleteServiceEvent(item.id));
                        } else {
                          _cartBloc.add(CartUpdateEvent(item.id, item.qty - 1));
                        }
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Icon(Icons.remove, size: 16, color: textDark),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        item.qty.toString(),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 13 / Constant.getTextScale(context),
                          color: textDark,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        _cartBloc.add(CartUpdateEvent(item.id, item.qty + 1));
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Icon(Icons.add, size: 16, color: textDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Bill Details Card ─────────────────────────────────────────────────────

  Widget _buildBillDetailsCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: textDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "Bill Summary",
                style: GoogleFonts.poppins(
                  fontSize: 15 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildBillRow(
            context,
            "Item Subtotal",
            "₹${cartSummaryModel.subtotal.toStringAsFixed(0)}",
          ),
          const SizedBox(height: 8),
          _buildBillRow(
            context,
            "Visiting Fee",
            "₹${cartSummaryModel.visitingFee.toStringAsFixed(0)}",
          ),
          const SizedBox(height: 8),
          _buildBillRow(
            context,
            "Platform Fee",
            "₹${cartSummaryModel.platformFee.toStringAsFixed(0)}",
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: borderColor, height: 1),
          ),
          _buildBillRow(
            context,
            "To Pay",
            "₹${cartSummaryModel.total.toStringAsFixed(0)}",
            isBold: true,
            amountColor: textDark,
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(
    BuildContext context,
    String title,
    String amount, {
    bool isBold = false,
    Color? amountColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            color: isBold ? textDark : textGrey,
            fontSize: (isBold ? 15 : 13) / Constant.getTextScale(context),
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          amount,
          style: GoogleFonts.poppins(
            color: amountColor ?? (isBold ? textDark : textDark),
            fontSize: (isBold ? 16 : 14) / Constant.getTextScale(context),
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ─── Bottom Navigation Bar ─────────────────────────────────────────────────

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TOTAL AMOUNT",
                    style: GoogleFonts.poppins(
                      fontSize: 11 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                      color: textGrey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    "₹${cartSummaryModel.total.toStringAsFixed(0)}",
                    style: GoogleFonts.poppins(
                      fontSize: 18 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w700,
                      color: textDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: appRedContainer,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: isBottomLoading
                      ? null
                      : () {
                          final bool hasAddress =
                              defaultAddressModel.id != 0 &&
                              defaultAddressModel.address.trim().isNotEmpty;
                          if (!hasAddress) {
                            _showErrorSnackBar(
                              context,
                              "Please add a delivery address to proceed.",
                            );
                            _navigateToAddress(context);
                            return;
                          }
                          _cartBloc.add(DatesEvent());
                        },
                  child: isBottomLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Continue Order",
                              style: GoogleFonts.poppins(
                                fontSize: 15 / Constant.getTextScale(context),
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Slot Selection Modal ──────────────────────────────────────────────────

  void _showSelectSlotBottomSheet(BuildContext context) {
    isCreateBookingLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        String bottomSheetError = "";

        return StatefulBuilder(
          builder: (context, setModalState) {
            void showBottomSheetError(String message) {
              setModalState(() {
                bottomSheetError = message;
              });

              Future.delayed(const Duration(seconds: 4), () {
                if (mounted) {
                  setModalState(() {
                    bottomSheetError = "";
                  });
                }
              });
            }

            return BlocConsumer<CartBloc, CartState>(
              bloc: _cartBloc,
              listener: (context, state) {
                if (state is CartSlotsLoadedState) {
                  setModalState(() {
                    slotsModel = state.slotModel;
                    if (slotsModel.isNotEmpty) {
                      selectedTimeIndex = 0;
                      slotTime = slotsModel[0].workTime;
                    } else {
                      selectedTimeIndex = -1;
                      slotTime = "";
                    }
                  });
                }

                if (state is CreateBookingLoadingState) {
                  setModalState(() {
                    isCreateBookingLoading = true;
                    bottomSheetError = "";
                  });
                }

                if (state is CreateBookingPaymentSessionState) {
                  setModalState(() {
                    isCreateBookingLoading = false;
                  });
                  if (Navigator.canPop(bottomSheetContext)) {
                    Navigator.pop(bottomSheetContext);
                  }
                }

                if (state is CreateBookingSuccessState) {
                  setModalState(() {
                    isCreateBookingLoading = false;
                  });
                  if (Navigator.canPop(bottomSheetContext)) {
                    Navigator.pop(bottomSheetContext);
                  }
                }

                if (state is CartPaymentFailedState) {
                  setModalState(() {
                    isCreateBookingLoading = false;
                  });
                  if (Navigator.canPop(bottomSheetContext)) {
                    Navigator.pop(bottomSheetContext);
                  }
                }

                if (state is CreateBookingErrorState) {
                  setModalState(() {
                    isCreateBookingLoading = false;
                  });
                  showBottomSheetError(state.error);
                }

                if (state is CartSlotsErrorState) {
                  setModalState(() {
                    isCreateBookingLoading = false;
                    selectedTimeIndex = -1;
                    slotTime = "";
                    slotsModel.clear();
                  });
                  showBottomSheetError(state.error);
                }
              },
              builder: (context, state) {
                return Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.90,
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            height: 4,
                            width: 48,
                            decoration: BoxDecoration(
                              color: borderGrey1,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Select Date & Time",
                              style: GoogleFonts.poppins(
                                fontSize: 18 / Constant.getTextScale(context),
                                fontWeight: FontWeight.w700,
                                color: textDark,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(bottomSheetContext),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 20,
                                  color: textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Choose Date",
                          style: GoogleFonts.poppins(
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 74,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: dateModel.length,
                            itemBuilder: (context, index) {
                              final isSelected = selectedDateIndex == index;
                              final dates = dateModel[index];

                              return GestureDetector(
                                onTap: () {
                                  setModalState(() {
                                    selectedDateIndex = index;
                                    selectedTimeIndex = -1;
                                    selectedWorkDate = dates.date;
                                    slotTime = "";
                                    slotsModel.clear();
                                    bottomSheetError = "";
                                  });

                                  _cartBloc.add(
                                    SlotsEvent(currentCartId, selectedWorkDate),
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 68,
                                  margin: const EdgeInsets.only(right: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryRed.withValues(alpha: 0.08)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryRed
                                          : borderColor,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        dates.dayName,
                                        style: GoogleFonts.poppins(
                                          fontSize:
                                              12 /
                                              Constant.getTextScale(context),
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? primaryRed
                                              : textGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        dates.dayNum.toString(),
                                        style: GoogleFonts.poppins(
                                          fontSize:
                                              16 /
                                              Constant.getTextScale(context),
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? primaryRed
                                              : textDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Choose Time Slot",
                          style: GoogleFonts.poppins(
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w600,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (state is CartSlotsLoadingState)
                          const Padding(
                            padding: EdgeInsets.all(28),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: primaryRed,
                              ),
                            ),
                          )
                        else if (slotsModel.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                "No slots available for this date",
                                style: GoogleFonts.poppins(
                                  fontSize: 13 / Constant.getTextScale(context),
                                  fontWeight: FontWeight.w500,
                                  color: textGrey,
                                ),
                              ),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: slotsModel.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  childAspectRatio: 2.6,
                                ),
                            itemBuilder: (context, index) {
                              final isSelected = selectedTimeIndex == index;
                              final slot = slotsModel[index];

                              return GestureDetector(
                                onTap: () {
                                  setModalState(() {
                                    selectedTimeIndex = index;
                                    slotTime = slot.workTime;
                                    bottomSheetError = "";
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryRed
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryRed
                                          : borderColor,
                                    ),
                                  ),
                                  child: Text(
                                    slot.label.isNotEmpty
                                        ? slot.label
                                        : slot.workTime,
                                    style: GoogleFonts.poppins(
                                      color: isSelected
                                          ? Colors.white
                                          : textDark,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontSize:
                                          12 / Constant.getTextScale(context),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 20),
                        if (bottomSheetError.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: appRedContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    bottomSheetError,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize:
                                          12 / Constant.getTextScale(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: appRedContainer,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: isCreateBookingLoading
                                ? null
                                : () {
                                    if (selectedWorkDate.isEmpty ||
                                        slotTime.isEmpty) {
                                      showBottomSheetError(
                                        "Please select date and time slot",
                                      );
                                      return;
                                    }

                                    setModalState(() {
                                      isCreateBookingLoading = true;
                                      bottomSheetError = "";
                                    });

                                    _cartBloc.add(
                                      CreateBookingEvent(
                                        currentCartId,
                                        selectedWorkDate,
                                        slotTime,
                                      ),
                                    );
                                  },
                            child: isCreateBookingLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    "Confirm & Pay",
                                    style: GoogleFonts.poppins(
                                      fontSize:
                                          15 / Constant.getTextScale(context),
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ─── Success Dialog ────────────────────────────────────────────────────────

  void _showSuccessPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 2), () {
          if (!context.mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            PageTransition(
              child: BottomNavBar(selectedIndex: 1),
              type: PageTransitionType.fade,
            ),
            (route) => false,
          );
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'Images/success.png',
                  width: 140,
                  height: 100,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 18),
                Text(
                  "Payment Confirmed!",
                  style: GoogleFonts.poppins(
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Your booking is confirmed and nearby partners have been notified.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPaymentFailedDialog(
    BuildContext context,
    int bookingId,
    String reason,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: appRedContainer.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: appRedContainer,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Payment Incomplete",
                  style: GoogleFonts.poppins(
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reason,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w400,
                    color: textGrey,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appRedContainer,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _cartBloc.add(CartRetryPaymentEvent(bookingId));
                    },
                    child: Text(
                      "Retry Payment Now",
                      style: GoogleFonts.poppins(
                        fontSize: 14 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      if (bookingId > 0) {
                        Navigator.pushReplacement(
                          context,
                          PageTransition(
                            type: PageTransitionType.fade,
                            child: BookingDetails(booking: bookingId),
                          ),
                        );
                      } else {
                        Navigator.of(context).pushAndRemoveUntil(
                          PageTransition(
                            child: BottomNavBar(selectedIndex: 1),
                            type: PageTransitionType.fade,
                          ),
                          (route) => false,
                        );
                      }
                    },
                    child: Text(
                      "View Order & Pay Later",
                      style: GoogleFonts.poppins(
                        fontSize: 13 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w600,
                        color: textDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              "Images/emptyRed.json",
              height: 180,
              width: 180,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(
              "Your Cart is Empty",
              style: GoogleFonts.poppins(
                fontSize: 18 / Constant.getTextScale(context),
                fontWeight: FontWeight.w700,
                color: textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Looks like you haven't added any services yet.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13 / Constant.getTextScale(context),
                fontWeight: FontWeight.w400,
                color: textGrey,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: appRedContainer,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "Explore Services",
                  style: GoogleFonts.poppins(
                    fontSize: 14 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Shimmer Loading ───────────────────────────────────────────────────────

  Widget _buildShimmer(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Address shimmer
              Container(
                height: 80,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 18,
                width: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              // Cart items shimmer
              ...List.generate(
                3,
                (_) => Container(
                  height: 90,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Bill summary shimmer
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
