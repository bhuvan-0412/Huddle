/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:huddle_server/src/generated/protocol.dart' as _i8h64kwd;
import 'package:serverpod/serverpod.dart' as _is;
import 'area.dart' as _i5gtkc5a;
import 'join_mode.dart' as _i1yb0qp8;
import 'party_status.dart' as _id7m5phg;
import 'place.dart' as _isaqapjx;
import 'vehicle.dart' as _imszitsy;

/// A shared ride being formed: one pickup, one drop, equal split.
abstract class Party implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Party._({
    this.id,
    required this.leaderId,
    required this.placeId,
    this.place,
    required this.areaId,
    this.area,
    required this.dropLat,
    required this.dropLng,
    required this.vehicle,
    required this.seats,
    required this.joinMode,
    required this.womenOnly,
    bool? showExactDrop,
    required this.leavesAt,
    required this.status,
    bool? openAtMeet,
    bool? practice,
    required this.quotedFare,
    this.colorIndex,
    this.flashPattern,
    this.ridePlate,
    this.payerId,
    DateTime? createdAt,
    this.startedAt,
    this.doneAt,
  }) : showExactDrop = showExactDrop ?? false,
       openAtMeet = openAtMeet ?? false,
       practice = practice ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory Party({
    int? id,
    required int leaderId,
    required int placeId,
    _isaqapjx.Place? place,
    required int areaId,
    _i5gtkc5a.Area? area,
    required double dropLat,
    required double dropLng,
    required _imszitsy.VehicleType vehicle,
    required int seats,
    required _i1yb0qp8.JoinMode joinMode,
    required bool womenOnly,
    bool? showExactDrop,
    required DateTime leavesAt,
    required _id7m5phg.PartyStatus status,
    bool? openAtMeet,
    bool? practice,
    required int quotedFare,
    int? colorIndex,
    String? flashPattern,
    String? ridePlate,
    int? payerId,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? doneAt,
  }) = _PartyImpl;

  factory Party.fromJson(Map<String, dynamic> jsonSerialization) {
    return Party(
      id: jsonSerialization['id'] as int?,
      leaderId: jsonSerialization['leaderId'] as int,
      placeId: jsonSerialization['placeId'] as int,
      place: jsonSerialization['place'] == null
          ? null
          : _i8h64kwd.Protocol().deserialize<_isaqapjx.Place>(
              jsonSerialization['place'],
            ),
      areaId: jsonSerialization['areaId'] as int,
      area: jsonSerialization['area'] == null
          ? null
          : _i8h64kwd.Protocol().deserialize<_i5gtkc5a.Area>(
              jsonSerialization['area'],
            ),
      dropLat: (jsonSerialization['dropLat'] as num).toDouble(),
      dropLng: (jsonSerialization['dropLng'] as num).toDouble(),
      vehicle: _imszitsy.VehicleType.fromJson(
        (jsonSerialization['vehicle'] as String),
      ),
      seats: jsonSerialization['seats'] as int,
      joinMode: _i1yb0qp8.JoinMode.fromJson(
        (jsonSerialization['joinMode'] as String),
      ),
      womenOnly: _is.BoolJsonExtension.fromJson(jsonSerialization['womenOnly']),
      showExactDrop: jsonSerialization['showExactDrop'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['showExactDrop']),
      leavesAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['leavesAt'],
      ),
      status: _id7m5phg.PartyStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      openAtMeet: jsonSerialization['openAtMeet'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['openAtMeet']),
      practice: jsonSerialization['practice'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['practice']),
      quotedFare: jsonSerialization['quotedFare'] as int,
      colorIndex: jsonSerialization['colorIndex'] as int?,
      flashPattern: jsonSerialization['flashPattern'] as String?,
      ridePlate: jsonSerialization['ridePlate'] as String?,
      payerId: jsonSerialization['payerId'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      doneAt: jsonSerialization['doneAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['doneAt']),
    );
  }

  static final t = PartyTable();

  static const db = PartyRepository._();

  @override
  int? id;

  int leaderId;

  int placeId;

  _isaqapjx.Place? place;

  int areaId;

  /// The landmark nearest the drop, which names it.
  _i5gtkc5a.Area? area;

  /// The exact drop point. Strangers see it only if [showExactDrop] is on.
  double dropLat;

  double dropLng;

  _imszitsy.VehicleType vehicle;

  int seats;

  _i1yb0qp8.JoinMode joinMode;

  bool womenOnly;

  /// Whether people outside the party may see the exact drop point.
  bool showExactDrop;

  DateTime leavesAt;

  _id7m5phg.PartyStatus status;

  /// True when the leader started Meet alone and others may still join until
  /// the ride starts.
  bool openAtMeet;

  /// True for a practice ride with pretend co-riders.
  bool practice;

  /// The quoted fare in whole rupees, split equally. Members accept it by
  /// checking in.
  int quotedFare;

  /// Index into the app's Go palette. Set when the leader taps Go.
  int? colorIndex;

  /// Short (.) and long (-) flashlight pattern shared by the party at Meet.
  String? flashPattern;

  /// The last four digits on the number plate, so everyone can spot the ride.
  String? ridePlate;

  /// Whose ride it is. They pay the driver and the others pay them back.
  /// Null means the leader.
  int? payerId;

  DateTime createdAt;

  DateTime? startedAt;

  DateTime? doneAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Party]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Party copyWith({
    int? id,
    int? leaderId,
    int? placeId,
    _isaqapjx.Place? place = const _UndefinedParty$place(),
    int? areaId,
    _i5gtkc5a.Area? area = const _UndefinedParty$area(),
    double? dropLat,
    double? dropLng,
    _imszitsy.VehicleType? vehicle,
    int? seats,
    _i1yb0qp8.JoinMode? joinMode,
    bool? womenOnly,
    bool? showExactDrop,
    DateTime? leavesAt,
    _id7m5phg.PartyStatus? status,
    bool? openAtMeet,
    bool? practice,
    int? quotedFare,
    int? colorIndex,
    String? flashPattern,
    String? ridePlate,
    int? payerId,
    DateTime? createdAt,
    DateTime? startedAt = const _is.$UndefinedDateTime(),
    DateTime? doneAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Party',
      if (id != null) 'id': id,
      'leaderId': leaderId,
      'placeId': placeId,
      if (place != null) 'place': place?.toJson(),
      'areaId': areaId,
      if (area != null) 'area': area?.toJson(),
      'dropLat': dropLat,
      'dropLng': dropLng,
      'vehicle': vehicle.toJson(),
      'seats': seats,
      'joinMode': joinMode.toJson(),
      'womenOnly': womenOnly,
      'showExactDrop': showExactDrop,
      'leavesAt': leavesAt.toJson(),
      'status': status.toJson(),
      'openAtMeet': openAtMeet,
      'practice': practice,
      'quotedFare': quotedFare,
      if (colorIndex != null) 'colorIndex': colorIndex,
      if (flashPattern != null) 'flashPattern': flashPattern,
      if (ridePlate != null) 'ridePlate': ridePlate,
      if (payerId != null) 'payerId': payerId,
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (doneAt != null) 'doneAt': doneAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PartyInclude include({
    _isaqapjx.PlaceInclude? place,
    _i5gtkc5a.AreaInclude? area,
  }) {
    return PartyInclude._(
      place: place,
      area: area,
    );
  }

  static PartyIncludeList includeList({
    _is.WhereExpressionBuilder<PartyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyTable>? orderBy,
    _is.OrderByListBuilder<PartyTable>? orderByList,
    PartyInclude? include,
  }) {
    return PartyIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Party.t),
      orderByList: orderByList?.call(Party.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedParty$place extends _is.UndefinedSentinel
    implements _isaqapjx.Place {
  const _UndefinedParty$place();
}

class _UndefinedParty$area extends _is.UndefinedSentinel
    implements _i5gtkc5a.Area {
  const _UndefinedParty$area();
}

class _PartyImpl extends Party {
  _PartyImpl({
    int? id,
    required int leaderId,
    required int placeId,
    _isaqapjx.Place? place,
    required int areaId,
    _i5gtkc5a.Area? area,
    required double dropLat,
    required double dropLng,
    required _imszitsy.VehicleType vehicle,
    required int seats,
    required _i1yb0qp8.JoinMode joinMode,
    required bool womenOnly,
    bool? showExactDrop,
    required DateTime leavesAt,
    required _id7m5phg.PartyStatus status,
    bool? openAtMeet,
    bool? practice,
    required int quotedFare,
    int? colorIndex,
    String? flashPattern,
    String? ridePlate,
    int? payerId,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? doneAt,
  }) : super._(
         id: id,
         leaderId: leaderId,
         placeId: placeId,
         place: place,
         areaId: areaId,
         area: area,
         dropLat: dropLat,
         dropLng: dropLng,
         vehicle: vehicle,
         seats: seats,
         joinMode: joinMode,
         womenOnly: womenOnly,
         showExactDrop: showExactDrop,
         leavesAt: leavesAt,
         status: status,
         openAtMeet: openAtMeet,
         practice: practice,
         quotedFare: quotedFare,
         colorIndex: colorIndex,
         flashPattern: flashPattern,
         ridePlate: ridePlate,
         payerId: payerId,
         createdAt: createdAt,
         startedAt: startedAt,
         doneAt: doneAt,
       );

  /// Returns a shallow copy of this [Party]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Party copyWith({
    Object? id = _Undefined,
    int? leaderId,
    int? placeId,
    _isaqapjx.Place? place = const _UndefinedParty$place(),
    int? areaId,
    _i5gtkc5a.Area? area = const _UndefinedParty$area(),
    double? dropLat,
    double? dropLng,
    _imszitsy.VehicleType? vehicle,
    int? seats,
    _i1yb0qp8.JoinMode? joinMode,
    bool? womenOnly,
    bool? showExactDrop,
    DateTime? leavesAt,
    _id7m5phg.PartyStatus? status,
    bool? openAtMeet,
    bool? practice,
    int? quotedFare,
    Object? colorIndex = _Undefined,
    Object? flashPattern = _Undefined,
    Object? ridePlate = _Undefined,
    Object? payerId = _Undefined,
    DateTime? createdAt,
    DateTime? startedAt = const _is.$UndefinedDateTime(),
    DateTime? doneAt = const _is.$UndefinedDateTime(),
  }) {
    return Party(
      id: id is int? ? id : this.id,
      leaderId: leaderId ?? this.leaderId,
      placeId: placeId ?? this.placeId,
      place: place is _is.UndefinedSentinel ? this.place?.copyWith() : place,
      areaId: areaId ?? this.areaId,
      area: area is _is.UndefinedSentinel ? this.area?.copyWith() : area,
      dropLat: dropLat ?? this.dropLat,
      dropLng: dropLng ?? this.dropLng,
      vehicle: vehicle ?? this.vehicle,
      seats: seats ?? this.seats,
      joinMode: joinMode ?? this.joinMode,
      womenOnly: womenOnly ?? this.womenOnly,
      showExactDrop: showExactDrop ?? this.showExactDrop,
      leavesAt: leavesAt ?? this.leavesAt,
      status: status ?? this.status,
      openAtMeet: openAtMeet ?? this.openAtMeet,
      practice: practice ?? this.practice,
      quotedFare: quotedFare ?? this.quotedFare,
      colorIndex: colorIndex is int? ? colorIndex : this.colorIndex,
      flashPattern: flashPattern is String? ? flashPattern : this.flashPattern,
      ridePlate: ridePlate is String? ? ridePlate : this.ridePlate,
      payerId: payerId is int? ? payerId : this.payerId,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt is _is.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      doneAt: doneAt is _is.UndefinedSentinel ? this.doneAt : doneAt,
    );
  }
}

class PartyUpdateTable extends _is.UpdateTable<PartyTable> {
  PartyUpdateTable(super.table);

  _is.ColumnValue<int, int> leaderId(int value) => _is.ColumnValue(
    table.leaderId,
    value,
  );

  _is.ColumnValue<int, int> placeId(int value) => _is.ColumnValue(
    table.placeId,
    value,
  );

  _is.ColumnValue<int, int> areaId(int value) => _is.ColumnValue(
    table.areaId,
    value,
  );

  _is.ColumnValue<double, double> dropLat(double value) => _is.ColumnValue(
    table.dropLat,
    value,
  );

  _is.ColumnValue<double, double> dropLng(double value) => _is.ColumnValue(
    table.dropLng,
    value,
  );

  _is.ColumnValue<_imszitsy.VehicleType, _imszitsy.VehicleType> vehicle(
    _imszitsy.VehicleType value,
  ) => _is.ColumnValue(
    table.vehicle,
    value,
  );

  _is.ColumnValue<int, int> seats(int value) => _is.ColumnValue(
    table.seats,
    value,
  );

  _is.ColumnValue<_i1yb0qp8.JoinMode, _i1yb0qp8.JoinMode> joinMode(
    _i1yb0qp8.JoinMode value,
  ) => _is.ColumnValue(
    table.joinMode,
    value,
  );

  _is.ColumnValue<bool, bool> womenOnly(bool value) => _is.ColumnValue(
    table.womenOnly,
    value,
  );

  _is.ColumnValue<bool, bool> showExactDrop(bool value) => _is.ColumnValue(
    table.showExactDrop,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> leavesAt(DateTime value) =>
      _is.ColumnValue(
        table.leavesAt,
        value,
      );

  _is.ColumnValue<_id7m5phg.PartyStatus, _id7m5phg.PartyStatus> status(
    _id7m5phg.PartyStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<bool, bool> openAtMeet(bool value) => _is.ColumnValue(
    table.openAtMeet,
    value,
  );

  _is.ColumnValue<bool, bool> practice(bool value) => _is.ColumnValue(
    table.practice,
    value,
  );

  _is.ColumnValue<int, int> quotedFare(int value) => _is.ColumnValue(
    table.quotedFare,
    value,
  );

  _is.ColumnValue<int, int> colorIndex(int? value) => _is.ColumnValue(
    table.colorIndex,
    value,
  );

  _is.ColumnValue<String, String> flashPattern(String? value) =>
      _is.ColumnValue(
        table.flashPattern,
        value,
      );

  _is.ColumnValue<String, String> ridePlate(String? value) => _is.ColumnValue(
    table.ridePlate,
    value,
  );

  _is.ColumnValue<int, int> payerId(int? value) => _is.ColumnValue(
    table.payerId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime? value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> doneAt(DateTime? value) =>
      _is.ColumnValue(
        table.doneAt,
        value,
      );
}

class PartyTable extends _is.Table<int?> {
  PartyTable({super.tableRelation}) : super(tableName: 'party') {
    updateTable = PartyUpdateTable(this);
    leaderId = _is.ColumnInt(
      'leaderId',
      this,
    );
    placeId = _is.ColumnInt(
      'placeId',
      this,
    );
    areaId = _is.ColumnInt(
      'areaId',
      this,
    );
    dropLat = _is.ColumnDouble(
      'dropLat',
      this,
    );
    dropLng = _is.ColumnDouble(
      'dropLng',
      this,
    );
    vehicle = _is.ColumnEnum(
      'vehicle',
      this,
      _is.EnumSerialization.byName,
    );
    seats = _is.ColumnInt(
      'seats',
      this,
    );
    joinMode = _is.ColumnEnum(
      'joinMode',
      this,
      _is.EnumSerialization.byName,
    );
    womenOnly = _is.ColumnBool(
      'womenOnly',
      this,
    );
    showExactDrop = _is.ColumnBool(
      'showExactDrop',
      this,
      hasDefault: true,
    );
    leavesAt = _is.ColumnDateTime(
      'leavesAt',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
    );
    openAtMeet = _is.ColumnBool(
      'openAtMeet',
      this,
      hasDefault: true,
    );
    practice = _is.ColumnBool(
      'practice',
      this,
      hasDefault: true,
    );
    quotedFare = _is.ColumnInt(
      'quotedFare',
      this,
    );
    colorIndex = _is.ColumnInt(
      'colorIndex',
      this,
    );
    flashPattern = _is.ColumnString(
      'flashPattern',
      this,
    );
    ridePlate = _is.ColumnString(
      'ridePlate',
      this,
    );
    payerId = _is.ColumnInt(
      'payerId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
    );
    doneAt = _is.ColumnDateTime(
      'doneAt',
      this,
    );
  }

  late final PartyUpdateTable updateTable;

  late final _is.ColumnInt leaderId;

  late final _is.ColumnInt placeId;

  _isaqapjx.PlaceTable? _place;

  late final _is.ColumnInt areaId;

  /// The landmark nearest the drop, which names it.
  _i5gtkc5a.AreaTable? _area;

  /// The exact drop point. Strangers see it only if [showExactDrop] is on.
  late final _is.ColumnDouble dropLat;

  late final _is.ColumnDouble dropLng;

  late final _is.ColumnEnum<_imszitsy.VehicleType> vehicle;

  late final _is.ColumnInt seats;

  late final _is.ColumnEnum<_i1yb0qp8.JoinMode> joinMode;

  late final _is.ColumnBool womenOnly;

  /// Whether people outside the party may see the exact drop point.
  late final _is.ColumnBool showExactDrop;

  late final _is.ColumnDateTime leavesAt;

  late final _is.ColumnEnum<_id7m5phg.PartyStatus> status;

  /// True when the leader started Meet alone and others may still join until
  /// the ride starts.
  late final _is.ColumnBool openAtMeet;

  /// True for a practice ride with pretend co-riders.
  late final _is.ColumnBool practice;

  /// The quoted fare in whole rupees, split equally. Members accept it by
  /// checking in.
  late final _is.ColumnInt quotedFare;

  /// Index into the app's Go palette. Set when the leader taps Go.
  late final _is.ColumnInt colorIndex;

  /// Short (.) and long (-) flashlight pattern shared by the party at Meet.
  late final _is.ColumnString flashPattern;

  /// The last four digits on the number plate, so everyone can spot the ride.
  late final _is.ColumnString ridePlate;

  /// Whose ride it is. They pay the driver and the others pay them back.
  /// Null means the leader.
  late final _is.ColumnInt payerId;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime startedAt;

  late final _is.ColumnDateTime doneAt;

  _isaqapjx.PlaceTable get place {
    if (_place != null) return _place!;
    _place = _is.createRelationTable(
      relationFieldName: 'place',
      field: Party.t.placeId,
      foreignField: _isaqapjx.Place.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _isaqapjx.PlaceTable(tableRelation: foreignTableRelation),
    );
    return _place!;
  }

  _i5gtkc5a.AreaTable get area {
    if (_area != null) return _area!;
    _area = _is.createRelationTable(
      relationFieldName: 'area',
      field: Party.t.areaId,
      foreignField: _i5gtkc5a.Area.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i5gtkc5a.AreaTable(tableRelation: foreignTableRelation),
    );
    return _area!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    leaderId,
    placeId,
    areaId,
    dropLat,
    dropLng,
    vehicle,
    seats,
    joinMode,
    womenOnly,
    showExactDrop,
    leavesAt,
    status,
    openAtMeet,
    practice,
    quotedFare,
    colorIndex,
    flashPattern,
    ridePlate,
    payerId,
    createdAt,
    startedAt,
    doneAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'place') {
      return place;
    }
    if (relationField == 'area') {
      return area;
    }
    return null;
  }
}

class PartyInclude extends _is.IncludeObject {
  PartyInclude._({
    _isaqapjx.PlaceInclude? place,
    _i5gtkc5a.AreaInclude? area,
  }) {
    _place = place;
    _area = area;
  }

  _isaqapjx.PlaceInclude? _place;

  _i5gtkc5a.AreaInclude? _area;

  @override
  Map<String, _is.Include?> get includes => {
    'place': _place,
    'area': _area,
  };

  @override
  _is.Table<int?> get table => Party.t;
}

class PartyIncludeList extends _is.IncludeList {
  PartyIncludeList._({
    _is.WhereExpressionBuilder<PartyTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Party.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Party.t;
}

class PartyRepository {
  const PartyRepository._();

  final attachRow = const PartyAttachRowRepository._();

  /// Returns a list of [Party]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Party>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyTable>? orderBy,
    _is.OrderByListBuilder<PartyTable>? orderByList,
    _is.Transaction? transaction,
    PartyInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Party>(
      where: where?.call(Party.t),
      orderBy: orderBy?.call(Party.t),
      orderByList: orderByList?.call(Party.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Party]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Party.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Party>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyTable>? orderBy,
    _is.OrderByListBuilder<PartyTable>? orderByList,
    PartyInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Party>(
      where: where?.call(Party.t),
      orderBy: orderBy?.call(Party.t),
      orderByList: orderByList?.call(Party.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Party] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Party?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyTable>? where,
    int? offset,
    _is.OrderByBuilder<PartyTable>? orderBy,
    _is.OrderByListBuilder<PartyTable>? orderByList,
    _is.Transaction? transaction,
    PartyInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Party>(
      where: where?.call(Party.t),
      orderBy: orderBy?.call(Party.t),
      orderByList: orderByList?.call(Party.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Party] by its [id] or null if no such row exists.
  Future<Party?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    PartyInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Party>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Party]s in the list and returns the inserted rows.
  ///
  /// The returned [Party]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Party>> insert(
    _is.DatabaseSession session,
    List<Party> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Party>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Party] and returns the inserted row.
  ///
  /// The returned [Party] will have its `id` field set.
  Future<Party> insertRow(
    _is.DatabaseSession session,
    Party row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Party>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Party]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Party]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Party>> upsert(
    _is.DatabaseSession session,
    List<Party> rows, {
    required _is.ColumnSelections<PartyTable> conflictColumns,
    _is.ColumnSelections<PartyTable>? updateColumns,
    _is.WhereExpressionBuilder<PartyTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Party>(
      rows,
      conflictColumns: conflictColumns(Party.t),
      updateColumns: updateColumns?.call(Party.t),
      updateWhere: updateWhere?.call(Party.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Party] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Party] will have its `id` field set.
  Future<Party?> upsertRow(
    _is.DatabaseSession session,
    Party row, {
    required _is.ColumnSelections<PartyTable> conflictColumns,
    _is.ColumnSelections<PartyTable>? updateColumns,
    _is.WhereExpressionBuilder<PartyTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Party>(
      row,
      conflictColumns: conflictColumns(Party.t),
      updateColumns: updateColumns?.call(Party.t),
      updateWhere: updateWhere?.call(Party.t),
      transaction: transaction,
    );
  }

  /// Updates all [Party]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Party>> update(
    _is.DatabaseSession session,
    List<Party> rows, {
    _is.ColumnSelections<PartyTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Party>(
      rows,
      columns: columns?.call(Party.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Party]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Party> updateRow(
    _is.DatabaseSession session,
    Party row, {
    _is.ColumnSelections<PartyTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Party>(
      row,
      columns: columns?.call(Party.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Party] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Party?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PartyUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Party>(
      id,
      columnValues: columnValues(Party.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Party]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Party>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PartyUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PartyTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PartyTable>? orderBy,
    _is.OrderByListBuilder<PartyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Party>(
      columnValues: columnValues(Party.t.updateTable),
      where: where(Party.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Party.t),
      orderByList: orderByList?.call(Party.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Party]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Party>> delete(
    _is.DatabaseSession session,
    List<Party> rows, {
    _is.OrderByBuilder<PartyTable>? orderBy,
    _is.OrderByListBuilder<PartyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Party>(
      rows,
      orderBy: orderBy?.call(Party.t),
      orderByList: orderByList?.call(Party.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Party].
  Future<Party> deleteRow(
    _is.DatabaseSession session,
    Party row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Party>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Party>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PartyTable> where,
    _is.OrderByBuilder<PartyTable>? orderBy,
    _is.OrderByListBuilder<PartyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Party>(
      where: where(Party.t),
      orderBy: orderBy?.call(Party.t),
      orderByList: orderByList?.call(Party.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PartyTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Party>(
      where: where?.call(Party.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Party] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PartyTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Party>(
      where: where(Party.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class PartyAttachRowRepository {
  const PartyAttachRowRepository._();

  /// Creates a relation between the given [Party] and [Place]
  /// by setting the [Party]'s foreign key `placeId` to refer to the [Place].
  Future<void> place(
    _is.DatabaseSession session,
    Party party,
    _isaqapjx.Place place, {
    _is.Transaction? transaction,
  }) async {
    if (party.id == null) {
      throw ArgumentError.notNull('party.id');
    }
    if (place.id == null) {
      throw ArgumentError.notNull('place.id');
    }

    var $party = party.copyWith(placeId: place.id);
    await session.db.updateRow<Party>(
      $party,
      columns: [Party.t.placeId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Party] and [Area]
  /// by setting the [Party]'s foreign key `areaId` to refer to the [Area].
  Future<void> area(
    _is.DatabaseSession session,
    Party party,
    _i5gtkc5a.Area area, {
    _is.Transaction? transaction,
  }) async {
    if (party.id == null) {
      throw ArgumentError.notNull('party.id');
    }
    if (area.id == null) {
      throw ArgumentError.notNull('area.id');
    }

    var $party = party.copyWith(areaId: area.id);
    await session.db.updateRow<Party>(
      $party,
      columns: [Party.t.areaId],
      transaction: transaction,
    );
  }
}
