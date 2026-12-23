// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_progress.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetChildProgressCollection on Isar {
  IsarCollection<ChildProgress> get childProgress => this.collection();
}

const ChildProgressSchema = CollectionSchema(
  name: r'ChildProgress',
  id: -5127213291646646817,
  properties: {
    r'badgeCounts': PropertySchema(
      id: 0,
      name: r'badgeCounts',
      type: IsarType.longList,
    ),
    r'badgeNames': PropertySchema(
      id: 1,
      name: r'badgeNames',
      type: IsarType.stringList,
    ),
    r'childId': PropertySchema(
      id: 2,
      name: r'childId',
      type: IsarType.string,
    ),
    r'completedThemes': PropertySchema(
      id: 3,
      name: r'completedThemes',
      type: IsarType.stringList,
    ),
    r'totalScore': PropertySchema(
      id: 4,
      name: r'totalScore',
      type: IsarType.long,
    )
  },
  estimateSize: _childProgressEstimateSize,
  serialize: _childProgressSerialize,
  deserialize: _childProgressDeserialize,
  deserializeProp: _childProgressDeserializeProp,
  idName: r'id',
  indexes: {
    r'childId': IndexSchema(
      id: -5533418659857701897,
      name: r'childId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'childId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _childProgressGetId,
  getLinks: _childProgressGetLinks,
  attach: _childProgressAttach,
  version: '3.4.1',
);

int _childProgressEstimateSize(
  ChildProgress object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.badgeCounts.length * 8;
  bytesCount += 3 + object.badgeNames.length * 3;
  {
    for (var i = 0; i < object.badgeNames.length; i++) {
      final value = object.badgeNames[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.childId.length * 3;
  bytesCount += 3 + object.completedThemes.length * 3;
  {
    for (var i = 0; i < object.completedThemes.length; i++) {
      final value = object.completedThemes[i];
      bytesCount += value.length * 3;
    }
  }
  return bytesCount;
}

void _childProgressSerialize(
  ChildProgress object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLongList(offsets[0], object.badgeCounts);
  writer.writeStringList(offsets[1], object.badgeNames);
  writer.writeString(offsets[2], object.childId);
  writer.writeStringList(offsets[3], object.completedThemes);
  writer.writeLong(offsets[4], object.totalScore);
}

ChildProgress _childProgressDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ChildProgress();
  object.badgeCounts = reader.readLongList(offsets[0]) ?? [];
  object.badgeNames = reader.readStringList(offsets[1]) ?? [];
  object.childId = reader.readString(offsets[2]);
  object.completedThemes = reader.readStringList(offsets[3]) ?? [];
  object.id = id;
  object.totalScore = reader.readLong(offsets[4]);
  return object;
}

P _childProgressDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongList(offset) ?? []) as P;
    case 1:
      return (reader.readStringList(offset) ?? []) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readStringList(offset) ?? []) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _childProgressGetId(ChildProgress object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _childProgressGetLinks(ChildProgress object) {
  return [];
}

void _childProgressAttach(
    IsarCollection<dynamic> col, Id id, ChildProgress object) {
  object.id = id;
}

extension ChildProgressByIndex on IsarCollection<ChildProgress> {
  Future<ChildProgress?> getByChildId(String childId) {
    return getByIndex(r'childId', [childId]);
  }

  ChildProgress? getByChildIdSync(String childId) {
    return getByIndexSync(r'childId', [childId]);
  }

  Future<bool> deleteByChildId(String childId) {
    return deleteByIndex(r'childId', [childId]);
  }

  bool deleteByChildIdSync(String childId) {
    return deleteByIndexSync(r'childId', [childId]);
  }

  Future<List<ChildProgress?>> getAllByChildId(List<String> childIdValues) {
    final values = childIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'childId', values);
  }

  List<ChildProgress?> getAllByChildIdSync(List<String> childIdValues) {
    final values = childIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'childId', values);
  }

  Future<int> deleteAllByChildId(List<String> childIdValues) {
    final values = childIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'childId', values);
  }

  int deleteAllByChildIdSync(List<String> childIdValues) {
    final values = childIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'childId', values);
  }

  Future<Id> putByChildId(ChildProgress object) {
    return putByIndex(r'childId', object);
  }

  Id putByChildIdSync(ChildProgress object, {bool saveLinks = true}) {
    return putByIndexSync(r'childId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByChildId(List<ChildProgress> objects) {
    return putAllByIndex(r'childId', objects);
  }

  List<Id> putAllByChildIdSync(List<ChildProgress> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'childId', objects, saveLinks: saveLinks);
  }
}

extension ChildProgressQueryWhereSort
    on QueryBuilder<ChildProgress, ChildProgress, QWhere> {
  QueryBuilder<ChildProgress, ChildProgress, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ChildProgressQueryWhere
    on QueryBuilder<ChildProgress, ChildProgress, QWhereClause> {
  QueryBuilder<ChildProgress, ChildProgress, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterWhereClause> idNotEqualTo(
      Id id) {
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

  QueryBuilder<ChildProgress, ChildProgress, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterWhereClause> idBetween(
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

  QueryBuilder<ChildProgress, ChildProgress, QAfterWhereClause> childIdEqualTo(
      String childId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'childId',
        value: [childId],
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterWhereClause>
      childIdNotEqualTo(String childId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'childId',
              lower: [],
              upper: [childId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'childId',
              lower: [childId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'childId',
              lower: [childId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'childId',
              lower: [],
              upper: [childId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension ChildProgressQueryFilter
    on QueryBuilder<ChildProgress, ChildProgress, QFilterCondition> {
  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'badgeCounts',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'badgeCounts',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'badgeCounts',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'badgeCounts',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeCounts',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeCounts',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeCounts',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeCounts',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeCounts',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeCountsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeCounts',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'badgeNames',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'badgeNames',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'badgeNames',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'badgeNames',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'badgeNames',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'badgeNames',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'badgeNames',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'badgeNames',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'badgeNames',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'badgeNames',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeNames',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeNames',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeNames',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeNames',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeNames',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      badgeNamesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'badgeNames',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'childId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'childId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'childId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'childId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'childId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'childId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'childId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'childId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'childId',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      childIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'childId',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'completedThemes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'completedThemes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'completedThemes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'completedThemes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'completedThemes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'completedThemes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'completedThemes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'completedThemes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'completedThemes',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'completedThemes',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'completedThemes',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'completedThemes',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'completedThemes',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'completedThemes',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'completedThemes',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      completedThemesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'completedThemes',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition> idBetween(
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

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      totalScoreEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalScore',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      totalScoreGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalScore',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      totalScoreLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalScore',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterFilterCondition>
      totalScoreBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ChildProgressQueryObject
    on QueryBuilder<ChildProgress, ChildProgress, QFilterCondition> {}

extension ChildProgressQueryLinks
    on QueryBuilder<ChildProgress, ChildProgress, QFilterCondition> {}

extension ChildProgressQuerySortBy
    on QueryBuilder<ChildProgress, ChildProgress, QSortBy> {
  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> sortByChildId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'childId', Sort.asc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> sortByChildIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'childId', Sort.desc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> sortByTotalScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.asc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy>
      sortByTotalScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.desc);
    });
  }
}

extension ChildProgressQuerySortThenBy
    on QueryBuilder<ChildProgress, ChildProgress, QSortThenBy> {
  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> thenByChildId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'childId', Sort.asc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> thenByChildIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'childId', Sort.desc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy> thenByTotalScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.asc);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QAfterSortBy>
      thenByTotalScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.desc);
    });
  }
}

extension ChildProgressQueryWhereDistinct
    on QueryBuilder<ChildProgress, ChildProgress, QDistinct> {
  QueryBuilder<ChildProgress, ChildProgress, QDistinct>
      distinctByBadgeCounts() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'badgeCounts');
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QDistinct> distinctByBadgeNames() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'badgeNames');
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QDistinct> distinctByChildId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'childId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QDistinct>
      distinctByCompletedThemes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'completedThemes');
    });
  }

  QueryBuilder<ChildProgress, ChildProgress, QDistinct> distinctByTotalScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalScore');
    });
  }
}

extension ChildProgressQueryProperty
    on QueryBuilder<ChildProgress, ChildProgress, QQueryProperty> {
  QueryBuilder<ChildProgress, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ChildProgress, List<int>, QQueryOperations>
      badgeCountsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'badgeCounts');
    });
  }

  QueryBuilder<ChildProgress, List<String>, QQueryOperations>
      badgeNamesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'badgeNames');
    });
  }

  QueryBuilder<ChildProgress, String, QQueryOperations> childIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'childId');
    });
  }

  QueryBuilder<ChildProgress, List<String>, QQueryOperations>
      completedThemesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'completedThemes');
    });
  }

  QueryBuilder<ChildProgress, int, QQueryOperations> totalScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalScore');
    });
  }
}
