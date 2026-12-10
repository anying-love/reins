/// A model exposed by an OpenAI-compatible endpoint.
class AiModel {
  /// The identifier passed back as `model` in a chat completion request.
  final String id;

  /// A human-readable name supplied separately from [id], when available.
  final String? displayName;

  /// The owner/provider reported by the model-list endpoint, when available.
  final String? provider;

  /// Whether the endpoint explicitly marked the model as available.
  final bool isAvailable;

  AiModel({
    required this.id,
    this.displayName,
    this.provider,
    this.isAvailable = true,
  });

  /// Reads a model entry from a `/models` response.
  ///
  /// `id` is the canonical field; `name` is accepted as a fallback because
  /// some OpenAI-compatible servers use it instead.
  factory AiModel.fromJson(Map<String, dynamic> json) {
    final rawId = _nonEmptyString(json['id']);
    final rawName = _nonEmptyString(json['name']);
    final id = rawId ?? rawName ?? '';
    final availability = json['available'] ?? json['enabled'];

    return AiModel(
      id: id,
      displayName:
          _nonEmptyString(json['display_name']) ??
          (rawId != null && rawName != rawId ? rawName : null),
      provider:
          _nonEmptyString(json['owned_by']) ??
          _nonEmptyString(json['provider']),
      isAvailable: availability is bool ? availability : true,
    );
  }

  static String? _nonEmptyString(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }

  @override
  String toString() {
    return id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AiModel && other.id == id;
  }
}
