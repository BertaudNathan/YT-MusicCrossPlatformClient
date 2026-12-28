import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Pages légales publiques (US-PRIVACY-06).
enum LegalDocument { privacyPolicy, legalNotice, accessibilityStatement }

/// Une section d'une page légale : un intertitre et son texte.
typedef LegalSection = ({String heading, String body});

/// Date de la dernière modification des textes : à changer avec eux.
final legalLastUpdated = DateTime(2026, 12, 15);

/// Textes des pages légales, dans la langue de l'app.
extension LegalContent on LegalDocument {
  String title(AppLocalizations l10n) => switch (this) {
    LegalDocument.privacyPolicy => l10n.legalPrivacyTitle,
    LegalDocument.legalNotice => l10n.legalNoticeTitle,
    LegalDocument.accessibilityStatement => l10n.legalAccessibilityTitle,
  };

  List<LegalSection> sections(AppLocalizations l10n) => switch (this) {
    LegalDocument.privacyPolicy => _privacyPolicy(l10n),
    LegalDocument.legalNotice => _legalNotice(l10n),
    LegalDocument.accessibilityStatement => _accessibilityStatement(l10n),
  };
}

List<LegalSection> _privacyPolicy(AppLocalizations l10n) => [
  (
    heading: l10n.legalPrivacySummaryHeading,
    body: l10n.legalPrivacySummaryBody,
  ),
  (
    heading: l10n.legalPrivacyControllerHeading,
    body: l10n.legalPrivacyControllerBody,
  ),
  (heading: l10n.legalPrivacyDataHeading, body: l10n.legalPrivacyDataBody),
  (heading: l10n.legalPrivacyDeviceHeading, body: l10n.legalPrivacyDeviceBody),
  (heading: l10n.legalPrivacyServerHeading, body: l10n.legalPrivacyServerBody),
  (
    heading: l10n.legalPrivacyRecipientsHeading,
    body: l10n.legalPrivacyRecipientsBody,
  ),
  (
    heading: l10n.legalPrivacyRetentionHeading,
    body: l10n.legalPrivacyRetentionBody,
  ),
  (heading: l10n.legalPrivacyRightsHeading, body: l10n.legalPrivacyRightsBody),
];

List<LegalSection> _legalNotice(AppLocalizations l10n) => [
  (
    heading: l10n.legalNoticePublisherHeading,
    body: l10n.legalNoticePublisherBody,
  ),
  (heading: l10n.legalNoticeHostingHeading, body: l10n.legalNoticeHostingBody),
  (
    heading: l10n.legalNoticeTrademarksHeading,
    body: l10n.legalNoticeTrademarksBody,
  ),
  (heading: l10n.legalNoticeDataHeading, body: l10n.legalNoticeDataBody),
];

List<LegalSection> _accessibilityStatement(AppLocalizations l10n) => [
  (
    heading: l10n.legalAccessibilityCommitmentHeading,
    body: l10n.legalAccessibilityCommitmentBody,
  ),
  (
    heading: l10n.legalAccessibilityStatusHeading,
    body: l10n.legalAccessibilityStatusBody,
  ),
  (
    heading: l10n.legalAccessibilityCheckedHeading,
    body: l10n.legalAccessibilityCheckedBody,
  ),
  (
    heading: l10n.legalAccessibilityFeedbackHeading,
    body: l10n.legalAccessibilityFeedbackBody,
  ),
  (
    heading: l10n.legalAccessibilityRemediesHeading,
    body: l10n.legalAccessibilityRemediesBody,
  ),
];
