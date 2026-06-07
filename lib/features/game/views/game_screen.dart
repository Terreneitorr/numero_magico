import 'package:flutter/material.dart';
import 'package:numero_magico/features/game/viewmodels/game_viewmodel.dart';
import 'package:numero_magico/features/game/data/models/game_model.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _vm = GameViewModel();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(
            title: const Text('Numero Magico'),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: SafeArea(
            child: _vm.phase == GamePhase.setup
                ? _SetupView(onStart: _vm.startGame)
                : _vm.phase == GamePhase.playing
                    ? _PlayingView(
                        state: _vm.state,
                        onTooLow: _vm.guessTooLow,
                        onTooHigh: _vm.guessTooHigh,
                        onCorrect: _vm.guessCorrect,
                      )
                    : _FinishedView(
                        state: _vm.state,
                        onReset: _vm.resetGame,
                      ),
          ),
        );
      },
    );
  }
}

class _SetupView extends StatelessWidget {
  const _SetupView({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.psychology_alt_rounded, size: 96, color: cs.primary),
          const SizedBox(height: 24),
          Text(
            'Piensa un numero entre 1 y 100',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'La computadora intentara adivinarlo en maximo 7 intentos.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: cs.onSurface.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 48),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Ya lo tengo! Empieza'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayingView extends StatelessWidget {
  const _PlayingView({
    required this.state,
    required this.onTooLow,
    required this.onTooHigh,
    required this.onCorrect,
  });

  final GameModel state;
  final VoidCallback onTooLow;
  final VoidCallback onTooHigh;
  final VoidCallback onCorrect;

  String get _hint {
    if (state.lastResult == GuessResult.notStarted) return 'Aqui va mi primer intento!';
    if (state.lastResult == GuessResult.tooLow) return 'Subiendo... el numero es mayor.';
    if (state.lastResult == GuessResult.tooHigh) return 'Bajando... el numero es menor.';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          _AttemptsBar(used: state.attemptsUsed, max: state.maxAttempts),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('Rango: ' + state.minRange.toString() + ' - ' + state.maxRange.toString(),
                style: tt.bodyLarge?.copyWith(color: cs.primary)),
          ),
          const SizedBox(height: 40),
          Text('Mi intento:', style: tt.titleMedium),
          const SizedBox(height: 8),
          Text(
            state.currentGuess.toString(),
            style: tt.displayLarge?.copyWith(fontWeight: FontWeight.bold, color: cs.primary),
          ),
          const SizedBox(height: 8),
          Text(_hint,
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.onSurface.withValues(alpha: 0.55))),
          const Spacer(),
          Text('Esta en lo correcto?',
              style: tt.titleSmall?.copyWith(color: cs.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HintButton(
                  icon: Icons.arrow_downward_rounded,
                  label: 'Es mayor\n(esta arriba)',
                  color: Colors.orange,
                  onTap: onTooLow,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HintButton(
                  icon: Icons.arrow_upward_rounded,
                  label: 'Es menor\n(esta abajo)',
                  color: Colors.blue,
                  onTap: onTooHigh,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onCorrect,
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Eso es! Adivinaste'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              foregroundColor: Colors.green,
              side: const BorderSide(color: Colors.green),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _HintButton extends StatelessWidget {
  const _HintButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        minimumSize: const Size(double.infinity, 80),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _AttemptsBar extends StatelessWidget {
  const _AttemptsBar({required this.used, required this.max});
  final int used;
  final int max;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Intento ' + used.toString() + ' / ' + max.toString(), style: Theme.of(context).textTheme.labelLarge),
            Text((max - used).toString() + ' restantes',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.5))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(max, (i) {
            final color = i < used ? cs.primary : cs.onSurface.withValues(alpha: 0.15);
            return Expanded(
              child: Container(
                height: 8,
                margin: EdgeInsets.only(right: i < max - 1 ? 4 : 0),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _FinishedView extends StatelessWidget {
  const _FinishedView({required this.state, required this.onReset});
  final GameModel state;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final won = state.playerWon;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            won ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
            size: 96,
            color: won ? Colors.amber : cs.error,
          ),
          const SizedBox(height: 24),
          Text(
            won ? 'Lo adivine!' : 'Me rendi!',
            style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            won
                ? 'Tu numero era ' + state.currentGuess.toString() + '. Lo consigui en ' + state.attemptsUsed.toString() + ' intentos.'
                : 'No pude adivinar en ' + state.maxAttempts.toString() + ' intentos. Ganaste esta vez!',
            textAlign: TextAlign.center,
            style: tt.bodyLarge?.copyWith(color: cs.onSurface.withValues(alpha: 0.65)),
          ),
          const SizedBox(height: 48),
          FilledButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Jugar de nuevo'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
