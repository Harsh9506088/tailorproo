import 'package:flutter/material.dart';


class AppColors {
  static const Color primaryLight = Color(0xFF77948D); // lighter green accent
  static const Color primary = Color(0xFF2E5B4F); // main accent — brand green
  static const Color primaryDark = Color(0xFF1E3B33); // deepest green, for gradients

  static const Color secondaryLight = Color(0xFFC9971F); // lighter gold accent
  static const Color secondary = Color(0xFFA67C10); // gold accent — secondary
  static const Color secondaryDark = Color(0xFF6E4F0A); // deepest gold, for gradients

  static const Color black = Color(0xFF000000); // secondary accent / text
  static const Color white = Color(0xFFFFFFFF); // pure white
  static const Color background = Color(0xFFFFFFFF); // app background
  static const Color surface = Color(0xFFF7F7F7); // card / surface
  static const Color shadow = Color(0x1A000000); // soft card shadow

  // Header gradient: deep black fading into deep green — modern, premium feel.
  static const List<Color> headerGradient = [
    Color(0xFF1A1A1A),
    primaryDark,
  ];

  // Order status colors — single source of truth so OrderStatus, badges,
  // the status timeline, and the update-status sheet all stay in sync.
  static const Color statusPending = Color(0xFFB3541E); // burnt orange
  static const Color statusInProgress = secondary; // gold — matches accent
  static const Color statusReady = Color(0xFF2E7D32); // green
  static const Color statusDelivered = Color(0xFF616161); // grey
}