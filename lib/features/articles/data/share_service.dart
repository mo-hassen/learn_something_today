import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/article.dart';

part 'share_service.g.dart';

/// Opens the phone's share sheet. Behind an interface so the reader
/// screen can be tested with a fake.
abstract interface class ShareService {
  /// Shares the title and the Wikipedia address of [article]. Only the
  /// address leaves the phone, and only to the app the reader picks.
  Future<void> shareArticle(Article article);
}

/// The text that is shared: the title, then the address on its own line,
/// so messaging apps show a link preview.
String shareTextFor(Article article) =>
    '${article.title}\n${article.articleUrl}';

/// The system share sheet through `share_plus`. No permission is needed.
class SharePlusShareService implements ShareService {
  SharePlusShareService([SharePlus? sharePlus])
    : _share = sharePlus ?? SharePlus.instance;

  final SharePlus _share;

  @override
  Future<void> shareArticle(Article article) async {
    await _share.share(
      ShareParams(text: shareTextFor(article), subject: article.title),
    );
  }
}

@Riverpod(keepAlive: true)
ShareService shareService(Ref ref) => SharePlusShareService();
