/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:huddle_server/src/generated/area.dart' as _ile2cpjd;
import 'package:huddle_server/src/generated/area_going.dart' as _is8wos2r;
import 'package:huddle_server/src/generated/blocked_person.dart' as _ia8gwblm;
import 'package:huddle_server/src/generated/chat_line.dart' as _itzafl68;
import 'package:huddle_server/src/generated/party_view.dart' as _iav107ak;
import 'package:huddle_server/src/generated/past_ride.dart' as _ipb57cmy;
import 'package:huddle_server/src/generated/place.dart' as _iiwhk6q1;
import 'package:huddle_server/src/generated/place_result.dart' as _i47rvw56;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'app_language.dart' as _ih6qz9bo;
import 'area.dart' as _i5gtkc5a;
import 'area_going.dart' as _i47u9ekt;
import 'block.dart' as _i4zx6p2m;
import 'blocked_person.dart' as _ijxdb01u;
import 'chat_line.dart' as _i7o85aar;
import 'chat_message.dart' as _ivuncx2e;
import 'email_check.dart' as _i0zp6p0s;
import 'future_calls_generated_models/practice_future_call_advance_model.dart'
    as _ixmxszgk;
import 'gender.dart' as _i7sh9gcj;
import 'group_access.dart' as _iuju821r;
import 'group_going.dart' as _ip6tmwbr;
import 'group_impact.dart' as _in09ndzx;
import 'huddle_exception.dart' as _ieyor966;
import 'join_mode.dart' as _i1yb0qp8;
import 'member_status.dart' as _iolegqnm;
import 'my_profile.dart' as _i1hmtol2;
import 'party.dart' as _iqh9lzv8;
import 'party_detail.dart' as _i60ca4zj;
import 'party_event.dart' as _ilu0bj9y;
import 'party_event_type.dart' as _io7ul7gt;
import 'party_member.dart' as _io7jnc5o;
import 'party_status.dart' as _id7m5phg;
import 'party_view.dart' as _i7nzwjxs;
import 'past_ride.dart' as _ir6z9mnx;
import 'phrase_key.dart' as _if49zlpt;
import 'place.dart' as _isaqapjx;
import 'place_result.dart' as _i0zpfmve;
import 'profile.dart' as _ilz0o8l0;
import 'public_member.dart' as _ir5lqezt;
import 'report.dart' as _i2t8i3ij;
import 'report_reason.dart' as _ijgj7dn0;
import 'ride_feedback.dart' as _izsnv2rm;
import 'ride_summary.dart' as _isdt0dzf;
import 'rider.dart' as _ip9hsy4o;
import 'vehicle.dart' as _imszitsy;
import 'voice_clip.dart' as _ijzso130;
export 'app_language.dart';
export 'area.dart';
export 'area_going.dart';
export 'block.dart';
export 'blocked_person.dart';
export 'chat_line.dart';
export 'chat_message.dart';
export 'email_check.dart';
export 'gender.dart';
export 'group_access.dart';
export 'group_going.dart';
export 'group_impact.dart';
export 'huddle_exception.dart';
export 'join_mode.dart';
export 'member_status.dart';
export 'my_profile.dart';
export 'party.dart';
export 'party_detail.dart';
export 'party_event.dart';
export 'party_event_type.dart';
export 'party_member.dart';
export 'party_status.dart';
export 'party_view.dart';
export 'past_ride.dart';
export 'phrase_key.dart';
export 'place.dart';
export 'place_result.dart';
export 'profile.dart';
export 'public_member.dart';
export 'report.dart';
export 'report_reason.dart';
export 'ride_feedback.dart';
export 'ride_summary.dart';
export 'rider.dart';
export 'vehicle.dart';
export 'voice_clip.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ih6qz9bo.AppLanguage>,
          _is.getType<_i5gtkc5a.Area>,
          _is.getType<_i47u9ekt.AreaGoing>,
          _is.getType<_i4zx6p2m.Block>,
          _is.getType<_ijxdb01u.BlockedPerson>,
          _is.getType<_i7o85aar.ChatLine>,
          _is.getType<_ivuncx2e.ChatMessage>,
          _is.getType<_i0zp6p0s.EmailCheck>,
          _is.getType<_ixmxszgk.PracticeFutureCallAdvanceModel>,
          _is.getType<_i7sh9gcj.Gender>,
          _is.getType<_iuju821r.GroupAccess>,
          _is.getType<_ip6tmwbr.GroupGoing>,
          _is.getType<_in09ndzx.GroupImpact>,
          _is.getType<_ieyor966.HuddleException>,
          _is.getType<_i1yb0qp8.JoinMode>,
          _is.getType<_iolegqnm.MemberStatus>,
          _is.getType<_i1hmtol2.MyProfile>,
          _is.getType<_iqh9lzv8.Party>,
          _is.getType<_i60ca4zj.PartyDetail>,
          _is.getType<_ilu0bj9y.PartyEvent>,
          _is.getType<_io7ul7gt.PartyEventType>,
          _is.getType<_io7jnc5o.PartyMember>,
          _is.getType<_id7m5phg.PartyStatus>,
          _is.getType<_i7nzwjxs.PartyView>,
          _is.getType<_ir6z9mnx.PastRide>,
          _is.getType<_if49zlpt.PhraseKey>,
          _is.getType<_isaqapjx.Place>,
          _is.getType<_i0zpfmve.PlaceResult>,
          _is.getType<_ilz0o8l0.Profile>,
          _is.getType<_ir5lqezt.PublicMember>,
          _is.getType<_i2t8i3ij.Report>,
          _is.getType<_ijgj7dn0.ReportReason>,
          _is.getType<_izsnv2rm.RideFeedback>,
          _is.getType<_isdt0dzf.RideSummary>,
          _is.getType<_ip9hsy4o.Rider>,
          _is.getType<_imszitsy.VehicleType>,
          _is.getType<_ijzso130.VoiceClip>,
          _is.getType<_ih6qz9bo.AppLanguage?>,
          _is.getType<_i5gtkc5a.Area?>,
          _is.getType<_i47u9ekt.AreaGoing?>,
          _is.getType<_i4zx6p2m.Block?>,
          _is.getType<_ijxdb01u.BlockedPerson?>,
          _is.getType<_i7o85aar.ChatLine?>,
          _is.getType<_ivuncx2e.ChatMessage?>,
          _is.getType<_i0zp6p0s.EmailCheck?>,
          _is.getType<_ixmxszgk.PracticeFutureCallAdvanceModel?>,
          _is.getType<_i7sh9gcj.Gender?>,
          _is.getType<_iuju821r.GroupAccess?>,
          _is.getType<_ip6tmwbr.GroupGoing?>,
          _is.getType<_in09ndzx.GroupImpact?>,
          _is.getType<_ieyor966.HuddleException?>,
          _is.getType<_i1yb0qp8.JoinMode?>,
          _is.getType<_iolegqnm.MemberStatus?>,
          _is.getType<_i1hmtol2.MyProfile?>,
          _is.getType<_iqh9lzv8.Party?>,
          _is.getType<_i60ca4zj.PartyDetail?>,
          _is.getType<_ilu0bj9y.PartyEvent?>,
          _is.getType<_io7ul7gt.PartyEventType?>,
          _is.getType<_io7jnc5o.PartyMember?>,
          _is.getType<_id7m5phg.PartyStatus?>,
          _is.getType<_i7nzwjxs.PartyView?>,
          _is.getType<_ir6z9mnx.PastRide?>,
          _is.getType<_if49zlpt.PhraseKey?>,
          _is.getType<_isaqapjx.Place?>,
          _is.getType<_i0zpfmve.PlaceResult?>,
          _is.getType<_ilz0o8l0.Profile?>,
          _is.getType<_ir5lqezt.PublicMember?>,
          _is.getType<_i2t8i3ij.Report?>,
          _is.getType<_ijgj7dn0.ReportReason?>,
          _is.getType<_izsnv2rm.RideFeedback?>,
          _is.getType<_isdt0dzf.RideSummary?>,
          _is.getType<_ip9hsy4o.Rider?>,
          _is.getType<_imszitsy.VehicleType?>,
          _is.getType<_ijzso130.VoiceClip?>,
          _is.getType<Map<String, String>>,
          _is.getType<List<_ir5lqezt.PublicMember>>,
          _is.getType<List<_itzafl68.ChatLine>>,
          _is.getType<List<String>>,
          _is.getType<List<_iiwhk6q1.Place>>,
          _is.getType<List<_is8wos2r.AreaGoing>>,
          _is.getType<List<_ile2cpjd.Area>>,
          _is.getType<List<_iav107ak.PartyView>>,
          _is.getType<List<_ipb57cmy.PastRide>>,
          _is.getType<List<_ia8gwblm.BlockedPerson>>,
          _is.getType<List<_i47rvw56.PlaceResult>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'AppLanguage',
          'Area',
          'AreaGoing',
          'Block',
          'BlockedPerson',
          'ChatLine',
          'ChatMessage',
          'EmailCheck',
          'PracticeFutureCallAdvanceModel',
          'Gender',
          'GroupAccess',
          'GroupGoing',
          'GroupImpact',
          'HuddleException',
          'JoinMode',
          'MemberStatus',
          'MyProfile',
          'Party',
          'PartyDetail',
          'PartyEvent',
          'PartyEventType',
          'PartyMember',
          'PartyStatus',
          'PartyView',
          'PastRide',
          'PhraseKey',
          'Place',
          'PlaceResult',
          'Profile',
          'PublicMember',
          'Report',
          'ReportReason',
          'RideFeedback',
          'RideSummary',
          'Rider',
          'VehicleType',
          'VoiceClip',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'area',
      dartName: 'Area',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'locality',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'lat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'area__name__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'block',
      dartName: 'Block',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'blockerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'blockedId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'block_fk_0',
          columns: ['blockerId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'block_fk_1',
          columns: ['blockedId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'block_pair_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'blockerId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'blockedId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'block_blocked_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'blockedId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'chat_message',
      dartName: 'ChatMessage',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'partyId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'memberId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'language',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AppLanguage',
        ),
        _isp.ColumnDefinition(
          name: 'translations',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'Map<String,String>',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'chat_message_fk_0',
          columns: ['partyId'],
          referenceTable: 'party',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'email_check',
      dartName: 'EmailCheck',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'profileId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'codeHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'attempts',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'email_check_fk_0',
          columns: ['profileId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'email_check_profile_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'profileId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'group_access',
      dartName: 'GroupAccess',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'placeId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'profileId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'grantedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'group_access_fk_0',
          columns: ['placeId'],
          referenceTable: 'place',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'group_access_fk_1',
          columns: ['profileId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'group_access_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'placeId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'profileId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'group_going',
      dartName: 'GroupGoing',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'placeId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'profileId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'areaId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'group_going_fk_0',
          columns: ['placeId'],
          referenceTable: 'place',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'group_going_fk_1',
          columns: ['profileId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'group_going_fk_2',
          columns: ['areaId'],
          referenceTable: 'area',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'group_going_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'placeId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'profileId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'party',
      dartName: 'Party',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'leaderId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'placeId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'areaId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'dropLat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'dropLng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'vehicle',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:VehicleType',
        ),
        _isp.ColumnDefinition(
          name: 'seats',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'joinMode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:JoinMode',
        ),
        _isp.ColumnDefinition(
          name: 'womenOnly',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'showExactDrop',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'leavesAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PartyStatus',
        ),
        _isp.ColumnDefinition(
          name: 'openAtMeet',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'practice',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'quotedFare',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'colorIndex',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'flashPattern',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'ridePlate',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'payerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'doneAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'party_fk_0',
          columns: ['leaderId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'party_fk_1',
          columns: ['placeId'],
          referenceTable: 'place',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'party_fk_2',
          columns: ['areaId'],
          referenceTable: 'area',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'party_place_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'placeId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'party_member',
      dartName: 'PartyMember',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'partyId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'profileId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'riderName',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'riderGender',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:Gender?',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MemberStatus',
        ),
        _isp.ColumnDefinition(
          name: 'etaAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'joinedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'reachedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'unpaid',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'dismissedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'agreedShare',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'tripToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'party_member_fk_0',
          columns: ['partyId'],
          referenceTable: 'party',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'party_member_fk_1',
          columns: ['profileId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'party_member__tripToken__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tripToken',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'party_member_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'partyId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'profileId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'party_member_profile_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'profileId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'place',
      dartName: 'Place',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'lat',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'lng',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'group',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'closesAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'place__code__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'profile',
      dartName: 'Profile',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'phone',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'displayName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'username',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'showUsername',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'gender',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:Gender?',
        ),
        _isp.ColumnDefinition(
          name: 'language',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:AppLanguage?',
        ),
        _isp.ColumnDefinition(
          name: 'emergencyContact',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'\'',
        ),
        _isp.ColumnDefinition(
          name: 'practice',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'verifiedEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'emailVerifiedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'womenOnlyPausedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'completedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'profile__authUserId__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'profile__phone__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'phone',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'profile__username__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'username',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'profile__verifiedEmail__unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'verifiedEmail',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'report',
      dartName: 'Report',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'reporterId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reportedId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'partyId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ReportReason',
        ),
        _isp.ColumnDefinition(
          name: 'note',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'report_fk_0',
          columns: ['reporterId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'report_fk_1',
          columns: ['reportedId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'report_fk_2',
          columns: ['partyId'],
          referenceTable: 'party',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'ride_feedback',
      dartName: 'RideFeedback',
      schema: 'public',
      module: 'huddle',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'partyId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'profileId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'again',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'ride_feedback_fk_0',
          columns: ['partyId'],
          referenceTable: 'party',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'ride_feedback_fk_1',
          columns: ['profileId'],
          referenceTable: 'profile',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ride_feedback_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'partyId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'profileId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ih6qz9bo.AppLanguage) {
      return _ih6qz9bo.AppLanguage.fromJson(data) as T;
    }
    if (t == _i5gtkc5a.Area) {
      return _i5gtkc5a.Area.fromJson(data) as T;
    }
    if (t == _i47u9ekt.AreaGoing) {
      return _i47u9ekt.AreaGoing.fromJson(data) as T;
    }
    if (t == _i4zx6p2m.Block) {
      return _i4zx6p2m.Block.fromJson(data) as T;
    }
    if (t == _ijxdb01u.BlockedPerson) {
      return _ijxdb01u.BlockedPerson.fromJson(data) as T;
    }
    if (t == _i7o85aar.ChatLine) {
      return _i7o85aar.ChatLine.fromJson(data) as T;
    }
    if (t == _ivuncx2e.ChatMessage) {
      return _ivuncx2e.ChatMessage.fromJson(data) as T;
    }
    if (t == _i0zp6p0s.EmailCheck) {
      return _i0zp6p0s.EmailCheck.fromJson(data) as T;
    }
    if (t == _ixmxszgk.PracticeFutureCallAdvanceModel) {
      return _ixmxszgk.PracticeFutureCallAdvanceModel.fromJson(data) as T;
    }
    if (t == _i7sh9gcj.Gender) {
      return _i7sh9gcj.Gender.fromJson(data) as T;
    }
    if (t == _iuju821r.GroupAccess) {
      return _iuju821r.GroupAccess.fromJson(data) as T;
    }
    if (t == _ip6tmwbr.GroupGoing) {
      return _ip6tmwbr.GroupGoing.fromJson(data) as T;
    }
    if (t == _in09ndzx.GroupImpact) {
      return _in09ndzx.GroupImpact.fromJson(data) as T;
    }
    if (t == _ieyor966.HuddleException) {
      return _ieyor966.HuddleException.fromJson(data) as T;
    }
    if (t == _i1yb0qp8.JoinMode) {
      return _i1yb0qp8.JoinMode.fromJson(data) as T;
    }
    if (t == _iolegqnm.MemberStatus) {
      return _iolegqnm.MemberStatus.fromJson(data) as T;
    }
    if (t == _i1hmtol2.MyProfile) {
      return _i1hmtol2.MyProfile.fromJson(data) as T;
    }
    if (t == _iqh9lzv8.Party) {
      return _iqh9lzv8.Party.fromJson(data) as T;
    }
    if (t == _i60ca4zj.PartyDetail) {
      return _i60ca4zj.PartyDetail.fromJson(data) as T;
    }
    if (t == _ilu0bj9y.PartyEvent) {
      return _ilu0bj9y.PartyEvent.fromJson(data) as T;
    }
    if (t == _io7ul7gt.PartyEventType) {
      return _io7ul7gt.PartyEventType.fromJson(data) as T;
    }
    if (t == _io7jnc5o.PartyMember) {
      return _io7jnc5o.PartyMember.fromJson(data) as T;
    }
    if (t == _id7m5phg.PartyStatus) {
      return _id7m5phg.PartyStatus.fromJson(data) as T;
    }
    if (t == _i7nzwjxs.PartyView) {
      return _i7nzwjxs.PartyView.fromJson(data) as T;
    }
    if (t == _ir6z9mnx.PastRide) {
      return _ir6z9mnx.PastRide.fromJson(data) as T;
    }
    if (t == _if49zlpt.PhraseKey) {
      return _if49zlpt.PhraseKey.fromJson(data) as T;
    }
    if (t == _isaqapjx.Place) {
      return _isaqapjx.Place.fromJson(data) as T;
    }
    if (t == _i0zpfmve.PlaceResult) {
      return _i0zpfmve.PlaceResult.fromJson(data) as T;
    }
    if (t == _ilz0o8l0.Profile) {
      return _ilz0o8l0.Profile.fromJson(data) as T;
    }
    if (t == _ir5lqezt.PublicMember) {
      return _ir5lqezt.PublicMember.fromJson(data) as T;
    }
    if (t == _i2t8i3ij.Report) {
      return _i2t8i3ij.Report.fromJson(data) as T;
    }
    if (t == _ijgj7dn0.ReportReason) {
      return _ijgj7dn0.ReportReason.fromJson(data) as T;
    }
    if (t == _izsnv2rm.RideFeedback) {
      return _izsnv2rm.RideFeedback.fromJson(data) as T;
    }
    if (t == _isdt0dzf.RideSummary) {
      return _isdt0dzf.RideSummary.fromJson(data) as T;
    }
    if (t == _ip9hsy4o.Rider) {
      return _ip9hsy4o.Rider.fromJson(data) as T;
    }
    if (t == _imszitsy.VehicleType) {
      return _imszitsy.VehicleType.fromJson(data) as T;
    }
    if (t == _ijzso130.VoiceClip) {
      return _ijzso130.VoiceClip.fromJson(data) as T;
    }
    if (t == _is.getType<_ih6qz9bo.AppLanguage?>()) {
      return (data != null ? _ih6qz9bo.AppLanguage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5gtkc5a.Area?>()) {
      return (data != null ? _i5gtkc5a.Area.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i47u9ekt.AreaGoing?>()) {
      return (data != null ? _i47u9ekt.AreaGoing.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4zx6p2m.Block?>()) {
      return (data != null ? _i4zx6p2m.Block.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijxdb01u.BlockedPerson?>()) {
      return (data != null ? _ijxdb01u.BlockedPerson.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i7o85aar.ChatLine?>()) {
      return (data != null ? _i7o85aar.ChatLine.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ivuncx2e.ChatMessage?>()) {
      return (data != null ? _ivuncx2e.ChatMessage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0zp6p0s.EmailCheck?>()) {
      return (data != null ? _i0zp6p0s.EmailCheck.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ixmxszgk.PracticeFutureCallAdvanceModel?>()) {
      return (data != null
              ? _ixmxszgk.PracticeFutureCallAdvanceModel.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i7sh9gcj.Gender?>()) {
      return (data != null ? _i7sh9gcj.Gender.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iuju821r.GroupAccess?>()) {
      return (data != null ? _iuju821r.GroupAccess.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ip6tmwbr.GroupGoing?>()) {
      return (data != null ? _ip6tmwbr.GroupGoing.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_in09ndzx.GroupImpact?>()) {
      return (data != null ? _in09ndzx.GroupImpact.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ieyor966.HuddleException?>()) {
      return (data != null ? _ieyor966.HuddleException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i1yb0qp8.JoinMode?>()) {
      return (data != null ? _i1yb0qp8.JoinMode.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iolegqnm.MemberStatus?>()) {
      return (data != null ? _iolegqnm.MemberStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1hmtol2.MyProfile?>()) {
      return (data != null ? _i1hmtol2.MyProfile.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iqh9lzv8.Party?>()) {
      return (data != null ? _iqh9lzv8.Party.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i60ca4zj.PartyDetail?>()) {
      return (data != null ? _i60ca4zj.PartyDetail.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilu0bj9y.PartyEvent?>()) {
      return (data != null ? _ilu0bj9y.PartyEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_io7ul7gt.PartyEventType?>()) {
      return (data != null ? _io7ul7gt.PartyEventType.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_io7jnc5o.PartyMember?>()) {
      return (data != null ? _io7jnc5o.PartyMember.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_id7m5phg.PartyStatus?>()) {
      return (data != null ? _id7m5phg.PartyStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7nzwjxs.PartyView?>()) {
      return (data != null ? _i7nzwjxs.PartyView.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ir6z9mnx.PastRide?>()) {
      return (data != null ? _ir6z9mnx.PastRide.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_if49zlpt.PhraseKey?>()) {
      return (data != null ? _if49zlpt.PhraseKey.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isaqapjx.Place?>()) {
      return (data != null ? _isaqapjx.Place.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0zpfmve.PlaceResult?>()) {
      return (data != null ? _i0zpfmve.PlaceResult.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilz0o8l0.Profile?>()) {
      return (data != null ? _ilz0o8l0.Profile.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ir5lqezt.PublicMember?>()) {
      return (data != null ? _ir5lqezt.PublicMember.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2t8i3ij.Report?>()) {
      return (data != null ? _i2t8i3ij.Report.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijgj7dn0.ReportReason?>()) {
      return (data != null ? _ijgj7dn0.ReportReason.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izsnv2rm.RideFeedback?>()) {
      return (data != null ? _izsnv2rm.RideFeedback.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isdt0dzf.RideSummary?>()) {
      return (data != null ? _isdt0dzf.RideSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ip9hsy4o.Rider?>()) {
      return (data != null ? _ip9hsy4o.Rider.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imszitsy.VehicleType?>()) {
      return (data != null ? _imszitsy.VehicleType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijzso130.VoiceClip?>()) {
      return (data != null ? _ijzso130.VoiceClip.fromJson(data) : null) as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_ir5lqezt.PublicMember>) {
      return (data as List)
              .map((e) => deserialize<_ir5lqezt.PublicMember>(e))
              .toList()
          as T;
    }
    if (t == List<_itzafl68.ChatLine>) {
      return (data as List)
              .map((e) => deserialize<_itzafl68.ChatLine>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iiwhk6q1.Place>) {
      return (data as List).map((e) => deserialize<_iiwhk6q1.Place>(e)).toList()
          as T;
    }
    if (t == List<_is8wos2r.AreaGoing>) {
      return (data as List)
              .map((e) => deserialize<_is8wos2r.AreaGoing>(e))
              .toList()
          as T;
    }
    if (t == List<_ile2cpjd.Area>) {
      return (data as List).map((e) => deserialize<_ile2cpjd.Area>(e)).toList()
          as T;
    }
    if (t == List<_iav107ak.PartyView>) {
      return (data as List)
              .map((e) => deserialize<_iav107ak.PartyView>(e))
              .toList()
          as T;
    }
    if (t == List<_ipb57cmy.PastRide>) {
      return (data as List)
              .map((e) => deserialize<_ipb57cmy.PastRide>(e))
              .toList()
          as T;
    }
    if (t == List<_ia8gwblm.BlockedPerson>) {
      return (data as List)
              .map((e) => deserialize<_ia8gwblm.BlockedPerson>(e))
              .toList()
          as T;
    }
    if (t == List<_i47rvw56.PlaceResult>) {
      return (data as List)
              .map((e) => deserialize<_i47rvw56.PlaceResult>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ih6qz9bo.AppLanguage => 'AppLanguage',
      _i5gtkc5a.Area => 'Area',
      _i47u9ekt.AreaGoing => 'AreaGoing',
      _i4zx6p2m.Block => 'Block',
      _ijxdb01u.BlockedPerson => 'BlockedPerson',
      _i7o85aar.ChatLine => 'ChatLine',
      _ivuncx2e.ChatMessage => 'ChatMessage',
      _i0zp6p0s.EmailCheck => 'EmailCheck',
      _ixmxszgk.PracticeFutureCallAdvanceModel =>
        'PracticeFutureCallAdvanceModel',
      _i7sh9gcj.Gender => 'Gender',
      _iuju821r.GroupAccess => 'GroupAccess',
      _ip6tmwbr.GroupGoing => 'GroupGoing',
      _in09ndzx.GroupImpact => 'GroupImpact',
      _ieyor966.HuddleException => 'HuddleException',
      _i1yb0qp8.JoinMode => 'JoinMode',
      _iolegqnm.MemberStatus => 'MemberStatus',
      _i1hmtol2.MyProfile => 'MyProfile',
      _iqh9lzv8.Party => 'Party',
      _i60ca4zj.PartyDetail => 'PartyDetail',
      _ilu0bj9y.PartyEvent => 'PartyEvent',
      _io7ul7gt.PartyEventType => 'PartyEventType',
      _io7jnc5o.PartyMember => 'PartyMember',
      _id7m5phg.PartyStatus => 'PartyStatus',
      _i7nzwjxs.PartyView => 'PartyView',
      _ir6z9mnx.PastRide => 'PastRide',
      _if49zlpt.PhraseKey => 'PhraseKey',
      _isaqapjx.Place => 'Place',
      _i0zpfmve.PlaceResult => 'PlaceResult',
      _ilz0o8l0.Profile => 'Profile',
      _ir5lqezt.PublicMember => 'PublicMember',
      _i2t8i3ij.Report => 'Report',
      _ijgj7dn0.ReportReason => 'ReportReason',
      _izsnv2rm.RideFeedback => 'RideFeedback',
      _isdt0dzf.RideSummary => 'RideSummary',
      _ip9hsy4o.Rider => 'Rider',
      _imszitsy.VehicleType => 'VehicleType',
      _ijzso130.VoiceClip => 'VoiceClip',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('huddle.', '');
    }

    switch (data) {
      case _ih6qz9bo.AppLanguage():
        return 'AppLanguage';
      case _i5gtkc5a.Area():
        return 'Area';
      case _i47u9ekt.AreaGoing():
        return 'AreaGoing';
      case _i4zx6p2m.Block():
        return 'Block';
      case _ijxdb01u.BlockedPerson():
        return 'BlockedPerson';
      case _i7o85aar.ChatLine():
        return 'ChatLine';
      case _ivuncx2e.ChatMessage():
        return 'ChatMessage';
      case _i0zp6p0s.EmailCheck():
        return 'EmailCheck';
      case _ixmxszgk.PracticeFutureCallAdvanceModel():
        return 'PracticeFutureCallAdvanceModel';
      case _i7sh9gcj.Gender():
        return 'Gender';
      case _iuju821r.GroupAccess():
        return 'GroupAccess';
      case _ip6tmwbr.GroupGoing():
        return 'GroupGoing';
      case _in09ndzx.GroupImpact():
        return 'GroupImpact';
      case _ieyor966.HuddleException():
        return 'HuddleException';
      case _i1yb0qp8.JoinMode():
        return 'JoinMode';
      case _iolegqnm.MemberStatus():
        return 'MemberStatus';
      case _i1hmtol2.MyProfile():
        return 'MyProfile';
      case _iqh9lzv8.Party():
        return 'Party';
      case _i60ca4zj.PartyDetail():
        return 'PartyDetail';
      case _ilu0bj9y.PartyEvent():
        return 'PartyEvent';
      case _io7ul7gt.PartyEventType():
        return 'PartyEventType';
      case _io7jnc5o.PartyMember():
        return 'PartyMember';
      case _id7m5phg.PartyStatus():
        return 'PartyStatus';
      case _i7nzwjxs.PartyView():
        return 'PartyView';
      case _ir6z9mnx.PastRide():
        return 'PastRide';
      case _if49zlpt.PhraseKey():
        return 'PhraseKey';
      case _isaqapjx.Place():
        return 'Place';
      case _i0zpfmve.PlaceResult():
        return 'PlaceResult';
      case _ilz0o8l0.Profile():
        return 'Profile';
      case _ir5lqezt.PublicMember():
        return 'PublicMember';
      case _i2t8i3ij.Report():
        return 'Report';
      case _ijgj7dn0.ReportReason():
        return 'ReportReason';
      case _izsnv2rm.RideFeedback():
        return 'RideFeedback';
      case _isdt0dzf.RideSummary():
        return 'RideSummary';
      case _ip9hsy4o.Rider():
        return 'Rider';
      case _imszitsy.VehicleType():
        return 'VehicleType';
      case _ijzso130.VoiceClip():
        return 'VoiceClip';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AppLanguage') {
      return deserialize<_ih6qz9bo.AppLanguage>(data['data']);
    }
    if (dataClassName == 'Area') {
      return deserialize<_i5gtkc5a.Area>(data['data']);
    }
    if (dataClassName == 'AreaGoing') {
      return deserialize<_i47u9ekt.AreaGoing>(data['data']);
    }
    if (dataClassName == 'Block') {
      return deserialize<_i4zx6p2m.Block>(data['data']);
    }
    if (dataClassName == 'BlockedPerson') {
      return deserialize<_ijxdb01u.BlockedPerson>(data['data']);
    }
    if (dataClassName == 'ChatLine') {
      return deserialize<_i7o85aar.ChatLine>(data['data']);
    }
    if (dataClassName == 'ChatMessage') {
      return deserialize<_ivuncx2e.ChatMessage>(data['data']);
    }
    if (dataClassName == 'EmailCheck') {
      return deserialize<_i0zp6p0s.EmailCheck>(data['data']);
    }
    if (dataClassName == 'PracticeFutureCallAdvanceModel') {
      return deserialize<_ixmxszgk.PracticeFutureCallAdvanceModel>(
        data['data'],
      );
    }
    if (dataClassName == 'Gender') {
      return deserialize<_i7sh9gcj.Gender>(data['data']);
    }
    if (dataClassName == 'GroupAccess') {
      return deserialize<_iuju821r.GroupAccess>(data['data']);
    }
    if (dataClassName == 'GroupGoing') {
      return deserialize<_ip6tmwbr.GroupGoing>(data['data']);
    }
    if (dataClassName == 'GroupImpact') {
      return deserialize<_in09ndzx.GroupImpact>(data['data']);
    }
    if (dataClassName == 'HuddleException') {
      return deserialize<_ieyor966.HuddleException>(data['data']);
    }
    if (dataClassName == 'JoinMode') {
      return deserialize<_i1yb0qp8.JoinMode>(data['data']);
    }
    if (dataClassName == 'MemberStatus') {
      return deserialize<_iolegqnm.MemberStatus>(data['data']);
    }
    if (dataClassName == 'MyProfile') {
      return deserialize<_i1hmtol2.MyProfile>(data['data']);
    }
    if (dataClassName == 'Party') {
      return deserialize<_iqh9lzv8.Party>(data['data']);
    }
    if (dataClassName == 'PartyDetail') {
      return deserialize<_i60ca4zj.PartyDetail>(data['data']);
    }
    if (dataClassName == 'PartyEvent') {
      return deserialize<_ilu0bj9y.PartyEvent>(data['data']);
    }
    if (dataClassName == 'PartyEventType') {
      return deserialize<_io7ul7gt.PartyEventType>(data['data']);
    }
    if (dataClassName == 'PartyMember') {
      return deserialize<_io7jnc5o.PartyMember>(data['data']);
    }
    if (dataClassName == 'PartyStatus') {
      return deserialize<_id7m5phg.PartyStatus>(data['data']);
    }
    if (dataClassName == 'PartyView') {
      return deserialize<_i7nzwjxs.PartyView>(data['data']);
    }
    if (dataClassName == 'PastRide') {
      return deserialize<_ir6z9mnx.PastRide>(data['data']);
    }
    if (dataClassName == 'PhraseKey') {
      return deserialize<_if49zlpt.PhraseKey>(data['data']);
    }
    if (dataClassName == 'Place') {
      return deserialize<_isaqapjx.Place>(data['data']);
    }
    if (dataClassName == 'PlaceResult') {
      return deserialize<_i0zpfmve.PlaceResult>(data['data']);
    }
    if (dataClassName == 'Profile') {
      return deserialize<_ilz0o8l0.Profile>(data['data']);
    }
    if (dataClassName == 'PublicMember') {
      return deserialize<_ir5lqezt.PublicMember>(data['data']);
    }
    if (dataClassName == 'Report') {
      return deserialize<_i2t8i3ij.Report>(data['data']);
    }
    if (dataClassName == 'ReportReason') {
      return deserialize<_ijgj7dn0.ReportReason>(data['data']);
    }
    if (dataClassName == 'RideFeedback') {
      return deserialize<_izsnv2rm.RideFeedback>(data['data']);
    }
    if (dataClassName == 'RideSummary') {
      return deserialize<_isdt0dzf.RideSummary>(data['data']);
    }
    if (dataClassName == 'Rider') {
      return deserialize<_ip9hsy4o.Rider>(data['data']);
    }
    if (dataClassName == 'VehicleType') {
      return deserialize<_imszitsy.VehicleType>(data['data']);
    }
    if (dataClassName == 'VoiceClip') {
      return deserialize<_ijzso130.VoiceClip>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('huddle', this);
    _iacs.Protocol().registerHostProtocol('huddle', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i5gtkc5a.Area:
        return _i5gtkc5a.Area.t;
      case _i4zx6p2m.Block:
        return _i4zx6p2m.Block.t;
      case _ivuncx2e.ChatMessage:
        return _ivuncx2e.ChatMessage.t;
      case _i0zp6p0s.EmailCheck:
        return _i0zp6p0s.EmailCheck.t;
      case _iuju821r.GroupAccess:
        return _iuju821r.GroupAccess.t;
      case _ip6tmwbr.GroupGoing:
        return _ip6tmwbr.GroupGoing.t;
      case _iqh9lzv8.Party:
        return _iqh9lzv8.Party.t;
      case _io7jnc5o.PartyMember:
        return _io7jnc5o.PartyMember.t;
      case _isaqapjx.Place:
        return _isaqapjx.Place.t;
      case _ilz0o8l0.Profile:
        return _ilz0o8l0.Profile.t;
      case _i2t8i3ij.Report:
        return _i2t8i3ij.Report.t;
      case _izsnv2rm.RideFeedback:
        return _izsnv2rm.RideFeedback.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'huddle';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
