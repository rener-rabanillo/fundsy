import 'package:fundsy/features/profile/domain/entities/user_profile.dart';

abstract interface class ProfileRepository {
  /// The stored profile, or null before the first sign-in.
  Future<UserProfile?> getProfile();

  /// Stores the profile of the user who just signed in, as the server holds
  /// it ([id] = the server's user id, [version] = its profile version). The
  /// same profile keeps its local name (an edit may still be uploading); any
  /// other profile is replaced.
  Future<UserProfile> saveSignedIn({required String id, required String email, required String name, int version = 0});

  /// Throws [StateError] when there is no profile.
  Future<UserProfile> updateName(String name);
}
