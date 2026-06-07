import 'package:flutter/foundation.dart';
import 'package:numero_magico/features/game/data/models/game_model.dart';

enum GamePhase { setup, playing, finished }

class GameViewModel extends ChangeNotifier {
  GameModel _state = GameModel.initial();
  GamePhase _phase = GamePhase.setup;

  GameModel get state => _state;
  GamePhase get phase => _phase;

  void startGame() {
    _state = GameModel.initial();
    _phase = GamePhase.playing;
    notifyListeners();
  }

  void guessTooLow() => _processHint(GuessResult.tooLow);
  void guessTooHigh() => _processHint(GuessResult.tooHigh);

  void guessCorrect() {
    _state = _state.copyWith(
      lastResult: GuessResult.correct,
      isGameOver: true,
      playerWon: true,
      attemptsUsed: _state.attemptsUsed + 1,
    );
    _phase = GamePhase.finished;
    notifyListeners();
  }

  void _processHint(GuessResult hint) {
    final s = _state;
    final newAttempts = s.attemptsUsed + 1;
    int newMin = s.minRange;
    int newMax = s.maxRange;
    if (hint == GuessResult.tooLow) {
      newMin = s.currentGuess + 1;
    } else {
      newMax = s.currentGuess - 1;
    }
    final nextGuess = newMin + ((newMax - newMin) ~/ 2);
    if (newAttempts >= s.maxAttempts || newMin > newMax) {
      _state = s.copyWith(
        minRange: newMin,
        maxRange: newMax,
        currentGuess: nextGuess,
        attemptsUsed: newAttempts,
        lastResult: hint,
        isGameOver: true,
        playerWon: false,
      );
      _phase = GamePhase.finished;
    } else {
      _state = s.copyWith(
        minRange: newMin,
        maxRange: newMax,
        currentGuess: nextGuess,
        attemptsUsed: newAttempts,
        lastResult: hint,
      );
    }
    notifyListeners();
  }

  void resetGame() {
    _state = GameModel.initial();
    _phase = GamePhase.setup;
    notifyListeners();
  }
}
