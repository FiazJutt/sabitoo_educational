import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_cards.dart';
import 'package:sabitoo/Widgets/custom_app_bar.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/providers/user_profile_provider.dart';
import 'package:sabitoo/services/auth_service.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProfileProvider>().loadCurrentUserProfile();
    });
  }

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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tags updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating tags: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Show edit name dialog
  Future<void> _showEditNameDialog(String currentName) async {
    final TextEditingController nameController = TextEditingController(text: currentName);
    
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Name'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Enter your name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(nameController.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      try {
        await context.read<UserProfileProvider>().updateUserName(result);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Name updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating name: ${e.toString()}'),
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
          /// --- User Info ---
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      userProfileProvider.userName ?? 'User',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _showEditNameDialog(userProfileProvider.userName ?? '');
                      },
                      icon: const Icon(Icons.mode_edit_outlined, size: 20),
                    ),
                  ],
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

                /// --- Teacher / PTA Tags ---
                if (userProfileProvider.userRole == 'Teacher') ...[
                  _buildRoleTagSection(
                    title: 'Subjects Teaching',
                    tags: userProfileProvider.teacherSubjects,
                    onEdit: (sections) async => userProfileProvider
                        .updateTeacherSubjects(sections[0].tags),
                  ),
                ] else if (userProfileProvider.userRole == 'PTA') ...[
                  _buildRoleTagSection(
                    title: 'PTA Activities',
                    tags: userProfileProvider.ptaActivities,
                    onEdit: (sections) async => userProfileProvider
                        .updatePtaActivities(sections[0].tags),
                  ),
                ],

                const SizedBox(height: 8),

                /// --- Followers / Following / Posts ---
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

          /// --- Contact Info ---
          _buildContactInfoSection(),

          const SizedBox(height: 16),

          /// --- Student Role ---
          if (userProfileProvider.userRole == 'Student')
            MyCards.styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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

          const SizedBox(height: 16),

          /// --- Settings ---
          MyCards.styledCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Settings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildSettingsItem(
                  icon: Icons.language,
                  title: 'Language',
                  subtitle: 'EN → FR',
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                _buildSettingsItem(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'ON',
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                _buildSettingsItem(
                  icon: Icons.person_outline,
                  title: 'Privacy',
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                _buildSettingsItem(
                  icon: Icons.group,
                  title: 'Terms & Conditions',
                  onTap: () {},
                ),
                const SizedBox(height: 16),
                _buildSignOutButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleTagSection({
    required String title,
    required List<String> tags,
    required Future<void> Function(List<TagSection>) onEdit,
  }) {
    return Container(
      color: Colors.transparent,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () {
                  _showEditTagsDialog(
                    title: 'Edit $title',
                    tagSections: [
                      TagSection(
                        title: title,
                        tags: tags,
                        tagColor: const Color(0XFF008D34),
                        tagTextColor: const Color(0XFF008D34),
                      ),
                    ],
                    onSave: onEdit,
                  );
                },
                icon: const Icon(Icons.mode_edit_outlined, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          buildTags(tags, const Color(0XFF008D34), const Color(0XFF008D34)),
        ],
      ),
    );
  }

  Widget _buildContactInfoSection() {
    return Consumer<UserProfileProvider>(
      builder: (context, userProfileProvider, child) {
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
                text: userProfileProvider.userEmail ?? 'No email provided',
                onTap: userProfileProvider.userEmail != null
                    ? () {
                        // TODO: Implement email action (e.g., open email app)
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              _ContactItem(
                icon: Icons.phone,
                text: userProfileProvider.userPhone ?? 'No phone provided',
                onTap: userProfileProvider.userPhone != null
                    ? () {
                        // TODO: Implement phone action (e.g., open dialer)
                      }
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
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
            Container(
              width: 41,
              height: 41,
              decoration: const BoxDecoration(
                color: Color(0xFF3F4FE2),
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              )
            else
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildSignOutButton() {
    return GestureDetector(
      onTap: () {
        AuthService().signOut();
      },
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.orangeAccent.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orangeAccent, width: 1),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(width: 12),
            Icon(Icons.logout, color: Colors.orangeAccent, size: 20),
            SizedBox(width: 12),
            Text(
              'Sign Out',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),
          ],
        ),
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
