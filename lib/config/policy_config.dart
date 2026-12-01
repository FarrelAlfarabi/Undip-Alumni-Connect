/// The version of the privacy policy and community rules. Change this when
/// the text changes: everyone is then asked to accept it again. Never shown
/// on every launch, only when the accepted version differs from this one.
const String kPolicyVersion = '2026-11-30';

/// "Last updated" date shown in the text, in each language.
const String kPolicyUpdatedId = '30 November 2026';
const String kPolicyUpdatedEn = '30 November 2026';

/// Who runs the app (the data controller under UU PDP), and how people can
/// reach them. Farrel chose IKAFE Undip on 30 Nov 2026; Bigma builds and runs
/// the app for them (named in section 4 of both texts). Confirm the exact name
/// with IKAFE before a public launch. These two values are put into both
/// policy texts (assets/policy/privacy_id.md and assets/policy/privacy_en.md)
/// in place of {{OPERATOR}} and {{CONTACT_EMAIL}}.
const String kOperatorName =
    'IKAFE Undip (Ikatan Alumni Fakultas Ekonomika dan Bisnis Universitas Diponegoro)';
const String kContactEmail = 'lingkaranikafe@gmail.com';

/// I MUST FILL IN: IKAFE Undip's postal address, as IKAFE confirms it. Shown
/// on Profile > About with the operator name and contact email. While it says
/// [FILL IN, the release gate (test/release_check_test.dart) fails on purpose.
const String kOperatorAddress =
    '[FILL IN: alamat pos IKAFE Undip, tunggu konfirmasi IKAFE]';

/// The two text files. Indonesian first, English second. Replace the text in
/// them at any time; keep the {{...}} tokens where the values should go.
const String kPolicyAssetId = 'assets/policy/privacy_id.md';
const String kPolicyAssetEn = 'assets/policy/privacy_en.md';

/// True when a policy value is empty or still has its `[FILL IN: ...]` text.
/// The release gate (test/release_check_test.dart, run by the CI APK job) uses
/// this so a build for testers cannot go out with an unfilled operator.
bool hasPolicyPlaceholder(String value) =>
    value.trim().isEmpty || value.contains('[FILL IN');
