import 'package:flutter/cupertino.dart';

class AppTheme {
  // iOS 17+ Color Palette
  static const Color primaryBlue = Color(0xFF007AFF);
  static const Color primaryGreen = Color(0xFF34C759);
  static const Color primaryRed = Color(0xFFFF3B30);
  static const Color primaryOrange = Color(0xFFFF9500);
  static const Color primaryPurple = Color(0xFFAF52DE);
  static const Color primaryYellow = Color(0xFFFFCC00);
  static const Color primaryTeal = Color(0xFF5AC8FA);

  // Neutral Colors
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightSecondaryBackground = Color(0xFFFFFFFF);

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkCardBackground = Color(0xFF1C1C1E);
  static const Color darkSecondaryBackground = Color(0xFF2C2C2E);

  // Text Colors
  static const Color lightPrimaryText = Color(0xFF000000);
  static const Color lightSecondaryText = Color(0xFF8E8E93);
  static const Color lightTertiaryText = Color(0xFFC7C7CC);

  static const Color darkPrimaryText = Color(0xFFFFFFFF);
  static const Color darkSecondaryText = Color(0xFF8E8E93);
  static const Color darkTertiaryText = Color(0xFF48484A);

  // Separator Colors
  static const Color lightSeparator = Color(0xFFC6C6C8);
  static const Color darkSeparator = Color(0xFF38383A);

  static CupertinoThemeData get lightTheme {
    return const CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: lightBackground,
      barBackgroundColor: lightCardBackground,
      textTheme: CupertinoTextThemeData(
        primaryColor: lightPrimaryText,
        textStyle: TextStyle(
          fontFamily: '.SF UI Text',
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: lightPrimaryText,
        ),
        navTitleTextStyle: TextStyle(
          fontFamily: '.SF UI Display',
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: lightPrimaryText,
        ),
        navLargeTitleTextStyle: TextStyle(
          fontFamily: '.SF UI Display',
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: lightPrimaryText,
        ),
        tabLabelTextStyle: TextStyle(
          fontFamily: '.SF UI Text',
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: lightSecondaryText,
        ),
      ),
    );
  }

  static CupertinoThemeData get darkTheme {
    return const CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: darkBackground,
      barBackgroundColor: darkCardBackground,
      textTheme: CupertinoTextThemeData(
        primaryColor: darkPrimaryText,
        textStyle: TextStyle(
          fontFamily: '.SF UI Text',
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: darkPrimaryText,
        ),
        navTitleTextStyle: TextStyle(
          fontFamily: '.SF UI Display',
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: darkPrimaryText,
        ),
        navLargeTitleTextStyle: TextStyle(
          fontFamily: '.SF UI Display',
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: darkPrimaryText,
        ),
        tabLabelTextStyle: TextStyle(
          fontFamily: '.SF UI Text',
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: darkSecondaryText,
        ),
      ),
    );
  }

  // Custom text styles
  static const TextStyle largeTitle = TextStyle(
    fontFamily: '.SF UI Display',
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const TextStyle title1 = TextStyle(
    fontFamily: '.SF UI Display',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const TextStyle title2 = TextStyle(
    fontFamily: '.SF UI Display',
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  static const TextStyle title3 = TextStyle(
    fontFamily: '.SF UI Display',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: '.SF UI Text',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
  );

  static const TextStyle body = TextStyle(
    fontFamily: '.SF UI Text',
    fontSize: 17,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.4,
  );

  static const TextStyle callout = TextStyle(
    fontFamily: '.SF UI Text',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.3,
  );

  static const TextStyle subheadline = TextStyle(
    fontFamily: '.SF UI Text',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.2,
  );

  static const TextStyle footnote = TextStyle(
    fontFamily: '.SF UI Text',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
  );

  static const TextStyle caption1 = TextStyle(
    fontFamily: '.SF UI Text',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  static const TextStyle caption2 = TextStyle(
    fontFamily: '.SF UI Text',
    fontSize: 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
  );
}
