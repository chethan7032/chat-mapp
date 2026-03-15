import '../../domain/entities/contact.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../datasources/contacts_remote_datasource.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  const ContactsRepositoryImpl(this._remoteDataSource);

  final ContactsRemoteDataSource _remoteDataSource;

  @override
  Future<List<ContactEntity>> getContacts({int perPage = 20}) {
    return _remoteDataSource.getContacts(perPage: perPage);
  }

  @override
  Future<List<ContactEntity>> searchUsers(String query, {int perPage = 20}) {
    return _remoteDataSource.searchUsers(query, perPage: perPage);
  }

  @override
  Future<List<ContactEntity>> getFavorites() {
    return _remoteDataSource.getFavorites();
  }
}
