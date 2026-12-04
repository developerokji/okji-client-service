import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Model/ProfileModel.dart';
import 'package:okji/Screens/Address/address.dart';
import 'package:okji/Screens/Auth/Login/login.dart';
import 'package:okji/Screens/Cart/cart.dart';
import 'package:okji/Screens/Profile/HelpAndSupportWebView/helpSupportWebView.dart';
import 'package:okji/Screens/Profile/TermAndConditionWebView/termAndConditionWebView.dart';
import 'package:okji/Screens/Profile/UpdateProfile/updateProfile.dart';
import 'package:okji/Screens/Profile/profileBloc.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final ProfileBloc _profileBloc = ProfileBloc();
  bool _isLoading = false;
  ProfileModel _profileModel = ProfileModel.object();

  @override
  void initState() {
    super.initState();
    _profileBloc.add(ProfileLoadEvent());
  }

  @override
  void dispose() {
    _profileBloc.close();
    super.dispose();
  }

  // ─── Main Build ───────────────────
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _profileBloc,
      child: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) async {
          if (state is ProfileLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }

          if (state is ProfileLoadedState) {
            setState(() {
              _isLoading = false;
              _profileModel = state.profileModel;
            });

            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('name', _profileModel.name);
            await prefs.setString('email', _profileModel.mail);
            await prefs.setString('phone', _profileModel.phone);
            final bool isProfileCompleted =
                _profileModel.name.trim().isNotEmpty &&
                _profileModel.mail.trim().isNotEmpty;
            await prefs.setString(
              'isProfileCompleted',
              isProfileCompleted ? 'yes' : 'no',
            );
          }
        },
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: bgColor,
              body: SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: RefreshIndicator(
                        color: appRedContainer,
                        backgroundColor: cardBg,
                        onRefresh: () async {
                          _profileBloc.add(ProfileLoadEvent());
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          child:
                              _isLoading &&
                                  _profileModel.name.isEmpty &&
                                  _profileModel.phone.isEmpty
                              ? _buildShimmer(context)
                              : _buildContent(context),
                        ),
                      ),
                    ),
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
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Profile',
            style: GoogleFonts.poppins(
              color: textDark,
              fontSize: 20 / Constant.getTextScale(context),
              fontWeight: FontWeight.w700,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Cart()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Image.asset(
                'Images/cart.png',
                height: 20,
                width: 20,
                color: textDark,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Content ───────────────────
  Widget _buildContent(BuildContext context) {
    return Column(
      children: [
        _buildProfileCard(context),
        const SizedBox(height: 16),
        _buildMenuCard(context),
      ],
    );
  }

  // ─── Profile Card ───────────────────
  Widget _buildProfileCard(BuildContext context) {
    final bool hasName = _profileModel.name.trim().isNotEmpty;
    final bool hasMail = _profileModel.mail.trim().isNotEmpty;
    final bool isProfileComplete = hasName && hasMail;
    final String actionButtonText = isProfileComplete
        ? 'Edit Profile'
        : 'Update Profile';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: appRedContainer.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: _profileModel.avatar.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: _profileModel.avatar,
                      height: 76,
                      width: 76,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 76,
                        width: 76,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => Image.asset(
                        'Images/profile.png',
                        height: 76,
                        width: 76,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      'Images/profile.png',
                      height: 76,
                      width: 76,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // User Name
          Text(
            hasName ? _profileModel.name : 'Guest User',
            style: GoogleFonts.poppins(
              color: textDark,
              fontSize: 18 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),

          // Phone Number
          if (_profileModel.phone.trim().isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone_outlined, size: 14, color: textGrey),
                const SizedBox(width: 5),
                Text(
                  _profileModel.phone,
                  style: GoogleFonts.poppins(
                    color: textGrey,
                    fontSize: 13 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],

          // Email Address
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasMail ? Icons.email_outlined : Icons.info_outline_rounded,
                size: 14,
                color: hasMail ? textGrey : appRedContainer,
              ),
              const SizedBox(width: 5),
              Text(
                hasMail ? _profileModel.mail : 'Email not added',
                style: GoogleFonts.poppins(
                  color: hasMail ? textGrey : appRedContainer,
                  fontSize: 13 / Constant.getTextScale(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Action Button (Edit Profile vs Update Profile)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                PageTransition(
                  type: PageTransitionType.fade,
                  child: UpdateProfile(profileModel: _profileModel),
                ),
              ).then((_) {
                _profileBloc.add(ProfileLoadEvent());
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 9.0,
                horizontal: 22.0,
              ),
              decoration: BoxDecoration(
                color: appRedContainer,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: appRedContainer.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isProfileComplete
                        ? Icons.edit_outlined
                        : Icons.person_outline_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    actionButtonText,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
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

  // ─── Menu Options Card ───────────────────
  Widget _buildMenuCard(BuildContext context) {
    return Container(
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
      child: Column(
        children: [
          _buildMenuItem(
            context: context,
            icon: Icons.location_on_outlined,
            iconBgColor: const Color(0xFFFFF3E0),
            iconColor: const Color(0xFFFF9800),
            title: 'Saved Addresses',
            subtitle: 'Manage your delivery & service locations',
            onTap: () {
              Navigator.push(
                context,
                PageTransition(type: PageTransitionType.fade, child: Address()),
              );
            },
          ),
          const Divider(height: 1, thickness: 0.8, color: borderColor),
          _buildMenuItem(
            context: context,
            icon: Icons.support_agent_rounded,
            iconBgColor: const Color(0xFFE3F2FD),
            iconColor: const Color(0xFF1976D2),
            title: 'Help & Support',
            subtitle: 'Customer care, FAQs & assistance',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpSupportWebView()),
              );
            },
          ),
          const Divider(height: 1, thickness: 0.8, color: borderColor),
          _buildMenuItem(
            context: context,
            icon: Icons.shield_outlined,
            iconBgColor: const Color(0xFFE8F5E9),
            iconColor: const Color(0xFF388E3C),
            title: 'Terms & Conditions',
            subtitle: 'Privacy policy, T&C & legal details',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TermAndConditionWebView(),
                ),
              );
            },
          ),
          const Divider(height: 1, thickness: 0.8, color: borderColor),
          _buildMenuItem(
            context: context,
            icon: Icons.logout_rounded,
            iconBgColor: const Color(0xFFFFEBEE),
            iconColor: primaryRed,
            title: 'Logout',
            subtitle: 'Sign out from this device',
            isDestructive: true,
            onTap: () {
              _showLogoutConfirmation(context);
            },
          ),
        ],
      ),
    );
  }

  // ─── Menu Item Tile ───────────────────
  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: isDestructive ? primaryRed : textDark,
                      fontSize: 14 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: textGrey,
                      fontSize: 11 / Constant.getTextScale(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isDestructive ? primaryRed : textGrey,
            ),
          ],
        ),
      ),
    );
  }

  // ─── Shimmer Skeleton ───────────────────
  Widget _buildShimmer(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(
        children: [
          // Profile Card Skeleton
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  height: 76,
                  width: 76,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 18,
                  width: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 14,
                  width: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 14,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 36,
                  width: 130,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Menu Options Skeleton
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: List.generate(
                4,
                (index) => Padding(
                  padding: EdgeInsets.only(bottom: index < 3 ? 16.0 : 0),
                  child: Row(
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 14,
                              width: 120,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 10,
                              width: 180,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Logout Confirmation Modal ───────────────────
  void _showLogoutConfirmation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: cardBg,
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    color: primaryRed,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Logout',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 18 / Constant.getTextScale(context),
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Are you sure you want to logout from your account?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13 / Constant.getTextScale(context),
                    color: textGrey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: borderColor),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14 / Constant.getTextScale(context),
                            color: textDark,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryRed,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.clear();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Login(),
                              ),
                              (route) => false,
                            );
                          }
                        },
                        child: Text(
                          'Logout',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14 / Constant.getTextScale(context),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
