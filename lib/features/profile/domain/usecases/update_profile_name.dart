import 'package:fundsy/features/profile/domain/entities/user_profile.dart';
import 'package:fundsy/features/profile/domain/repositories/profile_repository.dart';

class UpdateProfileName {
  const UpdateProfileName(this._repository);

  static const int maxLength = 50;

  final ProfileRepository _repository;

  Future<UserProfile> call(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'Name is required.');
    if (trimmed.length > maxLength) throw ArgumentError.value(name, 'name', 'Name is too long.');
    return _repository.updateName(trimmed);
  }
}
