import '../../document/domain/shot_document.dart';
import '../../document/domain/text_measurer.dart';
import '../../specs/domain/store_validator.dart';
import 'project.dart';

enum ItemStatus { ready, warning, error }

/// Avisos e erros de uma imagem, somando o documento e a análise do print.
List<StoreIssue> reviewDocument(
  ShotDocument doc,
  ShotItem item,
  TextMeasurer measurer,
) {
  final issues = validateDocument(doc, measurer);
  final a = item.analysis;
  if (a == null) return issues;
  final own = doc.screenshots
      .where((s) => s.visible && s.assetId == item.assetId)
      .toList();
  if (own.isEmpty) return issues;
  if (a.statusBarBusy &&
      own.any((s) => s.statusBar == null && s.crop.y < a.statusBar * 0.8)) {
    issues.add(const StoreIssue.warning(IssueCode.busyStatusBar));
  }
  final exposed = own.any((s) {
    final blurs = doc.layers.whereType<BlurLayer>().where(
      (b) => b.visible && b.targetId == s.id,
    );
    return a.sensitive.any((spot) {
      final seen = spot.rect.intersect(s.crop);
      return seen != null && !blurs.any((b) => b.region.contains(seen, 0.01));
    });
  });
  if (exposed) issues.add(const StoreIssue.warning(IssueCode.personalData));
  if (!a.ocrAvailable) {
    issues.add(const StoreIssue.warning(IssueCode.analysisDegraded));
  }
  return issues;
}

ItemStatus statusOf(ShotItem item, List<StoreIssue> issues) {
  if (item.failed || item.document == null || issues.any((i) => i.isError)) {
    return ItemStatus.error;
  }
  return issues.isEmpty ? ItemStatus.ready : ItemStatus.warning;
}
