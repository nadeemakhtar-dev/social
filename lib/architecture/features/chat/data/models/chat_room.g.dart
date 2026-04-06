// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_room.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetChatRoomCollection on Isar {
  IsarCollection<ChatRoom> get chatRooms => this.collection();
}

const ChatRoomSchema = CollectionSchema(
  name: r'ChatRoom',
  id: 3645375135519982771,
  properties: {
    r'chatID': PropertySchema(
      id: 0,
      name: r'chatID',
      type: IsarType.string,
    ),
    r'contactImage': PropertySchema(
      id: 1,
      name: r'contactImage',
      type: IsarType.string,
    ),
    r'contactName': PropertySchema(
      id: 2,
      name: r'contactName',
      type: IsarType.string,
    ),
    r'contactUID': PropertySchema(
      id: 3,
      name: r'contactUID',
      type: IsarType.string,
    ),
    r'isSeen': PropertySchema(
      id: 4,
      name: r'isSeen',
      type: IsarType.bool,
    ),
    r'message': PropertySchema(
      id: 5,
      name: r'message',
      type: IsarType.string,
    ),
    r'messageType': PropertySchema(
      id: 6,
      name: r'messageType',
      type: IsarType.string,
    ),
    r'ownerUID': PropertySchema(
      id: 7,
      name: r'ownerUID',
      type: IsarType.string,
    ),
    r'roomID': PropertySchema(
      id: 8,
      name: r'roomID',
      type: IsarType.string,
    ),
    r'senderUID': PropertySchema(
      id: 9,
      name: r'senderUID',
      type: IsarType.string,
    ),
    r'timeSent': PropertySchema(
      id: 10,
      name: r'timeSent',
      type: IsarType.dateTime,
    ),
    r'unreadCount': PropertySchema(
      id: 11,
      name: r'unreadCount',
      type: IsarType.long,
    )
  },
  estimateSize: _chatRoomEstimateSize,
  serialize: _chatRoomSerialize,
  deserialize: _chatRoomDeserialize,
  deserializeProp: _chatRoomDeserializeProp,
  idName: r'id',
  indexes: {
    r'roomID': IndexSchema(
      id: 5423512991348797675,
      name: r'roomID',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'roomID',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'chatID': IndexSchema(
      id: -2762558781865636376,
      name: r'chatID',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'chatID',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'ownerUID': IndexSchema(
      id: -1088719766342772509,
      name: r'ownerUID',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'ownerUID',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'timeSent': IndexSchema(
      id: 3651189837681991531,
      name: r'timeSent',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'timeSent',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _chatRoomGetId,
  getLinks: _chatRoomGetLinks,
  attach: _chatRoomAttach,
  version: '3.1.0+1',
);

int _chatRoomEstimateSize(
  ChatRoom object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.chatID.length * 3;
  bytesCount += 3 + object.contactImage.length * 3;
  bytesCount += 3 + object.contactName.length * 3;
  bytesCount += 3 + object.contactUID.length * 3;
  bytesCount += 3 + object.message.length * 3;
  bytesCount += 3 + object.messageType.length * 3;
  bytesCount += 3 + object.ownerUID.length * 3;
  bytesCount += 3 + object.roomID.length * 3;
  bytesCount += 3 + object.senderUID.length * 3;
  return bytesCount;
}

void _chatRoomSerialize(
  ChatRoom object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.chatID);
  writer.writeString(offsets[1], object.contactImage);
  writer.writeString(offsets[2], object.contactName);
  writer.writeString(offsets[3], object.contactUID);
  writer.writeBool(offsets[4], object.isSeen);
  writer.writeString(offsets[5], object.message);
  writer.writeString(offsets[6], object.messageType);
  writer.writeString(offsets[7], object.ownerUID);
  writer.writeString(offsets[8], object.roomID);
  writer.writeString(offsets[9], object.senderUID);
  writer.writeDateTime(offsets[10], object.timeSent);
  writer.writeLong(offsets[11], object.unreadCount);
}

ChatRoom _chatRoomDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ChatRoom();
  object.chatID = reader.readString(offsets[0]);
  object.contactImage = reader.readString(offsets[1]);
  object.contactName = reader.readString(offsets[2]);
  object.contactUID = reader.readString(offsets[3]);
  object.id = id;
  object.isSeen = reader.readBool(offsets[4]);
  object.message = reader.readString(offsets[5]);
  object.messageType = reader.readString(offsets[6]);
  object.ownerUID = reader.readString(offsets[7]);
  object.roomID = reader.readString(offsets[8]);
  object.senderUID = reader.readString(offsets[9]);
  object.timeSent = reader.readDateTime(offsets[10]);
  object.unreadCount = reader.readLong(offsets[11]);
  return object;
}

P _chatRoomDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readDateTime(offset)) as P;
    case 11:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _chatRoomGetId(ChatRoom object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _chatRoomGetLinks(ChatRoom object) {
  return [];
}

void _chatRoomAttach(IsarCollection<dynamic> col, Id id, ChatRoom object) {
  object.id = id;
}

extension ChatRoomByIndex on IsarCollection<ChatRoom> {
  Future<ChatRoom?> getByRoomID(String roomID) {
    return getByIndex(r'roomID', [roomID]);
  }

  ChatRoom? getByRoomIDSync(String roomID) {
    return getByIndexSync(r'roomID', [roomID]);
  }

  Future<bool> deleteByRoomID(String roomID) {
    return deleteByIndex(r'roomID', [roomID]);
  }

  bool deleteByRoomIDSync(String roomID) {
    return deleteByIndexSync(r'roomID', [roomID]);
  }

  Future<List<ChatRoom?>> getAllByRoomID(List<String> roomIDValues) {
    final values = roomIDValues.map((e) => [e]).toList();
    return getAllByIndex(r'roomID', values);
  }

  List<ChatRoom?> getAllByRoomIDSync(List<String> roomIDValues) {
    final values = roomIDValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'roomID', values);
  }

  Future<int> deleteAllByRoomID(List<String> roomIDValues) {
    final values = roomIDValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'roomID', values);
  }

  int deleteAllByRoomIDSync(List<String> roomIDValues) {
    final values = roomIDValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'roomID', values);
  }

  Future<Id> putByRoomID(ChatRoom object) {
    return putByIndex(r'roomID', object);
  }

  Id putByRoomIDSync(ChatRoom object, {bool saveLinks = true}) {
    return putByIndexSync(r'roomID', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByRoomID(List<ChatRoom> objects) {
    return putAllByIndex(r'roomID', objects);
  }

  List<Id> putAllByRoomIDSync(List<ChatRoom> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'roomID', objects, saveLinks: saveLinks);
  }
}

extension ChatRoomQueryWhereSort on QueryBuilder<ChatRoom, ChatRoom, QWhere> {
  QueryBuilder<ChatRoom, ChatRoom, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhere> anyTimeSent() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'timeSent'),
      );
    });
  }
}

extension ChatRoomQueryWhere on QueryBuilder<ChatRoom, ChatRoom, QWhereClause> {
  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> idBetween(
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

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> roomIDEqualTo(
      String roomID) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'roomID',
        value: [roomID],
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> roomIDNotEqualTo(
      String roomID) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'roomID',
              lower: [],
              upper: [roomID],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'roomID',
              lower: [roomID],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'roomID',
              lower: [roomID],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'roomID',
              lower: [],
              upper: [roomID],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> chatIDEqualTo(
      String chatID) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'chatID',
        value: [chatID],
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> chatIDNotEqualTo(
      String chatID) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'chatID',
              lower: [],
              upper: [chatID],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'chatID',
              lower: [chatID],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'chatID',
              lower: [chatID],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'chatID',
              lower: [],
              upper: [chatID],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> ownerUIDEqualTo(
      String ownerUID) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'ownerUID',
        value: [ownerUID],
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> ownerUIDNotEqualTo(
      String ownerUID) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'ownerUID',
              lower: [],
              upper: [ownerUID],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'ownerUID',
              lower: [ownerUID],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'ownerUID',
              lower: [ownerUID],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'ownerUID',
              lower: [],
              upper: [ownerUID],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> timeSentEqualTo(
      DateTime timeSent) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'timeSent',
        value: [timeSent],
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> timeSentNotEqualTo(
      DateTime timeSent) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timeSent',
              lower: [],
              upper: [timeSent],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timeSent',
              lower: [timeSent],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timeSent',
              lower: [timeSent],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timeSent',
              lower: [],
              upper: [timeSent],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> timeSentGreaterThan(
    DateTime timeSent, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timeSent',
        lower: [timeSent],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> timeSentLessThan(
    DateTime timeSent, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timeSent',
        lower: [],
        upper: [timeSent],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterWhereClause> timeSentBetween(
    DateTime lowerTimeSent,
    DateTime upperTimeSent, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timeSent',
        lower: [lowerTimeSent],
        includeLower: includeLower,
        upper: [upperTimeSent],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ChatRoomQueryFilter
    on QueryBuilder<ChatRoom, ChatRoom, QFilterCondition> {
  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'chatID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'chatID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'chatID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'chatID',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'chatID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'chatID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'chatID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'chatID',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'chatID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> chatIDIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'chatID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactImageEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contactImage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      contactImageGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contactImage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactImageLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contactImage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactImageBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contactImage',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      contactImageStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'contactImage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactImageEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'contactImage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactImageContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'contactImage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactImageMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'contactImage',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      contactImageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contactImage',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      contactImageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'contactImage',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contactName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      contactNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contactName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contactName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contactName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'contactName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'contactName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'contactName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'contactName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contactName',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      contactNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'contactName',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contactUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contactUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contactUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contactUID',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'contactUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'contactUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'contactUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'contactUID',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> contactUIDIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contactUID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      contactUIDIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'contactUID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> idBetween(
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

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> isSeenEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isSeen',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'message',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'message',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'message',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'message',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'message',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'message',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'message',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'message',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'message',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'message',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'messageType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      messageTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'messageType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'messageType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'messageType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'messageType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'messageType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'messageType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'messageType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> messageTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'messageType',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      messageTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'messageType',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ownerUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ownerUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ownerUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ownerUID',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'ownerUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'ownerUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'ownerUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'ownerUID',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ownerUID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> ownerUIDIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'ownerUID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roomID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'roomID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'roomID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'roomID',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'roomID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'roomID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'roomID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'roomID',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roomID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> roomIDIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'roomID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'senderUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'senderUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'senderUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'senderUID',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'senderUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'senderUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'senderUID',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'senderUID',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> senderUIDIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'senderUID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      senderUIDIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'senderUID',
        value: '',
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> timeSentEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timeSent',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> timeSentGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timeSent',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> timeSentLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timeSent',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> timeSentBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timeSent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> unreadCountEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'unreadCount',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition>
      unreadCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'unreadCount',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> unreadCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'unreadCount',
        value: value,
      ));
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterFilterCondition> unreadCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'unreadCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ChatRoomQueryObject
    on QueryBuilder<ChatRoom, ChatRoom, QFilterCondition> {}

extension ChatRoomQueryLinks
    on QueryBuilder<ChatRoom, ChatRoom, QFilterCondition> {}

extension ChatRoomQuerySortBy on QueryBuilder<ChatRoom, ChatRoom, QSortBy> {
  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByChatID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chatID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByChatIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chatID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByContactImage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactImage', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByContactImageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactImage', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByContactName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactName', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByContactNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactName', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByContactUID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactUID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByContactUIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactUID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByIsSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSeen', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByIsSeenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSeen', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByMessage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'message', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByMessageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'message', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByMessageType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageType', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByMessageTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageType', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByOwnerUID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByOwnerUIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByRoomID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByRoomIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortBySenderUID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderUID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortBySenderUIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderUID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByTimeSent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeSent', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByTimeSentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeSent', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> sortByUnreadCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.desc);
    });
  }
}

extension ChatRoomQuerySortThenBy
    on QueryBuilder<ChatRoom, ChatRoom, QSortThenBy> {
  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByChatID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chatID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByChatIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chatID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByContactImage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactImage', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByContactImageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactImage', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByContactName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactName', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByContactNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactName', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByContactUID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactUID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByContactUIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contactUID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByIsSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSeen', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByIsSeenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSeen', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByMessage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'message', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByMessageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'message', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByMessageType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageType', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByMessageTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageType', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByOwnerUID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByOwnerUIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerUID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByRoomID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByRoomIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenBySenderUID() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderUID', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenBySenderUIDDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderUID', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByTimeSent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeSent', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByTimeSentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timeSent', Sort.desc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.asc);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QAfterSortBy> thenByUnreadCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.desc);
    });
  }
}

extension ChatRoomQueryWhereDistinct
    on QueryBuilder<ChatRoom, ChatRoom, QDistinct> {
  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByChatID(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'chatID', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByContactImage(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contactImage', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByContactName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contactName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByContactUID(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contactUID', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByIsSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSeen');
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByMessage(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'message', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByMessageType(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'messageType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByOwnerUID(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerUID', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByRoomID(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roomID', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctBySenderUID(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'senderUID', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByTimeSent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timeSent');
    });
  }

  QueryBuilder<ChatRoom, ChatRoom, QDistinct> distinctByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'unreadCount');
    });
  }
}

extension ChatRoomQueryProperty
    on QueryBuilder<ChatRoom, ChatRoom, QQueryProperty> {
  QueryBuilder<ChatRoom, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> chatIDProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'chatID');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> contactImageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contactImage');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> contactNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contactName');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> contactUIDProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contactUID');
    });
  }

  QueryBuilder<ChatRoom, bool, QQueryOperations> isSeenProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSeen');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> messageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'message');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> messageTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'messageType');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> ownerUIDProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerUID');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> roomIDProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roomID');
    });
  }

  QueryBuilder<ChatRoom, String, QQueryOperations> senderUIDProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'senderUID');
    });
  }

  QueryBuilder<ChatRoom, DateTime, QQueryOperations> timeSentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timeSent');
    });
  }

  QueryBuilder<ChatRoom, int, QQueryOperations> unreadCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'unreadCount');
    });
  }
}
