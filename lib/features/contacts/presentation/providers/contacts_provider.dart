import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../data/datasources/contacts_remote_datasource.dart';
import '../../data/repositories/contacts_repository_impl.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contacts_repository.dart';

class ContactsState {
  const ContactsState({
    required this.isLoading,
    this.isSearching = false,
    this.contacts = const [],
    this.favorites = const [],
    this.searchResults = const [],
    this.errorMessage,
    this.searchQuery = '',
  });

  final bool isLoading;
  final bool isSearching;
  final List<ContactEntity> contacts;
  final List<ContactEntity> favorites;
  final List<ContactEntity> searchResults;
  final String? errorMessage;
  final String searchQuery;

  ContactsState copyWith({
    bool? isLoading,
    bool? isSearching,
    List<ContactEntity>? contacts,
    List<ContactEntity>? favorites,
    List<ContactEntity>? searchResults,
    String? errorMessage,
    String? searchQuery,
    bool clearError = false,
  }) {
    return ContactsState(
      isLoading: isLoading ?? this.isLoading,
      isSearching: isSearching ?? this.isSearching,
      contacts: contacts ?? this.contacts,
      favorites: favorites ?? this.favorites,
      searchResults: searchResults ?? this.searchResults,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final contactsRemoteDataSourceProvider = Provider<ContactsRemoteDataSource>((
  ref,
) {
  return ContactsRemoteDataSource(ref.watch(dioProvider));
});

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  return ContactsRepositoryImpl(ref.watch(contactsRemoteDataSourceProvider));
});

final contactsControllerProvider =
    StateNotifierProvider<ContactsController, ContactsState>((ref) {
      return ContactsController(
        repository: ref.watch(contactsRepositoryProvider),
      );
    });

class ContactsController extends StateNotifier<ContactsState> {
  ContactsController({required ContactsRepository repository})
    : _repository = repository,
      super(const ContactsState(isLoading: true));

  final ContactsRepository _repository;

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final results = await Future.wait([
        _repository.getContacts(),
        _repository.getFavorites(),
      ]);

      state = state.copyWith(
        isLoading: false,
        contacts: results[0],
        favorites: results[1],
      );
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _extractMessage(e),
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load contacts.',
      );
    }
  }

  Future<void> refresh() async {
    await loadInitial();
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      state = state.copyWith(searchResults: [], searchQuery: '');
      return;
    }

    state = state.copyWith(
      isSearching: true,
      searchQuery: trimmed,
      clearError: true,
    );

    try {
      final users = await _repository.searchUsers(trimmed);
      state = state.copyWith(isSearching: false, searchResults: users);
    } on DioException catch (e) {
      state = state.copyWith(
        isSearching: false,
        errorMessage: _extractMessage(e),
      );
    } catch (_) {
      state = state.copyWith(
        isSearching: false,
        errorMessage: 'Search failed. Try again.',
      );
    }
  }

  String _extractMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }

    return 'Request failed. Please try again.';
  }
}
