import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:korsan_hazinesi/application/game_controller.dart';
import 'package:korsan_hazinesi/domain/generator/level_generator.dart';
import 'package:korsan_hazinesi/domain/models/game_enums.dart';
import 'package:korsan_hazinesi/domain/models/level_config.dart';
import 'package:korsan_hazinesi/main.dart';
import 'package:korsan_hazinesi/presentation/screens/dp_explanation_screen.dart';

class _StubLevelGenerator implements LevelGenerator {
  const _StubLevelGenerator({required this.chests, required this.firstTurn});

  final List<int> chests;
  final PlayerTurn firstTurn;

  @override
  LevelConfig generate(int levelNumber) {
    return LevelConfig(
      levelNumber: levelNumber,
      chests: chests,
      firstTurn: firstTurn,
    );
  }
}

void main() {
  testWidgets('Ana ekran açılışı temel bileşenleri gösterir', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KorsanHazinesiApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Korsan Hazinesi'), findsOneWidget);
    expect(find.text('Bölüm 1'), findsOneWidget);
    expect(find.text('Kolay'), findsOneWidget);
    expect(find.text('Orta'), findsOneWidget);
    expect(find.text('Zor'), findsOneWidget);
    expect(find.text('Oyuncu'), findsOneWidget);
    expect(find.text('Bilgisayar'), findsOneWidget);
    expect(find.text('Neden bu sandık?'), findsOneWidget);

    final explanationButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Neden bu sandık?'),
        matching: find.byWidgetPredicate((widget) => widget is OutlinedButton),
      ),
    );
    expect(explanationButton.onPressed, isNull);
  });

  testWidgets('Sol ve sağ hamle akışı puanları günceller ve oyunu bitirir', (
    WidgetTester tester,
  ) async {
    final controller = GameController(
      levelGenerator: const _StubLevelGenerator(
        chests: [10, 4, 7, 2],
        firstTurn: PlayerTurn.player,
      ),
      initialMode: DifficultyMode.medium,
      computerMoveDelay: Duration.zero,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(KorsanHazinesiApp(controller: controller));

    expect(find.text('Sıra sizde'), findsOneWidget);
    expect(find.text('Kalan: 4'), findsOneWidget);
    expect(find.text('Solu al (10)'), findsOneWidget);
    expect(find.text('Sağı al (2)'), findsOneWidget);

    // Oyuncu solu (10) alır -> Orta mod bilgisayar [4, 7, 2] dizisinden 4'ü alır.
    await tester.tap(find.text('Solu al (10)'));
    await tester.pump();

    expect(find.text('Kalan: 2'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('player_score_value'))).data,
      '10',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('computer_score_value'))).data,
      '4',
    );
    expect(find.text('Solu al (7)'), findsOneWidget);
    expect(find.text('Sağı al (2)'), findsOneWidget);

    // Oyuncu sağı (2) alır -> Bilgisayar kalan 7'yi alır; sonuç 12-11.
    await tester.tap(find.text('Sağı al (2)'));
    await tester.pump();

    expect(find.text('Kazandınız!'), findsOneWidget);
    expect(find.text('Tekrar Oyna'), findsOneWidget);
    expect(find.text('Sonraki Bölüm'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('player_score_value'))).data,
      '12',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('computer_score_value'))).data,
      '11',
    );
  });

  testWidgets('97. bölümde 100 sandık dar ekranda taşma olmadan çizilir', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = GameController(
      initialLevel: 97,
      initialMode: DifficultyMode.medium,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(KorsanHazinesiApp(controller: controller));

    expect(tester.takeException(), isNull);
    expect(find.text('Bölüm 97'), findsOneWidget);
    expect(controller.currentLevel.chests.length, 100);
    expect(find.text('Kalan: 100'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(-400, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Zor modda Neden bu sandık? ekranına geçiş ve DP doğrulaması', (
    WidgetTester tester,
  ) async {
    final controller = GameController(
      levelGenerator: const _StubLevelGenerator(
        chests: [4, 8, 1, 3],
        firstTurn: PlayerTurn.computer,
      ),
      initialMode: DifficultyMode.hard,
      computerMoveDelay: Duration.zero,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(KorsanHazinesiApp(controller: controller));

    expect(controller.canShowExplanation, isTrue);

    await tester.tap(find.text('Neden bu sandık?'));
    await tester.pumpAndSettle();

    expect(find.byType(DpExplanationScreen), findsOneWidget);
    expect(find.text('Neden bu sandık?'), findsOneWidget);
    expect(find.text('Karar anındaki dizi'), findsOneWidget);
    expect(find.text('Beklenen puan farkı'), findsOneWidget);
    expect(find.text('Sol uç (4)'), findsOneWidget);
    expect(find.text('-2'), findsOneWidget);
    expect(find.text('Sağ uç (3)'), findsOneWidget);
    expect(find.text('+6'), findsOneWidget);
    expect(find.text('Sağ uç seçildi.'), findsOneWidget);
  });

  testWidgets('Dışarıdan verilen controller ekran kapanınca dispose edilmez', (
    WidgetTester tester,
  ) async {
    final controller = GameController(
      initialLevel: 1,
      computerMoveDelay: Duration.zero,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(KorsanHazinesiApp(controller: controller));
    await tester.pumpWidget(const SizedBox.shrink());

    var notified = false;
    controller.addListener(() => notified = true);
    controller.restartLevel();
    expect(notified, isTrue);
  });
}
