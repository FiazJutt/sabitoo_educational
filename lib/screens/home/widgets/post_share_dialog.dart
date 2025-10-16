import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sabitoo/Widgets/my_buttons.dart';
import 'package:sabitoo/models/share_contact.dart';
import 'package:sabitoo/screens/home/widgets/contact_list.dart';
import 'package:sabitoo/services/contacts_service.dart';

enum ShareMode { private, group }

/// Dialog for sharing a post. Returns selected contacts on submit.
class PostShareDialog extends StatefulWidget {
  final List<ShareContact> contacts;
  final ShareMode initialMode;
  final bool isSubmitting;

  const PostShareDialog({
    super.key,
    required this.contacts,
    this.initialMode = ShareMode.private,
    this.isSubmitting = false,
  });

  static Future<List<ShareContact>?> show(
    BuildContext context, {
    ShareMode initialMode = ShareMode.private,
    bool isSubmitting = false,
  }) async {
    // Fetch real user contacts instead of using sample data
    final contacts = await ContactsService.fetchRealUserContacts();

    return showDialog<List<ShareContact>>(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: SizedBox(
          width: 300,
          height: 550,
          child: PostShareDialog(
            contacts: contacts,
            initialMode: initialMode,
            isSubmitting: isSubmitting,
          ),
        ),
      ),
    );
  }

  @override
  State<PostShareDialog> createState() => _PostShareDialogState();
}

class _PostShareDialogState extends State<PostShareDialog> {
  late ShareMode _mode;
  List<ShareContact> _selected = const [];

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 6),
        _buildModeTabs(),
        const SizedBox(height: 8),
        Expanded(
          child: ContactList(
            contacts: widget.contacts,
            onSelectionChanged: (value) => _selected = value,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(bottom: 18, right: 18, left: 18),
          child: MyButtons.iconButton(
            text: 'Share',
            icon: Icons.send,
            isLoading: widget.isSubmitting,
            onPressed: widget.isSubmitting
                ? null
                : () {
                    Navigator.of(context).pop(_selected);
                  },
            width: 300,
            height: 45,
            backgroundColor: const Color(0xFF2563EB),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 8),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Share a Post',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close, color: Color(0xFF8A8A8A)),
            splashRadius: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildModeTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(5),
        ),
        height: 48,
        child: Row(
          children: [
            const SizedBox(width: 5),
            Expanded(
              child: _ModeChip(
                label: 'Private',
                icon: Icons.chat_bubble_outline,
                selected: _mode == ShareMode.private,
                onTap: () => setState(() => _mode = ShareMode.private),
              ),
            ),
            // const Spacer(),
            Expanded(
              child: _ModeChip(
                label: 'Group',
                icon: Icons.group,
                selected: _mode == ShareMode.group,
                onTap: () => setState(() => _mode = ShareMode.group),
              ),
            ),
            const SizedBox(width: 5),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(5),
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x1C000000),
                    blurRadius: 6,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: selected ? const Color(0xFF7240EB) : const Color(0xFF4B5563)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: selected ? const Color(0xFF7240EB) : const Color(0xFF4B5563),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
