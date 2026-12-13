# OronBox Privacy Notice

Version: 1.2.0
Effective upon publication of this revision

## 1. Scope

This notice applies to the OronBox client and official online services, but does not apply to self-hosted OronBox Server instances, nor does it replace the privacy policies or terms of third-party platforms.

## 2. Information processed

When logging in or authorizing via third-party accounts, official online services process only user identifiers, usernames, avatars, and authorization credentials necessary to verify identity and maintain sessions.
When using the creator center, the client submits resource metadata, files and catalog changes directly to GitHub and AstroBox-Repo. Enabling BandBBS cross-publishing allows the OronBox server to process the associated configuration, public resource files and synchronization status.

After signing in, the client reports current version and platform info to calculate active usage and version distribution; this report excludes any audio streams, health records, workout routes, or device keys.

When running locally on user devices, the client processes wearable connection credentials, health records, workout data, device screenshots, and plugin data.
All such local data is stored exclusively on the current terminal device (mobile device or computer) and is never uploaded to the server.

When processing complaints or security events, complaint materials, ownership proof, and directly relevant evidence records are processed.
Except where required by law or specific disputes, official services do not collect personal ID documents, biometrics, bank accounts, or other unrelated data.

## 3. Purposes

Processed information is used exclusively to:

- Verify user identity and safeguard account security
- Store, review, display, and distribute app and watchface resources
- Synchronize publications to third-party platforms per user instruction
- Maintain client compatibility and diagnose system issues
- Resolve intellectual property disputes and policy complaints

Information is strictly never used for advertising, user profiling, or sale to third parties.

## 4. System permissions and device interactions

The client requests necessary operating system permissions to provide local features; users may revoke permissions in system settings at any time:

- Camera: Used exclusively when the user scans QR codes.
- Bluetooth and nearby devices: Used to discover, connect to wearables, and synchronize data.
- Location: When assisted positioning is enabled, mobile device positions are sent to wearables in real time during workouts to track exercise routes; the client does not record phone routes or upload positions to the server.
- Local storage capacity: Checks available space locally before downloading offline resources; capacity data is never uploaded to the server.

## 5. Speech recognition and experimental features

Speech experimental features process audio only when actively triggered by the user.
When using offline local recognition, audio is processed entirely on the local device without network transmission.
When using third-party online recognition test interfaces, audio is sent directly to third-party providers upon user confirmation to transcribe text; third parties process data under their own rules; online services are not called without user confirmation.

Operational client logs never record audio streams, transcribed text, or service credentials.
Voice data is used only transiently during the current session and is not persisted without explicit user export.

## 6. Local app data and backup export

Users can clear local caches or export data backups via application data management.
Backup archives contain user-selected local data in plain files saved to user-designated local storage; users must safeguard archives and avoid sharing them with untrusted parties.
Device pairing and authentication keys are included in backups only when explicitly checked by the user.

Backups do not contain third-party plugin permissions; restoring backups does not automatically authorize plugins.
Exported files remain under the management and responsibility of the user.

## 7. Accounts and authorization credentials

The client stores and manages GitHub and AstroBox access tokens, refresh tokens, and expiry information independently.

GitHub sign-in uses OronBox's registered OAuth App.
For Device Flow, the client requests the authorization code and exchanges and refreshes tokens directly with GitHub.
For OAuth, the OronBox server uses the app secret to exchange and refresh tokens and holds the result briefly for delivery.
The app secret remains on the server.

AstroBox sign-in opens in an embedded webpage.
The client handles the callback and exchanges it for tokens directly with AstroBox.

The client uses the BandBBS read access token. Its refresh token is encrypted and refreshed by the OronBox server. BandBBS publishing access and refresh tokens are encrypted on the server for enabled cross-publishing and confirmed deletion. The client also holds an OronBox session for cross-publishing, messages and activity statistics; the user-facing identity is the BandBBS account.

Credentials are excluded from logs and ordinary draft backups. Signing out or revoking authorization does not delete previously published third-party resources.

## 8. Storage and publication

Primary processing and storage for official online services are in Hong Kong, China. The client reads resource descriptions, images and files directly from third-party sources. The server retrieves and stores files locally only for enabled BandBBS cross-publishing and does not use R2. Public catalogs, author repositories, pull requests, resource descriptions, media and versions are processed by the respective third-party platforms under their policies.

Local drafts and files remain on the user's device and can be managed and backed up through application data management. Resource access and cross-publishing do not upload health records.

## 9. BandBBS cross-publishing

When enabled, the server periodically reads public catalogs, author repositories and manifests, retrieves the necessary descriptions, images and files, and submits them to BandBBS. Upstream entitlement requirements remain applicable.

The server stores target categories, device-to-file mappings, upstream versions, BandBBS resource identifiers and synchronization errors. Disabling cross-publishing stops future synchronization. Upstream delisting also stops it. Unlinking removes the association while retaining BandBBS resources. Confirmed deletion requests removal of linked resources. Independently downloaded copies are outside this service's control.

## 10. Retention and deletion

Local drafts remain until the user deletes them or clears application data. Files no longer referenced by drafts are reclaimed. Completed or expired temporary login transactions are cleared. Client credentials are managed independently upon logout or invalidation.

Cross-publishing records remain while linked; unlinking removes them. Failed remote deletion retains the information required for retry.

The server does not automatically delete historical business data or R2 objects. Requests to access, correct or delete personal information are handled through the user-rights contact below.

## 11. User rights

Users have the right to query, correct account info, revoke authorization, delete drafts, and delete accounts; content published to third-party platforms must be handled according to third-party rules.
Users can submit rights requests via official email; requests are processed within 15 business days after verification.

## 12. Self-hosted instances

Self-hosted OronBox Server instances are independently controlled by their operators.
Open-source maintainers cannot access or view data in self-hosted instances and bear no compliance responsibility for them.

## 13. Information security

Official online services implement reasonable security measures including encrypted transit, access controls, and data desensitization.
In security events, maintainers will execute containment and notify affected parties in accordance with law.
The internet carries inherent risks; users are responsible for safeguarding devices and accounts.

## 14. Minors

This service is intended for users with full civil capacity.
Minors must use authorization and publishing features under parental or guardian guidance.

## 15. Changes and contact

Notice updates will be announced via the client or official services; material changes will re-obtain user consent, and dispute resolution follows the Terms of Use and Disclaimer.

- Operator: OronBox Operations Team
- Inquiries: t3164473115@163.com
- Public discussions: <https://github.com/OronCanopy/OronBox/discussions>
