import 'package:flutter/material.dart';
import 'package:sabitoo/models/share_contact.dart';

typedef ContactSelected = void Function(List<ShareContact> selected);

/// Scrollable selectable contact list with search box.
class ContactList extends StatefulWidget {
  final List<ShareContact> contacts;
  final ContactSelected? onSelectionChanged;
  final EdgeInsetsGeometry padding;

  const ContactList({
    super.key,
    required this.contacts,
    this.onSelectionChanged,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  @override
  State<ContactList> createState() => _ContactListState();
}

class _ContactListState extends State<ContactList> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIds = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final List<ShareContact> filtered = query.isEmpty
        ? widget.contacts
        : widget.contacts
              .where((c) => c.displayName.toLowerCase().contains(query))
              .toList();

    return Column(
      children: [
        _SearchField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: widget.padding,
            itemBuilder: (context, index) {
              final contact = filtered[index];
              final bool selected = _selectedIds.contains(contact.id);
              return _ContactTile(
                contact: contact,
                selected: selected,
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedIds.remove(contact.id);
                    } else {
                      _selectedIds.add(contact.id);
                    }
                  });
                  widget.onSelectionChanged?.call(
                    widget.contacts
                        .where((c) => _selectedIds.contains(c.id))
                        .toList(),
                  );
                },
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 0),
            itemCount: filtered.length,
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const _SearchField({required this.controller, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(5),
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: const InputDecoration(
            hintText: 'Search users....',
            prefixIcon: Icon(Icons.search, color: Color(0xFF767676), size: 18),
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 10),
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final ShareContact contact;
  final bool selected;
  final VoidCallback onTap;

  const _ContactTile({
    required this.contact,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Build subtitle with role and school information
    List<String> subtitleParts = [];
    if (contact.role != null && contact.role!.isNotEmpty) {
      subtitleParts.add(contact.role!);
    }
    if (contact.school != null && contact.school!.isNotEmpty) {
      subtitleParts.add(contact.school!);
    }

    String subtitle = subtitleParts.join(' · ');
    if (subtitle.isEmpty) {
      subtitle = contact.avatarUrl != null ? 'Online' : 'Offline';
    }

    return ListTile(
      onTap: onTap,
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF7A4AEA),
            backgroundImage: contact.avatarUrl != null
                ? NetworkImage(contact.avatarUrl!)
                : null,
            child: contact.avatarUrl == null
                ? Text(
                    contact.displayName.isNotEmpty
                        ? contact.displayName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: contact.isOnline
                    ? const Color(0xFF22C55E)
                    : const Color(0xFF9CA3AF),
                border: Border.all(color: Colors.white, width: 2),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
      title: Text(
        contact.displayName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: Color(0xFF767676)),
      ),
      trailing: selected
          ? Icon(Icons.check_circle, color: const Color(0xFF3F51F4))
          : Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD1D5DB), width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
    );
  }
}
