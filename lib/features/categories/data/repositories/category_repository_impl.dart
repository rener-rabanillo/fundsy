import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/categories/data/datasources/category_local_datasource.dart';
import 'package:fundsy/features/categories/data/models/category_model.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._localDataSource);

  final CategoryLocalDatasource _localDataSource;

  @override
  Future<List<Category>> getAll() async {
    final models = await _localDataSource.getAll();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Category?> getById(String id) async {
    final model = await _localDataSource.getById(DbCodecs.encodeId(id));
    return model?.toEntity();
  }

  @override
  Future<void> add(Category category) async {
    await _localDataSource.insert(CategoryModel.fromEntity(category));
  }

  @override
  Future<void> addMissing(List<Category> categories, {int? defaultsVersion}) => _localDataSource.insertMissing(
    categories.map(CategoryModel.fromEntity).toList(growable: false),
    defaultsVersion: defaultsVersion,
  );

  @override
  Future<int> defaultsVersion() => _localDataSource.defaultsVersion();

  @override
  Future<void> restyleUntouched(List<Category> categories) =>
      _localDataSource.restyleUntouched(categories.map(CategoryModel.fromEntity).toList(growable: false));

  @override
  Future<void> update(Category category) async {
    final success = await _localDataSource.update(CategoryModel.fromEntity(category));
    if (!success) throw StateError('Category not found: ${category.id}');
  }

  @override
  Future<void> hide(String id, bool value) async {
    final success = await _localDataSource.hide(DbCodecs.encodeId(id), DbCodecs.encodeBool(value));
    if (!success) throw StateError('Category not found: $id');
  }

  @override
  Future<int> countTransactions(String id) => _localDataSource.countTransactions(DbCodecs.encodeId(id));

  @override
  Future<void> delete(String id) async {
    final success = await _localDataSource.delete(DbCodecs.encodeId(id));
    if (!success) throw StateError('Category not found: $id');
  }
}
