import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

// ─── Paleta ───────────────────────────────────────────────────────────────────
class _C {
  static const bg      = Color(0xFF0F1117);
  static const surface = Color(0xFF1C1E27);
  static const border  = Color(0xFF2A2D3A);
  static const accent  = Color(0xFF6C63FF);
  static const success = Color(0xFF34D399);
  static const warning = Color(0xFFFBBF24);
  static const info    = Color(0xFF60A5FA);
  static const danger  = Color(0xFFF87171);
  static const textPrimary   = Color(0xFFE8E8F0);
  static const textSecondary = Color(0xFF6B7280);
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _controller = TextEditingController();
  final _focusNode  = FocusNode();
  String? _inputError;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit(GameProvider provider) {
    final number = int.tryParse(_controller.text.trim());
    if (number == null) {
      setState(() => _inputError = 'Ingresa un número entero');
      return;
    }
    if (number < provider.minNumber || number > provider.maxNumber) {
      setState(() => _inputError =
          'El número debe estar entre ${provider.minNumber} y ${provider.maxNumber}');
      return;
    }
    setState(() => _inputError = null);
    provider.guess(number);
    _controller.clear();
    _focusNode.requestFocus();
  }

  static Color _colorFor(HintType h) => switch (h) {
        HintType.correct   => _C.success,
        HintType.veryClose => _C.warning,
        HintType.close     => _C.info,
        _                  => _C.danger,
      };

  static IconData _iconFor(HintType h) => switch (h) {
        HintType.correct   => Icons.check_circle_outline,
        HintType.veryClose => Icons.trending_flat,
        HintType.close     => Icons.swap_vert,
        HintType.tooLow    => Icons.keyboard_arrow_up,
        HintType.tooHigh   => Icons.keyboard_arrow_down,
        HintType.none      => Icons.remove,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.watch<GameProvider>();

    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(p),
            _buildInputRow(p),
            if (p.isGameOver) _buildWinBanner(p),
            const SizedBox(height: 4),
            Expanded(
              child: p.attempts.isEmpty
                  ? _buildEmpty(p)
                  : _buildList(p),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader(GameProvider p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Número mágico',
                  style: TextStyle(
                    color: _C.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Del 1 al 100  ·  ${p.minNumber}–${p.maxNumber}',
                  style: const TextStyle(
                    color: _C.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (p.attemptCount > 0)
            _StatChip(label: 'Intentos', value: '${p.attemptCount}'),
        ],
      ),
    );
  }

  // ── Input ─────────────────────────────────────────────────────────────────
  Widget _buildInputRow(GameProvider p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: !p.isGameOver,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                color: _C.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              cursorColor: _C.accent,
              decoration: InputDecoration(
                hintText: 'Tu número',
                hintStyle: const TextStyle(
                  color: _C.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                errorText: _inputError,
                errorStyle: const TextStyle(
                  color: _C.danger,
                  fontSize: 12,
                ),
                filled: true,
                fillColor: _C.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _C.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _C.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _C.accent, width: 1.5),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _C.border.withOpacity(0.4)),
                ),
              ),
              onSubmitted: (_) {
                if (!p.isGameOver) _submit(p);
              },
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 56,
            width: 56,
            child: FilledButton(
              onPressed: p.isGameOver ? null : () => _submit(p),
              style: FilledButton.styleFrom(
                backgroundColor: _C.accent,
                disabledBackgroundColor: _C.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.zero,
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // ── Win banner ────────────────────────────────────────────────────────────
  Widget _buildWinBanner(GameProvider p) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: _C.success.withOpacity(0.08),
        border: Border.all(color: _C.success.withOpacity(0.35)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, color: _C.success, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              p.attempts.isNotEmpty ? p.attempts.first.message : '¡Correcto!',
              style: const TextStyle(
                color: _C.success,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: p.restart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _C.success.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Nueva partida',
                style: TextStyle(
                  color: _C.success,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmpty(GameProvider p) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: _C.surface,
              shape: BoxShape.circle,
              border: Border.all(color: _C.border),
            ),
            child: const Icon(
              Icons.question_mark_rounded,
              color: _C.textSecondary,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Ingresa tu primer número',
            style: TextStyle(
              color: _C.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tengo un número entre ${p.minNumber} y ${p.maxNumber} en mente.',
            style: const TextStyle(
              color: _C.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ── Attempts list ─────────────────────────────────────────────────────────
  Widget _buildList(GameProvider p) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      itemCount: p.attempts.length,
      itemBuilder: (_, i) {
        final attempt = p.attempts[i];
        final isLatest = i == 0;
        final color = _colorFor(attempt.hint);
        final icon  = _iconFor(attempt.hint);
        final number = p.attemptCount - i;

        return _AttemptRow(
          attempt: attempt,
          attemptNumber: number,
          isLatest: isLatest,
          color: color,
          icon: icon,
        );
      },
    );
  }
}

// ─── Widgets auxiliares ───────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: _C.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: _C.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttemptRow extends StatelessWidget {
  final Attempt attempt;
  final int attemptNumber;
  final bool isLatest;
  final Color color;
  final IconData icon;

  const _AttemptRow({
    required this.attempt,
    required this.attemptNumber,
    required this.isLatest,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: isLatest ? color.withOpacity(0.06) : _C.surface,
        border: Border.all(
          color: isLatest ? color.withOpacity(0.4) : _C.border,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Indicador del número del intento
          SizedBox(
            width: 26,
            child: Text(
              '$attemptNumber',
              style: TextStyle(
                color: isLatest ? color : _C.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Número ingresado
          Container(
            width: 48,
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              '${attempt.number}',
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Icono de dirección
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          // Mensaje
          Expanded(
            child: Text(
              attempt.message,
              style: TextStyle(
                color: isLatest ? _C.textPrimary : _C.textSecondary,
                fontSize: 13,
                fontWeight: isLatest ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
