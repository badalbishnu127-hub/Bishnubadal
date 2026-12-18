/// Pure-Dart phrase matching for voice commands (no plugins, fully testable).
class PhraseMatch {
  final int phraseMatches;
  final bool customPhrase;
  final double threatLanguage;
  final List<String> matched;

  const PhraseMatch({
    this.phraseMatches = 0,
    this.customPhrase = false,
    this.threatLanguage = 0,
    this.matched = const [],
  });

  bool get any => phraseMatches > 0 || customPhrase;
}

class PhraseMatcher {
  /// Explicit emergency phrases (English, romanized Nepali, Nepali).
  static const List<String> defaultPhrases = [
    'gpvc help',
    'i need help',
    'emergency',
    'save me',
    'bachau',
    'bachaunus',
    'guhar',
    'malai bachau',
    'बचाउ',
    'बचाउनुहोस्',
    'गुहार',
    'मलाई बचाउ',
    'मद्दत गर',
  ];

  /// Threatening language (weak signal — never alerts on its own).
  static const List<String> threatPhrases = [
    'i will kill you',
    'shut up',
    "don't scream",
    'do not scream',
    'get in the car',
    'nobody will hear you',
    'chup lag',
    'karais bhane',
    'maardinchhu',
    'मारिदिन्छु',
    'चुप लाग',
    'कराइस् भने',
  ];

  final List<String> phrases;
  final String? customPhrase;

  PhraseMatcher({List<String>? phrases, this.customPhrase})
      : phrases = (phrases ?? defaultPhrases).map(normalize).toList();

  static String normalize(String s) {
    final lower = s.toLowerCase();
    // Keep letters/digits of any script (Devanagari included) and spaces.
    final cleaned = lower.replaceAll(RegExp(r"[^\p{L}\p{M}\p{N}' ]", unicode: true), ' ');
    return cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static int _count(String text, String phrase) {
    if (phrase.isEmpty) return 0;
    final padded = ' $text ';
    final needle = ' $phrase ';
    var n = 0;
    var i = padded.indexOf(needle);
    while (i >= 0) {
      n++;
      i = padded.indexOf(needle, i + needle.length - 1);
    }
    return n;
  }

  PhraseMatch match(String transcript) {
    final t = normalize(transcript);
    if (t.isEmpty) return const PhraseMatch();
    final matched = <String>[];
    var count = 0;

    final custom = customPhrase == null ? '' : normalize(customPhrase!);
    final customHit = custom.isNotEmpty && _count(t, custom) > 0;
    if (customHit) matched.add('custom');

    for (final p in phrases) {
      final c = _count(t, p);
      if (c > 0) {
        count += c;
        matched.add(p);
      }
    }
    // A bare "help" is common in normal speech; only count it when repeated.
    final bareHelp = _count(t, 'help') - _count(t, 'i need help') - _count(t, 'gpvc help');
    if (bareHelp >= 2) {
      count += bareHelp;
      matched.add('help x$bareHelp');
    }

    var threat = 0.0;
    for (final p in threatPhrases) {
      if (_count(t, normalize(p)) > 0) threat += 0.7;
    }
    if (threat > 1) threat = 1;

    return PhraseMatch(
      phraseMatches: count,
      customPhrase: customHit,
      threatLanguage: threat,
      matched: matched,
    );
  }
}
