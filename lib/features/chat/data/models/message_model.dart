import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';

class MessageAttachmentModel extends MessageAttachment {
  const MessageAttachmentModel({
    required super.newName,
    required super.oldName,
  });

  factory MessageAttachmentModel.fromJson(Map<String, dynamic> json) {
    return MessageAttachmentModel(
      newName: (json['new_name'] as String?) ?? '',
      oldName: (json['old_name'] as String?) ?? '',
    );
  }
}

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.fromId,
    required super.toId,
    required super.body,
    super.attachment,
    required super.seen,
    required super.isSender,
    required super.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    MessageAttachment? attachment;
    final rawAttachment = json['attachment'];
    if (rawAttachment is Map<String, dynamic>) {
      attachment = MessageAttachmentModel.fromJson(rawAttachment);
    }

    final rawBody = (json['body'] as String?) ?? '';
    final body = _decodeHtml(rawBody);

    final rawCreatedAt = json['created_at'];
    DateTime createdAt;
    if (rawCreatedAt is String) {
      createdAt = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      createdAt = DateTime.now();
    }

    return MessageModel(
      id: (json['id'] as String?) ?? '',
      fromId: (json['from_id'] as num?)?.toInt() ?? 0,
      toId: (json['to_id'] as num?)?.toInt() ?? 0,
      body: body,
      attachment: attachment,
      seen: json['seen'] == true || json['seen'] == 1,
      isSender: json['is_sender'] == true || json['is_sender'] == 1,
      createdAt: createdAt,
    );
  }

  static String _decodeHtml(String text) {
    return text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'");
  }
}

// Re-export for datasource convenience
typedef MessagesPageModel = MessagesPage;
