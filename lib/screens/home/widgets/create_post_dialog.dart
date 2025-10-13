import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_fields.dart';
import 'package:sabitoo/Utills/showToast.dart';
import 'package:provider/provider.dart';

import '../../../Widgets/my_buttons.dart';
import '../../../providers/post_provider.dart';

class CreatePostDialog extends StatefulWidget {
  const CreatePostDialog({super.key});

  @override
  State<CreatePostDialog> createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<CreatePostDialog> {
  //#Controller
  final TextEditingController thoughtsController = TextEditingController();

  int _selectedCategoryIndex = 0;
  String _selectedSubject = 'Mathematics';

  final List<String> _categories = ['General', 'Technical', 'School Issues'];
  final List<String> _subjects = [
    'Mathematics',
    'Science',
    'English',
    'History',
    'Physics',
  ];

  @override
  Widget build(BuildContext context) {
    final creating = context.watch<PostProvider>().creating;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24,),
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
              //# Header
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
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Create Post',
                          style: TextStyle(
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
              ),
        
              //# Content
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //# Category Label
                    const Text(
                      'Category',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
        
                    // Category Pills
                    Row(
                      children: List.generate(
                        _categories.length,
                            (index) {
                          final isSelected = index == _selectedCategoryIndex;
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index < _categories.length - 1 ? 6 : 0,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedCategoryIndex = index;
                                });
                              },
                              child: Container(
                                height: 24,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF3F4FE2)
                                      : const Color(0xFFFFF8F8),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: const Color(0xFFD1D5DB),
                                    width: 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _categories[index],
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.black,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 27),
        
                    //# Subject Label
                    const Text(
                      'Subject',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
        
                    //# Subject Dropdown
                    MyFields.dropdownField(
                        value: _selectedSubject,
                        items: _subjects,
                        onChanged: (String? newValue) {
                          if (newValue == null) return;
                          setState(() => _selectedSubject = newValue);
                        }),
                    const SizedBox(height: 27),
        
                    //# What in Mind
                    const Text(
                      "What's on your Mind?",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
        
                    //# What in Mind Text Field
                    MyFields.textArea(controller: thoughtsController, hintText: 'Ask a question or share something...'),
        
                    const SizedBox(height: 27),
        
                    //# Post Button
                    MyButtons.iconButton(
                      icon: Icons.send,
                      text: creating ? "Posting..." : "Post",
                      isLoading: creating,
                      onPressed: creating
                          ? null
                          : () async {
                              final category = _categories[_selectedCategoryIndex];
                              final subject = _selectedSubject;
                              final content = thoughtsController.text.trim();
        
                              if (content.isEmpty) {
                                showToast(context, 'Please write something to post');
                                return;
                              }
        
                              await context.read<PostProvider>()
                                  .createPost(
                                    category: category,
                                    subject: subject,
                                    content: content,
                                  );
        
                              final error = context.read<PostProvider>().error;
                              if (error != null) {
                                showToast(context, error);
                                return;
                              }
                              Navigator.of(context).pop();
                            },
                    ),
                    // PrimaryButton(text: "Post", onPressed: (){}),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper function to show the dialog
void showCreatePostDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return const CreatePostDialog();
    },
  );
}