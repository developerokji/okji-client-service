import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:okjihomeservice/Constant/colors.dart';
import 'package:okjihomeservice/Constant/constant.dart';
import 'package:okjihomeservice/Design/BookingScreen/bookingScreen.dart';
import 'package:okjihomeservice/Design/HomeScreen/homeScreen.dart';
import 'package:okjihomeservice/Design/ProfileScreen/profileScreen.dart';
import 'package:okjihomeservice/Design/TransactionScreen/transactionScreen.dart';

class BottomNavigationBarPage extends StatefulWidget {
  int selectedIndex = 0;

  BottomNavigationBarPage({super.key, required this.selectedIndex});

  @override
  State<BottomNavigationBarPage> createState() =>
      _BottomNavigationBarPageState();
}

class _BottomNavigationBarPageState extends State<BottomNavigationBarPage> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const HomeScreen(),
    const BookingScreen(),
    const TransactionScreen(),
    const ProfileScreen(),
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
    final iconSize = screenWidth * 0.07; // Adjust as needed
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
                    child: Image.asset(
                      _selectedIndex == 0
                          ? 'Images/home.png'
                          : 'Images/home.png',
                      height: iconSize,
                      width: iconSize,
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
                    child: Image.asset(
                      _selectedIndex == 1
                          ? 'Images/notificationIcon.png'
                          : 'Images/notificationIcon.png',
                      height: iconSize,
                      width: iconSize,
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
                    child: Image.asset(
                      _selectedIndex == 2
                          ? 'Images/transactionIcon.png'
                          : 'Images/transactionIcon.png',
                      height: iconSize,
                      width: iconSize,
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
                    child: Image.asset(
                      _selectedIndex == 3
                          ? 'Images/profileIcon.png'
                          : 'Images/profileIcon.png',
                      height: iconSize,
                      width: iconSize,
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
              selectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontFamily: "BasisGrotesqueArabicPro",
                fontSize: 14 / Constant.getTextScale(context),
                color: appRedContainer,
              ),
              unselectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontFamily: "BasisGrotesqueArabicPro",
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
