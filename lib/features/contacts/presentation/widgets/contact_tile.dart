import 'package:flutter/material.dart';

import '../../domain/entities/contact.dart';

class ContactTile extends StatelessWidget {
  const ContactTile({super.key, required this.contact, required this.onTap});

  final ContactEntity contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        child: Text(
          contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
        ),
      ),
      title: Text(contact.name),
      subtitle: Text(contact.email),
      trailing: contact.activeStatus
          ? const Icon(Icons.circle, color: Colors.green, size: 12)
          : null,
    );
  }
}
