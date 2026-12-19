import 'package:huddle_client/huddle_client.dart';

/// Whole minutes until [time], never negative.
int minutesUntil(DateTime time) {
  final seconds = time.difference(DateTime.now()).inSeconds;
  return seconds <= 0 ? 0 : (seconds / 60).ceil();
}

String clock(DateTime time) {
  final t = time.toLocal();
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${t.hour < 12 ? 'am' : 'pm'}';
}

/// "Today, 10:55 pm", "Yesterday, 9:00 am" or "19 Dec, 8:15 am".
String dayAndTime(DateTime time) {
  final t = time.toLocal();
  final now = DateTime.now();
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(t.year, t.month, t.day)).inDays;
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final day = switch (days) {
    0 => 'Today',
    1 => 'Yesterday',
    _ => '${t.day} ${months[t.month - 1]}',
  };
  return '$day, ${clock(time)}';
}

/// Where a party has got to, in a few words.
String stageOf(PartyDetail detail) => switch (detail.party.status) {
  PartyStatus.going => 'Meeting now',
  PartyStatus.riding => 'On the way',
  PartyStatus.done => 'At the drop',
  _ when detail.me.status == MemberStatus.requested => 'Waiting for a yes',
  _ => 'Gathering',
};

String metres(int m) {
  if (m < 1000) return '$m m';
  final km = (m / 1000).toStringAsFixed(2);
  final trimmed = km.replaceFirst(RegExp(r'\.?0+$'), '');
  return '$trimmed km';
}

String rupees(num amount) => amount == amount.roundToDouble()
    ? '₹${amount.round()}'
    : '₹${amount.toStringAsFixed(2)}';

/// A pickup's name for the middle of a sentence, after a word like "from".
String fromPlace(String name) =>
    name.startsWith('Near ') ? 'near ${name.substring(5)}' : name;

/// "at Ameerpet Metro" or "near Yousufguda".
String atPlace(String name) =>
    name.startsWith('Near ') ? fromPlace(name) : 'at $name';

String vehicleName(VehicleType v) => switch (v) {
  VehicleType.auto => 'Auto',
  VehicleType.cab => 'Cab',
  VehicleType.suv => 'SUV',
};

/// For the middle of a sentence.
String vehicleInText(VehicleType v) => switch (v) {
  VehicleType.auto => 'auto',
  VehicleType.cab => 'cab',
  VehicleType.suv => 'SUV',
};

int seatsOf(VehicleType v) => switch (v) {
  VehicleType.auto => 3,
  VehicleType.cab => 4,
  VehicleType.suv => 6,
};

String languageName(AppLanguage l) => switch (l) {
  AppLanguage.en => 'English',
  AppLanguage.hi => 'हिन्दी',
  AppLanguage.te => 'తెలుగు',
};

/// Someone's track record with Huddle.
String historyOf(PublicMember m) {
  return [
    if (m.rides == 0) 'First Huddle ride',
    if (m.rides > 0) '${m.rides} ride${m.rides == 1 ? '' : 's'}',
    if (m.noShows > 0) '${m.noShows} no-show${m.noShows == 1 ? '' : 's'}',
    if (m.unpaidRides > 0)
      '${m.unpaidRides} unpaid ride${m.unpaidRides == 1 ? '' : 's'}',
  ].join(', ');
}

String messageOf(Object error) => error is HuddleException
    ? error.message
    : "Can't reach Huddle. Check your internet.";
