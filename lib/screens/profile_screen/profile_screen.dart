import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_cards.dart';
import 'package:sabitoo/Widgets/custom_app_bar.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/providers/user_profile_provider.dart';

import '../../Widgets/tags.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Load current user profile when screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProfileProvider>().loadCurrentUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Profile'),
      body: Consumer<UserProfileProvider>(
        builder: (context, userProfileProvider, child) {
          if (userProfileProvider.isLoading &&
              userProfileProvider.userId == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (userProfileProvider.error != null &&
              userProfileProvider.userId == null) {
            return Center(
              child: Text(
                'Error: ${userProfileProvider.error}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          return _buildProfileContent(userProfileProvider);
        },
      ),
    );
  }

  Widget _buildProfileContent(UserProfileProvider userProfileProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info Card
          MyCards.styledCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0xFF4D63F5),
                  child: Icon(Icons.person, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 16),
                Text(
                  userProfileProvider.userName ?? 'User',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  children: [
                    Material(
                      color: AppColors.subjectChipBg,
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(
                            color: AppColors.subjectChipBorder,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          userProfileProvider.userRole ?? 'User',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),
                    Text(
                      userProfileProvider.userSchool ?? 'Unknown School',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),

                // Show followers and following instead of member since date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _UserInfoItem(
                      value: userProfileProvider.followerCount.toString(),
                      label: 'Followers',
                    ),
                    _UserInfoItem(
                      value: userProfileProvider.followingCount.toString(),
                      label: 'Following',
                    ),
                    _UserInfoItem(
                      value: userProfileProvider.postCount.toString(),
                      label: 'Posts',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Contact Info Card
          _buildContactInfoSection(),

          const SizedBox(height: 16),

          // Role base Card
          if (userProfileProvider.userRole == 'Student')
            MyCards.styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Academic Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Good at Subjects:',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // TODO: Replace with actual data from provider
                  buildTags(
                    ['Mathematics', 'Physics', 'Chemistry'],
                    const Color(0XFF008D34),
                    const Color(0XFF008D34),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Need Help in Subjects:',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  // TODO: Replace with actual data from provider
                  buildTags(
                    ['Biology', 'Literature'],
                    const Color(0XFF9A3412),
                    const Color(0XFF9A3412),
                  ),
                ],
              ),
            ),

          if (userProfileProvider.userRole == 'Teacher')
            MyCards.styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Subjects Teaching',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  // TODO: Replace with actual data from provider
                  buildTags(
                    ['Mathematics', 'Physics', 'Chemistry'],
                    const Color(0XFF008D34),
                    const Color(0XFF008D34),
                  ),
                ],
              ),
            ),

          if (userProfileProvider.userRole == 'PTA')
            MyCards.styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PTA Activities',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  // TODO: Replace with actual data from provider
                  buildTags(
                    ['School Events', 'Parent Meetings', 'Fundraising'],
                    const Color(0XFF008D34),
                    const Color(0XFF008D34),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactInfoSection() {
    return MyCards.styledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Contact Information',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _ContactItem(
            icon: Icons.email,
            text: 'user@example.com',
            onTap: () {
              // TODO: Implement email action
            },
          ),
          const SizedBox(height: 12),
          _ContactItem(
            icon: Icons.phone,
            text: '+1 234 567 8900',
            onTap: () {
              // TODO: Implement phone action
            },
          ),
        ],
      ),
    );
  }
}

class _UserInfoItem extends StatelessWidget {
  final String value;
  final String label;

  const _UserInfoItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _ContactItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _ContactItem({required this.icon, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 41,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD1D5DB), width: 1),
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 41,
              height: 41,
              decoration: const BoxDecoration(
                color: Color(0xFF3F4FE2),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            // Text
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
