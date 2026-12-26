import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

enum AiConsent { notAsked, declined, granted }

class AiConsentNotifier extends Notifier<AiConsent> {
  @override
  AiConsent build() {
    ref.watch(
      reportItemProvider.select((report) => report.selectedImage?.path),
    );
    return AiConsent.notAsked;
  }

  void grant() => state = AiConsent.granted;

  void decline() => state = AiConsent.declined;
}

final aiConsentProvider =
    NotifierProvider.autoDispose<AiConsentNotifier, AiConsent>(
      AiConsentNotifier.new,
    );
