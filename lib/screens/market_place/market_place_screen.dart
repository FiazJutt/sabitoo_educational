import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sabitoo/screens/market_place/widgets/mp_custom_app_bar.dart';
import 'package:sabitoo/screens/market_place/widgets/mp_badge_card.dart';
import 'package:sabitoo/screens/market_place/widgets/payment_method_dialog.dart';
import 'package:easy_localization/easy_localization.dart';

class MarketPlaceScreen extends StatefulWidget {
  const MarketPlaceScreen({super.key});

  @override
  State<MarketPlaceScreen> createState() => _MarketPlaceScreenState();
}

class _MarketPlaceScreenState extends State<MarketPlaceScreen> {
  String? _userRole;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final emailKey = user.email?.replaceAll('.', '_');
      if (emailKey == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final snapshot = await FirebaseDatabase.instance
          .ref('UsersData/UserAuthData/$emailKey')
          .get();

      final role = snapshot.child('role').value?.toString();
      setState(() {
        _userRole = role;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _openPaymentDialog(String badgeTitle) {
    showDialog(
      context: context,
      builder: (ctx) => PaymentMethodDialog(
        itemTitle: badgeTitle,
        priceLabel: '\$9.99',
        onOrangeMoney: () {},
        onMtnMoney: () {},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final second = _secondCardConfig((_userRole ?? '').toLowerCase());

    return Scaffold(
      appBar: MpCustomAppBar(title: 'tab_marketplace'.tr()),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                  const SizedBox(height: 8),
                  Text(
                    'marketplace_title'.tr(),
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'marketplace_subtitle'.tr(),
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Card 1 - common across all roles (with SPECIAL ribbon)
                  MpBadgeCard(
                    title: 'badge_blue'.tr(),
                    subtitle: 'badge_special'.tr() == 'SPECIAL' ? 'Most Special' : 'Most Special',
                    leadingIcon: Icons.verified,
                    borderColor: const Color(0xFF3F4FF2),
                    fillTint: const Color(0x1A3F4FF2),
                    ctaColor: const Color(0xFF3F4FF2),
                    showRibbon: true,
                    ribbonText: 'badge_special'.tr(),
                    onPurchase: () => _openPaymentDialog('badge_blue'.tr()),
                  ),
                  const SizedBox(height: 14),

                  // Card 2 - varies by role (icon/color/text), same design
                  MpBadgeCard(
                    title: second.title,
                    subtitle: second.subtitle,
                    leadingIcon: second.icon,
                    borderColor: second.borderColor,
                    fillTint: second.fillTint,
                    ctaColor: second.ctaColor,
                    showRibbon: false,
                    onPurchase: () => _openPaymentDialog(second.title),
          ),
        ],
      ),
            ),
    );
  }

  _CardConfig _secondCardConfig(String role) {
    switch (role) {
      case 'student':
        return _CardConfig(
          title: 'badge_student'.tr(),
          subtitle: 'badge_for_students'.tr(),
          icon: Icons.auto_stories,
          borderColor: const Color(0xFF008D34),
          fillTint: const Color(0x1A0A8D34),
          ctaColor: const Color(0xFF0A8D34),
        );
      case 'teacher':
        return _CardConfig(
          title: 'badge_teacher'.tr(),
          subtitle: 'badge_for_teachers'.tr(),
          icon: Icons.school,
          borderColor: const Color(0xFFEA580C),
          fillTint: const Color(0x1AEA580C),
          ctaColor: const Color(0xFFEA580C),
        );
      case 'parent':
        return _CardConfig(
          title: 'badge_parent'.tr(),
          subtitle: 'badge_for_parents'.tr(),
          icon: Icons.groups_2_outlined,
          borderColor: const Color(0xFFFFC767),
          fillTint: const Color(0x1AFFC767),
          ctaColor: const Color(0xFFFFC767),
        );
      case 'pta':
      case 'PTA':
        return _CardConfig(
          title: 'badge_parent'.tr(),
          subtitle: 'badge_for_parents'.tr(),
          icon: Icons.groups_2_outlined,
          borderColor: const Color(0xFF9333EA),
          fillTint: const Color(0x1A9333EA),
          ctaColor: const Color(0xFF9333EA),
        );
      default:
        return _CardConfig(
          title: 'badge_professional'.tr(),
          subtitle: 'badge_for_professionals'.tr(),
          icon: Icons.verified_outlined,
          borderColor: const Color(0xFF0A8D34),
          fillTint: const Color(0x1A0A8D34),
          ctaColor: const Color(0xFF0A8D34),
        );
    }
  }
}

class _CardConfig {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color borderColor;
  final Color fillTint;
  final Color ctaColor;
  _CardConfig({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.borderColor,
    required this.fillTint,
    required this.ctaColor,
  });
}

















// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:sabitoo/screens/market_place/widgets/mp_custom_app_bar.dart';
//
// class MarketPlaceScreen extends StatefulWidget {
//   const MarketPlaceScreen({super.key});
//
//   @override
//   State<MarketPlaceScreen> createState() => _MarketPlaceScreenState();
// }
//
// class _MarketPlaceScreenState extends State<MarketPlaceScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: MpCustomAppBar(title: "MarketPlace"),
//       body: Padding(
//         padding: const EdgeInsets.only(left: 17, right: 17, top: 20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Badge Store",
//                   style: GoogleFonts.roboto(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black,
//                   ),
//                 ),
//
//                 Text(
//                   "Purchase badges to show your recognition and excellence.",
//                   style: GoogleFonts.roboto(
//                     fontSize: 15,
//                     fontWeight: FontWeight.normal,
//                     color: Colors.black,
//                   ),
//                 ),
//               ],
//             ),
//             Expanded(
//               // child: Container(),
//               child: ListView.builder(itemBuilder: (BuildContext context, int index) {  },
//
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
