/// Plain-language labels for the card-present fields on a transaction
/// (entry mode, cardholder verification), shared by the receipt and its PDF.
library;

import '../core/api/models/transaction_models.dart';
import '../l10n/generated/app_localizations.dart';

/// How the card was read ("Chip", "Tap (contactless)", "Swipe after chip
/// failed"…), or null for sales from before the engine recorded it.
String? entryModeLabel(TransactionResponse t, AppLocalizations l10n) {
  if (t.fallback == true) return l10n.entryFallback;
  return switch ((t.entryMode ?? '').trim().toUpperCase()) {
    'CONTACT_CHIP' => l10n.entryChip,
    'CONTACTLESS' => l10n.entryContactless,
    'MAGSTRIPE' => l10n.entryMagstripe,
    'FALLBACK' => l10n.entryFallback,
    'KEYED' => l10n.entryKeyed,
    _ => null,
  };
}

/// How the cardholder was verified ("Online PIN", "Signature"…), falling
/// back to the online/offline PIN flag; null when not recorded.
String? verificationLabel(TransactionResponse t, AppLocalizations l10n) {
  final cvm = switch ((t.cvmMethod ?? '').trim().toUpperCase()) {
    'ONLINE_PIN' => l10n.cvmOnlinePin,
    'OFFLINE_PIN' => l10n.cvmOfflinePin,
    'SIGNATURE' => l10n.cvmSignature,
    'NO_CVM' => l10n.cvmNone,
    _ => null,
  };
  if (cvm != null) return cvm;
  return switch (t.onlinePin) {
    true => l10n.cvmOnlinePin,
    false => l10n.cvmOfflinePin,
    null => null,
  };
}
