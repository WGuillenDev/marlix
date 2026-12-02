import 'package:flutter_test/flutter_test.dart';
import 'package:marlix/features/voice/domain/echo.dart';

void main() {
  group('speechWords', () {
    test('drops accents, punctuation and case', () {
      expect(speechWords('¿Cómo estás, MAÑANA?'), ['como', 'estas', 'manana']);
    });

    test('is empty for nothing', () {
      expect(speechWords('  ...  '), isEmpty);
    });
  });

  group('isEchoOf', () {
    const said = 'Cuéntame más sobre tu día.';

    test('is marlix coming back when every word is one marlix said', () {
      expect(isEchoOf('cuentame mas sobre', said), isTrue);
      expect(isEchoOf('Tu día', said), isTrue);
    });

    test('is the person when there is a word marlix did not say', () {
      expect(isEchoOf('espera un momento', said), isFalse);
      expect(isEchoOf('cuéntame algo más', said), isFalse);
    });

    test('is marlix garbled by the recognizer when most words match a long reply (F19)', () {
      const reply =
          'A veces la vida nos trae momentos tranquilos que nos permiten respirar y observar.';
      expect(isEchoOf('Nuestra y momentos trae.', reply), isTrue);
      expect(isEchoOf('pará', reply), isFalse);
      expect(isEchoOf('pará un momento por favor', reply), isFalse);
    });

    test('a bare stop word is the person even when the reply contains it', () {
      const reply = 'Podés hacer una pausa para respirar un momento y seguir.';
      expect(isEchoOf('pará', reply), isFalse);
      expect(isEchoOf('para', reply), isFalse);
      expect(isEchoOf('respirar un momento', reply), isTrue);
    });

    test('an empty hearing is nothing to act on', () {
      expect(isEchoOf('', said), isTrue);
    });

    test('with nothing said by marlix, anything is the person', () {
      expect(isEchoOf('hola', ''), isFalse);
    });
  });
}
