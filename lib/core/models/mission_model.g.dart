// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mission_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetMissionModelCollection on Isar {
  IsarCollection<MissionModel> get missionModels => this.collection();
}

const MissionModelSchema = CollectionSchema(
  name: r'MissionModel',
  id: 3976238352109843434,
  properties: {
    r'activityType': PropertySchema(
      id: 0,
      name: r'activityType',
      type: IsarType.string,
    ),
    r'difficulty': PropertySchema(
      id: 1,
      name: r'difficulty',
      type: IsarType.long,
    ),
    r'estimatedDurationMinutes': PropertySchema(
      id: 2,
      name: r'estimatedDurationMinutes',
      type: IsarType.long,
    ),
    r'evidenceTypes': PropertySchema(
      id: 3,
      name: r'evidenceTypes',
      type: IsarType.stringList,
    ),
    r'learningOutcomes': PropertySchema(
      id: 4,
      name: r'learningOutcomes',
      type: IsarType.stringList,
    ),
    r'missionId': PropertySchema(
      id: 5,
      name: r'missionId',
      type: IsarType.string,
    ),
    r'themeId': PropertySchema(
      id: 6,
      name: r'themeId',
      type: IsarType.string,
    )
  },
  estimateSize: _missionModelEstimateSize,
  serialize: _missionModelSerialize,
  deserialize: _missionModelDeserialize,
  deserializeProp: _missionModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'missionId': IndexSchema(
      id: 3765417159790828251,
      name: r'missionId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'missionId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'themeId': IndexSchema(
      id: 2474229918109385772,
      name: r'themeId',
      unique: false,
      replace: false,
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
  getId: _missionModelGetId,
  getLinks: _missionModelGetLinks,
  attach: _missionModelAttach,
  version: '3.4.1',
);

int _missionModelEstimateSize(
  MissionModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.activityType.length * 3;
  bytesCount += 3 + object.evidenceTypes.length * 3;
  {
    for (var i = 0; i < object.evidenceTypes.length; i++) {
      final value = object.evidenceTypes[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.learningOutcomes.length * 3;
  {
    for (var i = 0; i < object.learningOutcomes.length; i++) {
      final value = object.learningOutcomes[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.missionId.length * 3;
  bytesCount += 3 + object.themeId.length * 3;
  return bytesCount;
}

void _missionModelSerialize(
  MissionModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.activityType);
  writer.writeLong(offsets[1], object.difficulty);
  writer.writeLong(offsets[2], object.estimatedDurationMinutes);
  writer.writeStringList(offsets[3], object.evidenceTypes);
  writer.writeStringList(offsets[4], object.learningOutcomes);
  writer.writeString(offsets[5], object.missionId);
  writer.writeString(offsets[6], object.themeId);
}

MissionModel _missionModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = MissionModel();
  object.activityType = reader.readString(offsets[0]);
  object.difficulty = reader.readLong(offsets[1]);
  object.estimatedDurationMinutes = reader.readLong(offsets[2]);
  object.evidenceTypes = reader.readStringList(offsets[3]) ?? [];
  object.id = id;
  object.learningOutcomes = reader.readStringList(offsets[4]) ?? [];
  object.missionId = reader.readString(offsets[5]);
  object.themeId = reader.readString(offsets[6]);
  return object;
}

P _missionModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readStringList(offset) ?? []) as P;
    case 4:
      return (reader.readStringList(offset) ?? []) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _missionModelGetId(MissionModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _missionModelGetLinks(MissionModel object) {
  return [];
}

void _missionModelAttach(
    IsarCollection<dynamic> col, Id id, MissionModel object) {
  object.id = id;
}

extension MissionModelByIndex on IsarCollection<MissionModel> {
  Future<MissionModel?> getByMissionId(String missionId) {
    return getByIndex(r'missionId', [missionId]);
  }

  MissionModel? getByMissionIdSync(String missionId) {
    return getByIndexSync(r'missionId', [missionId]);
  }

  Future<bool> deleteByMissionId(String missionId) {
    return deleteByIndex(r'missionId', [missionId]);
  }

  bool deleteByMissionIdSync(String missionId) {
    return deleteByIndexSync(r'missionId', [missionId]);
  }

  Future<List<MissionModel?>> getAllByMissionId(List<String> missionIdValues) {
    final values = missionIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'missionId', values);
  }

  List<MissionModel?> getAllByMissionIdSync(List<String> missionIdValues) {
    final values = missionIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'missionId', values);
  }

  Future<int> deleteAllByMissionId(List<String> missionIdValues) {
    final values = missionIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'missionId', values);
  }

  int deleteAllByMissionIdSync(List<String> missionIdValues) {
    final values = missionIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'missionId', values);
  }

  Future<Id> putByMissionId(MissionModel object) {
    return putByIndex(r'missionId', object);
  }

  Id putByMissionIdSync(MissionModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'missionId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByMissionId(List<MissionModel> objects) {
    return putAllByIndex(r'missionId', objects);
  }

  List<Id> putAllByMissionIdSync(List<MissionModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'missionId', objects, saveLinks: saveLinks);
  }
}

extension MissionModelQueryWhereSort
    on QueryBuilder<MissionModel, MissionModel, QWhere> {
  QueryBuilder<MissionModel, MissionModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension MissionModelQueryWhere
    on QueryBuilder<MissionModel, MissionModel, QWhereClause> {
  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> idBetween(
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

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> missionIdEqualTo(
      String missionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'missionId',
        value: [missionId],
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause>
      missionIdNotEqualTo(String missionId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'missionId',
              lower: [],
              upper: [missionId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'missionId',
              lower: [missionId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'missionId',
              lower: [missionId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'missionId',
              lower: [],
              upper: [missionId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> themeIdEqualTo(
      String themeId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'themeId',
        value: [themeId],
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterWhereClause> themeIdNotEqualTo(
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

extension MissionModelQueryFilter
    on QueryBuilder<MissionModel, MissionModel, QFilterCondition> {
  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'activityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'activityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'activityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'activityType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'activityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'activityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'activityType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'activityType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'activityType',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      activityTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'activityType',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      difficultyEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'difficulty',
        value: value,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      difficultyGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'difficulty',
        value: value,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      difficultyLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'difficulty',
        value: value,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      difficultyBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'difficulty',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      estimatedDurationMinutesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estimatedDurationMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      estimatedDurationMinutesGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estimatedDurationMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      estimatedDurationMinutesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estimatedDurationMinutes',
        value: value,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      estimatedDurationMinutesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estimatedDurationMinutes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'evidenceTypes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'evidenceTypes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'evidenceTypes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'evidenceTypes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'evidenceTypes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'evidenceTypes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'evidenceTypes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'evidenceTypes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'evidenceTypes',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'evidenceTypes',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'evidenceTypes',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'evidenceTypes',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'evidenceTypes',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'evidenceTypes',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'evidenceTypes',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      evidenceTypesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'evidenceTypes',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition> idBetween(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'learningOutcomes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'learningOutcomes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'learningOutcomes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'learningOutcomes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'learningOutcomes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'learningOutcomes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'learningOutcomes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'learningOutcomes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'learningOutcomes',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'learningOutcomes',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningOutcomes',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningOutcomes',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningOutcomes',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningOutcomes',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningOutcomes',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      learningOutcomesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'learningOutcomes',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'missionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'missionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'missionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'missionId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'missionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'missionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'missionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'missionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'missionId',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      missionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'missionId',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdEqualTo(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdLessThan(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdBetween(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdStartsWith(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdEndsWith(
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

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'themeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'themeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'themeId',
        value: '',
      ));
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterFilterCondition>
      themeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'themeId',
        value: '',
      ));
    });
  }
}

extension MissionModelQueryObject
    on QueryBuilder<MissionModel, MissionModel, QFilterCondition> {}

extension MissionModelQueryLinks
    on QueryBuilder<MissionModel, MissionModel, QFilterCondition> {}

extension MissionModelQuerySortBy
    on QueryBuilder<MissionModel, MissionModel, QSortBy> {
  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> sortByActivityType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activityType', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      sortByActivityTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activityType', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> sortByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      sortByDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      sortByEstimatedDurationMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDurationMinutes', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      sortByEstimatedDurationMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDurationMinutes', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> sortByMissionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'missionId', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> sortByMissionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'missionId', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> sortByThemeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> sortByThemeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.desc);
    });
  }
}

extension MissionModelQuerySortThenBy
    on QueryBuilder<MissionModel, MissionModel, QSortThenBy> {
  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenByActivityType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activityType', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      thenByActivityTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activityType', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      thenByDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      thenByEstimatedDurationMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDurationMinutes', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy>
      thenByEstimatedDurationMinutesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDurationMinutes', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenByMissionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'missionId', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenByMissionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'missionId', Sort.desc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenByThemeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.asc);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QAfterSortBy> thenByThemeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'themeId', Sort.desc);
    });
  }
}

extension MissionModelQueryWhereDistinct
    on QueryBuilder<MissionModel, MissionModel, QDistinct> {
  QueryBuilder<MissionModel, MissionModel, QDistinct> distinctByActivityType(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activityType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QDistinct> distinctByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'difficulty');
    });
  }

  QueryBuilder<MissionModel, MissionModel, QDistinct>
      distinctByEstimatedDurationMinutes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estimatedDurationMinutes');
    });
  }

  QueryBuilder<MissionModel, MissionModel, QDistinct>
      distinctByEvidenceTypes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'evidenceTypes');
    });
  }

  QueryBuilder<MissionModel, MissionModel, QDistinct>
      distinctByLearningOutcomes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'learningOutcomes');
    });
  }

  QueryBuilder<MissionModel, MissionModel, QDistinct> distinctByMissionId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'missionId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MissionModel, MissionModel, QDistinct> distinctByThemeId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'themeId', caseSensitive: caseSensitive);
    });
  }
}

extension MissionModelQueryProperty
    on QueryBuilder<MissionModel, MissionModel, QQueryProperty> {
  QueryBuilder<MissionModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<MissionModel, String, QQueryOperations> activityTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activityType');
    });
  }

  QueryBuilder<MissionModel, int, QQueryOperations> difficultyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'difficulty');
    });
  }

  QueryBuilder<MissionModel, int, QQueryOperations>
      estimatedDurationMinutesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estimatedDurationMinutes');
    });
  }

  QueryBuilder<MissionModel, List<String>, QQueryOperations>
      evidenceTypesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'evidenceTypes');
    });
  }

  QueryBuilder<MissionModel, List<String>, QQueryOperations>
      learningOutcomesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'learningOutcomes');
    });
  }

  QueryBuilder<MissionModel, String, QQueryOperations> missionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'missionId');
    });
  }

  QueryBuilder<MissionModel, String, QQueryOperations> themeIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'themeId');
    });
  }
}
