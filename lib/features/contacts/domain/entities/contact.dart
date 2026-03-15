class ContactEntity {
  const ContactEntity({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    this.activeStatus = false,
    this.lastMessageTime,
  });

  final int id;
  final String name;
  final String email;
  final String? avatar;
  final bool activeStatus;
  final DateTime? lastMessageTime;
}
