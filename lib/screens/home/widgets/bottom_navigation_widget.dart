import 'package:flutter/material.dart';

class BottomNavigationWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<BottomNavItem> items;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final Color? centerButtonColor;

  const BottomNavigationWidget({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor = Colors.white,
    this.selectedItemColor = const Color(0xFF386BF6),
    this.unselectedItemColor = const Color(0xFFB8BCC8),
    this.centerButtonColor = const Color(0xFF386BF6),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        // borderRadius: const BorderRadius.only(
        //   topLeft: Radius.circular(24),
        //   topRight: Radius.circular(24),
        // ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 65,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == currentIndex;
              final isCenterButton = item.isCenterButton;

              if (isCenterButton) {
                return Transform.translate(
                  offset: const Offset(0, -24),
                  child: GestureDetector(
                    onTap: () => onTap(index),
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: centerButtonColor!,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.add,
                        color: centerButtonColor,
                        size: 24,
                      ),
                    ),
                  ),
                );
              }

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 28,
                        height: 3,
                        decoration: BoxDecoration(
                          color: isSelected ? selectedItemColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        item.icon,
                        color: isSelected ? selectedItemColor : unselectedItemColor,
                        size: 22,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          color: isSelected ? selectedItemColor : unselectedItemColor,
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class BottomNavItem {
  final IconData icon;
  final String label;
  final bool isCenterButton;

  const BottomNavItem({
    required this.icon,
    required this.label,
    this.isCenterButton = false,
  });
}















// import 'package:flutter/material.dart';
//
// class BottomNavigationWidget extends StatelessWidget {
//   final int currentIndex;
//   final ValueChanged<int> onTap;
//   final List<BottomNavItem> items;
//   final Color? backgroundColor;
//   final Color? selectedItemColor;
//   final Color? unselectedItemColor;
//   final Color? centerButtonColor;
//
//   const BottomNavigationWidget({
//     super.key,
//     required this.currentIndex,
//     required this.onTap,
//     required this.items,
//     this.backgroundColor = Colors.white,
//     this.selectedItemColor = const Color(0xFF3F4FE2),
//     this.unselectedItemColor = const Color(0xFF9CA3AF),
//     this.centerButtonColor = const Color(0xFF3F4FE2),
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: backgroundColor,
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(20),
//           topRight: Radius.circular(20),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: items.asMap().entries.map((entry) {
//               final index = entry.key;
//               final item = entry.value;
//               final isSelected = index == currentIndex;
//               final isCenterButton = item.isCenterButton;
//
//               if (isCenterButton) {
//                 return GestureDetector(
//                   onTap: () => onTap(index),
//                   child: Container(
//                     width: 56,
//                     height: 56,
//                     decoration: BoxDecoration(
//                       color: centerButtonColor,
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: centerButtonColor!.withOpacity(0.3),
//                           blurRadius: 8,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       item.icon,
//                       color: Colors.white,
//                       size: 24,
//                     ),
//                   ),
//                 );
//               }
//
//               return GestureDetector(
//                 onTap: () => onTap(index),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // Selection indicator
//                     if (isSelected)
//                       Container(
//                         width: 30,
//                         height: 3,
//                         decoration: BoxDecoration(
//                           color: selectedItemColor,
//                           borderRadius: BorderRadius.circular(2),
//                         ),
//                       ),
//                     if (isSelected) const SizedBox(height: 4),
//
//                     // Icon
//                     Icon(
//                       item.icon,
//                       color: isSelected ? selectedItemColor : unselectedItemColor,
//                       size: 24,
//                     ),
//                     const SizedBox(height: 4),
//
//                     // Label
//                     Text(
//                       item.label,
//                       style: TextStyle(
//                         color: isSelected ? selectedItemColor : unselectedItemColor,
//                         fontSize: 12,
//                         fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
//                         fontFamily: 'Roboto',
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class BottomNavItem {
//   final IconData icon;
//   final String label;
//   final bool isCenterButton;
//
//   const BottomNavItem({
//     required this.icon,
//     required this.label,
//     this.isCenterButton = false,
//   });
// }
