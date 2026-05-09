import 'package:flutter/material.dart';

const kCream    = Color(0xFFFAF6F0);
const kSand     = Color(0xFFE8D9C8);
const kCaramel  = Color(0xFFBE8A5A);
const kEspresso = Color(0xFF5C3A1E);
const kMilk     = Color(0xFFFDF9F5);
const kTextDark = Color(0xFF3B2612);
const kTextMid  = Color(0xFF7A5C3F);
const kTextLight= Color(0xFFB09070);

const kDarkBackground = Color(0xFF191511);
const kDarkSurface = Color(0xFF241D18);
const kDarkBorder = Color(0xFF4D3D31);
const kDarkTextPrimary = Color(0xFFF6EEE5);
const kDarkTextSecondary = Color(0xFFD3BFAE);

bool isDarkMode(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

Color appBackground(BuildContext context) {
  return isDarkMode(context) ? kDarkBackground : kCream;
}

Color appSurface(BuildContext context) {
  return isDarkMode(context) ? kDarkSurface : kMilk;
}

Color appCard(BuildContext context) {
  return isDarkMode(context) ? kDarkSurface : Colors.white;
}

Color appBorder(BuildContext context) {
  return isDarkMode(context) ? kDarkBorder : kSand;
}

Color appTextPrimary(BuildContext context) {
  return isDarkMode(context) ? kDarkTextPrimary : kTextDark;
}

Color appTextSecondary(BuildContext context) {
  return isDarkMode(context) ? kDarkTextSecondary : kTextMid;
}
