/// Thrown when content JSON has the wrong shape. [path] points at the
/// offending value, for example `lessons/l01.json: $.modes.preschool.items[2]`.
class ContentFormatException implements Exception {
  const ContentFormatException(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

/// A JSON value together with its location, used by content loaders to give
/// precise error messages without a code-generation step.
class JsonNode {
  const JsonNode(this.value, this.path);

  factory JsonNode.root(Object? value, String file) =>
      JsonNode(value, '$file: \$');

  final Object? value;
  final String path;

  Never fail(String message) => throw ContentFormatException(path, message);

  bool get isNull => value == null;
  bool get isObject => value is Map<String, Object?>;

  Map<String, Object?> get _map {
    final v = value;
    if (v is Map<String, Object?>) return v;
    if (v is Map) return v.cast<String, Object?>();
    fail('expected an object');
  }

  bool has(String key) => _map.containsKey(key) && _map[key] != null;

  JsonNode child(String key) {
    if (!_map.containsKey(key) || _map[key] == null) {
      fail('missing required field "$key"');
    }
    return JsonNode(_map[key], '$path.$key');
  }

  JsonNode? optChild(String key) =>
      has(key) ? JsonNode(_map[key], '$path.$key') : null;

  Iterable<String> get keys => _map.keys;

  /// Rejects keys that this schema version does not define.
  void allowOnly(Set<String> allowed) {
    for (final k in _map.keys) {
      if (!allowed.contains(k)) fail('unknown field "$k"');
    }
  }

  String string(String key) {
    final c = child(key);
    final v = c.value;
    if (v is! String) c.fail('expected a string');
    return v;
  }

  String? optString(String key) {
    final c = optChild(key);
    if (c == null) return null;
    final v = c.value;
    if (v is! String) c.fail('expected a string');
    return v;
  }

  int integer(String key) {
    final c = child(key);
    final v = c.value;
    if (v is! int) c.fail('expected an integer');
    return v;
  }

  int? optInt(String key) {
    final c = optChild(key);
    if (c == null) return null;
    final v = c.value;
    if (v is! int) c.fail('expected an integer');
    return v;
  }

  double? optNumber(String key) {
    final c = optChild(key);
    if (c == null) return null;
    final v = c.value;
    if (v is! num) c.fail('expected a number');
    return v.toDouble();
  }

  bool? optBool(String key) {
    final c = optChild(key);
    if (c == null) return null;
    final v = c.value;
    if (v is! bool) c.fail('expected true or false');
    return v;
  }

  List<JsonNode> get items {
    final v = value;
    if (v is! List) fail('expected an array');
    return [for (var i = 0; i < v.length; i++) JsonNode(v[i], '$path[$i]')];
  }

  List<JsonNode> list(String key) => child(key).items;

  List<JsonNode> optList(String key) => optChild(key)?.items ?? const [];

  List<String> strings(String key) => [
        for (final n in optList(key))
          if (n.value is String)
            n.value! as String
          else
            n.fail('expected a string'),
      ];

  String get asString {
    final v = value;
    if (v is! String) fail('expected a string');
    return v;
  }
}
