import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/AddressModel.dart';
import 'package:okji/Screens/Address/AddAddress/addAddress.dart';
import 'package:okji/Screens/Address/EditAddress/editAddress.dart';
import 'package:okji/Screens/Address/addressBloc.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';

class Address extends StatefulWidget {
  const Address({super.key});

  @override
  State<Address> createState() => _AddressState();
}

class _AddressState extends State<Address> {
  bool isLoading = false;
  bool isDefaultLoading = false;
  int? updatingAddressId;

  List<AddressModel> addressModel = [];
  final AddressBloc addressBloc = AddressBloc();

  @override
  void initState() {
    super.initState();
    addressBloc.add(AddressLoadEvent());
  }

  @override
  void dispose() {
    addressBloc.close();
    super.dispose();
  }

  // ─── Build Method ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => addressBloc,
      child: BlocListener<AddressBloc, AddressState>(
        listener: (context, state) {
          if (state is AddressLoadingState) {
            isLoading = true;
          }

          if (state is AddressLoadedState) {
            isLoading = false;
            isDefaultLoading = false;
            updatingAddressId = null;
            addressModel = state.addressModel;
          }

          if (state is AddressDefaultLoadingState) {
            isDefaultLoading = true;
          }

          if (state is AddressDefaultSuccessState) {
            _showSuccessPopup(context);
            addressBloc.add(AddressLoadEvent());
          }

          if (state is AddressDefaultFailureState) {
            isDefaultLoading = false;
            updatingAddressId = null;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Something went wrong. Please try again.",
                  style: GoogleFonts.poppins(
                    color: whiteText,
                    fontSize: 14 / Constant.getTextScale(context),
                  ),
                ),
                backgroundColor: appRedContainer,
              ),
            );
          }
        },
        child: BlocBuilder<AddressBloc, AddressState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: bgColor,
              appBar: _buildHeader(context),
              body: SafeArea(
                child: _buildBody(context),
              ),
              bottomNavigationBar: SafeArea(
                child: _buildBottomBar(context),
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildHeader(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AppBar(
          surfaceTintColor: cardBg,
          backgroundColor: cardBg,
          automaticallyImplyLeading: false,
          elevation: 0,
          leading: Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: cardBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderGrey, width: 1),
                ),
                child: Icon(
                  Icons.chevron_left,
                  color: textDark,
                  size: 24,
                ),
              ),
            ),
          ),
          title: Text(
            'Saved Addresses',
            style: GoogleFonts.poppins(
              color: textDark,
              fontSize: 18 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
            ),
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

    if (addressModel.isEmpty) {
      return _buildEmptyState(context);
    }

    return _buildAddressList(context);
  }

  // ─── Address List ──────────────────────────────────────────────────────────

  Widget _buildAddressList(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: addressModel.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final address = addressModel[index];
        return _buildAddressCard(context, address);
      },
    );
  }

  // ─── Address Card ──────────────────────────────────────────────────────────

  Widget _buildAddressCard(BuildContext context, AddressModel address) {
    final bool isDefault = address.isDefault ?? false;
    final bool isUpdatingThis = isDefaultLoading && updatingAddressId == address.id;

    // Address Type details
    IconData typeIcon = Icons.location_on_outlined;
    String typeLabel = address.secondaryName?.isNotEmpty == true
        ? address.secondaryName!
        : (address.tag?.isNotEmpty == true ? address.tag! : 'Address');

    final String lowerLabel = typeLabel.toLowerCase();
    if (lowerLabel.contains('home')) {
      typeIcon = Icons.home_outlined;
    } else if (lowerLabel.contains('work') || lowerLabel.contains('office')) {
      typeIcon = Icons.business_outlined;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (!isDefault && !isDefaultLoading) {
            setState(() {
              updatingAddressId = address.id;
            });
            addressBloc.add(
              AddressDefaultEvent(
                addressId: address.id,
                isDefault: true,
              ),
            );
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDefault ? primaryRed : borderGrey,
              width: isDefault ? 1.5 : 1.0,
            ),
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
              // Card Top Header (Icon + Name + Default Badge + Edit Button)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDefault
                            ? primaryRed.withValues(alpha: 0.1)
                            : appLightGreyContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        typeIcon,
                        color: isDefault ? primaryRed : textDark,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              typeLabel,
                              style: GoogleFonts.poppins(
                                color: textDark,
                                fontSize: 15 / Constant.getTextScale(context),
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: statusActiveBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "DEFAULT",
                                style: GoogleFonts.poppins(
                                  color: statusActiveText,
                                  fontSize: 10 / Constant.getTextScale(context),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Edit Button
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            PageTransition(
                              type: PageTransitionType.fade,
                              child: EditAddress(addressModel: address),
                            ),
                          );
                          addressBloc.add(AddressLoadEvent());
                        },
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: appLightGreyContainer,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderGrey, width: 0.5),
                          ),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: textDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Address Body
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (address.houseFlat != null && address.houseFlat!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          address.houseFlat!,
                          style: GoogleFonts.poppins(
                            color: textDark,
                            fontSize: 13 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (address.landmark != null && address.landmark!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          "Near ${address.landmark!}",
                          style: GoogleFonts.poppins(
                            color: textGrey,
                            fontSize: 12 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    Text(
                      address.address,
                      style: GoogleFonts.poppins(
                        color: lightGreyText,
                        fontSize: 12 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${address.city}, ${address.state} - ${address.pincode}",
                      style: GoogleFonts.poppins(
                        color: textDark,
                        fontSize: 12 / Constant.getTextScale(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              Divider(height: 1, color: borderGrey.withValues(alpha: 0.6)),

              // Bottom UX Row: Explicit Default Address Selection Option
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    if (isUpdatingThis)
                      SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primaryRed,
                        ),
                      )
                    else
                      Icon(
                        isDefault
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 20,
                        color: isDefault ? primaryRed : textGrey,
                      ),
                    const SizedBox(width: 8),
                    Text(
                      isDefault
                          ? "Default delivery address"
                          : "Set as default delivery address",
                      style: GoogleFonts.poppins(
                        color: isDefault ? textDark : textGrey,
                        fontSize: 12 / Constant.getTextScale(context),
                        fontWeight: isDefault ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Shimmer ───────────────────────────────────────────────────────────────

  Widget _buildShimmer(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 16,
                      width: 120,
                      color: Colors.white,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 12,
                  width: double.infinity,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Container(
                  height: 12,
                  width: 200,
                  color: Colors.white,
                ),
                const SizedBox(height: 14),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                Container(
                  height: 14,
                  width: 160,
                  color: Colors.white,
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 72,
              color: textGrey,
            ),
            const SizedBox(height: 16),
            Text(
              "No Addresses Saved",
              style: GoogleFonts.poppins(
                color: textDark,
                fontSize: 18 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Add a delivery address to get your orders delivered seamlessly.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: textGrey,
                fontSize: 13 / Constant.getTextScale(context),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Bottom Bar ────────────────────────────────────────────────────────────

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: cardBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        height: 50,
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: appRedContainer,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddAddress()),
            );
            addressBloc.add(AddressLoadEvent());
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "Add New Address",
                style: GoogleFonts.poppins(
                  fontSize: 15 / Constant.getTextScale(context),
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Success Popup ─────────────────────────────────────────────────────────

  void _showSuccessPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.25),
      builder: (dialogContext) => const _SuccessPopupCard(),
    );
  }
}

class _SuccessPopupCard extends StatefulWidget {
  const _SuccessPopupCard();

  @override
  State<_SuccessPopupCard> createState() => _SuccessPopupCardState();
}

class _SuccessPopupCardState extends State<_SuccessPopupCard> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 170,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF23B26D),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                "Default Address\nUpdated",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 13 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


