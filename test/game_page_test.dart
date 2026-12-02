import 'package:flutter_test/flutter_test.dart';

import 'package:bee2gether/models/gameCatalogModel.dart';

import 'helpers/game_page_test_harness.dart';

void main() {
  for (final game in gameCatalog) {
    testWidgets('opens the ${game.id} game page', (tester) async {
      await tester.pumpWidget(GamePageTestHarness(gameId: game.id));
      await tester.pump();

      expect(find.text(game.title), findsOneWidget);
    });
  }
}
