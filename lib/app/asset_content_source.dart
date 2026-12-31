import 'package:flutter/services.dart';
import 'package:learning_core/learning_core.dart';

/// Reads a content pack from the Flutter asset bundle. [root] is the pack's
/// asset directory, for example `content/packs/demo_original`.
class AssetContentSource extends ContentSource {
  AssetContentSource(this.root, {AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final String root;
  final AssetBundle _bundle;

  String _full(String path) => '$root/$path';

  @override
  Future<bool> exists(String path) async {
    try {
      await _bundle.load(_full(path));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Uint8List> readBytes(String path) async {
    try {
      final data = await _bundle.load(_full(path));
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      throw ContentSourceException(path, 'file not found in app assets');
    }
  }
}
