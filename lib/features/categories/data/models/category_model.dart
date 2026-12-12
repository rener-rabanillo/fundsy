import 'dart:typed_data';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    required this.color,
    required this.isHidden,
  });

  final Uint8List id;
  final String type;
  final String name;
  final String icon;
  final int color;
  final int isHidden;

  factory CategoryModel.fromMap(Map<String, Object?> map) => CategoryModel(
    id: map['id'] as Uint8List,
    type: map['type'] as String,
    name: map['name'] as String,
    icon: map['icon'] as String,
    color: map['color'] as int,
    isHidden: map['is_hidden'] as int,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'type': type,
    'name': name,
    'icon': icon,
    'color': color,
    'is_hidden': isHidden,
  };

  factory CategoryModel.fromEntity(Category category) => CategoryModel(
    id: DbCodecs.encodeId(category.id),
    type: category.type.name,
    name: category.name,
    icon: category.icon,
    color: DbCodecs.encodeColor(category.color),
    isHidden: DbCodecs.encodeBool(category.isHidden),
  );

  Category toEntity() => Category(
    id: DbCodecs.decodeId(id),
    type: CategoryType.values.byName(type),
    name: name,
    icon: icon,
    color: DbCodecs.decodeColor(color),
    isHidden: DbCodecs.decodeBool(isHidden),
  );
}
