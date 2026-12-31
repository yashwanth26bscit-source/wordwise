import '../models/grammar_rule.dart';

const List<GrammarRule> kGrammarRules = [
  GrammarRule(
    id: 'gr_subject_verb',
    title: 'Subject–Verb Agreement',
    topic: 'Sentence Structure',
    simpleRule: 'Singular subjects take singular verbs; plural subjects take plural verbs.',
    explanation:
        'Match the verb to the true subject, not to words inside a phrase between the subject and verb.',
    correctExample: 'The box of chocolates is on the kitchen table.',
    incorrectExample: 'The box of chocolates are on the kitchen table.',
    quickTip: 'Cross out "of + noun" mentally ("The box ... is") to check the verb.',
  ),
  GrammarRule(
    id: 'gr_articles',
    title: 'Articles: A, An, and The',
    topic: 'Determiners',
    simpleRule: 'Use "a/an" for any non-specific item; use "the" for a specific one.',
    explanation:
        'Choose "a" before consonant sounds and "an" before vowel sounds (not just vowel letters).',
    correctExample: 'She waited an hour for a university shuttle.',
    incorrectExample: 'She waited a hour for an university shuttle.',
    quickTip: '"Hour" starts with a vowel sound (ow-er) → "an hour". "University" starts with a "y" sound → "a university".',
  ),
  GrammarRule(
    id: 'gr_active_passive',
    title: 'Active vs. Passive Voice',
    topic: 'Clarity & Style',
    simpleRule: 'In active voice, the subject does the action; in passive voice, it receives the action.',
    explanation:
        'Active voice is usually shorter, clearer, and more energetic for everyday and business writing.',
    correctExample: 'The engineering team shipped the update on Friday.',
    incorrectExample: 'The update was shipped by the engineering team on Friday.',
    quickTip: 'Prefer active voice unless the doer is unknown or less important than the result.',
  ),
  GrammarRule(
    id: 'gr_tenses',
    title: 'Present Perfect vs. Simple Past',
    topic: 'Verb Tenses',
    simpleRule: 'Use simple past for finished times; use present perfect for experiences or ongoing results.',
    explanation:
        'If you mention a specific past time (yesterday, in 2022), use simple past. If the time is unspecified or still relevant now, use "have/has + past participle".',
    correctExample: 'I visited Paris in 2023. / I have visited Paris twice.',
    incorrectExample: 'I have visited Paris in 2023.',
    quickTip: 'Specific past timestamp = simple past. Life experience up to now = present perfect.',
  ),
  GrammarRule(
    id: 'gr_conditionals',
    title: 'First & Second Conditionals',
    topic: 'Clauses',
    simpleRule: 'Use "will" for real future possibilities; use "would" for imaginary situations.',
    explanation:
        'First conditional: If + present, will + verb (likely). Second conditional: If + past, would + verb (hypothetical).',
    correctExample: 'If I had more free time, I would learn Japanese.',
    incorrectExample: 'If I would have more free time, I would learn Japanese.',
    quickTip: 'Avoid putting "would" inside the "if" clause in standard English.',
  ),
  GrammarRule(
    id: 'gr_prepositions',
    title: 'Prepositions of Time: At, On, In',
    topic: 'Prepositions',
    simpleRule: 'AT for exact times, ON for days/dates, IN for months, years, and seasons.',
    explanation:
        'Think of a funnel from widest to narrowest: In (year/month) → On (day/date) → At (clock time).',
    correctExample: 'The workshop starts at 9:30 AM on Monday in October.',
    incorrectExample: 'The workshop starts in 9:30 AM at Monday on October.',
    quickTip: 'Remember: IN 2026, ON Friday, AT noon.',
  ),
  GrammarRule(
    id: 'gr_punctuation',
    title: 'Comma Splice vs. Semicolon',
    topic: 'Punctuation',
    simpleRule: 'Never join two complete sentences with only a comma.',
    explanation:
        'Use a period, a semicolon, or a comma + conjunction (and, but, so) to connect two independent clauses.',
    correctExample: 'I practiced every morning; my confidence grew quickly.',
    incorrectExample: 'I practiced every morning, my confidence grew quickly.',
    quickTip: 'If both halves can stand alone as full sentences, swap the comma for ";" or ", and".',
  ),
  GrammarRule(
    id: 'gr_modifiers',
    title: 'Fewer vs. Less',
    topic: 'Quantifiers',
    simpleRule: 'Use "fewer" for things you can count individually; use "less" for uncountable amounts.',
    explanation:
        'Countable nouns (books, mistakes, emails) take "fewer". Uncountable nouns (water, time, stress) take "less".',
    correctExample: 'There were fewer typos and less confusion in the final draft.',
    incorrectExample: 'There were less typos in the final draft.',
    quickTip: 'If you can put a number in front of it ("3 emails"), use "fewer".',
  ),
];
