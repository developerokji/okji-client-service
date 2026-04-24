import 'dart:ui';

Color appWhiteContainer = HexColor('FFFFFF');
Color appBlackContainer = HexColor('272727');
Color appRedContainer = HexColor('D92342');
Color textGrey = HexColor('7B8794');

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
// #F9F9F9

Color borderGrey = HexColor('E1E1E2');

// new

// Text Colors New App
// Color blackText = HexColor("000000");
// Color whiteText = HexColor("FFFFFF");
Color navyBlueDarkText = HexColor("0F172A");

// Containers Color New App
Color yellowContainer = HexColor("FFD900");
Color primaryYellowContainer = HexColor("FFC31F");
Color screenContainer = HexColor("F8F8F5");
Color iconColour = HexColor("D94B58");
// Color textGrey = HexColor('7B8794');
// Color borderGrey = HexColor('E1E1E2');
// Color blackText = HexColor("000000");
// Color whiteText = HexColor("FFFFFF");
Color appNeutralGrey800TextColor = HexColor('323F4B');
Color appNeutralGrey400TextColor = HexColor('7B8794');
Color appBlackTextColor = HexColor('23334A');
Color appOrangeTextColor = HexColor('FF8D28');
Color redText = HexColor("FF5F57");
Color appGrey700TextColor = HexColor('777777');
Color appGreyDark700TextColor = HexColor('303030');
Color buttonColors = HexColor("1C274C");
Color buttonColorGrey = HexColor("001A2C");

// Container Color
// Color appWhiteContainer = HexColor('FFFFFF');
Color appDarKPinkContainer = HexColor('490025');
Color appLightPinkContainer = HexColor('AA0561');
// Color appLightGreyContainer = HexColor('F7F8F9');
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
