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
import 'package:huddle_client/src/protocol/area.dart' as _il63qw8w;
import 'package:huddle_client/src/protocol/area_going.dart' as _ipebtbfr;
import 'package:huddle_client/src/protocol/blocked_person.dart' as _ie7vx9xh;
import 'package:huddle_client/src/protocol/chat_line.dart' as _ivch49qd;
import 'package:huddle_client/src/protocol/party_view.dart' as _i8uefuli;
import 'package:huddle_client/src/protocol/past_ride.dart' as _i0y0tj2j;
import 'package:huddle_client/src/protocol/place.dart' as _ikvkyzpi;
import 'package:huddle_client/src/protocol/place_result.dart' as _isl51gwy;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'app_language.dart' as _ih6qz9bo;
import 'area.dart' as _i5gtkc5a;
import 'area_going.dart' as _i47u9ekt;
import 'blocked_person.dart' as _ijxdb01u;
import 'chat_line.dart' as _i7o85aar;
import 'gender.dart' as _i7sh9gcj;
import 'group_impact.dart' as _in09ndzx;
import 'huddle_exception.dart' as _ieyor966;
import 'join_mode.dart' as _i1yb0qp8;
import 'member_status.dart' as _iolegqnm;
import 'my_profile.dart' as _i1hmtol2;
import 'party_detail.dart' as _i60ca4zj;
import 'party_event.dart' as _ilu0bj9y;
import 'party_event_type.dart' as _io7ul7gt;
import 'party_status.dart' as _id7m5phg;
import 'party_view.dart' as _i7nzwjxs;
import 'past_ride.dart' as _ir6z9mnx;
import 'phrase_key.dart' as _if49zlpt;
import 'place.dart' as _isaqapjx;
import 'place_result.dart' as _i0zpfmve;
import 'public_member.dart' as _ir5lqezt;
import 'report_reason.dart' as _ijgj7dn0;
import 'ride_summary.dart' as _isdt0dzf;
import 'rider.dart' as _ip9hsy4o;
import 'vehicle.dart' as _imszitsy;
import 'voice_clip.dart' as _ijzso130;
export 'app_language.dart';
export 'area.dart';
export 'area_going.dart';
export 'blocked_person.dart';
export 'chat_line.dart';
export 'gender.dart';
export 'group_impact.dart';
export 'huddle_exception.dart';
export 'join_mode.dart';
export 'member_status.dart';
export 'my_profile.dart';
export 'party_detail.dart';
export 'party_event.dart';
export 'party_event_type.dart';
export 'party_status.dart';
export 'party_view.dart';
export 'past_ride.dart';
export 'phrase_key.dart';
export 'place.dart';
export 'place_result.dart';
export 'public_member.dart';
export 'report_reason.dart';
export 'ride_summary.dart';
export 'rider.dart';
export 'vehicle.dart';
export 'voice_clip.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ih6qz9bo.AppLanguage>,
          _isc.getType<_i5gtkc5a.Area>,
          _isc.getType<_i47u9ekt.AreaGoing>,
          _isc.getType<_ijxdb01u.BlockedPerson>,
          _isc.getType<_i7o85aar.ChatLine>,
          _isc.getType<_i7sh9gcj.Gender>,
          _isc.getType<_in09ndzx.GroupImpact>,
          _isc.getType<_ieyor966.HuddleException>,
          _isc.getType<_i1yb0qp8.JoinMode>,
          _isc.getType<_iolegqnm.MemberStatus>,
          _isc.getType<_i1hmtol2.MyProfile>,
          _isc.getType<_i60ca4zj.PartyDetail>,
          _isc.getType<_ilu0bj9y.PartyEvent>,
          _isc.getType<_io7ul7gt.PartyEventType>,
          _isc.getType<_id7m5phg.PartyStatus>,
          _isc.getType<_i7nzwjxs.PartyView>,
          _isc.getType<_ir6z9mnx.PastRide>,
          _isc.getType<_if49zlpt.PhraseKey>,
          _isc.getType<_isaqapjx.Place>,
          _isc.getType<_i0zpfmve.PlaceResult>,
          _isc.getType<_ir5lqezt.PublicMember>,
          _isc.getType<_ijgj7dn0.ReportReason>,
          _isc.getType<_isdt0dzf.RideSummary>,
          _isc.getType<_ip9hsy4o.Rider>,
          _isc.getType<_imszitsy.VehicleType>,
          _isc.getType<_ijzso130.VoiceClip>,
          _isc.getType<_ih6qz9bo.AppLanguage?>,
          _isc.getType<_i5gtkc5a.Area?>,
          _isc.getType<_i47u9ekt.AreaGoing?>,
          _isc.getType<_ijxdb01u.BlockedPerson?>,
          _isc.getType<_i7o85aar.ChatLine?>,
          _isc.getType<_i7sh9gcj.Gender?>,
          _isc.getType<_in09ndzx.GroupImpact?>,
          _isc.getType<_ieyor966.HuddleException?>,
          _isc.getType<_i1yb0qp8.JoinMode?>,
          _isc.getType<_iolegqnm.MemberStatus?>,
          _isc.getType<_i1hmtol2.MyProfile?>,
          _isc.getType<_i60ca4zj.PartyDetail?>,
          _isc.getType<_ilu0bj9y.PartyEvent?>,
          _isc.getType<_io7ul7gt.PartyEventType?>,
          _isc.getType<_id7m5phg.PartyStatus?>,
          _isc.getType<_i7nzwjxs.PartyView?>,
          _isc.getType<_ir6z9mnx.PastRide?>,
          _isc.getType<_if49zlpt.PhraseKey?>,
          _isc.getType<_isaqapjx.Place?>,
          _isc.getType<_i0zpfmve.PlaceResult?>,
          _isc.getType<_ir5lqezt.PublicMember?>,
          _isc.getType<_ijgj7dn0.ReportReason?>,
          _isc.getType<_isdt0dzf.RideSummary?>,
          _isc.getType<_ip9hsy4o.Rider?>,
          _isc.getType<_imszitsy.VehicleType?>,
          _isc.getType<_ijzso130.VoiceClip?>,
          _isc.getType<List<_ir5lqezt.PublicMember>>,
          _isc.getType<List<_ivch49qd.ChatLine>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ikvkyzpi.Place>>,
          _isc.getType<List<_ipebtbfr.AreaGoing>>,
          _isc.getType<List<_il63qw8w.Area>>,
          _isc.getType<List<_i8uefuli.PartyView>>,
          _isc.getType<List<_i0y0tj2j.PastRide>>,
          _isc.getType<List<_ie7vx9xh.BlockedPerson>>,
          _isc.getType<List<_isl51gwy.PlaceResult>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'AppLanguage',
          'Area',
          'AreaGoing',
          'BlockedPerson',
          'ChatLine',
          'Gender',
          'GroupImpact',
          'HuddleException',
          'JoinMode',
          'MemberStatus',
          'MyProfile',
          'PartyDetail',
          'PartyEvent',
          'PartyEventType',
          'PartyStatus',
          'PartyView',
          'PastRide',
          'PhraseKey',
          'Place',
          'PlaceResult',
          'PublicMember',
          'ReportReason',
          'RideSummary',
          'Rider',
          'VehicleType',
          'VoiceClip',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _ijxdb01u.BlockedPerson) {
      return _ijxdb01u.BlockedPerson.fromJson(data) as T;
    }
    if (t == _i7o85aar.ChatLine) {
      return _i7o85aar.ChatLine.fromJson(data) as T;
    }
    if (t == _i7sh9gcj.Gender) {
      return _i7sh9gcj.Gender.fromJson(data) as T;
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
    if (t == _i60ca4zj.PartyDetail) {
      return _i60ca4zj.PartyDetail.fromJson(data) as T;
    }
    if (t == _ilu0bj9y.PartyEvent) {
      return _ilu0bj9y.PartyEvent.fromJson(data) as T;
    }
    if (t == _io7ul7gt.PartyEventType) {
      return _io7ul7gt.PartyEventType.fromJson(data) as T;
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
    if (t == _ir5lqezt.PublicMember) {
      return _ir5lqezt.PublicMember.fromJson(data) as T;
    }
    if (t == _ijgj7dn0.ReportReason) {
      return _ijgj7dn0.ReportReason.fromJson(data) as T;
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
    if (t == _isc.getType<_ih6qz9bo.AppLanguage?>()) {
      return (data != null ? _ih6qz9bo.AppLanguage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5gtkc5a.Area?>()) {
      return (data != null ? _i5gtkc5a.Area.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i47u9ekt.AreaGoing?>()) {
      return (data != null ? _i47u9ekt.AreaGoing.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijxdb01u.BlockedPerson?>()) {
      return (data != null ? _ijxdb01u.BlockedPerson.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i7o85aar.ChatLine?>()) {
      return (data != null ? _i7o85aar.ChatLine.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7sh9gcj.Gender?>()) {
      return (data != null ? _i7sh9gcj.Gender.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_in09ndzx.GroupImpact?>()) {
      return (data != null ? _in09ndzx.GroupImpact.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieyor966.HuddleException?>()) {
      return (data != null ? _ieyor966.HuddleException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1yb0qp8.JoinMode?>()) {
      return (data != null ? _i1yb0qp8.JoinMode.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iolegqnm.MemberStatus?>()) {
      return (data != null ? _iolegqnm.MemberStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1hmtol2.MyProfile?>()) {
      return (data != null ? _i1hmtol2.MyProfile.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i60ca4zj.PartyDetail?>()) {
      return (data != null ? _i60ca4zj.PartyDetail.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilu0bj9y.PartyEvent?>()) {
      return (data != null ? _ilu0bj9y.PartyEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_io7ul7gt.PartyEventType?>()) {
      return (data != null ? _io7ul7gt.PartyEventType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_id7m5phg.PartyStatus?>()) {
      return (data != null ? _id7m5phg.PartyStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7nzwjxs.PartyView?>()) {
      return (data != null ? _i7nzwjxs.PartyView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ir6z9mnx.PastRide?>()) {
      return (data != null ? _ir6z9mnx.PastRide.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_if49zlpt.PhraseKey?>()) {
      return (data != null ? _if49zlpt.PhraseKey.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isaqapjx.Place?>()) {
      return (data != null ? _isaqapjx.Place.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0zpfmve.PlaceResult?>()) {
      return (data != null ? _i0zpfmve.PlaceResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ir5lqezt.PublicMember?>()) {
      return (data != null ? _ir5lqezt.PublicMember.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijgj7dn0.ReportReason?>()) {
      return (data != null ? _ijgj7dn0.ReportReason.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isdt0dzf.RideSummary?>()) {
      return (data != null ? _isdt0dzf.RideSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ip9hsy4o.Rider?>()) {
      return (data != null ? _ip9hsy4o.Rider.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imszitsy.VehicleType?>()) {
      return (data != null ? _imszitsy.VehicleType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijzso130.VoiceClip?>()) {
      return (data != null ? _ijzso130.VoiceClip.fromJson(data) : null) as T;
    }
    if (t == List<_ir5lqezt.PublicMember>) {
      return (data as List)
              .map((e) => deserialize<_ir5lqezt.PublicMember>(e))
              .toList()
          as T;
    }
    if (t == List<_ivch49qd.ChatLine>) {
      return (data as List)
              .map((e) => deserialize<_ivch49qd.ChatLine>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ikvkyzpi.Place>) {
      return (data as List).map((e) => deserialize<_ikvkyzpi.Place>(e)).toList()
          as T;
    }
    if (t == List<_ipebtbfr.AreaGoing>) {
      return (data as List)
              .map((e) => deserialize<_ipebtbfr.AreaGoing>(e))
              .toList()
          as T;
    }
    if (t == List<_il63qw8w.Area>) {
      return (data as List).map((e) => deserialize<_il63qw8w.Area>(e)).toList()
          as T;
    }
    if (t == List<_i8uefuli.PartyView>) {
      return (data as List)
              .map((e) => deserialize<_i8uefuli.PartyView>(e))
              .toList()
          as T;
    }
    if (t == List<_i0y0tj2j.PastRide>) {
      return (data as List)
              .map((e) => deserialize<_i0y0tj2j.PastRide>(e))
              .toList()
          as T;
    }
    if (t == List<_ie7vx9xh.BlockedPerson>) {
      return (data as List)
              .map((e) => deserialize<_ie7vx9xh.BlockedPerson>(e))
              .toList()
          as T;
    }
    if (t == List<_isl51gwy.PlaceResult>) {
      return (data as List)
              .map((e) => deserialize<_isl51gwy.PlaceResult>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ih6qz9bo.AppLanguage => 'AppLanguage',
      _i5gtkc5a.Area => 'Area',
      _i47u9ekt.AreaGoing => 'AreaGoing',
      _ijxdb01u.BlockedPerson => 'BlockedPerson',
      _i7o85aar.ChatLine => 'ChatLine',
      _i7sh9gcj.Gender => 'Gender',
      _in09ndzx.GroupImpact => 'GroupImpact',
      _ieyor966.HuddleException => 'HuddleException',
      _i1yb0qp8.JoinMode => 'JoinMode',
      _iolegqnm.MemberStatus => 'MemberStatus',
      _i1hmtol2.MyProfile => 'MyProfile',
      _i60ca4zj.PartyDetail => 'PartyDetail',
      _ilu0bj9y.PartyEvent => 'PartyEvent',
      _io7ul7gt.PartyEventType => 'PartyEventType',
      _id7m5phg.PartyStatus => 'PartyStatus',
      _i7nzwjxs.PartyView => 'PartyView',
      _ir6z9mnx.PastRide => 'PastRide',
      _if49zlpt.PhraseKey => 'PhraseKey',
      _isaqapjx.Place => 'Place',
      _i0zpfmve.PlaceResult => 'PlaceResult',
      _ir5lqezt.PublicMember => 'PublicMember',
      _ijgj7dn0.ReportReason => 'ReportReason',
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
      case _ijxdb01u.BlockedPerson():
        return 'BlockedPerson';
      case _i7o85aar.ChatLine():
        return 'ChatLine';
      case _i7sh9gcj.Gender():
        return 'Gender';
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
      case _i60ca4zj.PartyDetail():
        return 'PartyDetail';
      case _ilu0bj9y.PartyEvent():
        return 'PartyEvent';
      case _io7ul7gt.PartyEventType():
        return 'PartyEventType';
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
      case _ir5lqezt.PublicMember():
        return 'PublicMember';
      case _ijgj7dn0.ReportReason():
        return 'ReportReason';
      case _isdt0dzf.RideSummary():
        return 'RideSummary';
      case _ip9hsy4o.Rider():
        return 'Rider';
      case _imszitsy.VehicleType():
        return 'VehicleType';
      case _ijzso130.VoiceClip():
        return 'VoiceClip';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
    if (dataClassName == 'BlockedPerson') {
      return deserialize<_ijxdb01u.BlockedPerson>(data['data']);
    }
    if (dataClassName == 'ChatLine') {
      return deserialize<_i7o85aar.ChatLine>(data['data']);
    }
    if (dataClassName == 'Gender') {
      return deserialize<_i7sh9gcj.Gender>(data['data']);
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
    if (dataClassName == 'PartyDetail') {
      return deserialize<_i60ca4zj.PartyDetail>(data['data']);
    }
    if (dataClassName == 'PartyEvent') {
      return deserialize<_ilu0bj9y.PartyEvent>(data['data']);
    }
    if (dataClassName == 'PartyEventType') {
      return deserialize<_io7ul7gt.PartyEventType>(data['data']);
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
    if (dataClassName == 'PublicMember') {
      return deserialize<_ir5lqezt.PublicMember>(data['data']);
    }
    if (dataClassName == 'ReportReason') {
      return deserialize<_ijgj7dn0.ReportReason>(data['data']);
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('huddle', this);
    _iacc.Protocol().registerHostProtocol('huddle', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
