import 'package:drift/drift.dart';

import '../db/database.dart';
import '../domain/models.dart';

Tag tagFromRow(TagRow r) => Tag(
  id: r.id,
  name: r.name,
  color: r.colour,
  icon: r.icon,
  monthlyLimitPaise: r.monthlyLimitPaise,
  archived: r.archived,
  sortOrder: r.sortOrder,
);

class TagNameTakenException implements Exception {
  const TagNameTakenException(this.name);
  final String name;
  @override
  String toString() => 'A tag called "$name" already exists';
}

class TagsRepository {
  TagsRepository(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$TagsTable, TagRow> _ordered({bool archived = false}) =>
      _db.select(_db.tags)
        ..where((t) => archived ? const Constant(true) : t.archived.not())
        ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]);

  /// Active tags in display order.
  Stream<List<Tag>> watchActive() =>
      _ordered().watch().map((rows) => rows.map(tagFromRow).toList());

  /// All tags including archived ones (archived last).
  Stream<List<Tag>> watchAll() => (_db.select(_db.tags)
        ..orderBy([
          (t) => OrderingTerm(expression: t.archived),
          (t) => OrderingTerm(expression: t.sortOrder),
        ]))
      .watch()
      .map((rows) => rows.map(tagFromRow).toList());

  Future<List<Tag>> active() async =>
      (await _ordered().get()).map(tagFromRow).toList();

  Future<void> _checkName(String name, {int? exceptId}) async {
    final clash = await (_db.select(_db.tags)
          ..where(
            (t) =>
                t.name.lower().equals(name.trim().toLowerCase()) &
                (exceptId == null
                    ? const Constant(true)
                    : t.id.equals(exceptId).not()),
          ))
        .getSingleOrNull();
    if (clash != null) throw TagNameTakenException(name.trim());
  }

  Future<int> create({
    required String name,
    required int color,
    required String icon,
    int? monthlyLimitPaise,
  }) async {
    await _checkName(name);
    final maxOrder = await (_db.selectOnly(
      _db.tags,
    )..addColumns([_db.tags.sortOrder.max()])).getSingle();
    return _db
        .into(_db.tags)
        .insert(
          TagsCompanion.insert(
            name: name.trim(),
            colour: color,
            icon: icon,
            monthlyLimitPaise: Value(monthlyLimitPaise),
            sortOrder: Value(
              (maxOrder.read(_db.tags.sortOrder.max()) ?? -1) + 1,
            ),
          ),
        );
  }

  Future<void> update(Tag tag) async {
    await _checkName(tag.name, exceptId: tag.id);
    await (_db.update(_db.tags)..where((t) => t.id.equals(tag.id))).write(
      TagsCompanion(
        name: Value(tag.name.trim()),
        colour: Value(tag.color),
        icon: Value(tag.icon),
        monthlyLimitPaise: Value(tag.monthlyLimitPaise),
        archived: Value(tag.archived),
      ),
    );
  }

  Future<void> setLimit(int tagId, int? limitPaise) =>
      (_db.update(_db.tags)..where((t) => t.id.equals(tagId))).write(
        TagsCompanion(
          monthlyLimitPaise: Value(
            limitPaise == null || limitPaise <= 0 ? null : limitPaise,
          ),
        ),
      );

  /// Archived tags stay on old payments but are hidden from pickers.
  Future<void> setArchived(int tagId, bool archived) =>
      (_db.update(_db.tags)..where((t) => t.id.equals(tagId))).write(
        TagsCompanion(archived: Value(archived)),
      );

  Future<void> reorder(List<int> orderedIds) => _db.batch((b) {
    for (final (i, id) in orderedIds.indexed) {
      b.update(
        _db.tags,
        TagsCompanion(sortOrder: Value(i)),
        where: (t) => t.id.equals(id),
      );
    }
  });
}
