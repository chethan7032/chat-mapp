import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._dataSource);

  final ChatRemoteDataSource _dataSource;

  @override
  Future<MessagesPage> fetchMessages(
    int userId, {
    int page = 1,
    int perPage = 30,
  }) => _dataSource.fetchMessages(userId, page: page, perPage: perPage);

  @override
  Future<MessageEntity> sendMessage({
    required int toUserId,
    String? message,
    String? filePath,
  }) => _dataSource.sendMessage(
    toUserId: toUserId,
    message: message,
    filePath: filePath,
  );

  @override
  Future<void> markSeen(int userId) => _dataSource.markSeen(userId);

  @override
  Future<void> deleteMessage(String messageId) =>
      _dataSource.deleteMessage(messageId);

  @override
  Future<void> deleteConversation(int userId) =>
      _dataSource.deleteConversation(userId);
}
