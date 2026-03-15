import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/message_model.dart';

class ChatRemoteDataSource {
  const ChatRemoteDataSource(this._dio);

  final Dio _dio;

  Future<MessagesPage> fetchMessages(
    int userId, {
    int page = 1,
    int perPage = 30,
  }) async {
    final response = await _dio.get(
      ApiConstants.messagesWithUser(userId),
      queryParameters: {'page': page, 'per_page': perPage},
    );

    final data = response.data as Map<String, dynamic>;
    final messages = (data['messages'] as List<dynamic>? ?? [])
        .map((item) => MessageModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return MessagesPage(
      messages: messages,
      currentPage: (data['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (data['last_page'] as num?)?.toInt() ?? 1,
    );
  }

  Future<MessageModel> sendMessage({
    required int toUserId,
    String? message,
    String? filePath,
  }) async {
    final Map<String, dynamic> fields = {'user_id': toUserId};
    if (message != null && message.isNotEmpty) {
      fields['message'] = message;
    }

    FormData formData;
    if (filePath != null) {
      final fileName = filePath.split(Platform.pathSeparator).last;
      formData = FormData.fromMap({
        ...fields,
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });
    } else {
      formData = FormData.fromMap(fields);
    }

    final response = await _dio.post(ApiConstants.messages, data: formData);
    final data = response.data as Map<String, dynamic>;
    return MessageModel.fromJson(data['message'] as Map<String, dynamic>);
  }

  Future<void> markSeen(int userId) async {
    await _dio.post(ApiConstants.seenMessages(userId));
  }

  Future<void> deleteMessage(String messageId) async {
    await _dio.delete(ApiConstants.deleteMessage(messageId));
  }

  Future<void> deleteConversation(int userId) async {
    await _dio.delete(ApiConstants.deleteConversation(userId));
  }
}
