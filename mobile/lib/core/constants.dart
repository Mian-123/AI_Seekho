import 'package:flutter/material.dart';

class AppConstants {
  // ─── API ────────────────────────────────────────────────────────────────────
  static const String apiBaseUrl = 'http://localhost:3000/api/v1';
  static const String socketUrl = 'http://localhost:3000';

  // ─── Khedmat Graphite Palette ────────────────────────────────────────────────
  static const Color ink = Color(0xFF111111);   // deepest bg
  static const Color ink2 = Color(0xFF1A1A1A);  // card bg
  static const Color ink3 = Color(0xFF242424);  // elevated card
  static const Color ink4 = Color(0xFF2E2E2E);  // selected / hover

  static const Color line = Color(0xFF3A3A3A);      // all borders
  static const Color lineSoft = Color(0xFF282828);  // subtle dividers

  static const Color primaryRed = Color(0xFFE03030);
  static const Color redHi = Color(0xFFF04545);
  static const Color redMid = Color(0xFF8A1A1A);
  static const Color redPale = Color(0xFFFFF0F0);

  static const Color gold = Color(0xFFE8960A);
  static const Color goldHi = Color(0xFFF2A616);
  static const Color goldPale = Color(0xFFFEF8E0);
  static const Color goldMid = Color(0xFFB97208);

  static const Color ok = Color(0xFF22C55E);
  static const Color okPale = Color(0xFFDCFCE7);
  static const Color okMid = Color(0xFF15803D);

  static const Color warn = Color(0xFFF59E0B);
  static const Color warnPale = Color(0xFFFEF3C7);

  static const Color textHi = Color(0xFFF5F5F5);
  static const Color textMid = Color(0xFFA3A3A3);
  static const Color textLow = Color(0xFF525252);
  static const Color textMute = Color(0xFF2E2E2E);

  // ─── Services ────────────────────────────────────────────────────────────────
  static const Map<String, List<Map<String, dynamic>>> categorizedServices = {
    'Home Services': [
      {'label': 'AC Tech',     'icon': Icons.ac_unit,             'image': 'assets/images/04_ac_technician.png', 'query': 'AC technician'},
      {'label': 'Electrician', 'icon': Icons.electrical_services, 'image': 'assets/images/05_electrician.png', 'query': 'electrician'},
      {'label': 'Plumber',     'icon': Icons.plumbing,            'image': 'assets/images/06_plumber.png', 'query': 'plumber'},
      {'label': 'Carpenter',   'icon': Icons.handyman,            'image': 'assets/images/08_repair_wrench.png', 'query': 'carpenter'},
      {'label': 'Painter',     'icon': Icons.format_paint,        'image': 'assets/images/09_servicing.png', 'query': 'painter'},
      {'label': 'Cleaner',     'icon': Icons.cleaning_services,          'query': 'house cleaner'},
      {'label': 'Fridge Rep.', 'icon': Icons.kitchen,                    'query': 'refrigerator repair'},
      {'label': 'Wash. Mach.', 'icon': Icons.wash,                       'query': 'washing machine repair'},
      {'label': 'Pest Control','icon': Icons.pest_control,               'query': 'pest control'},
      {'label': 'Locksmith',   'icon': Icons.vpn_key,                    'query': 'locksmith'},
      {'label': 'Gardening',   'icon': Icons.yard,                       'query': 'gardener'},
      {'label': 'Movers',      'icon': Icons.local_shipping,             'query': 'movers'},
    ],
    'Outside Services': [
      {'label': 'Car Mechanic','icon': Icons.directions_car,             'query': 'car mechanic'},
      {'label': 'Bike Mech.',  'icon': Icons.two_wheeler,                'query': 'bike mechanic'},
      {'label': 'Laundry',     'icon': Icons.local_laundry_service,      'query': 'laundry'},
      {'label': 'Courier',     'icon': Icons.local_post_office,          'query': 'courier'},
      {'label': 'Shopping',    'icon': Icons.shopping_bag,               'query': 'shopping'},
      {'label': 'Petrol',      'icon': Icons.local_gas_station,          'query': 'petrol delivery'},
    ],
    'Health & Personal Care': [
      {'label': 'Doctor',      'icon': Icons.local_hospital,             'query': 'doctor'},
      {'label': 'Lab Test',    'icon': Icons.science,                    'query': 'lab test'},
      {'label': 'Beautician',  'icon': Icons.face_retouching_natural,    'query': 'beautician'},
      {'label': 'Saloon',      'icon': Icons.spa,                        'query': 'saloon'},
      {'label': 'Barber',      'icon': Icons.content_cut,                'query': 'barber'},
      {'label': 'Home Tutor',  'icon': Icons.menu_book,                  'query': 'home tutor'},
    ],
  };

  static List<Map<String, dynamic>> get services => 
      categorizedServices.values.expand((element) => element).toList();
}
