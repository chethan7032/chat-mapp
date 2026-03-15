import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/contact_model.dart';

class ContactsRemoteDataSource {
  const ContactsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<ContactModel>> getContacts({int perPage = 20}) async {
    final response = await _dio.get(
      ApiConstants.contacts,
      queryParameters: {'per_page': perPage},
    );

    final data = response.data as Map<String, dynamic>;
    final contacts = (data['contacts'] as List<dynamic>? ?? [])
        .map((item) => ContactModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return contacts;
  }

  Future<List<ContactModel>> searchUsers(
    String query, {
    int perPage = 20,
  }) async {
    final response = await _dio.get(
      ApiConstants.search,
      queryParameters: {'query': query, 'per_page': perPage},
    );

    final data = response.data as Map<String, dynamic>;
    final users = (data['users'] as List<dynamic>? ?? [])
        .map((item) => ContactModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return users;
  }

  Future<List<ContactModel>> getFavorites() async {
    final response = await _dio.get(ApiConstants.favorites);

    final data = response.data as Map<String, dynamic>;
    final users = (data['favorites'] as List<dynamic>? ?? [])
        .map((item) => ContactModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return users;
  }
}
