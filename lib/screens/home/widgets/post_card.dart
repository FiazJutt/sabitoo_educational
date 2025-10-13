import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:sabitoo/core/constants/app_images.dart';
import 'package:flutter/material.dart';

class PostCard extends StatelessWidget {
  final String authorName;
  final String? authorSubtitle; // school name
  final String subjectChip;
  final String content;
  final int? upvotes;
  final int? downvotes;
  final int? comments;
  final String? avatarUrl;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final VoidCallback? onFollow;

  const PostCard({
    super.key,
    required this.authorName,
    required this.subjectChip,
    required this.content,
    this.authorSubtitle,
    this.upvotes,
    this.downvotes,
    this.comments,
    this.avatarUrl,
    this.onShare,
    this.onSave,
    this.onFollow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderGray, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top blue bar (11px)
          Container(
            height: 11,
            decoration: const BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(11, 12, 11, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: avatar + name/subtitle + Follow
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    //# Profile image(pending) / Placehlder
                    Container(
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.black,
                        child: CircleAvatar(
                          radius: 17,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: AppColors.primaryBlue,
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              //# Name
                              Expanded(
                                child: Text(
                                  authorName,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),

                              //# Follow button
                              GestureDetector(
                                onTap: onFollow,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: const Text(
                                    'FOLLOW',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          //# Subtitile
                          if (authorSubtitle != null)
                            Text(
                              authorSubtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          const SizedBox(height: 8),

                          //# Subject chip
                          Material(
                              color: AppColors.subjectChipBg,
                              borderRadius: BorderRadius.circular(50),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), border: Border.all(color: AppColors.subjectChipBorder, width: 1)),
                                child: Text(subjectChip, style: const TextStyle(color: AppColors.textPrimary, fontSize: 9, fontWeight: FontWeight.w400)),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Content
                Text(
                  content,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const SizedBox(height: 12),

                // Divider (0.5px)
                const Divider(height: 1, color: AppColors.borderGray, thickness: 0.5),

                const SizedBox(height: 8),

                // Bottom actions row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Row(
                    children: [
                      _iconCount(icon: Icons.arrow_upward, count: upvotes, color: AppColors.upvoteGreen),
                      const SizedBox(width: 19),
                      _iconCount(icon: Icons.arrow_downward, count: downvotes),
                      const SizedBox(width: 19),
                      _iconCount(icon: Icons.mode_comment_outlined, count: comments),
                      const Spacer(),
                      GestureDetector(
                        onTap: onShare,
                        child: Icon(Icons.ios_share, size: 16, color: Colors.black),
                      ),
                      const SizedBox(width: 19),
                      GestureDetector(
                        onTap: onSave,
                        child: Icon(Icons.flag_outlined, size: 16, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconCount({required IconData icon, int? count, Color color = Colors.black}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 5),
        Text(
          (count ?? 12).toString(),
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}


