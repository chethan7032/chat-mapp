import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';

// ── Providers ────────────────────────────────────────────────────────────────

final chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSource(ref.watch(dioProvider));
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(ref.watch(chatRemoteDataSourceProvider));
});

final chatControllerProvider =
    StateNotifierProvider.family<ChatController, ChatState, int>((
      ref,
      otherUserId,
    ) {
      return ChatController(
        repository: ref.watch(chatRepositoryProvider),
        otherUserId: otherUserId,
      );
    });

// ── State ─────────────────────────────────────────────────────────────────────

class ChatState {
  const ChatState({
    required this.otherUserId,
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentPage = 0,
    this.lastPage = 1,
    this.errorMessage,
    this.isBlocked = false,
  });

  final int otherUserId;
  final List<MessageEntity> messages;
  final bool isLoading;
  final bool isSending;
  final bool isLoadingMore;
  final bool hasMore;
  final int currentPage;
  final int lastPage;
  final String? errorMessage;
  final bool isBlocked;

  ChatState copyWith({
    List<MessageEntity>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isLoadingMore,
    bool? hasMore,
    int? currentPage,
    int? lastPage,
    String? errorMessage,
    bool? isBlocked,
    bool clearError = false,
  }) {
    return ChatState(
      otherUserId: otherUserId,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}

// ── Controller ────────────────────────────────────────────────────────────────

class ChatController extends StateNotifier<ChatState> {
  ChatController({required ChatRepository repository, required int otherUserId})
    : _repository = repository,
      super(ChatState(otherUserId: otherUserId));

  final ChatRepository _repository;

  Future<void> loadMessages() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await _repository.fetchMessages(state.otherUserId, page: 1);
      state = state.copyWith(
        isLoading: false,
        messages: page.messages,
        currentPage: page.currentPage,
        lastPage: page.lastPage,
        hasMore: page.currentPage < page.lastPage,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        state = state.copyWith(
          isLoading: false,
          isBlocked: true,
          errorMessage: 'You are not allowed to chat with this user.',
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _extractMessage(e),
        );
      }
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load messages.',
      );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || state.isLoading) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.currentPage + 1;
      final page = await _repository.fetchMessages(
        state.otherUserId,
        page: nextPage,
      );
      state = state.copyWith(
        isLoadingMore: false,
        messages: [...page.messages, ...state.messages],
        currentPage: page.currentPage,
        lastPage: page.lastPage,
        hasMore: page.currentPage < page.lastPage,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<bool> syncLatest() async {
    if (state.isLoading || state.isLoadingMore) {
      return false;
    }

    try {
      final page = await _repository.fetchMessages(state.otherUserId, page: 1);

      final hasChanged = _hasMessageListChanged(state.messages, page.messages);

      if (hasChanged) {
        state = state.copyWith(
          messages: page.messages,
          currentPage: page.currentPage,
          lastPage: page.lastPage,
          hasMore: page.currentPage < page.lastPage,
          clearError: true,
        );

        final hasUnreadIncoming = page.messages.any(
          (message) => !message.isSender && !message.seen,
        );
        if (hasUnreadIncoming) {
          await markSeen();
        }
      }

      return hasChanged;
    } catch (_) {
      return false;
    }
  }

  Future<void> sendMessage({String? message, String? filePath}) async {
    final text = message?.trim();
    if ((text == null || text.isEmpty) && filePath == null) return;

    state = state.copyWith(isSending: true, clearError: true);
    try {
      final sent = await _repository.sendMessage(
        toUserId: state.otherUserId,
        message: text,
        filePath: filePath,
      );
      state = state.copyWith(
        isSending: false,
        messages: [...state.messages, sent],
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isSending: false,
        errorMessage: _extractMessage(e),
      );
    } catch (_) {
      state = state.copyWith(
        isSending: false,
        errorMessage: 'Failed to send message.',
      );
    }
  }

  Future<void> markSeen() async {
    try {
      await _repository.markSeen(state.otherUserId);
    } catch (_) {}
  }

  Future<void> deleteMessage(String messageId) async {
    try {
      await _repository.deleteMessage(messageId);
      state = state.copyWith(
        messages: state.messages.where((m) => m.id != messageId).toList(),
      );
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: _extractMessage(e));
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to delete message.');
    }
  }

  Future<bool> deleteConversation() async {
    try {
      await _repository.deleteConversation(state.otherUserId);
      state = state.copyWith(messages: [], clearError: true);
      return true;
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: _extractMessage(e));
      return false;
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to delete conversation.');
      return false;
    }
  }

  void addIncomingMessage(MessageEntity message) {
    final isSameConversation =
        message.fromId == state.otherUserId ||
        message.toId == state.otherUserId;

    if (!isSameConversation) {
      return;
    }

    final alreadyExists = state.messages.any((m) => m.id == message.id);
    if (alreadyExists) {
      return;
    }

    state = state.copyWith(
      messages: [...state.messages, message],
      clearError: true,
    );
  }

  void markOutgoingMessagesSeen() {
    final updated = state.messages.map((message) {
      if (message.isSender && !message.seen) {
        return message.copyWith(seen: true);
      }
      return message;
    }).toList();

    state = state.copyWith(messages: updated);
  }

  bool _hasMessageListChanged(
    List<MessageEntity> previous,
    List<MessageEntity> next,
  ) {
    if (previous.length != next.length) {
      return true;
    }

    for (var i = 0; i < previous.length; i++) {
      final a = previous[i];
      final b = next[i];

      if (a.id != b.id || a.seen != b.seen || a.body != b.body) {
        return true;
      }
    }

    return false;
  }

  String _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return 'Request failed. Please try again.';
  }
}
