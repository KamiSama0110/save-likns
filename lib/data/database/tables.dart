import 'package:drift/drift.dart';

class Folders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get colorValue => integer()();
  TextColumn get emoji => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  IntColumn get colorValue => integer().nullable()();
}

@TableIndex(name: 'links_network', columns: {#network})
@TableIndex(name: 'links_folder_id', columns: {#folderId})
@TableIndex(name: 'links_created_at', columns: {#createdAt})
class Links extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text()();
  TextColumn get normalizedUrl => text().unique()();
  TextColumn get title => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get author => text().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get network => text()();
  IntColumn get folderId => integer()
      .nullable()
      .customConstraint('REFERENCES folders(id) ON DELETE SET NULL')();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get metadataStatus =>
      text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class LinkTags extends Table {
  IntColumn get linkId => integer()
      .customConstraint('NOT NULL REFERENCES links(id) ON DELETE CASCADE')();
  IntColumn get tagId => integer()
      .customConstraint('NOT NULL REFERENCES tags(id) ON DELETE CASCADE')();

  @override
  Set<Column<Object>> get primaryKey => {linkId, tagId};
}
