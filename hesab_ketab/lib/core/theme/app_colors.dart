import 'package:flutter/material.dart';

class AppColors {
  // Dark Fintech Canvas & Surfaces
  static const Color darkBg = Color(0xFF0F1720);
  static const Color darkSurface = Color(0xFF182330);
  static const Color darkElevated = Color(0xFF223042);
  static const Color darkBorder = Color(0xFF2A3B4F);

  // Light Canvas & Surfaces (aligned with WRE reference light slate-50 palette)
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Reference Semantic Accents
  static const Color skyBlue = Color(0xFF0284C7);
  static const Color incomeRef = Color(0xFF10B981);
  static const Color expenseRef = Color(0xFFEF4444);

  // Fintech Accents
  static const Color emerald = Color(0xFF3FBC99); // Income & Primary Brand
  static const Color emeraldDark = Color(0xFF2E997B);
  static const Color coral = Color(0xFFFF7B51);   // Expense & Warning
  static const Color coralDark = Color(0xFFE05E36);
  static const Color gold = Color(0xFFE0B94A);    // Assets & Savings
  static const Color violet = Color(0xFF7C69EF);  // Debt & Loans
  static const Color cyan = Color(0xFF00CEC9);    // Transfers & Inter-account
  static const Color blue = Color(0xFF3B82F6);    // Info & Analytics

  // 9 Entity Slot Colors
  static const List<Color> entityColors = [
    Color(0xFF3FBC99), // Emerald
    Color(0xFFFF7B51), // Coral
    Color(0xFFE0B94A), // Amber
    Color(0xFF7C69EF), // Violet
    Color(0xFF3B82F6), // Blue
    Color(0xFF00CEC9), // Cyan
    Color(0xFFEC4899), // Pink
    Color(0xFF8B5CF6), // Purple
    Color(0xFF10B981), // Mint
  ];

  // Neutrals - Dark
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);

  // Neutrals - Light
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textTertiaryLight = Color(0xFF94A3B8);
}
