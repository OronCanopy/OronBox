# OronBox resource publishing agreement

Version: 1.2.0
Effective upon publication of this revision

## 1. Scope

The creator center is a third-party client for AstroBox Creator Console. It provides resource editing, uploads to author repositories, catalog pull requests and review status. The OronBox-owned resource source, independent resource review and proprietary plugin submission services are retired.

This agreement covers client submissions and optional BandBBS cross-publishing. GitHub, AstroBox and BandBBS terms and rules also apply.

## 2. Authors and content

Submitters must hold the necessary rights to resources, text, images and materials, and accurately identify authors, resource types, versions, supported devices and prices. A resource may contain different files for different devices. Identical package IDs do not imply identical files.

Third-party licenses, attribution, prices and entitlement requirements remain applicable. Authors must check upstream submission rules. OronBox does not guarantee acceptance, merging or listing.

## 3. GitHub repositories and AstroBox-Repo submissions

The client uses the author's authorized GitHub account to create or select a public repository and upload files, images and manifests. Uploading and catalog submission are separate steps. A successful upload does not mean a resource is listed.

Catalog changes are submitted as pull requests to the official AstroBox-Repo repository. AstroBox-Repo controls review, merging, rejection and delisting. Changes to pending resources update their corresponding submissions. Status reflects actual pull requests and published catalogs.

The client stores and manages GitHub and AstroBox tokens.
Device Flow exchanges and refreshes tokens directly with GitHub.
For OAuth, the server uses the app secret to exchange and refresh tokens and holds the result briefly for delivery.

Separate multiple tags with semicolons.
If BandBBS cross-publishing is enabled, the client uses the PR to prove the request came from the person who submitted it.

## 4. Files and encryption

Authors must check catalog IDs, internal file identities, versions and device compatibility. Similar names or file extensions do not make files compatible across platforms or devices.

When encryption is selected, newly uploaded files are processed using AstroBox's format and their file and device encryption information is registered with AstroBox. Applicable account entitlements and rules are required. Downloadability does not grant decryption or usage rights. Existing files are not automatically re-encrypted by changing the option.

## 5. Extensions and recommendations

Authors may configure translations, trial files and installation recommendations. Recommended and required groups retain their upstream classification, but users may continue without installing them. Related content is not installed automatically. The client does not perform forced updates, silent actions or plugin-controlled resource installation.

## 6. BandBBS cross-publishing

Cross-publishing is optional and uses a separate BandBBS publishing authorization. Summaries, update messages, purchase links, categories and file mappings are BandBBS-specific settings. The server periodically checks published catalogs and resource commits. Pending upstream content is not cross-published as an already published resource.

Account expiry, platform rules, resource changes or network errors may cause failures. Status and retry information are retained. Successful targets remain linked so retries can continue without recreating them.

Disabling cross-publishing stops subsequent synchronization. Upstream delisting also stops it without automatically deleting BandBBS resources. Delisted resources provide unlink and delete actions with confirmation. Unlinking retains BandBBS resources. Deletion requests actual removal and retains remaining associations if it fails.

## 7. Resource access and rights

The client retrieves resources directly from AstroBox-Repo upstream and uses public CDN fallbacks after request failures. OronBox does not provide a resource mirror or catalog proxy and does not automatically delete historical resources or R2 objects.

Resource ownership, licenses, pricing and entitlement requirements continue to apply. Cross-publishing does not transfer ownership or grant additional rights.

## 8. Local drafts and outcomes

Drafts are stored on the user's device and can be saved, backed up or deleted. Clearing them may permanently remove unpublished changes. Local saving, repository uploading, pull request submission, review merging and BandBBS publication have independent outcomes. Completion of one step does not imply that all operations succeeded.
