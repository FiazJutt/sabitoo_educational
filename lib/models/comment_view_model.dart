class CommentViewModel {
  final String id;
  final String text;
  final String? authorName;
  final String? authorId;
  final String? authorRole;
  final String? authorSchool;

  CommentViewModel({
    required this.id,
    required this.text,
    this.authorName,
    this.authorId,
    this.authorRole,
    this.authorSchool,
  });
}