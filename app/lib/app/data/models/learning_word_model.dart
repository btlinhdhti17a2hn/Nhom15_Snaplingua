class LearningWord {
  const LearningWord({
    required this.word,
    required this.ipa,
    required this.meaningVi,
    required this.exampleEn,
    this.audioUrl,
  });

  final String word;
  final String ipa;
  final String meaningVi;
  final String exampleEn;
  final String? audioUrl;

  /// Sample 15-word set matching Round 1 (`Zebra` as 1/15, `Tiger` as 15/15).
  static const List<LearningWord> sample15 = [
    LearningWord(
      word: 'Zebra',
      ipa: "/'zebrə/",
      meaningVi: 'Ngựa vằn',
      exampleEn: 'The zebra has black and white stripes.',
    ),
    LearningWord(
      word: 'Giraffe',
      ipa: '/dʒəˈrɑːf/',
      meaningVi: 'Hươu cao cổ',
      exampleEn: 'The giraffe eats leaves from tall trees.',
    ),
    LearningWord(
      word: 'Accommodation',
      ipa: '/əˌkɑːməˈdeɪʃən/',
      meaningVi: 'Chỗ ở',
      exampleEn: 'We booked comfortable accommodation near the beach.',
    ),
    LearningWord(
      word: 'Accept',
      ipa: '/əkˈsept/',
      meaningVi: 'Chấp nhận',
      exampleEn: 'She decided to accept the job offer.',
    ),
    LearningWord(
      word: 'Extraordinary',
      ipa: '/ɪkˈstrɔːrdəneri/',
      meaningVi: 'Đặc biệt',
      exampleEn: 'That was an extraordinary performance.',
    ),
    LearningWord(
      word: 'Elephant',
      ipa: '/ˈelɪfənt/',
      meaningVi: 'Con voi',
      exampleEn: 'The elephant is the largest land animal.',
    ),
    LearningWord(
      word: 'Penguin',
      ipa: '/ˈpeŋɡwɪn/',
      meaningVi: 'Chim cánh cụt',
      exampleEn: 'A penguin loves swimming in cold water.',
    ),
    LearningWord(
      word: 'Notebook',
      ipa: '/ˈnoʊtbʊk/',
      meaningVi: 'Quyển vở',
      exampleEn: 'Write the new words in your notebook.',
    ),
    LearningWord(
      word: 'Library',
      ipa: '/ˈlaɪbreri/',
      meaningVi: 'Thư viện',
      exampleEn: 'I study English at the library every afternoon.',
    ),
    LearningWord(
      word: 'Journey',
      ipa: '/ˈdʒɜːrni/',
      meaningVi: 'Hành trình',
      exampleEn: 'Learning a language is a wonderful journey.',
    ),
    LearningWord(
      word: 'Camera',
      ipa: '/ˈkæmərə/',
      meaningVi: 'Máy ảnh',
      exampleEn: 'Take a photo with your camera to learn words.',
    ),
    LearningWord(
      word: 'Morning',
      ipa: '/ˈmɔːrnɪŋ/',
      meaningVi: 'Buổi sáng',
      exampleEn: 'I review flashcards every morning.',
    ),
    LearningWord(
      word: 'Friend',
      ipa: '/frend/',
      meaningVi: 'Người bạn',
      exampleEn: 'Practice speaking with a close friend.',
    ),
    LearningWord(
      word: 'River',
      ipa: '/ˈrɪvər/',
      meaningVi: 'Con sông',
      exampleEn: 'The bridge crosses a wide river.',
    ),
    LearningWord(
      word: 'Tiger',
      ipa: "/'taɪɡə(r)/",
      meaningVi: 'Hổ',
      exampleEn: 'The tiger lives in the jungle.',
    ),
  ];
}

enum QuizType { mcq, matching, letterScramble }

class MatchingPair {
  const MatchingPair({
    required this.id,
    required this.leftText,
    required this.rightText,
  });

  final String id;
  final String leftText;
  final String rightText;
}

class QuizQuestion {
  const QuizQuestion.mcq({
    required this.word,
    required this.ipa,
    required this.options,
    required this.correctIndex,
  })  : type = QuizType.mcq,
        pairs = const [],
        hintVi = null,
        answerWord = null,
        scrambledLetters = const [];

  const QuizQuestion.matching({
    required this.pairs,
  })  : type = QuizType.matching,
        word = '',
        ipa = '',
        options = const [],
        correctIndex = 0,
        hintVi = null,
        answerWord = null,
        scrambledLetters = const [];

  const QuizQuestion.letterScramble({
    required this.hintVi,
    required this.answerWord,
    required this.scrambledLetters,
  })  : type = QuizType.letterScramble,
        word = '',
        ipa = '',
        options = const [],
        correctIndex = 0,
        pairs = const [];

  final QuizType type;

  // MCQ
  final String word;
  final String ipa;
  final List<String> options;
  final int correctIndex;

  // Matching
  final List<MatchingPair> pairs;

  // Letter scramble
  final String? hintVi;
  final String? answerWord;
  final List<String> scrambledLetters;

  static const List<QuizQuestion> sampleRound3 = [
    QuizQuestion.mcq(
      word: 'Accommodation',
      ipa: '/əˌkɑːməˈdeɪʃən/',
      options: ['Chỗ ở', 'Đồ uống', 'Thế giới', 'Chắc chắn'],
      correctIndex: 0,
    ),
    QuizQuestion.matching(
      pairs: [
        MatchingPair(
          id: 'p1',
          leftText: 'Accommodation',
          rightText: 'Chỗ ở',
        ),
        MatchingPair(
          id: 'p2',
          leftText: 'Accept',
          rightText: 'Chấp nhận',
        ),
        MatchingPair(
          id: 'p3',
          leftText: 'Extraordinary',
          rightText: 'Đặc biệt',
        ),
        MatchingPair(
          id: 'p4',
          leftText: 'Hello',
          rightText: 'Xin chào',
        ),
        MatchingPair(
          id: 'p5',
          leftText: 'Good bye',
          rightText: 'Tạm biệt',
        ),
      ],
    ),
    QuizQuestion.letterScramble(
      hintVi: 'Nơi để ở hoặc sinh sống',
      answerWord: 'ACCOMMODATION',
      scrambledLetters: [
        'M',
        'C',
        'A',
        'A',
        'I',
        'O',
        'M',
        'D',
        'N',
        'C',
        'T',
        'O',
        'O',
      ],
    ),
  ];
}

class RewardItem {
  const RewardItem({
    required this.imageAsset,
    required this.amountLabel,
    required this.name,
  });

  final String imageAsset;
  final String amountLabel;
  final String name;
}

class SessionRewardsData {
  const SessionRewardsData({
    required this.accuracyPercent,
    this.monthlyRewards = defaultMonthlyRewards,
    this.dailyRewards = defaultDailyRewards,
  });

  final int accuracyPercent;
  final List<RewardItem> monthlyRewards;
  final List<RewardItem> dailyRewards;

  static const List<RewardItem> defaultMonthlyRewards = [
    RewardItem(
      imageAsset: 'assets/icons/gem.png',
      amountLabel: 'x1',
      name: 'ngọc băng',
    ),
    RewardItem(
      imageAsset: 'assets/images/mascot/sticker_september.png',
      amountLabel: 'x1',
      name: 'sticker\ntháng 9',
    ),
  ];

  static const List<RewardItem> defaultDailyRewards = [
    RewardItem(
      imageAsset: 'assets/icons/scale_coin.png',
      amountLabel: 'x15',
      name: 'vảy',
    ),
  ];
}
