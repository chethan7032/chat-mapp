import '../entities/contact.dart';

abstract class ContactsRepository {
  Future<List<ContactEntity>> getContacts({int perPage = 20});
  Future<List<ContactEntity>> searchUsers(String query, {int perPage = 20});
  Future<List<ContactEntity>> getFavorites();
}
