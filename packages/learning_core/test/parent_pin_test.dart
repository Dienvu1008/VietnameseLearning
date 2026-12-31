import 'dart:convert';
import 'dart:math';

import 'package:learning_core/learning_core.dart';
import 'package:test/test.dart';

void main() {
  late InMemorySettingsRepository settings;
  var now = DateTime(2026, 1, 1, 12);
  late ParentPinService pin;

  setUp(() {
    settings = InMemorySettingsRepository();
    now = DateTime(2026, 1, 1, 12);
    pin = ParentPinService(settings,
        clock: () => now, random: Random(7), iterations: 50);
  });

  test('PBKDF2-HMAC-SHA256 matches the RFC 6070 style known answer', () {
    // Known answer for password "password", salt "salt", 1 iteration (RFC 7914 test vector, first 32 bytes).
    final out = pbkdf2('password', utf8.encode('salt'), 1);
    expect(out.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b');
    final out2 = pbkdf2('password', utf8.encode('salt'), 2);
    expect(out2.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43');
  });

  test('format: 4 to 8 digits only', () {
    expect(ParentPinService.isValidFormat('1234'), isTrue);
    expect(ParentPinService.isValidFormat('12345678'), isTrue);
    expect(ParentPinService.isValidFormat('123'), isFalse);
    expect(ParentPinService.isValidFormat('123456789'), isFalse);
    expect(ParentPinService.isValidFormat('12a4'), isFalse);
    expect(ParentPinService.isValidFormat(''), isFalse);
    expect(() => pin.setPin('12'), throwsArgumentError);
  });

  test('set, verify, and the PIN is never stored in clear', () async {
    expect(await pin.isSet(), isFalse);
    await pin.setPin('4821');
    expect(await pin.isSet(), isTrue);
    expect(await pin.verify('4821'), isA<PinAccepted>());
    expect(await pin.verify('4822'), isA<PinRejected>());
    for (final k in [
      'parent_pin_salt',
      'parent_pin_hash',
      'parent_pin_iterations',
      'parent_pin_failures'
    ]) {
      expect(await settings.get(k) ?? '', isNot(contains('4821')));
    }
  });

  test('two PINs, and the same PIN twice, get different salts and hashes',
      () async {
    await pin.setPin('1111');
    final h1 = await settings.get('parent_pin_hash');
    final s1 = await settings.get('parent_pin_salt');
    await pin.setPin('1111');
    expect(await settings.get('parent_pin_hash'), isNot(h1));
    expect(await settings.get('parent_pin_salt'), isNot(s1));
    expect(await pin.verify('1111'), isA<PinAccepted>());
  });

  test('five wrong tries lock for 30 s, then the lock doubles', () async {
    await pin.setPin('2468');
    for (var i = 1; i <= 4; i++) {
      final r = await pin.verify('0000') as PinRejected;
      expect(r.attemptsBeforeLock, 5 - i);
    }
    final locked = await pin.verify('0000') as PinLocked;
    expect(locked.until, now.add(const Duration(seconds: 30)));

    // While locked even the right PIN is refused.
    expect(await pin.verify('2468'), isA<PinLocked>());
    now = now.add(const Duration(seconds: 31));
    for (var i = 0; i < 4; i++) {
      await pin.verify('0000');
    }
    final second = await pin.verify('0000') as PinLocked;
    expect(second.until, now.add(const Duration(seconds: 60)));
  });

  test('lock time is capped and a correct PIN resets the counter', () async {
    await pin.setPin('2468');
    for (var batch = 0; batch < 10; batch++) {
      for (var i = 0; i < 5; i++) {
        await pin.verify('0000');
      }
      now = now.add(const Duration(hours: 1));
    }
    now = now.add(const Duration(hours: 1));
    for (var i = 0; i < 4; i++) {
      await pin.verify('0000');
    }
    final last = await pin.verify('0000') as PinLocked;
    expect(last.until.difference(now), const Duration(minutes: 15));

    now = now.add(const Duration(minutes: 16));
    expect(await pin.verify('2468'), isA<PinAccepted>());
    final fresh = await pin.verify('0000') as PinRejected;
    expect(fresh.attemptsBeforeLock, 4, reason: 'counter restarted');
  });

  test('the lock survives a restart (it is stored, not in memory)', () async {
    await pin.setPin('2468');
    for (var i = 0; i < 5; i++) {
      await pin.verify('0000');
    }
    final restarted =
        ParentPinService(settings, clock: () => now, iterations: 50);
    expect(await restarted.verify('2468'), isA<PinLocked>());
  });

  test('clear removes the PIN and the lock', () async {
    await pin.setPin('2468');
    for (var i = 0; i < 5; i++) {
      await pin.verify('0000');
    }
    await pin.clear();
    expect(await pin.isSet(), isFalse);
    expect(await pin.verify('anything'), isA<PinAccepted>(),
        reason: 'no PIN set means no check');
  });

  test('an iteration count change keeps old PINs working', () async {
    await pin.setPin('2468');
    final stronger =
        ParentPinService(settings, clock: () => now, iterations: 500);
    expect(await stronger.verify('2468'), isA<PinAccepted>());
  });
}
