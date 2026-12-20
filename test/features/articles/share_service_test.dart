import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/features/articles/data/share_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:share_plus/share_plus.dart';

import '../../helpers.dart';

class _MockSharePlus extends Mock implements SharePlus {}

void main() {
  setUpAll(() => registerFallbackValue(ShareParams(text: '')));

  final article = testArticle(id: 'Lalibela', title: 'Lalibela');

  test('the shared text is the title, then the address on its own line', () {
    expect(
      shareTextFor(article),
      'Lalibela\nhttps://en.wikipedia.org/wiki/Test',
    );
  });

  test('SharePlusShareService opens the share sheet with that text', () async {
    final sharePlus = _MockSharePlus();
    when(
      () => sharePlus.share(any()),
    ).thenAnswer((_) async => const ShareResult('', ShareResultStatus.success));

    await SharePlusShareService(sharePlus).shareArticle(article);

    final params =
        verify(() => sharePlus.share(captureAny())).captured.single
            as ShareParams;
    expect(params.text, shareTextFor(article));
    expect(params.subject, 'Lalibela');
  });
}
