import 'dart:math';
import 'package:flutter/foundation.dart';

enum HintType { tooLow, tooHigh, close, veryClose, correct, none }

class Attempt {
  final int number;
  final HintType hint;
  final String message;

  const Attempt({
    required this.number,
    required this.hint,
    required this.message,
  });
}

class GameProvider with ChangeNotifier {
  static const int _minNumber = 1;
  static const int _maxNumber = 100;

  late int _secretNumber;
  final List<Attempt> _attempts = [];
  bool _isGameOver = false;
  int _attemptCount = 0;

  GameProvider() {
    _generateSecret();
  }

  List<Attempt> get attempts => List.unmodifiable(_attempts);
  bool get isGameOver => _isGameOver;
  int get attemptCount => _attemptCount;
  int get minNumber => _minNumber;
  int get maxNumber => _maxNumber;

  void _generateSecret() {
    _secretNumber = Random().nextInt(_maxNumber - _minNumber + 1) + _minNumber;
    debugPrint('Número mágico: $_secretNumber');
  }

  HintType _evaluate(int guess) {
    final diff = (guess - _secretNumber).abs();
    if (diff == 0) return HintType.correct;
    if (diff <= 5) return HintType.veryClose;
    if (diff <= 15) return HintType.close;
    if (guess < _secretNumber) return HintType.tooLow;
    return HintType.tooHigh;
  }

  String _buildMessage(int guess, HintType hint) {
    final diff = (guess - _secretNumber).abs();
    return switch (hint) {
      HintType.correct =>
        'Correcto. Era el $_secretNumber. $_attemptCount intento${_attemptCount == 1 ? '' : 's'}.',
      HintType.veryClose => guess < _secretNumber
          ? 'Muy cerca, solo $diff por debajo.'
          : 'Muy cerca, solo $diff por encima.',
      HintType.close => guess < _secretNumber
          ? 'Te faltaron $diff. El número es mayor.'
          : 'Te pasaste por $diff. El número es menor.',
      HintType.tooLow => 'El número es mayor.',
      HintType.tooHigh => 'El número es menor.',
      HintType.none => '',
    };
  }

  bool guess(int number) {
    if (_isGameOver) return false;
    _attemptCount++;
    final hint = _evaluate(number);
    final message = _buildMessage(number, hint);
    _attempts.insert(0, Attempt(number: number, hint: hint, message: message));
    if (hint == HintType.correct) _isGameOver = true;
    notifyListeners();
    return true;
  }

  void restart() {
    _attempts.clear();
    _isGameOver = false;
    _attemptCount = 0;
    _generateSecret();
    notifyListeners();
  }
}
