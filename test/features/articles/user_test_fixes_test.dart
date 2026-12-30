// The two problems of USER_TEST.md, checked so they stay fixed.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/features/articles/presentation/article_reader_screen.dart';
import 'package:learn_something_today/features/articles/presentation/widgets/offline_notice.dart';

import '../../helpers.dart';

void main() {
  testWidgets(
    'leaving an article while it is read aloud stops it and says so',
    (tester) async {
      final voice = FakeReadAloudService();
      await pumpApp(tester, readAloud: voice);
      await tester.tap(find.text('አዲስ አበባ'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Read aloud'));
      await tester.pump();
      expect(voice.isSpeaking, isTrue);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(voice.isSpeaking, isFalse);
      expect(find.text(readingStoppedMessage), findsOneWidget);
    },
  );

  testWidgets('the offline notice starts with a bold "You are offline."', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: OfflineNotice())),
    );
    expect(find.text(OfflineNotice.message), findsOneWidget);
    final text = tester.widget<Text>(find.text(OfflineNotice.message));
    final first = (text.textSpan! as TextSpan).children!.first as TextSpan;
    expect(first.text, OfflineNotice.headline);
    expect(first.style?.fontWeight, FontWeight.bold);
  });
}
