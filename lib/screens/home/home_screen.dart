import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sabitoo/screens/home/widgets/post_share_dialog.dart';
import 'package:sabitoo/screens/market_place/market_place_screen.dart';
import 'package:sabitoo/screens/profile_screen/profile_screen.dart';
import '../home/widgets/create_post_dialog.dart';
import '../home/widgets/category_tabs_widget.dart';
import '../home/widgets/bottom_navigation_widget.dart';
import '../home/widgets/custom_app_bar.dart';
import '../home/widgets/empty_placeholder_widget.dart';
import '../home/widgets/search_bar_widget.dart';
import 'home_backend.dart';
import 'package:provider/provider.dart';
import '../../providers/post_provider.dart';
import 'widgets/post_card.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategoryIndex = 0;
  int _selectedBottomNavIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  late final HomeBackend _backend;
  late final FocusNode _searchFocusNode;
  late StreamSubscription<bool> _keyboardSubscription;

  //# Category tabs
  final List<String> _categories = [
    'General Education',
    'Technical Education',
    'School issues',
  ];

  //# Bottom navigation items
  List<BottomNavItem> get _bottomNavItems => [
    BottomNavItem(icon: Icons.home, label: 'tab_timeline'.tr()),
    BottomNavItem(icon: Icons.wallet, label: 'tab_marketplace'.tr()),
    const BottomNavItem(icon: Icons.add, label: 'Create', isCenterButton: true),
    BottomNavItem(icon: Icons.chat_outlined, label: 'Messages'.tr()),
    BottomNavItem(icon: Icons.person_outline, label: 'Profile'.tr()),
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();

    // Add keyboard visibility listener
    _keyboardSubscription = KeyboardVisibilityController().onChange.listen((
      bool visible,
    ) {
      if (!visible && _searchFocusNode.hasFocus) {
        // Keyboard is hidden and search bar is focused, unfocus it
        _searchFocusNode.unfocus();
        setState(() {}); // Trigger rebuild to update UI
      }
    });

    // Delay until context is available for provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _backend = HomeBackend(context);
      _backend.init();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _keyboardSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyByTab() {
      switch (_selectedBottomNavIndex) {
        case 0:
          return _buildTimelineBody();
        case 1:
          return const MarketPlaceScreen();
        case 3:
          return _placeholder('Messages');
        case 4:
          return const ProfileScreen();
        default:
          return _buildTimelineBody();
      }
    }

    return KeyboardVisibilityBuilder(
      builder: (context, isKeyboardVisible) {
        return Scaffold(
          //* Body
          body: bodyByTab(),
          bottomNavigationBar: isKeyboardVisible
              ? const SizedBox.shrink() // Hide bottom nav when keyboard is visible
              : BottomNavigationWidget(
                  currentIndex: _selectedBottomNavIndex,
                  onTap: (index) {
                    if (index == 2) {
                      showCreatePostDialog(context);
                    } else {
                      // Unfocus search when navigating to other tabs
                      _searchFocusNode.unfocus();
                      setState(() {
                        _selectedBottomNavIndex = index;
                      });
                    }
                  },
                  items: _bottomNavItems,
                ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
        );
      },
    );
  }

  Widget _buildTimelineBody() {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: CustomAppBar(title: "app_name".tr()),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          //# Category Tabs
          Consumer<PostProvider>(
            builder: (context, provider, _) {
              final posts = provider.posts;
              int countFor(String key) =>
                  posts.where((p) => p.category == key).length;
              final counts = <int>[
                countFor('General'),
                countFor('Technical'),
                countFor('School Issues'),
              ];
              return CategoryTabsWidget(
                categories: _categories,
                selectedIndex: _selectedCategoryIndex,
                onTabSelected: (index) {
                  setState(() {
                    _selectedCategoryIndex = index;
                  });
                },
                counts: counts,
                badgeColor: const Color(0xFFE5E7EB),
                badgeTextColor: Colors.black,
              );
            },
          ),

          //# Search Bar
          SearchBarWidget(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: (value) {
              context.read<PostProvider>().query = value;
            },
            onTap: () {
              // Request focus when tapped
              FocusScope.of(context).requestFocus(_searchFocusNode);
            },
          ),

          //# Main Content
          Expanded(
            child: Consumer<PostProvider>(
              builder: (context, provider, _) {
                final posts = provider.posts;
                String _mapSelectedTabToCategory(int idx) {
                  switch (idx) {
                    case 0:
                      return 'General';
                    case 1:
                      return 'Technical';
                    case 2:
                      return 'School Issues';
                    default:
                      return 'General';
                  }
                }

                final selectedCategoryKey = _mapSelectedTabToCategory(
                  _selectedCategoryIndex,
                );
                final metaMap = provider.userMetaByUid;
                final filtered = provider.filterByCategory(
                  selectedCategoryKey,
                  metaMap,
                );

                if (posts.isEmpty) {
                  return Container(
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
                  );
                }
                if (filtered.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    child: const EmptyPlaceholderWidget(
                      icon: Icons.filter_list_off,
                      text: 'No posts in this category yet',
                      iconSize: 80,
                      iconColor: Color(0xFF9CA3AF),
                      textColor: Color(0xFF9CA3AF),
                      textSize: 18,
                      textWeight: FontWeight.w500,
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final p = filtered[index];
                    final meta = provider.userMetaByUid[p.authorId];
                    final subtitle = [
                      if ((meta?.role ?? p.authorRole)?.isNotEmpty == true)
                        (meta?.role ?? p.authorRole)!,
                      if ((meta?.school ?? p.authorSchool)?.isNotEmpty == true)
                        (meta?.school ?? p.authorSchool)!,
                    ].join(' · ');

                    return PostCard(
                      postId: p.id,
                      authorId: p.authorId,
                      authorName: meta?.name ?? p.authorName ?? 'Unknown',
                      authorSubtitle: subtitle.isEmpty ? null : subtitle,
                      authorRole: (meta?.role ?? p.authorRole)!,
                      authorSchool: (meta?.school ?? p.authorSchool)!,
                      subjectChip: p.subject,
                      content: p.content,
                      upvotes: provider.upvotesFor(p.id),
                      downvotes: provider.downvotesFor(p.id),
                      comments: 12,
                      avatarUrl: meta?.photoUrl,
                      onShare: () async {
                        // Fetch and show real user contacts
                        final selected = await PostShareDialog.show(context);
                        // TODO: handle sending the post to selected contacts
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(String title) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Text(
          '$title screen coming soon',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
