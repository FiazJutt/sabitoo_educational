import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_buttons.dart';
import 'package:sabitoo/Widgets/my_fields.dart';
import 'package:sabitoo/Widgets/tags.dart'; // Import your existing tags widget

class EditProfileTagsDialog extends StatefulWidget {
  final String title;
  final List<TagSection> tagSections;

  const EditProfileTagsDialog({
    Key? key,
    required this.title,
    required this.tagSections,
  }) : super(key: key);

  @override
  State<EditProfileTagsDialog> createState() => _EditProfileTagsDialogState();
}

class TagSection {
  final String title;
  final List<String> tags;
  final Color tagColor;
  final Color tagTextColor;

  TagSection({
    required this.title,
    required this.tags,
    required this.tagColor,
    required this.tagTextColor,
  });
}

class _EditProfileTagsDialogState extends State<EditProfileTagsDialog> {
  late List<TagSection> _tagSections;

  @override
  void initState() {
    super.initState();
    _tagSections = widget.tagSections
        .map((section) => TagSection(
      title: section.title,
      tags: List.from(section.tags),
      tagColor: section.tagColor,
      tagTextColor: section.tagTextColor,
    ))
        .toList();
  }

  void _addTag(int sectionIndex, String tag) {
    if (tag.trim().isNotEmpty) {
      setState(() {
        _tagSections[sectionIndex].tags.add(tag.trim());
      });
    }
  }

  void _removeTag(int sectionIndex, int tagIndex) {
    setState(() {
      _tagSections[sectionIndex].tags.removeAt(tagIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFF3F4FE2),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < _tagSections.length; i++)
                      _buildTagSection(i, _tagSections[i]),

                    const SizedBox(height: 16),

                    MyButtons.iconButton(
                      icon: Icons.save,
                      text: "Save Changes",
                      isLoading: false,
                      onPressed: () {
                        Navigator.of(context).pop(_tagSections);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagSection(int sectionIndex, TagSection section) {
    final TextEditingController newTagController = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sectionIndex > 0) const SizedBox(height: 20),
        Text(
          section.title,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),

        // Use buildEditableTags instead of duplicating code
        section.tags.isNotEmpty
            ? Container(
          constraints: const BoxConstraints(maxHeight: 150),
          child: SingleChildScrollView(
            child: buildEditableTags(
              section.tags,
              section.tagColor,
              section.tagTextColor,
                  (tagIndex) => _removeTag(sectionIndex, tagIndex),
            ),
          ),
        )
            : const Text(
          'No tags added yet',
          style: TextStyle(
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
        ),

        const SizedBox(height: 14),

        // Add new tag field
        Row(
          children: [
            Expanded(
              child: MyFields.textField(
                controller: newTagController,
                hintText: 'Add new tag',
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                if (newTagController.text.trim().isNotEmpty) {
                  _addTag(sectionIndex, newTagController.text);
                  newTagController.clear();
                }
              },
              icon: const Icon(Icons.add, color: Color(0xFF3F4FE2)),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ],
    );
  }
}












// import 'package:flutter/material.dart';
// import 'package:sabitoo/Widgets/my_buttons.dart';
// import 'package:sabitoo/Widgets/my_fields.dart';
//
// class EditProfileTagsDialog extends StatefulWidget {
//   final String title;
//   final List<TagSection> tagSections;
//
//   const EditProfileTagsDialog({
//     Key? key,
//     required this.title,
//     required this.tagSections,
//   }) : super(key: key);
//
//   @override
//   State<EditProfileTagsDialog> createState() => _EditProfileTagsDialogState();
// }
//
// class TagSection {
//   final String title;
//   final List<String> tags;
//   final Color tagColor;
//   final Color tagTextColor;
//
//   TagSection({
//     required this.title,
//     required this.tags,
//     required this.tagColor,
//     required this.tagTextColor,
//   });
// }
//
// class _EditProfileTagsDialogState extends State<EditProfileTagsDialog> {
//   late List<TagSection> _tagSections;
//
//   @override
//   void initState() {
//     super.initState();
//     // Create a deep copy of the tag sections to avoid modifying the original
//     _tagSections = widget.tagSections
//         .map((section) => TagSection(
//               title: section.title,
//               tags: List.from(section.tags),
//               tagColor: section.tagColor,
//               tagTextColor: section.tagTextColor,
//             ))
//         .toList();
//   }
//
//   void _addTag(int sectionIndex, String tag) {
//     if (tag.trim().isNotEmpty) {
//       setState(() {
//         _tagSections[sectionIndex].tags.add(tag.trim());
//       });
//     }
//   }
//
//   void _updateTag(int sectionIndex, int tagIndex, String newTag) {
//     if (newTag.trim().isNotEmpty) {
//       setState(() {
//         _tagSections[sectionIndex].tags[tagIndex] = newTag.trim();
//       });
//     }
//   }
//
//   void _removeTag(int sectionIndex, int tagIndex) {
//     setState(() {
//       _tagSections[sectionIndex].tags.removeAt(tagIndex);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 24),
//       child: SingleChildScrollView(
//         child: Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: const Color(0xFFFFF8F8),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Header
//               Container(
//                 height: 56,
//                 decoration: const BoxDecoration(
//                   color: Color(0xFF3F4FE2),
//                   borderRadius: BorderRadius.only(
//                     topLeft: Radius.circular(10),
//                     topRight: Radius.circular(10),
//                   ),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 18.0),
//                   child: Center(
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           widget.title,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 15,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         GestureDetector(
//                           onTap: () => Navigator.of(context).pop(),
//                           child: const Icon(
//                             Icons.close,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//
//               // Content
//               Padding(
//                 padding: const EdgeInsets.all(18),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Tag sections
//                     for (int i = 0; i < _tagSections.length; i++)
//                       _buildTagSection(i, _tagSections[i]),
//
//                     const SizedBox(height: 16),
//
//                     // Save Button
//                     MyButtons.iconButton(
//                       icon: Icons.save,
//                       text: "Save Changes",
//                       isLoading: false,
//                       onPressed: () {
//                         Navigator.of(context).pop(_tagSections);
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTagSection(int sectionIndex, TagSection section) {
//     final TextEditingController newTagController = TextEditingController();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (sectionIndex > 0) const SizedBox(height: 20),
//         Text(
//           section.title,
//           style: const TextStyle(
//             color: Colors.black,
//             fontSize: 15,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         const SizedBox(height: 14),
//         // Tags display
//         if (section.tags.isNotEmpty)
//           Container(
//             constraints: const BoxConstraints(maxHeight: 150),
//             child: SingleChildScrollView(
//               child: Wrap(
//                 spacing: 8,
//                 runSpacing: 8,
//                 children: section.tags.asMap().entries.map((entry) {
//                   final tagIndex = entry.key;
//                   final tag = entry.value;
//                   return _TagItem(
//                     tag: tag,
//                     color: section.tagColor,
//                     textColor: section.tagTextColor,
//                     onRemove: () => _removeTag(sectionIndex, tagIndex),
//                   );
//                 }).toList(),
//               ),
//             ),
//           )
//         else
//           const Text(
//             'No tags added yet',
//             style: TextStyle(
//               color: Colors.grey,
//               fontStyle: FontStyle.italic,
//             ),
//           ),
//         const SizedBox(height: 14),
//         // Add new tag field
//         Row(
//           children: [
//             Expanded(
//               child: MyFields.textField(
//                 controller: newTagController,
//                 hintText: 'Add new tag',
//               ),
//             ),
//             const SizedBox(width: 8),
//             TextButton(
//               onPressed: () {
//                 if (newTagController.text.trim().isNotEmpty) {
//                   _addTag(sectionIndex, newTagController.text);
//                   newTagController.clear();
//                 }
//               },
//               child: Text("ADD"),
//               // icon: const Icon(Icons.add, color: Color(0xFF3F4FE2)),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
//
// class _TagItem extends StatelessWidget {
//   final String tag;
//   final Color color;
//   final Color textColor;
//   final VoidCallback onRemove;
//
//   const _TagItem({
//     Key? key,
//     required this.tag,
//     required this.color,
//     required this.textColor,
//     required this.onRemove,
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
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             tag,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: textColor,
//             ),
//           ),
//           const SizedBox(width: 4),
//           GestureDetector(
//             onTap: onRemove,
//             child: const Icon(
//               Icons.close,
//               size: 14,
//               color: Colors.grey,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }