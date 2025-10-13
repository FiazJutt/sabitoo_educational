import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoryTabsWidget extends StatelessWidget {
  final List<String> categories;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedTextColor;
  final Color? unselectedTextColor;
  final List<int>? counts; // per-tab counts
  final Color badgeColor;
  final Color badgeTextColor;

  const CategoryTabsWidget({
    super.key,
    required this.categories,
    required this.selectedIndex,
    required this.onTabSelected,
    this.selectedColor = const Color(0xFF3F4FE2),
    this.unselectedColor = Colors.white,
    this.selectedTextColor = Colors.white,
    this.unselectedTextColor = Colors.black,
    this.counts,
    this.badgeColor = const Color(0xFFE5E7EB),
    this.badgeTextColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: const Color(0xFFD1D5DB), // RGB(209, 213, 219)
          width: 1,
        ),
      ),
      child: Row(
        children: List.generate(
          categories.length,
              (index) {
            final isSelected = index == selectedIndex;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTabSelected(index),
                child: Container(
                  height: 48,
                  margin: EdgeInsets.only(
                    right: index < categories.length - 1 ? 5 : 0,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF2563EB) : Colors
                        .transparent,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        categories[index],
                        style: GoogleFonts.roboto(
                          color: isSelected ? Colors.white : Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      if (counts != null && index < counts!.length)
                        Container(
                          height: 16,
                          width: 64,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Center(
                            child: Text(
                              '${counts![index]} ${counts![index] == 1 ? 'New post' : 'New posts'}',
                              style: GoogleFonts.roboto(
                                color: badgeTextColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


















// import 'package:flutter/material.dart';
//
// class CategoryTabsWidget extends StatelessWidget {
//   final List<String> categories;
//   final int selectedIndex;
//   final ValueChanged<int> onTabSelected;
//   final Color? selectedColor;
//   final Color? unselectedColor;
//   final Color? selectedTextColor;
//   final Color? unselectedTextColor;
//
//   const CategoryTabsWidget({
//     super.key,
//     required this.categories,
//     required this.selectedIndex,
//     required this.onTabSelected,
//     this.selectedColor = const Color(0xFF3F4FE2),
//     this.unselectedColor = Colors.white,
//     this.selectedTextColor = Colors.white,
//     this.unselectedTextColor = Colors.black,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 40,
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: categories.length,
//         itemBuilder: (context, index) {
//           final isSelected = index == selectedIndex;
//           return GestureDetector(
//             onTap: () => onTabSelected(index),
//             child: Container(
//               margin: const EdgeInsets.only(right: 8),
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: isSelected ? selectedColor : unselectedColor,
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: isSelected ? selectedColor! : const Color(0xFFE5E7EB),
//                   width: 1,
//                 ),
//               ),
//               child: Center(
//                 child: Text(
//                   categories[index],
//                   style: TextStyle(
//                     color: isSelected ? selectedTextColor : unselectedTextColor,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     fontFamily: 'Roboto',
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
