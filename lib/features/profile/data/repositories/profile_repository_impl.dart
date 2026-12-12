import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:fundsy/features/profile/data/models/profile_model.dart';
import 'package:fundsy/features/profile/domain/entities/user_profile.dart';
import 'package:fundsy/features/profile/domain/repositories/profile_repository.dart';

/// Reads a profile saved by an older version (name and email in
/// SharedPreferences), or null when there is none.
typedef LegacyProfileReader = Future<({String? name, String? email})> Function();

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._datasource, {this._legacy});

  final ProfileLocalDatasource _datasource;
  final LegacyProfileReader? _legacy;

  @override
  Future<UserProfile?> getProfile() async {
    final stored = await _datasource.get();
    if (stored != null) return stored.toEntity();

    // A profile saved before version 2 is moved into the table once.
    final legacy = await _legacy?.call();
    final email = legacy?.email;
    if (email == null || email.isEmpty) return null;
    final profile = UserProfile(id: IdGenerator.newId(), name: legacy?.name ?? defaultNameFor(email), email: email);
    await _datasource.insert(ProfileModel.fromEntity(profile));
    return profile;
  }

  @override
  Future<UserProfile> saveSignedIn({
    required String id,
    required String email,
    required String name,
    int version = 0,
  }) async {
    final stored = await _datasource.get();
    final current = stored?.toEntity();
    if (current != null && current.id == id) {
      if (current.email == email) return current;
      await _datasource.setEmail(stored!.id, email);
      return UserProfile(id: id, name: current.name, email: email);
    }
    final trimmed = name.trim();
    final profile = UserProfile(id: id, name: trimmed.isEmpty ? defaultNameFor(email) : trimmed, email: email);
    await _datasource.replaceFromServer(ProfileModel.fromEntity(profile), version: version);
    return profile;
  }

  @override
  Future<UserProfile> updateName(String name) async {
    final stored = await _datasource.get();
    if (stored == null) throw StateError('There is no profile.');
    final profile = stored.toEntity().copyWith(name: name);
    await _datasource.update(ProfileModel.fromEntity(profile));
    return profile;
  }

  /// The email's local part (`ana.cruz@mail.com` → `ana.cruz`).
  static String defaultNameFor(String email) {
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }
}
