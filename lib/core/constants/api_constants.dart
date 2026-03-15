import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get baseUrl =>
      dotenv.maybeGet('API_BASE_URL') ?? 'http://10.0.2.2:8000/api';

  static const String v1 = '/v1';

  // Auth
  static const String login = '$v1/auth/login';
  static const String register = '$v1/auth/register';
  static const String logout = '$v1/auth/logout';
  static const String me = '$v1/auth/me';
  static const String profile = '$v1/auth/profile';
  static const String avatar = '$v1/auth/avatar';
  static const String activeStatus = '$v1/auth/active-status';

  // Realtime auth
  static const String pusherAuth = '$v1/pusher/auth';

  // Chat
  static const String contacts = '$v1/chat/contacts';
  static const String search = '$v1/chat/search';
  static const String messages = '$v1/chat/messages';
  static const String favorites = '$v1/chat/favorites';
  static const String blockedUsers = '$v1/chat/blocked-users';
  static const String block = '$v1/chat/block';
  static const String conversations = '$v1/chat/conversations';

  static String messagesWithUser(int userId) => '$messages/$userId';
  static String seenMessages(int userId) => '$messages/$userId/seen';
  static String deleteMessage(String messageId) => '$messages/$messageId';
  static String blockUser(int userId) => '$block/$userId';
  static String deleteConversation(int userId) => '$conversations/$userId';
}
