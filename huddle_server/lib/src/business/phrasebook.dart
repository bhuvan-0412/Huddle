import '../generated/protocol.dart';

typedef Phrase = Map<AppLanguage, String>;

Phrase _p(String en, String hi, String te) => {
  AppLanguage.en: en,
  AppLanguage.hi: hi,
  AppLanguage.te: te,
};

/// Also moves the sender's arrival time, see [lateMinutes].
final runningLate = _p(
  'Running 2 min late',
  '2 मिनट देर हो रही है',
  '2 నిమిషాలు ఆలస్యం అవుతుంది',
);
const lateMinutes = 2;

/// One-tap chat messages. Translated here, so they work without any service.
final quickReplies = <Phrase>[
  _p('On my way', 'रास्ते में हूँ', 'దారిలో ఉన్నాను'),
  runningLate,
  _p(
    'Can you wait 3 min?',
    'क्या आप 3 मिनट रुक सकते हैं?',
    '3 నిమిషాలు ఆగగలరా?',
  ),
  _p("I'm at Exit A", 'मैं Exit A पर हूँ', 'నేను Exit A దగ్గర ఉన్నాను'),
  _p("I'm at Exit B", 'मैं Exit B पर हूँ', 'నేను Exit B దగ్గర ఉన్నాను'),
  _p('OK', 'ठीक है', 'సరే'),
];

/// Things riders say to a driver. `{area}` is replaced by the drop point.
final driverPhrases = <PhraseKey, Phrase>{
  PhraseKey.goTo: _p(
    'Please go to {area}.',
    '{area} चलिए।',
    '{area} కి వెళ్ళాలండి.',
  ),
  PhraseKey.howMuch: _p(
    'How much will it cost?',
    'कितने पैसे लगेंगे?',
    'ఎంత అవుతుందండి?',
  ),
  PhraseKey.useMeter: _p(
    'Please use the meter.',
    'कृपया मीटर से चलिए।',
    'దయచేసి మీటర్ వేయండి.',
  ),
  PhraseKey.stopHere: _p(
    'Please stop here.',
    'यहीं रोक दीजिए।',
    'ఇక్కడ ఆపండి.',
  ),
};

Phrase joinedNotice(String name) =>
    _p('$name joined', '$name शामिल हुए', '$name చేరారు');
Phrase leftNotice(String name) =>
    _p('$name left', '$name निकल गए', '$name వెళ్ళిపోయారు');
Phrase leaderNotice(String name) =>
    _p('$name is the leader now', 'अब $name लीडर हैं', 'ఇప్పుడు $name లీడర్');
Phrase waitNotice(int minutes) => _p(
  'Leaving $minutes min later',
  '$minutes मिनट बाद निकलेंगे',
  '$minutes నిమిషాల తర్వాత బయలుదేరుతాం',
);
final goNotice = _p('Time to go', 'चलने का समय', 'బయలుదేరే సమయం');
Phrase fareNotice(int fare) => _p(
  'The fare is now ₹$fare',
  'अब किराया ₹$fare है',
  'ఇప్పుడు ఛార్జీ ₹$fare',
);

Phrase rideNotice(String name, String plate) => _p(
  '$name found a ride. Look for $plate',
  '$name को गाड़ी मिल गई। नंबर $plate देखें',
  '$name కి బండి దొరికింది. నంబర్ $plate చూడండి',
);

/// All translations of a ready-made phrase, whichever language it is in.
Phrase? lookUpPhrase(String text) {
  final wanted = text.trim().toLowerCase();
  for (final phrase in [...quickReplies, ...driverPhrases.values]) {
    if (phrase.values.any((t) => t.toLowerCase() == wanted)) return phrase;
  }
  return null;
}

/// Guesses a message's language from its script. Latin text counts as English.
AppLanguage languageOf(String text) {
  for (final rune in text.runes) {
    if (rune >= 0x0900 && rune <= 0x097F) return AppLanguage.hi;
    if (rune >= 0x0C00 && rune <= 0x0C7F) return AppLanguage.te;
  }
  return AppLanguage.en;
}
