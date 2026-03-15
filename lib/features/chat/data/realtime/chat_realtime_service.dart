import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../../../core/constants/api_constants.dart';

class ChatRealtimeService {
  ChatRealtimeService(this._dio)
    : _pusher = PusherChannelsFlutter.getInstance();

  final Dio _dio;
  final PusherChannelsFlutter _pusher;

  bool _initialized = false;
  String? _subscribedChannel;

  Future<void> subscribeUserChannel({
    required int myUserId,
    required void Function(Map<String, dynamic> messagePayload) onMessaging,
    required void Function(Map<String, dynamic> rawPayload) onMessagingFallback,
    required void Function(Map<String, dynamic> seenPayload) onSeen,
  }) async {
    await _ensureInitialized();

    final channelName = 'private-chatify.$myUserId';

    if (_subscribedChannel != null && _subscribedChannel != channelName) {
      await _pusher.unsubscribe(channelName: _subscribedChannel!);
      _subscribedChannel = null;
    }

    if (_subscribedChannel == channelName) {
      return;
    }

    await _pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        final decoded = _decodeEventData(event.data);
        if (decoded == null) return;

        if (event.eventName == 'messaging') {
          final rawMessage = decoded['message_data'] ?? decoded['message'];
          if (rawMessage is Map<String, dynamic>) {
            onMessaging(rawMessage);
          } else if (rawMessage is Map) {
            onMessaging(rawMessage.map((k, v) => MapEntry('$k', v)));
          } else {
            // Chatify web emits HTML in "message". Fallback lets UI refresh thread.
            onMessagingFallback(decoded);
          }
        }

        if (event.eventName == 'seen') {
          onSeen(decoded);
        }
      },
    );

    _subscribedChannel = channelName;
  }

  Future<void> unsubscribe() async {
    if (_subscribedChannel == null) return;
    await _pusher.unsubscribe(channelName: _subscribedChannel!);
    _subscribedChannel = null;
  }

  Future<void> dispose() async {
    await unsubscribe();
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    final apiKey = dotenv.maybeGet('PUSHER_APP_KEY') ?? '';
    if (apiKey.isEmpty) {
      throw Exception('PUSHER_APP_KEY is missing in env.dev');
    }

    final cluster = dotenv.maybeGet('PUSHER_CLUSTER') ?? 'mt1';
    final scheme = (dotenv.maybeGet('PUSHER_SCHEME') ?? 'http').toLowerCase();

    await _pusher.init(
      apiKey: apiKey,
      cluster: cluster,
      useTLS: scheme == 'https',
      onAuthorizer: (channelName, socketId, options) async {
        final response = await _dio.post(
          ApiConstants.pusherAuth,
          data: {'socket_id': socketId, 'channel_name': channelName},
        );

        final data = response.data;
        if (data is Map<String, dynamic>) {
          return data;
        }

        if (data is String) {
          final decoded = jsonDecode(data);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
        }

        throw Exception('Invalid pusher auth response format');
      },
    );

    await _pusher.connect();
    _initialized = true;
  }

  Map<String, dynamic>? _decodeEventData(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }

    if (raw is Map) {
      return raw.map((k, v) => MapEntry('$k', v));
    }

    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;

      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry('$k', v));
      }
    }

    return null;
  }
}
