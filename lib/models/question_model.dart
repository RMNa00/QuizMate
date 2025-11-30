class Question {
  final String id;
  final String title;
  final Map<String, bool> options;
  final String correctAnswer;
  final int score;

  Question({
    required this.id,
    required this.title,
    required this.options,
    this.correctAnswer = '',
    this.score = 1,
  });

  @override
  String toString() {
    return 'Question{id: $id, title: $title, options: $options, correctAnswer: $correctAnswer, score: $score}';
  }
}
