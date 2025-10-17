class CommentViewModel {
  final String id;
  final String text;
  final String? authorName;

  CommentViewModel({
    required this.id,
    required this.text,
    this.authorName,
  });
}