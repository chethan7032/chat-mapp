class MessageAttachment {
  const MessageAttachment({required this.newName, required this.oldName});

  final String newName;
  final String oldName;

  bool get isImage {
    final lower = newName.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp');
  }
}

class MessageEntity {
  const MessageEntity({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.body,
    this.attachment,
    required this.seen,
    required this.isSender,
    required this.createdAt,
  });

  final String id;
  final int fromId;
  final int toId;
  final String body;
  final MessageAttachment? attachment;
  final bool seen;
  final bool isSender;
  final DateTime createdAt;

  MessageEntity copyWith({
    String? id,
    int? fromId,
    int? toId,
    String? body,
    MessageAttachment? attachment,
    bool? seen,
    bool? isSender,
    DateTime? createdAt,
  }) {
    return MessageEntity(
      id: id ?? this.id,
      fromId: fromId ?? this.fromId,
      toId: toId ?? this.toId,
      body: body ?? this.body,
      attachment: attachment ?? this.attachment,
      seen: seen ?? this.seen,
      isSender: isSender ?? this.isSender,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
