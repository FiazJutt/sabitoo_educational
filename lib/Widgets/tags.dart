import 'package:flutter/material.dart';

class _Tag extends StatelessWidget {
  final String subject;
  final Color color;
  final Color textColor;
  final VoidCallback? onRemove;

  const _Tag({
    Key? key,
    required this.subject,
    required this.color,
    required this.textColor,
    this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            subject,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onRemove,
              child: const Icon(
                Icons.close,
                size: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Original read-only tags
Widget buildTags(List<String> subjects, Color color, Color textColor) {
  if (subjects.isEmpty) {
    return const SizedBox.shrink();
  }
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: subjects
        .map((tag) => _Tag(subject: tag, color: color, textColor: textColor))
        .toList(),
  );
}

// New editable tags with remove functionality
Widget buildEditableTags(
    List<String> subjects,
    Color color,
    Color textColor,
    Function(int) onRemove,
    ) {
  if (subjects.isEmpty) {
    return const SizedBox.shrink();
  }
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: subjects.asMap().entries.map((entry) {
      final index = entry.key;
      final tag = entry.value;
      return _Tag(
        subject: tag,
        color: color,
        textColor: textColor,
        onRemove: () => onRemove(index),
      );
    }).toList(),
  );
}











// import 'package:flutter/material.dart';
//
// class _Tag extends StatelessWidget {
//   final String subject;
//   final Color color;
//   final Color textColor;
//
//   const _Tag({
//     Key? key,
//     required this.subject,
//     required this.color,
//     required this.textColor,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color),
//       ),
//       child: Text(
//         subject,
//         style: TextStyle(
//           fontSize: 12,
//           fontWeight: FontWeight.w500,
//           color: textColor,
//         ),
//       ),
//     );
//   }
// }
//
// Widget buildTags(List<String> subjects, Color color, Color textColor) {
//   if (subjects.isEmpty) {
//     return const SizedBox.shrink();
//   }
//   return Wrap(
//     spacing: 8,
//     runSpacing: 8,
//     children: subjects
//         .map((tag) => _Tag(subject: tag, color: color, textColor: textColor))
//         .toList(),
//   );
//
//   // return Row(
//   //   children: subjects.map((tag) => _Tag(
//   //         subject: tag,
//   //         color: color,
//   //         textColor: textColor,
//   //       )).toList().map((chip) => Padding(
//   //         padding: const EdgeInsets.only(right: 8),
//   //         child: chip,
//   //       )).toList(),
//   // );
// }
