enum GuessResult { tooLow, tooHigh, correct, notStarted }

class GameModel {
  final int minRange;
  final int maxRange;
  final int maxAttempts;
  final int currentGuess;
  final int attemptsUsed;
  final GuessResult lastResult;
  final bool isGameOver;
  final bool playerWon;

  const GameModel({
    required this.minRange,
    required this.maxRange,
    required this.maxAttempts,
    required this.currentGuess,
    required this.attemptsUsed,
    required this.lastResult,
    required this.isGameOver,
    required this.playerWon,
  });

  factory GameModel.initial() => const GameModel(
        minRange: 1,
        maxRange: 100,
        maxAttempts: 7,
        currentGuess: 50,
        attemptsUsed: 0,
        lastResult: GuessResult.notStarted,
        isGameOver: false,
        playerWon: false,
      );

  GameModel copyWith({
    int? minRange,
    int? maxRange,
    int? currentGuess,
    int? attemptsUsed,
    GuessResult? lastResult,
    bool? isGameOver,
    bool? playerWon,
  }) => GameModel(
        minRange: minRange ?? this.minRange,
        maxRange: maxRange ?? this.maxRange,
        maxAttempts: maxAttempts,
        currentGuess: currentGuess ?? this.currentGuess,
        attemptsUsed: attemptsUsed ?? this.attemptsUsed,
        lastResult: lastResult ?? this.lastResult,
        isGameOver: isGameOver ?? this.isGameOver,
        playerWon: playerWon ?? this.playerWon,
      );

  int get attemptsLeft => maxAttempts - attemptsUsed;
}
