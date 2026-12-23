// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetThemeModelCollection on Isar {
  IsarCollection<ThemeModel> get themeModels => this.collection();
}

const ThemeModelSchema = CollectionSchema(
  name: r'ThemeModel',
  id: 4612194354298508629,
  properties: {
    r'ageBand': PropertySchema(
      id: 0,
      name: r'ageBand',
      type: IsarType.string,
    ),
    r'backgroundPath': PropertySchema(
      id: 1,
      name: r'backgroundPath',
      type: IsarType.string,
    ),
    r'iconPath': PropertySchema(
      id: 2,
      name: r'iconPath',
      type: IsarType.string,
    ),
    r'languages': PropertySchema(
      id: 3,
      name: r'languages',
      type: IsarType.stringList,
    ),
    r'learningAreas': PropertySchema(
      id: 4,
      name: r'learningAreas',
      type: IsarType.stringList,
    ),
    r'missions': PropertySchema(
      id: 5,
      name: r'missions',
      type: IsarType.stringList,
    ),
    r'offlineEnabled': PropertySchema(
      id: 6,
      name: r'offlineEnabled',
      type: IsarType.bool,
    ),
    r'parentActivityId': PropertySchema(
      id: 7,
      name: r'parentActivityId',
      type: IsarType.string,
    ),
    r'themeId': PropertySchema(
      id: 8,
      name: r'themeId',
      type: IsarType.string,
    ),
    r'titleKey': PropertySchema(
      id: 9,
      name: r'titleKey',
      type: IsarType.string,
    )
  },
  estimateSize: _themeModelEstimateSize,
  serialize: _themeModelSerialize,
  deserialize: _themeModelDeserialize,
  deserializeProp: _themeModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'themeId': IndexSchema(
      id: 2474229918109385772,
      name: r'themeId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'themeId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _themeModelGetId,
  getLinks: _themeModelGetLinks,
  attach: _themeModelAttach,
  version: '3.4.1',
);

int _themeModelEstimateSize(
  ThemeModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.ageBand.length * 3;
  {
    final value = object.backgroundPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.iconPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.languages.length * 3;
  {
    for (var i = 0; i < object.languages.length; i++) {
      final value = object.languages[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.learningAreas.length * 3;
  {
    for (var i = 0; i < object.learningAreas.length; i++) {
      final value = object.learningAreas[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.missions.length * 3;
  {
    for (var i = 0; i < object.missions.length; i++) {
      final value = object.missions[i];
      bytesCount += value.length * 3;
    }
  }
  {
    final value = object.parentActivityId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.themeId.length * 3;
  bytesCount += 3 + object.titleKey.length * 3;
  return bytesCount;
}

void _themeModelSerialize(
  ThemeModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.ageBand);
  writer.writeString(offsets[1], object.backgroundPath);
  writer.writeString(offsets[2], object.iconPath);
  writer.writeStringList(offsets[3], object.languages);
  writer.writeStringList(offsets[4], object.learningAreas);
  writer.writeStringList(offsets[5], object.missions);
  writer.writeBool(offsets[6], object.offlineEnabled);
  writer.writeString(offsets[7], object.parentActivityId);
  writer.writeString(offsets[8], object.themeId);
  writer.writeString(offsets[9], object.titleKey);
}

ThemeModel _themeModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ThemeModel();
  object.ageBand = reader.readString(offsets[0]);
  object.backgroundPath = reader.readStringOrNull(offsets[1]);
  object.iconPath = reader.readStringOrNull(offsets[2]);
  object.id = id;
  object.languages = reader.readStringList(offsets[3]) ?? [];
  object.learningAreas = reader.readStringList(offsets[4]) ?? [];
  object.missions = reader.readStringList(offsets[5]) ?? [];
  object.offlineEnabled = reader.readBool(offsets[6]);
  object.parentActivityId = reader.readStringOrNull(offsets[7]);
  object.themeId = reader.readString(offsets[8]);
  object.titleKey = reader.readString(offsets[9]);
  return object;
}

P _themeModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringList(offset) ?? []) as P;
    case 4:
      return (reader.readStringList(offset) ?? []) as P;
    case 5:
      return (reader.readStringList(offset) ?? []) as P;
    case 6:
      return (reader.readBool(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _themeModelGetId(ThemeModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _themeModelGetLinks(ThemeModel object) {
  return [];
}

void _themeModelAttach(IsarCollection<dynamic> col, Id id, ThemeModel object) {
  object.id = id;
}

extension ThemeModelByIndex on IsarCollection<ThemeModel> {
  Future<ThemeModel?> getByThemeId(String themeId) {
    return getByIndex(r'themeId', [themeId]);
  }

  ThemeModel? getByThemeIdSync(String themeId) {
    return getByIndexSync(r'themeId', [themeId]);
  }

  Future<bool> deleteByThemeId(String themeId) {
    return deleteByIndex(r'themeId', [themeId]);
  }

  bool deleteByThemeIdSync(String themeId) {
    return deleteByIndexSync(r'themeId', [themeId]);
  }

  Future<List<ThemeModel?>> getAllByThemeId(List<String> themeIdValues) {
    final values = themeIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'themeId', values);
  }

  List<ThemeModel?> getAllByThemeIdSync(List<String> themeIdValues) {
    final values = themeIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'themeId', values);
  }

  Future<int> deleteAllByThemeId(List<String> themeIdValues) {
    final values = themeIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'themeId', values);
  }

  int deleteAllByThemeIdSync(List<String> themeIdValues) {
    final values = themeIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'themeId', values);
  }

  Future<Id> putByThemeId(ThemeModel object) {
    return putByIndex(r'themeId', object);
  }

  Id putByThemeIdSync(ThemeModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'themeId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByThemeId(List<ThemeModel> objects) {
    return putAllByIndex(r'themeId', objects);
  }

  List<Id> putAllByThemeIdSync(List<ThemeModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'themeId', objects, saveLinks: saveLinks);
  }
}

extension ThemeModelQueryWhereSort
    on QueryBuilder<ThemeModel, ThemeModel, QWhere> {
  QueryBuilder<ThemeModel, ThemeModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ThemeModelQueryWhere
    on QueryBuilder<ThemeModel, ThemeModel, QWhereClause> {
  QueryBuilder<ThemeModel, ThemeModel, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterWhereClause> themeIdEqualTo(
      String themeId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'themeId',
        value: [themeId],
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterWhereClause> themeIdNotEqualTo(
      String themeId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'themeId',
              lower: [],
              upper: [themeId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'themeId',
              lower: [themeId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'themeId',
              lower: [themeId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'themeId',
              lower: [],
              upper: [themeId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension ThemeModelQueryFilter
    on QueryBuilder<ThemeModel, ThemeModel, QFilterCondition> {
  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ageBand',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      ageBandGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ageBand',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ageBand',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ageBand',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'ageBand',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'ageBand',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'ageBand',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'ageBand',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> ageBandIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ageBand',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      ageBandIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'ageBand',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'backgroundPath',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'backgroundPath',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'backgroundPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'backgroundPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'backgroundPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'backgroundPath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'backgroundPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'backgroundPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'backgroundPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'backgroundPath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'backgroundPath',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      backgroundPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'backgroundPath',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> iconPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'iconPath',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      iconPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'iconPath',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> iconPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'iconPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      iconPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'iconPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> iconPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'iconPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> iconPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'iconPath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      iconPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'iconPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> iconPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'iconPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> iconPathContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'iconPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> iconPathMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'iconPath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      iconPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'iconPath',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      iconPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'iconPath',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'languages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'languages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'languages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'languages',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'languages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'languages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'languages',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'languages',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'languages',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'languages',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'languages',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'languages',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'languages',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'languages',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'languages',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      languagesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'languages',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'learningAreas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'learningAreas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'learningAreas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'learningAreas',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'learningAreas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'learningAreas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'learningAreas',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'learningAreas',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'learningAreas',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'learningAreas',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningAreas',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningAreas',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningAreas',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningAreas',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningAreas',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      learningAreasLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningAreas',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'missions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'missions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'missions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'missions',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'missions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'missions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'missions',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'missions',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'missions',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'missions',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'missions',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'missions',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'missions',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'missions',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'missions',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      missionsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'missions',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      offlineEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'offlineEnabled',
        value: value,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'parentActivityId',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'parentActivityId',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'parentActivityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'parentActivityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'parentActivityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'parentActivityId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'parentActivityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'parentActivityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'parentActivityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'parentActivityId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'parentActivityId',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      parentActivityIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'parentActivityId',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'themeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      themeIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'themeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'themeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'themeId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'themeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'themeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'themeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'themeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> themeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'themeId',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      themeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'themeId',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> titleKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'titleKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      titleKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'titleKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> titleKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'titleKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> titleKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'titleKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      titleKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'titleKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> titleKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'titleKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> titleKeyContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'titleKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition> titleKeyMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'titleKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      titleKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'titleKey',
        value: '',
      ));
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterFilterCondition>
      titleKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'titleKey',
        value: '',
      ));
    });
  }
}

extension ThemeModelQueryObject
    on QueryBuilder<ThemeModel, ThemeModel, QFilterCondition> {}

extension ThemeModelQueryLinks
    on QueryBuilder<ThemeModel, ThemeModel, QFilterCondition> {}

extension ThemeModelQuerySortBy
    on QueryBuilder<ThemeModel, ThemeModel, QSortBy> {
  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByAgeBand() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ageBand', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByAgeBandDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ageBand', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByBackgroundPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backgroundPath', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy>
      sortByBackgroundPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backgroundPath', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByIconPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconPath', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByIconPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconPath', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByOfflineEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'offlineEnabled', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy>
      sortByOfflineEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'offlineEnabled', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByParentActivityId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parentActivityId', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy>
      sortByParentActivityIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parentActivityId', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByThemeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByThemeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByTitleKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'titleKey', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> sortByTitleKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'titleKey', Sort.desc);
    });
  }
}

extension ThemeModelQuerySortThenBy
    on QueryBuilder<ThemeModel, ThemeModel, QSortThenBy> {
  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByAgeBand() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ageBand', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByAgeBandDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ageBand', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByBackgroundPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backgroundPath', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy>
      thenByBackgroundPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backgroundPath', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByIconPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconPath', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByIconPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconPath', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByOfflineEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'offlineEnabled', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy>
      thenByOfflineEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'offlineEnabled', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByParentActivityId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parentActivityId', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy>
      thenByParentActivityIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'parentActivityId', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByThemeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByThemeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.desc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByTitleKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'titleKey', Sort.asc);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QAfterSortBy> thenByTitleKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'titleKey', Sort.desc);
    });
  }
}

extension ThemeModelQueryWhereDistinct
    on QueryBuilder<ThemeModel, ThemeModel, QDistinct> {
  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByAgeBand(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ageBand', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByBackgroundPath(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'backgroundPath',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByIconPath(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'iconPath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByLanguages() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'languages');
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByLearningAreas() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'learningAreas');
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByMissions() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'missions');
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByOfflineEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'offlineEnabled');
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByParentActivityId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'parentActivityId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByThemeId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'themeId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ThemeModel, ThemeModel, QDistinct> distinctByTitleKey(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'titleKey', caseSensitive: caseSensitive);
    });
  }
}

extension ThemeModelQueryProperty
    on QueryBuilder<ThemeModel, ThemeModel, QQueryProperty> {
  QueryBuilder<ThemeModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ThemeModel, String, QQueryOperations> ageBandProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ageBand');
    });
  }

  QueryBuilder<ThemeModel, String?, QQueryOperations> backgroundPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'backgroundPath');
    });
  }

  QueryBuilder<ThemeModel, String?, QQueryOperations> iconPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'iconPath');
    });
  }

  QueryBuilder<ThemeModel, List<String>, QQueryOperations> languagesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'languages');
    });
  }

  QueryBuilder<ThemeModel, List<String>, QQueryOperations>
      learningAreasProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'learningAreas');
    });
  }

  QueryBuilder<ThemeModel, List<String>, QQueryOperations> missionsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'missions');
    });
  }

  QueryBuilder<ThemeModel, bool, QQueryOperations> offlineEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'offlineEnabled');
    });
  }

  QueryBuilder<ThemeModel, String?, QQueryOperations>
      parentActivityIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'parentActivityId');
    });
  }

  QueryBuilder<ThemeModel, String, QQueryOperations> themeIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'themeId');
    });
  }

  QueryBuilder<ThemeModel, String, QQueryOperations> titleKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'titleKey');
    });
  }
}
