import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okjihomeservice/Constant/colors.dart';
import 'package:okjihomeservice/Constant/constant.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhiteContainer,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            color: appWhiteContainer,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 2,
                offset: Offset(0, 1), // only bottom
              ),
            ],
          ),
          child: AppBar(
            surfaceTintColor: appWhiteContainer,
            backgroundColor: appWhiteContainer,
            automaticallyImplyLeading: false,
            elevation: 0,
            // remove default elevation
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Profile',
                  style: TextStyle(
                    color: appBlackContainer,
                    fontFamily: "BasisGrotesqueArabicPro",
                    fontSize: 18 / Constant.getTextScale(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // Navigator.push(
                    //   context,
                    //   PageTransition(
                    //     type: PageTransitionType.fade,
                    //     child: CartScreen(),
                    //   ),
                    // );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: borderGrey,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.shopping_cart,
                        color: appBlackContainer,
                        size: 22,
                      ),
                      // Image.asset('Images/vector.png', scale: 4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(children: [profileWidget(context), otherOptions()]),
      ),
    );
  }

  Widget profileWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 12),
          Center(
            child: Text(
              "Johnson Business LLP",
              style: GoogleFonts.urbanist(
                color: appBlackContainer,
                fontSize: 20 / Constant.getTextScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 12),
          Image.asset("Images/profile.png", height: 80, width: 80),
          SizedBox(height: 12),
          Text(
            "Johnson Jain",
            style: GoogleFonts.urbanist(
              color: appBlackContainer,
              fontSize: 18 / Constant.getTextScale(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            "9987667700",
            style: GoogleFonts.urbanist(
              color: appBlackContainer,
              fontSize: 16 / Constant.getTextScale(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget otherOptions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16),
      child: Container(
        decoration: BoxDecoration(
          color: appWhiteContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: appGreyBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 2,
              offset: Offset(0, 0),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  // Navigator.push(
                  //   context,
                  //   PageTransition(
                  //     type: PageTransitionType.fade,
                  //     child: WishlistScreen(),
                  //   ),
                  // );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset('Images/heart.png', width: 20, height: 20),
                        const SizedBox(width: 12),
                        Text(
                          'Address',
                          style: GoogleFonts.plusJakartaSans(
                            color: appBlackTextColor,
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: appBlackTextColor,
                    ),
                  ],
                ),
              ),
              Divider(height: 32, color: appGreyBorderColor),

              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset('Images/heart.png', width: 20, height: 20),
                        const SizedBox(width: 12),
                        Text(
                          'Help & Support',
                          style: GoogleFonts.plusJakartaSans(
                            color: appBlackTextColor,
                            fontSize: 14 / Constant.getTextScale(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: appBlackTextColor,
                    ),
                  ],
                ),
              ),
              Divider(height: 32, color: appGreyBorderColor),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset('Images/heart.png', width: 20, height: 20),
                      const SizedBox(width: 12),
                      Text(
                        'Rate Us',
                        style: GoogleFonts.plusJakartaSans(
                          color: appBlackTextColor,
                          fontSize: 14 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: appBlackTextColor,
                  ),
                ],
              ),
              Divider(height: 32, color: appGreyBorderColor),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset('Images/heart.png', width: 20, height: 20),
                      const SizedBox(width: 12),
                      Text(
                        'T&C, Privacy Policy',
                        style: GoogleFonts.plusJakartaSans(
                          color: appBlackTextColor,
                          fontSize: 14 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: appBlackTextColor,
                  ),
                ],
              ),
              Divider(height: 32, color: appGreyBorderColor),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset('Images/heart.png', width: 20, height: 20),
                      const SizedBox(width: 12),
                      Text(
                        'Logout',
                        style: GoogleFonts.plusJakartaSans(
                          color: appBlackTextColor,
                          fontSize: 14 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: appBlackTextColor,
                  ),
                ],
              ),
              Divider(height: 32, color: appGreyBorderColor),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset('Images/heart.png', width: 20, height: 20),
                      const SizedBox(width: 12),
                      Text(
                        'Delete Account',
                        style: GoogleFonts.plusJakartaSans(
                          color: redText,
                          fontSize: 14 / Constant.getTextScale(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.arrow_forward_ios, size: 16, color: redText),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
