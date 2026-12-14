import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:korsan_hazinesi/domain/models/game_enums.dart';
import 'package:korsan_hazinesi/domain/strategies/greedy_strategy.dart';
import 'package:korsan_hazinesi/domain/strategies/random_strategy.dart';

class _StubRandom implements Random {
  _StubRandom(this._boolSequence);

  final List<bool> _boolSequence;
  int _index = 0;

  @override
  bool nextBool() {
    final value = _boolSequence[_index % _boolSequence.length];
    _index++;
    return value;
  }

  @override
  double nextDouble() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}

void main() {
  group('RandomStrategy', () {
    test('enjekte edilen Random ile sol ve sağ seçimleri doğru döner', () {
      final strategy = RandomStrategy(random: _StubRandom([true, false]));

      final leftChoice = strategy.chooseMove([4, 8, 1, 3]);
      expect(leftChoice.chosenEnd, ChestEnd.left);
      expect(leftChoice.goldValue, 4);
      expect(leftChoice.explanation, isNull);

      final rightChoice = strategy.chooseMove([4, 8, 1, 3]);
      expect(rightChoice.chosenEnd, ChestEnd.right);
      expect(rightChoice.goldValue, 3);
      expect(rightChoice.explanation, isNull);
    });

    test('sabit seed ile tekrarlanabilir ve her iki ucu da seçebilir', () {
      final first = RandomStrategy(random: Random(42));
      final second = RandomStrategy(random: Random(42));
      final chosenEnds = <ChestEnd>{};

      for (var i = 0; i < 20; i++) {
        final a = first.chooseMove([10, 2, 3, 7]);
        final b = second.chooseMove([10, 2, 3, 7]);
        expect(a, b);
        chosenEnds.add(a.chosenEnd);
      }

      expect(chosenEnds, containsAll(ChestEnd.values));
    });

    test('tek sandık kaldığında ChestEnd.left ve tek değeri döner', () {
      final strategy = RandomStrategy(random: _StubRandom([false]));
      final choice = strategy.chooseMove([7]);

      expect(choice.chosenEnd, ChestEnd.left);
      expect(choice.goldValue, 7);
    });

    test('boş sandık listesinde ArgumentError fırlatır', () {
      final strategy = RandomStrategy(random: Random(1));
      expect(() => strategy.chooseMove([]), throwsArgumentError);
    });
  });

  group('GreedyStrategy', () {
    const strategy = GreedyStrategy();

    test('[4, 8, 1, 3] kontrol örneğinde sol uçtaki 4 değerini seçer', () {
      final choice = strategy.chooseMove([4, 8, 1, 3]);

      expect(choice.chosenEnd, ChestEnd.left);
      expect(choice.goldValue, 4);
      expect(choice.explanation, isNull);
    });

    test('sağ uç daha büyük olduğunda ChestEnd.right seçer', () {
      final choice = strategy.chooseMove([2, 9, 6]);

      expect(choice.chosenEnd, ChestEnd.right);
      expect(choice.goldValue, 6);
    });

    test('tek sandık [7] durumunda deterministik olarak ChestEnd.left seçer', () {
      final choice = strategy.chooseMove([7]);

      expect(choice.chosenEnd, ChestEnd.left);
      expect(choice.goldValue, 7);
    });

    test('eşit uçlar [5, 5] durumunda deterministik olarak ChestEnd.left seçer', () {
      final choice = strategy.chooseMove([5, 5]);

      expect(choice.chosenEnd, ChestEnd.left);
      expect(choice.goldValue, 5);
    });

    test('boş sandık listesinde ArgumentError fırlatır', () {
      expect(() => strategy.chooseMove([]), throwsArgumentError);
    });
  });
}
