import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../progress/progress_service.dart' show Clock;
import '../progress/repositories.dart';

/// Result of checking a PIN.
sealed class PinCheck {
  const PinCheck();
}

class PinAccepted extends PinCheck {
  const PinAccepted();
}

class PinRejected extends PinCheck {
  const PinRejected(this.attemptsBeforeLock);

  /// Wrong tries left before the next lockout starts.
  final int attemptsBeforeLock;
}

class PinLocked extends PinCheck {
  const PinLocked(this.until);

  final DateTime until;
}

/// An optional local parent PIN.
///
/// Threat model: it keeps a child out of progress, recordings and deletion on a
/// shared device. It is **not** protection against someone who can read the
/// app's files. The PIN is never stored: only a random salt and a PBKDF2
/// (HMAC-SHA256) hash with the iteration count used. Repeated mistakes lock the
/// check for an increasing time. There is no recovery question or master code:
/// forgetting the PIN means erasing the learner's data (the app does that
/// through [clear] after the erase), so the protection cannot be bypassed
/// silently.
class ParentPinService {
  ParentPinService(
    this._settings, {
    Clock? clock,
    Random? random,
    this.iterations = defaultIterations,
    Future<Uint8List> Function(String pin, List<int> salt, int iterations)?
        derive,
  })  : _clock = clock ?? DateTime.now,
        _random = random ?? Random.secure(),
        _derive = derive ?? ((p, s, i) async => pbkdf2(p, s, i));

  static const int defaultIterations = 60000;
  static const int minLength = 4;
  static const int maxLength = 8;
  static const int attemptsPerBatch = 5;
  static const Duration baseLock = Duration(seconds: 30);
  static const Duration maxLock = Duration(minutes: 15);

  static const _saltKey = 'parent_pin_salt';
  static const _hashKey = 'parent_pin_hash';
  static const _iterKey = 'parent_pin_iterations';
  static const _failKey = 'parent_pin_failures';
  static const _lockKey = 'parent_pin_locked_until_ms';

  final SettingsRepository _settings;
  final Clock _clock;
  final Random _random;
  final int iterations;

  /// Key derivation. The app passes a version that runs in a background isolate.
  final Future<Uint8List> Function(String pin, List<int> salt, int iterations)
      _derive;

  /// Digits only, 4 to 8 of them.
  static bool isValidFormat(String pin) =>
      RegExp('^[0-9]{$minLength,$maxLength}\$').hasMatch(pin);

  Future<bool> isSet() async => (await _settings.get(_hashKey)) != null;

  Future<void> setPin(String pin) async {
    if (!isValidFormat(pin))
      throw ArgumentError('PIN must be $minLength-$maxLength digits');
    final salt =
        Uint8List.fromList(List<int>.generate(16, (_) => _random.nextInt(256)));
    final hash = await _derive(pin, salt, iterations);
    await _settings.set(_saltKey, base64Encode(salt));
    await _settings.set(_iterKey, '$iterations');
    await _settings.set(_hashKey, base64Encode(hash));
    await _resetFailures();
  }

  Future<PinCheck> verify(String pin) async {
    final now = _clock();
    final lockedUntil = await _lockedUntil();
    if (lockedUntil != null && lockedUntil.isAfter(now))
      return PinLocked(lockedUntil);

    final salt = await _settings.get(_saltKey);
    final stored = await _settings.get(_hashKey);
    final iter = int.tryParse(await _settings.get(_iterKey) ?? '');
    if (salt == null || stored == null || iter == null)
      return const PinAccepted(); // no PIN set
    final candidate = await _derive(pin, base64Decode(salt), iter);
    if (_constantTimeEquals(candidate, base64Decode(stored))) {
      await _resetFailures();
      return const PinAccepted();
    }
    final failures =
        (int.tryParse(await _settings.get(_failKey) ?? '') ?? 0) + 1;
    if (failures % attemptsPerBatch == 0) {
      final batch = failures ~/ attemptsPerBatch; // 1, 2, 3, ...
      var lock = baseLock * pow(2, batch - 1).toInt();
      if (lock > maxLock) lock = maxLock;
      final until = now.add(lock);
      await _settings.set(_failKey, '$failures');
      await _settings.set(_lockKey, '${until.millisecondsSinceEpoch}');
      return PinLocked(until);
    }
    await _settings.set(_failKey, '$failures');
    return PinRejected(attemptsPerBatch - failures % attemptsPerBatch);
  }

  /// Removes the PIN. Call only after the caller has authenticated or erased the data.
  Future<void> clear() async {
    for (final k in [_saltKey, _hashKey, _iterKey]) {
      await _settings.remove(k);
    }
    await _resetFailures();
  }

  Future<DateTime?> _lockedUntil() async {
    final ms = int.tryParse(await _settings.get(_lockKey) ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> _resetFailures() async {
    await _settings.remove(_failKey);
    await _settings.remove(_lockKey);
  }
}

/// PBKDF2 with HMAC-SHA256, one output block (32 bytes).
Uint8List pbkdf2(String password, List<int> salt, int iterations) {
  final hmac = Hmac(sha256, utf8.encode(password));
  final block = Uint8List.fromList([...salt, 0, 0, 0, 1]);
  var u = Uint8List.fromList(hmac.convert(block).bytes);
  final out = Uint8List.fromList(u);
  for (var i = 1; i < iterations; i++) {
    u = Uint8List.fromList(hmac.convert(u).bytes);
    for (var j = 0; j < out.length; j++) {
      out[j] ^= u[j];
    }
  }
  return out;
}

bool _constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
