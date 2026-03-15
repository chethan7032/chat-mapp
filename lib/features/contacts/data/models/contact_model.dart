import '../../domain/entities/contact.dart';

class ContactModel extends ContactEntity {
  const ContactModel({
    required super.id,
    required super.name,
    required super.email,
    super.avatar,
    super.activeStatus,
    super.lastMessageTime,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedLastMessageTime;
    final rawTime = json['last_message_time'];
    if (rawTime is String && rawTime.isNotEmpty) {
      parsedLastMessageTime = DateTime.tryParse(rawTime);
    }

    return ContactModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      avatar: json['avatar'] as String?,
      activeStatus: json['active_status'] == true || json['active_status'] == 1,
      lastMessageTime: parsedLastMessageTime,
    );
  }
}
