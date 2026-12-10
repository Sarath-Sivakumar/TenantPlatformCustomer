import 'package:flutter/material.dart';

/// Semantic color palette for the Triarch Loyalty Customer Application.
///
/// Primary direction: Deep Navy for trust and authority, Teal for loyalty
/// progress and positive actions, with clean neutral surfaces.
abstract final class AppColors {
  // Brand Primary (Deep Navy)
  static const Color navy900 = Color(0xFF091A32);
  static const Color navy800 = Color(0xFF0F294D);
  static const Color navy700 = Color(0xFF173B6B);
  static const Color navy600 = Color(0xFF1F4E8C);
  static const Color navy100 = Color(0xFFE2EBF6);
  static const Color navy50 = Color(0xFFF1F5FB);

  // Brand Accent (Teal / Emerald)
  static const Color teal700 = Color(0xFF0F766E);
  static const Color teal600 = Color(0xFF0D9488);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal100 = Color(0xFFCCFBF1);
  static const Color teal50 = Color(0xFFF0FDFA);

  // Neutrals & Surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // Semantic Status
  static const Color success = Color(0xFF15803D);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFB91C1C);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0369A1);
  static const Color infoLight = Color(0xFFE0F2FE);
}
