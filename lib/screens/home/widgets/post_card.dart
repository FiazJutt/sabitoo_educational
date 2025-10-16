import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/screens/home/widgets/comments_bottom_sheet.dart';
import 'package:provider/provider.dart';
import '../../../providers/post_provider.dart';

class PostCard extends StatelessWidget {
  final String authorName;
  final String? authorSubtitle; // school name
  final String subjectChip;
  final String content;
  final String? postId;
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
    this.postId,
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
    // Get vote state from provider
    final postProvider = context.watch<PostProvider>();
    final myReaction = postId != null ? postProvider.myReactionFor(postId!) : null;

    // Determine colors based on vote state and count
    final Color upvoteColor = (myReaction == 'up' && (upvotes ?? 0) > 0) ? AppColors.upvoteGreen : Colors.black;
    final Color downvoteColor = (myReaction == 'down' && (downvotes ?? 0) > 0) ? Colors.red : Colors.black;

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

                // Bottom actions centered & constrained
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: postId == null ? null : () => _onUpvoteTap(context),
                        child: _iconCount(icon: Icons.arrow_upward, count: upvotes, color: upvoteColor),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: postId == null ? null : () => _onDownvoteTap(context),
                        child: _iconCount(icon: Icons.arrow_downward, count: downvotes, color: downvoteColor),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          if ((postId ?? '').isNotEmpty) {
                            CommentsBottomSheet.showForPost(context, postId!);
                          }
                        },
                        child: _iconCount(icon: Icons.mode_comment_outlined, count: comments),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onShare,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          child: Icon(Icons.ios_share, size: 16, color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onSave,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          child: Icon(Icons.flag_outlined, size: 16, color: Colors.black),
                        ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            (count ?? 12).toString(),
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  void _onUpvoteTap(BuildContext context) {
    final id = postId;
    if (id == null) return;
    context.read<PostProvider>().toggleUpvote(id);
  }

  void _onDownvoteTap(BuildContext context) {
    final id = postId;
    if (id == null) return;
    context.read<PostProvider>().toggleDownvote(id);
  }
}





















// import 'package:sabitoo/core/constants/app_colors.dart';
// import 'package:sabitoo/core/constants/app_images.dart';
// import 'package:flutter/material.dart';
// import 'package:sabitoo/screens/home/widgets/comments_bottom_sheet.dart';
// import 'package:provider/provider.dart';
// import '../../../providers/post_provider.dart';
//
// class PostCard extends StatelessWidget {
//   final String authorName;
//   final String? authorSubtitle; // school name
//   final String subjectChip;
//   final String content;
//   final String? postId;
//   final int? upvotes;
//   final int? downvotes;
//   final int? comments;
//   final String? avatarUrl;
//   final VoidCallback? onShare;
//   final VoidCallback? onSave;
//   final VoidCallback? onFollow;
//
//   const PostCard({
//     super.key,
//     required this.authorName,
//     required this.subjectChip,
//     required this.content,
//     this.postId,
//     this.authorSubtitle,
//     this.upvotes,
//     this.downvotes,
//     this.comments,
//     this.avatarUrl,
//     this.onShare,
//     this.onSave,
//     this.onFollow,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: AppColors.borderGray, width: 1),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Top blue bar (11px)
//           Container(
//             height: 11,
//             decoration: const BoxDecoration(
//               color: AppColors.primaryBlue,
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(10),
//                 topRight: Radius.circular(10),
//               ),
//             ),
//           ),
//
//           Padding(
//             padding: const EdgeInsets.fromLTRB(11, 12, 11, 12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Header row: avatar + name/subtitle + Follow
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     //# Profile image(pending) / Placehlder
//                     Container(
//                       child: CircleAvatar(
//                         radius: 18,
//                         backgroundColor: Colors.black,
//                         child: CircleAvatar(
//                           radius: 17,
//                           backgroundColor: Colors.white,
//                           child: CircleAvatar(
//                             radius: 14,
//                             backgroundColor: AppColors.primaryBlue,
//                             child: const Icon(
//                               Icons.person,
//                               color: Colors.white,
//                               size: 24,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               //# Name
//                               Expanded(
//                                 child: Text(
//                                   authorName,
//                                   style: const TextStyle(
//                                     color: AppColors.textPrimary,
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ),
//
//                               //# Follow button
//                               GestureDetector(
//                                 onTap: onFollow,
//                                 child: Container(
//                                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.primaryBlue,
//                                     borderRadius: BorderRadius.circular(50),
//                                   ),
//                                   child: const Text(
//                                     'FOLLOW',
//                                     style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           //# Subtitile
//                           if (authorSubtitle != null)
//                             Text(
//                               authorSubtitle!,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(
//                                 color: AppColors.textSecondary,
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w400,
//                               ),
//                             ),
//                           const SizedBox(height: 8),
//
//                           //# Subject chip
//                           Material(
//                               color: AppColors.subjectChipBg,
//                               borderRadius: BorderRadius.circular(50),
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
//                                 decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), border: Border.all(color: AppColors.subjectChipBorder, width: 1)),
//                                 child: Text(subjectChip, style: const TextStyle(color: AppColors.textPrimary, fontSize: 9, fontWeight: FontWeight.w400)),
//                               )),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//
//                 // Content
//                 Text(
//                   content,
//                   style: const TextStyle(
//                     color: AppColors.textPrimary,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 // Divider (0.5px)
//                 const Divider(height: 1, color: AppColors.borderGray, thickness: 0.5),
//
//                 const SizedBox(height: 8),
//
//                 // Bottom actions centered & constrained
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                   child: Row(
//                     children: [
//                       GestureDetector(
//                         onTap: postId == null ? null : () => _onUpvoteTap(context),
//                         child: _iconCount(icon: Icons.arrow_upward, count: upvotes, color: AppColors.upvoteGreen),
//                       ),
//                       const SizedBox(width: 4),
//                       GestureDetector(
//                         onTap: postId == null ? null : () => _onDownvoteTap(context),
//                         child: _iconCount(icon: Icons.arrow_downward, count: downvotes),
//                       ),
//                       const SizedBox(width: 8),
//                       GestureDetector(
//                        onTap: () {
//                          if ((postId ?? '').isNotEmpty) {
//                            CommentsBottomSheet.showForPost(context, postId!);
//                          }
//                        },
//                         child: _iconCount(icon: Icons.mode_comment_outlined, count: comments),
//                       ),
//                       const Spacer(),
//                       GestureDetector(
//                         onTap: onShare,
//                         child: Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                             child: Icon(Icons.ios_share, size: 16, color: Colors.black),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       GestureDetector(
//                         onTap: onSave,
//                         child: Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                             child: Icon(Icons.flag_outlined, size: 16, color: Colors.black),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _iconCount({required IconData icon, int? count, Color color = Colors.black}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       child: Row(
//         children: [
//           Icon(icon, size: 16, color: color),
//           const SizedBox(width: 4),
//           Text(
//             (count ?? 12).toString(),
//             style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w400),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _onUpvoteTap(BuildContext context) {
//     final id = postId;
//     if (id == null) return;
//     context.read<PostProvider>().toggleUpvote(id);
//   }
//
//   void _onDownvoteTap(BuildContext context) {
//     final id = postId;
//     if (id == null) return;
//     context.read<PostProvider>().toggleDownvote(id);
//   }
// }
//
//
