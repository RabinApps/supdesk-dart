import 'json.dart';

/// Device details of the end user a post is about. Up to 64 characters each.
class DeviceParams {
  /// Creates device details to send with a post.
  const DeviceParams({
    this.os,
    this.osVersion,
    this.model,
    this.browser,
    this.appVersion,
  });

  /// Operating system.
  final String? os;

  /// Operating system version.
  final String? osVersion;

  /// Device model.
  final String? model;

  /// Browser.
  final String? browser;

  /// Version of your app.
  final String? appVersion;

  /// The wire representation, without unset fields.
  Map<String, Object?> toJson() => pruneNulls({
        'os': os,
        'osVersion': osVersion,
        'model': model,
        'browser': browser,
        'appVersion': appVersion,
      });
}

/// Device details stored with a post: what you sent, then what the User-Agent
/// revealed.
class DeviceContext {
  /// Creates a device context.
  const DeviceContext({
    required this.source,
    this.os,
    this.osVersion,
    this.model,
    this.browser,
    this.appVersion,
  });

  /// Reads a `device_context` object.
  factory DeviceContext.fromJson(Map<String, dynamic> json) => DeviceContext(
        source: stringOrEmpty(json['source']),
        os: stringOrNull(json['os']),
        osVersion: stringOrNull(json['osVersion']),
        model: stringOrNull(json['model']),
        browser: stringOrNull(json['browser']),
        appVersion: stringOrNull(json['appVersion']),
      );

  /// Reads a `device_context` field, or `null` when there is none.
  static DeviceContext? fromJsonOrNull(Object? value) {
    final json = objectOrNull(value);
    return json == null ? null : DeviceContext.fromJson(json);
  }

  /// Where the post came from: `web` or `api`.
  final String source;

  /// Operating system.
  final String? os;

  /// Operating system version.
  final String? osVersion;

  /// Device model.
  final String? model;

  /// Browser.
  final String? browser;

  /// Version of your app.
  final String? appVersion;

  /// The wire representation.
  Map<String, dynamic> toJson() => {
        'source': source,
        'os': os,
        'osVersion': osVersion,
        'model': model,
        'browser': browser,
        'appVersion': appVersion,
      };

  @override
  String toString() => 'DeviceContext(source: $source, os: $os)';

  @override
  bool operator ==(Object other) =>
      other is DeviceContext &&
      other.source == source &&
      other.os == os &&
      other.osVersion == osVersion &&
      other.model == model &&
      other.browser == browser &&
      other.appVersion == appVersion;

  @override
  int get hashCode =>
      Object.hash(source, os, osVersion, model, browser, appVersion);
}
