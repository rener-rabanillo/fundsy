import 'dart:typed_data';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/profile/domain/entities/user_profile.dart';

class ProfileModel {
  const ProfileModel({required this.id, required this.name, required this.email});

  final Uint8List id;
  final String name;
  final String email;

  factory ProfileModel.fromMap(Map<String, Object?> map) =>
      ProfileModel(id: map['id'] as Uint8List, name: map['name'] as String, email: map['email'] as String);

  factory ProfileModel.fromEntity(UserProfile profile) =>
      ProfileModel(id: DbCodecs.encodeId(profile.id), name: profile.name, email: profile.email);

  Map<String, Object?> toMap() => {'id': id, 'name': name, 'email': email};

  UserProfile toEntity() => UserProfile(id: DbCodecs.decodeId(id), name: name, email: email);
}
