part of 'creator_editor_page.dart';

extension _CreatorEditorSubmissionState on _CreatorEditorViewState {
  String _editableSubmissionState() {
    Object? asset(_DraftAsset? value) => value == null
        ? null
        : {
            'key': value.key,
            'name': value.name,
            'hash': value.sha256.isNotEmpty
                ? value.sha256
                : value.bytes == null
                ? ''
                : sha256.convert(value.bytes!).toString(),
            'package': value.packageId,
            'version': value.version,
            'versionCode': value.versionCode,
            'updateLogs': value.updateLogs.map((log) => log.toJson()).toList(),
          };
    return jsonEncode({
      'text': [
        _name.text,
        _summary.text,
        _description.text,
        _astroItemId.text,
        _astroRepository.text,
        _astroTags.text,
        _astroAuthor.text,
        _astroPRBody.text,
        _bandBbsVersionTitle.text,
        _bandBbsVersionMessage.text,
        _externalPurchaseLink.text,
        _externalPurchaseAmount.text,
      ],
      'paidType': _paidType.name,
      'externalPurchase': _externalPurchaseEnabled,
      'bandbbs': _publishBandBbs,
      'astrobox': _publishAstroBox,
      'overwrite': _overwritePreviousBandBbs,
      'encrypt': _encryptDownloads,
      'icon': asset(_icon),
      'cover': asset(_cover),
      'previews': _previews.map(asset).toList(),
      'artifacts': _artifacts.map(asset).toList(),
      'devices': {
        for (final entry in _deviceSelections.entries)
          entry.key: entry.value.toList()..sort(),
      },
      'bandbbsFiles': {
        for (final entry in _bandBbsFileSelections.entries)
          entry.key.toString(): entry.value,
      },
      'links': [
        for (final link in _links) [link.title.text, link.url.text],
      ],
      'extensions': _extensions,
      'attributes': _attributes.toList()..sort(),
    });
  }

  bool _requireFreshUpload() {
    if (_uploadedEditorState != null &&
        _uploadedEditorState == _editableSubmissionState()) {
      return true;
    }
    _update(() => _editorStage = 2);
    _showFailure(AppLocalizations.of(context)!.creatorUploadChanged);
    return false;
  }
}
