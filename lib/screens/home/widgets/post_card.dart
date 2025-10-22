import 'package:firebase_auth/firebase_auth.dart';
import 'package:sabitoo/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/screens/home/widgets/comments_bottom_sheet.dart';
import 'package:sabitoo/screens/home/widgets/report_dialog.dart';
import 'package:provider/provider.dart';
import 'package:sabitoo/Widgets/my_cards.dart';
import 'package:sabitoo/screens/home/widgets/post_content.dart';
import '../../../providers/post_provider.dart';
import '../../../services/comment_service.dart';

class PostCard extends StatelessWidget {
  final String authorName;
  final String? authorSubtitle; // school name and role combined
  final String? authorRole;
  final String? authorSchool;
  final String subjectChip;
  final String content;
  final String? postId;
  final String? authorId; // Add authorId parameter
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
    this.authorId, // Add authorId parameter
    this.authorSubtitle,
    this.authorRole,
    this.authorSchool,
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
    return MyCards.styledCard(
      child: PostContent(
        authorName: authorName,
        authorSubtitle: authorSubtitle,
        authorRole: authorRole,
        authorSchool: authorSchool,
        subjectChip: subjectChip,
        content: content,
        postId: postId,
        authorId: authorId,
        upvotes: upvotes,
        downvotes: downvotes,
        comments: comments,
        avatarUrl: avatarUrl,
        onShare: onShare,
        onSave: onSave,
        onFollow: onFollow,
      ),
    );
  }
}
