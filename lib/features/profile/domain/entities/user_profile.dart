/// The signed-in user. [email] identifies the account and can't be changed in
/// the app; [name] is how the app addresses the user.
final class UserProfile {
  const UserProfile({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  UserProfile copyWith({String? name}) => UserProfile(id: id, name: name ?? this.name, email: email);

  @override
  bool operator ==(Object other) =>
      other is UserProfile && other.id == id && other.name == name && other.email == email;

  @override
  int get hashCode => Object.hash(id, name, email);
}
