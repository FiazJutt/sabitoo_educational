import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool automaticallyImplyLeading;
  final bool showLogo;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.backgroundColor = const Color(0xFF4D63F5),
    this.foregroundColor = Colors.white,
    this.elevation = 0,
    this.automaticallyImplyLeading = true,
    this.showLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Container(
          height: kToolbarHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              if (showLogo) ...[
                // App Logo - Graduation cap icon
                Icon(
                  Icons.school,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 6),
              ],
              // App Title
              Text(
                title,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              // Trend Button
              Container(
                margin: const EdgeInsets.only(right: 6),
                child: Material(
                  color: const Color(0xFF5FD068),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.trending_up,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 3),
                          Text(
                            'Trend',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // New Button
              Material(
                color: const Color(0xFFFFB546),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 14,
                        ),
                        SizedBox(width: 3),
                        Text(
                          'New',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Notification Bell
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications,
                      color: Colors.white,
                      size: 22,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: () {},
                  ),
                  Positioned(
                    right: 16,
                    top: 16,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5252),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: backgroundColor!,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Profile Button
              Container(
                margin: const EdgeInsets.only(right: 4),
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: backgroundColor,
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}










// import 'package:flutter/material.dart';
//
// class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final String title;
//   final List<Widget>? actions;
//   final Widget? leading;
//   final Color? backgroundColor;
//   final Color? foregroundColor;
//   final double? elevation;
//   final bool automaticallyImplyLeading;
//
//   const CustomAppBar({
//     super.key,
//     required this.title,
//     this.actions,
//     this.leading,
//     this.backgroundColor = const Color(0xFF3F4FE2),
//     this.foregroundColor = Colors.white,
//     this.elevation = 0,
//     this.automaticallyImplyLeading = true,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       title: Row(
//         children: [
//           // App Logo
//           Container(
//             width: 32,
//             height: 32,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(
//               Icons.school,
//               color: Color(0xFF3F4FE2),
//               size: 20,
//             ),
//           ),
//           const SizedBox(width: 8),
//           // App Title
//           Text(
//             title,
//             style: TextStyle(
//               color: foregroundColor,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               fontFamily: 'Roboto',
//             ),
//           ),
//         ],
//       ),
//       backgroundColor: backgroundColor,
//       foregroundColor: foregroundColor,
//       elevation: elevation,
//       automaticallyImplyLeading: automaticallyImplyLeading,
//       leading: leading,
//       actions: actions,
//       centerTitle: false,
//     );
//   }
//
//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }
