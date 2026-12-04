import 'dart:ui';

Color appWhiteContainer = HexColor('FFFFFF');
Color appBlackContainer = HexColor('272727');
Color appRedContainer = HexColor('D92342');

// Booking Details & Theme Colors (Compile-time constants)
const Color primaryRed = Color(0xffEE3137);
const Color bgColor = Color(0xffF5F4F0);
const Color cardBg = Color(0xffFFFFFF);
const Color textDark = Color(0xff111111);
const Color textGrey = Color(0xff8E8D8A);
const Color borderColor = Color(0xffEBEAE6);

Color greenGradientOne = HexColor("00BCB6");
Color greenGradientTwo = HexColor("01EE86");

Color borderGrey1 = HexColor('E1E1E2');

// Text Color
Color whiteText = HexColor("FFFFFF");
Color blackText = HexColor("000000");
Color lightGreyText = HexColor('71727A');
Color lightGreyText1 = HexColor('545454');
Color darkGreyText = HexColor('71727A');
Color darkExtraGreyText = HexColor('5D5D5D');
Color darkGreyText1 = HexColor('8F9098');
Color containerGrey = HexColor('F5F5F5');
Color headingText = HexColor('334155');
Color payGreyText = HexColor('323F4B');
Color grayScaleText = HexColor('4C4E55');
Color darkYellowText = HexColor('ffa534');
Color selectTextColor = HexColor('1B2431');
Color toggleGrey = HexColor('D2D5DA');
Color naturalContainer = HexColor('F5F7FA');
Color redColor = HexColor('FF0000');
Color headColor = HexColor('021C3B');
Color appLightGreyContainer = HexColor('F7F8F9');
Color newGrey = HexColor('F9F9F9');

Color borderGrey = HexColor('E1E1E2');

// new
Color navyBlueDarkText = HexColor("0F172A");

// Containers Color New App
Color yellowContainer = HexColor("FFD900");
Color primaryYellowContainer = HexColor("FFC31F");
Color screenContainer = HexColor("F8F8F5");
Color iconColour = HexColor("D94B58");
Color appNeutralGrey800TextColor = HexColor('323F4B');
Color appNeutralGrey400TextColor = HexColor('7B8794');
Color appBlackTextColor = HexColor('23334A');
Color appOrangeTextColor = HexColor('FF8D28');
Color redText = HexColor("FF5F57");
Color appGrey700TextColor = HexColor('777777');
Color appGreyDark700TextColor = HexColor('303030');
Color buttonColors = HexColor("1C274C");
Color buttonColorGrey = HexColor("001A2C");

Color appDarKPinkContainer = HexColor('490025');
Color appLightPinkContainer = HexColor('AA0561');
Color appDarkGreenContainer = HexColor('095A54');
Color appLightGreenContainer = HexColor('EAFFED');
Color appExtraLightGreenContainer = HexColor('EBFFFE');
Color appLightEnglishPinkContainer = HexColor('ffb6c1');

Color greyText = HexColor("7B8794");

// Button Color
Color appPrimaryButtonColor = HexColor('EFB86F');

// Border Color
Color appGreyBorderColor = HexColor('E5E5E5');
Color appGreenBorderColor = HexColor('4F5756');

final Color appRedColor = const Color(0xFFD94B58);

// Border Colors New App
Color lightGreyBorderColor = HexColor("E2E8F0");

// Status Colors
const Color statusScheduledBg = Color(0xFFE3F2FD);
const Color statusScheduledText = Color(0xFF1976D2);
const Color statusScheduledDot = Color(0xFF2196F3);

const Color statusActiveBg = Color(0xFFE8F5E9);
const Color statusActiveText = Color(0xFF388E3C);
const Color statusActiveDot = Color(0xFF4CAF50);

const Color statusCompletedBg = Color(0xFFF5F5F5);
const Color statusCompletedText = Color(0xFF757575);
const Color statusCompletedDot = Color(0xFF9E9E9E);

const Color statusCancelledBg = Color(0xFFFFEBEE);
const Color statusCancelledText = Color(0xFFD32F2F);
const Color statusCancelledDot = Color(0xFFF44336);

// Transaction Status Colors
const Color txnSuccessBg = Color(0xFFE8F5E9);
const Color txnSuccessText = Color(0xFF2E7D32);
const Color txnSuccessDot = Color(0xFF4CAF50);

const Color txnFailedBg = Color(0xFFFFEBEE);
const Color txnFailedText = Color(0xFFC62828);
const Color txnFailedDot = Color(0xFFEF5350);

const Color txnPendingBg = Color(0xFFFFF8E1);
const Color txnPendingText = Color(0xFFF57F17);
const Color txnPendingDot = Color(0xFFFFB300);

// Transaction Detail Header — Success
const Color txnDetailSuccessHeaderBg   = Color(0xFF0D5A3A);
const Color txnDetailSuccessIconBg     = Color(0xFF17704A);
const Color txnDetailSuccessIconColor  = Color(0xFF4CAF50);
const Color txnDetailSuccessBadgeBg   = Color(0xFF1A7A50);
const Color txnDetailSuccessBadgeText = Color(0xFF4CEFA0);
const Color txnDetailSuccessBadgeDot  = Color(0xFF4CEFA0);

// Transaction Detail Header — Failed
const Color txnDetailFailedHeaderBg   = Color(0xFF5A0D15);
const Color txnDetailFailedIconBg     = Color(0xFF701722);
const Color txnDetailFailedIconColor  = Color(0xFFEF5350);
const Color txnDetailFailedBadgeBg    = Color(0xFF7A2030);
const Color txnDetailFailedBadgeText  = Color(0xFFFF8A80);
const Color txnDetailFailedBadgeDot   = Color(0xFFFF8A80);

// Transaction Detail Header — Pending
const Color txnDetailPendingHeaderBg   = Color(0xFF5A3D00);
const Color txnDetailPendingIconBg     = Color(0xFF704C00);
const Color txnDetailPendingIconColor  = Color(0xFFFFB300);
const Color txnDetailPendingBadgeBg    = Color(0xFF7A5200);
const Color txnDetailPendingBadgeText  = Color(0xFFFFD54F);
const Color txnDetailPendingBadgeDot   = Color(0xFFFFD54F);

// Transaction Detail Timeline — Pending step
const Color txnTimelinePendingDot  = Color(0xFFE0E0E0);
const Color txnTimelinePendingLine = Color(0xFFF5F5F5);

class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return int.parse(hexColor, radix: 16);
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}
