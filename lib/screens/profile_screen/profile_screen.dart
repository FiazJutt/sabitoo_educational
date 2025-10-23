import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_cards.dart';
import 'package:sabitoo/Widgets/custom_app_bar.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/providers/user_profile_provider.dart';

import '../../Widgets/tags.dart';
import 'edit_profile_tags_dialog.dart';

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

  // Show edit tags dialog and update tags
  Future<void> _showEditTagsDialog({
    required String title,
    required List<TagSection> tagSections,
    required Function(List<TagSection>) onSave,
  }) async {
    final result = await showDialog<List<TagSection>>(
      context: context,
      builder: (BuildContext context) {
        return EditProfileTagsDialog(title: title, tagSections: tagSections);
      },
    );

    if (result != null) {
      try {
        await onSave(result);
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tags updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating tags: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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

                const SizedBox(height: 8),

                /// tag chips or teacher and pta based on the user tole
                if (userProfileProvider.userRole == 'Teacher') ...[
                  Container(
                    color: Colors.transparent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Subjects Teaching',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                _showEditTagsDialog(
                                  title: 'Edit Subjects Teaching',
                                  tagSections: [
                                    TagSection(
                                      title: 'Subjects Teaching',
                                      tags: userProfileProvider.teacherSubjects,
                                      tagColor: const Color(0XFF008D34),
                                      tagTextColor: const Color(0XFF008D34),
                                    ),
                                  ],
                                  onSave: (sections) async {
                                    await userProfileProvider
                                        .updateTeacherSubjects(
                                          sections[0].tags,
                                        );
                                  },
                                );
                              },
                              icon: const Icon(
                                Icons.mode_edit_outlined,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        buildTags(
                          userProfileProvider.teacherSubjects,
                          const Color(0XFF008D34),
                          const Color(0XFF008D34),
                        ),
                      ],
                    ),
                  ),
                ] else if (userProfileProvider.userRole == 'PTA') ...[
                  Container(
                    color: Colors.transparent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'PTA Activities',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                _showEditTagsDialog(
                                  title: 'Edit PTA Activities',
                                  tagSections: [
                                    TagSection(
                                      title: 'PTA Activities',
                                      tags: userProfileProvider.ptaActivities,
                                      tagColor: const Color(0XFF008D34),
                                      tagTextColor: const Color(0XFF008D34),
                                    ),
                                  ],
                                  onSave: (sections) async {
                                    await userProfileProvider
                                        .updatePtaActivities(sections[0].tags);
                                  },
                                );
                              },
                              icon: const Icon(
                                Icons.mode_edit_outlined,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        buildTags(
                          userProfileProvider.ptaActivities,
                          const Color(0XFF008D34),
                          const Color(0XFF008D34),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 8),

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

                const SizedBox(height: 8),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text(
                        'Academic Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          _showEditTagsDialog(
                            title: 'Edit Academic Information',
                            tagSections: [
                              TagSection(
                                title: 'Good at Subjects',
                                tags: userProfileProvider.studentGoodSubjects,
                                tagColor: const Color(0XFF008D34),
                                tagTextColor: const Color(0XFF008D34),
                              ),
                              TagSection(
                                title: 'Need Help in Subjects',
                                tags: userProfileProvider.studentHelpSubjects,
                                tagColor: const Color(0XFF9A3412),
                                tagTextColor: const Color(0XFF9A3412),
                              ),
                            ],
                            onSave: (sections) async {
                              await userProfileProvider
                                  .updateStudentGoodSubjects(sections[0].tags);
                              await userProfileProvider
                                  .updateStudentHelpSubjects(sections[1].tags);
                            },
                          );
                        },
                        icon: const Icon(Icons.mode_edit_outlined, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Good at Subjects:',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  buildTags(
                    userProfileProvider.studentGoodSubjects,
                    const Color(0XFF008D34),
                    const Color(0XFF008D34),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Need Help in Subjects:',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  buildTags(
                    userProfileProvider.studentHelpSubjects,
                    const Color(0XFF9A3412),
                    const Color(0XFF9A3412),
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
