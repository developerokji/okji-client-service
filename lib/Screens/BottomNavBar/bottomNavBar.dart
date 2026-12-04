import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:okji/Constant/colors.dart';
import 'package:okji/Constant/constant.dart';
import 'package:okji/Design/BookingScreen/bookingScreen.dart';
import 'package:okji/Design/HomeScreen/homeScreen.dart';
import 'package:okji/Design/ProfileScreen/profileScreen.dart';
import 'package:okji/Design/TransactionScreen/transactionScreen.dart';
import 'package:okji/Screens/Booking/booking.dart';
import 'package:okji/Screens/Home/home.dart';
import 'package:okji/Screens/Profile/profile.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji/Screens/Transactions/transactions.dart';

class BottomNavBar extends StatefulWidget {
  int selectedIndex = 0;

  BottomNavBar({super.key, required this.selectedIndex});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const Home(),
    const Booking(),
    const Transactions(),
    const Profile(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Responsive values
    final iconSize = screenWidth * 0.07;
    final fontSize = screenHeight * 0.016;
    return Scaffold(
      extendBodyBehindAppBar: false,
      extendBody: false,
      backgroundColor: Colors.white,
      body: Center(child: _widgetOptions.elementAt(_selectedIndex)),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: CupertinoColors.systemGrey4,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, -3), // Shadow from top
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(),
          clipBehavior: Clip.hardEdge,
          child: Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              backgroundColor: appWhiteContainer,
              items: <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 6,
                    ),
                    child: Icon(
                      Icons.home_outlined,
                      size: iconSize,
                      color: _selectedIndex == 0
                          ? appRedContainer
                          : Colors.grey,
                    ),
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 6,
                    ),
                    child: Icon(
                      Icons.calendar_month_outlined,
                      size: iconSize,
                      color: _selectedIndex == 1
                          ? appRedContainer
                          : Colors.grey,
                    ),
                  ),
                  label: 'Booking',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 6,
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      size: iconSize,
                      color: _selectedIndex == 2
                          ? appRedContainer
                          : Colors.grey,
                    ),
                  ),
                  label: 'Transaction',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 6,
                    ),
                    child: Icon(
                      Icons.person_outline,
                      size: iconSize,
                      color: _selectedIndex == 3
                          ? appRedContainer
                          : Colors.grey,
                    ),
                  ),
                  label: 'Profile',
                ),
              ],
              type: BottomNavigationBarType.fixed,
              currentIndex: _selectedIndex,
              selectedItemColor: appRedContainer,
              unselectedItemColor: Colors.grey,
              selectedLabelStyle: GoogleFonts.outfit(
                fontWeight: FontWeight.w600,
                fontSize: 14 / Constant.getTextScale(context),
                color: appRedContainer,
              ),
              unselectedLabelStyle: GoogleFonts.outfit(
                fontWeight: FontWeight.w600,
                fontSize: 12 / Constant.getTextScale(context),
                color: Colors.grey,
              ),
              onTap: _onItemTapped,
              elevation: 5,
              showSelectedLabels: true,
              showUnselectedLabels: true,
            ),
          ),
        ),
      ),
    );
  }
}
