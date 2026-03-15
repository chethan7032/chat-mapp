import '../entities/message.dart';

class MessagesPage {
  const MessagesPage({
    required this.messages,
    required this.currentPage,
    required this.lastPage,
  });

  final List<MessageEntity> messages;
  final int currentPage;
  final int lastPage;
}

abstract class ChatRepository {
  Future<MessagesPage> fetchMessages(
    int userId, {
    int page = 1,
    int perPage = 30,
  });

  Future<MessageEntity> sendMessage({
    required int toUserId,
    String? message,
    String? filePath,
  });

  Future<void> markSeen(int userId);
  Future<void> deleteMessage(String messageId);
  Future<void> deleteConversation(int userId);
}
