import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sabitoo/screens/home/widgets/bottom_navigation_widget.dart';
import 'package:sabitoo/screens/home/widgets/custom_app_bar.dart';
import 'package:sabitoo/screens/home/widgets/empty_placeholder_widget.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategoryIndex = 0;
  int _selectedBottomNavIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  // Category tabs
  final List<String> _categories = [
    'General Education',
    'Technical Education',
    'School issues',
  ];

  // Bottom navigation items
  final List<BottomNavItem> _bottomNavItems = [
    const BottomNavItem(
      icon: Icons.home,
      label: 'TimeLine',
    ),
    const BottomNavItem(
      icon: Icons.wallet,
      label: 'Market Place',
    ),
    const BottomNavItem(
      icon: Icons.add,
      label: 'Create',
      isCenterButton: true,
    ),
    const BottomNavItem(
      icon: Icons.chat_outlined,
      label: 'Messages',
    ),
    const BottomNavItem(
      icon: Icons.person_outline,
      label: 'Profile',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: CustomAppBar(title: "app_name".tr()),
      // appBar: CustomAppBar(
      //   title: 'SABITOO',
      //   actions: [
      //     // // Trend Button
      //     // Container(
      //     //   margin: const EdgeInsets.only(right: 8),
      //     //   child: ElevatedButton.icon(
      //     //     onPressed: () {
      //     //       // Handle trend action
      //     //     },
      //     //     icon: const Icon(Icons.trending_up, size: 16),
      //     //     label: const Text('Trend'),
      //     //     style: ElevatedButton.styleFrom(
      //     //       backgroundColor: Colors.green,
      //     //       foregroundColor: Colors.white,
      //     //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      //     //       shape: RoundedRectangleBorder(
      //     //         borderRadius: BorderRadius.circular(16),
      //     //       ),
      //     //       textStyle: const TextStyle(
      //     //         fontSize: 12,
      //     //         fontWeight: FontWeight.w500,
      //     //       ),
      //     //     ),
      //     //   ),
      //     // ),
      //     // // New Button
      //     // Container(
      //     //   margin: const EdgeInsets.only(right: 8),
      //     //   child: ElevatedButton.icon(
      //     //     onPressed: () {
      //     //       // Handle new action
      //     //     },
      //     //     icon: const Icon(Icons.star, size: 16),
      //     //     label: const Text('New'),
      //     //     style: ElevatedButton.styleFrom(
      //     //       backgroundColor: Colors.orange,
      //     //       foregroundColor: Colors.white,
      //     //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      //     //       shape: RoundedRectangleBorder(
      //     //         borderRadius: BorderRadius.circular(16),
      //     //       ),
      //     //       textStyle: const TextStyle(
      //     //         fontSize: 12,
      //     //         fontWeight: FontWeight.w500,
      //     //       ),
      //     //     ),
      //     //   ),
      //     // ),
      //     // Notifications
      //     Stack(
      //       children: [
      //         IconButton(
      //           onPressed: () {
      //             // Handle notifications
      //           },
      //           icon: const Icon(Icons.notifications_outlined),
      //           color: Colors.white,
      //         ),
      //         Positioned(
      //           right: 8,
      //           top: 8,
      //           child: Container(
      //             width: 18,
      //             height: 18,
      //             decoration: const BoxDecoration(
      //               color: Colors.red,
      //               shape: BoxShape.circle,
      //             ),
      //             child: const Center(
      //               child: Text(
      //                 '3',
      //                 style: TextStyle(
      //                   color: Colors.white,
      //                   fontSize: 10,
      //                   fontWeight: FontWeight.bold,
      //                 ),
      //               ),
      //             ),
      //           ),
      //         ),
      //       ],
      //     ),
      //     // Profile
      //     IconButton(
      //       onPressed: () {
      //         // Handle profile
      //       },
      //       icon: const Icon(Icons.person_outline),
      //       color: Colors.white,
      //     ),
      //   ],
      // ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // // Category Tabs
          // CategoryTabsWidget(
          //   categories: _categories,
          //   selectedIndex: _selectedCategoryIndex,
          //   onTabSelected: (index) {
          //     setState(() {
          //       _selectedCategoryIndex = index;
          //     });
          //   },
          // ),
          
          // // Search Bar
          // SearchBarWidget(
          //   controller: _searchController,
          //   onChanged: (value) {
          //     // Handle search
          //   },
          // ),
          
          // Main Content
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: const EmptyPlaceholderWidget(
                icon: Icons.description_outlined,
                text: 'Be the first to post!',
                iconSize: 80,
                iconColor: Color(0xFF9CA3AF),
                textColor: Color(0xFF9CA3AF),
                textSize: 18,
                textWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _selectedBottomNavIndex,
        onTap: (index) {
          setState(() {
            _selectedBottomNavIndex = index;
          });
        },
        items: _bottomNavItems,
      ),
    );
  }
}