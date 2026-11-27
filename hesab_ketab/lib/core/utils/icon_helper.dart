import 'package:flutter/material.dart';

class IconHelper {
  static const Map<int, IconData> _iconMap = {
    // Housing & Living
    0xe318: Icons.home_rounded,
    0xf0289: Icons.vpn_key_rounded,
    0xf02af: Icons.water_drop_rounded,
    0xf05a1: Icons.bolt_rounded,
    0xe6e8: Icons.wifi_rounded,
    0xe687: Icons.tv_rounded,

    // Food & Dining
    0xe532: Icons.restaurant_rounded,
    0xe59c: Icons.shopping_basket_rounded,
    0xe59e: Icons.shopping_cart_rounded,
    0xe534: Icons.restaurant_menu_rounded,
    0xe395: Icons.local_cafe_rounded,

    // Transport
    0xe1d7: Icons.directions_car_rounded,
    0xe3a8: Icons.local_gas_station_rounded,
    0xe1d5: Icons.directions_bus_rounded,
    0xe3ad: Icons.local_parking_rounded,
    0xf05e6: Icons.car_crash_rounded,

    // Bills, Taxes & Insurance
    0xf00b8: Icons.receipt_long_rounded,
    0xe510: Icons.receipt_rounded,
    0xe566: Icons.security_rounded,
    0xe040: Icons.account_balance_rounded,

    // Health & Wellness
    0xe3e3: Icons.medical_services_rounded,
    0xf0621: Icons.medication_rounded,
    0xe28d: Icons.fitness_center_rounded,

    // Shopping, Fashion & Entertainment
    0xe59d: Icons.shopping_bag_rounded,
    0xe163: Icons.checkroom_rounded,
    0xe5fc: Icons.sports_esports_rounded,
    0xe559: Icons.school_rounded,
    0xe525: Icons.repeat_rounded,

    // Finance & Work
    0xf07a8: Icons.handshake_rounded,
    0xe13f: Icons.card_giftcard_rounded,
    0xe041: Icons.account_balance_wallet_rounded,
    0xe362: Icons.laptop_mac_rounded,
    0xe655: Icons.trending_up_rounded,
    0xe577: Icons.sell_rounded,
    0xe3eb: Icons.military_tech_rounded,
    0xf0144: Icons.savings_rounded,
    0xe1d2: Icons.diamond_rounded,

    // Others
    0xe406: Icons.more_horiz_rounded,
    0xe047: Icons.add_circle_outline_rounded,
  };

  static Map<int, IconData> get availableIcons => _iconMap;

  static IconData getIcon(int codePoint) {
    return _iconMap[codePoint] ?? Icons.category_rounded;
  }
}
