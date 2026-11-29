import 'package:json_annotation/json_annotation.dart';

import 'story_enums.dart';

part 'story_requests.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class StoryCreate {
  const StoryCreate({
    this.title,
    this.initialIdea,
    this.creationMode,
  });

  factory StoryCreate.fromJson(Map<String, dynamic> json) =>
      _$StoryCreateFromJson(json);

  final String? title;

  @JsonKey(name: 'initial_idea')
  final String? initialIdea;

  @JsonKey(name: 'creation_mode')
  final CreationMode? creationMode;

  Map<String, dynamic> toJson() => _$StoryCreateToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class StoryUpdate {
  const StoryUpdate({
    this.title,
    this.logline,
    this.synopsis,
    this.genre,
    this.tone,
    this.themes,
    this.artStyle,
    this.targetAudience,
    this.creationMode,
    this.visibility,
    this.storySettings,
  });

  factory StoryUpdate.fromJson(Map<String, dynamic> json) =>
      _$StoryUpdateFromJson(json);

  final String? title;
  final String? logline;
  final String? synopsis;
  final List<String>? genre;
  final List<String>? tone;
  final List<String>? themes;

  @JsonKey(name: 'art_style')
  final String? artStyle;

  @JsonKey(name: 'target_audience')
  final String? targetAudience;

  @JsonKey(name: 'creation_mode')
  final CreationMode? creationMode;

  final Visibility? visibility;

  @JsonKey(name: 'story_settings')
  final Map<String, dynamic>? storySettings;

  Map<String, dynamic> toJson() => _$StoryUpdateToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class StoryChatRequest {
  const StoryChatRequest({
    this.message,
    this.mode,
  });

  factory StoryChatRequest.fromJson(Map<String, dynamic> json) =>
      _$StoryChatRequestFromJson(json);

  final String? message;
  final CreationMode? mode;

  Map<String, dynamic> toJson() => _$StoryChatRequestToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class CharacterReferenceGenerateRequest {
  const CharacterReferenceGenerateRequest({
    this.promptOverride,
    this.viewType,
    this.steps,
    this.isCanonical,
  });

  factory CharacterReferenceGenerateRequest.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$CharacterReferenceGenerateRequestFromJson(json);

  @JsonKey(name: 'prompt_override')
  final String? promptOverride;

  @JsonKey(name: 'view_type')
  final String? viewType;

  final int? steps;

  @JsonKey(name: 'is_canonical')
  final bool? isCanonical;

  Map<String, dynamic> toJson() =>
      _$CharacterReferenceGenerateRequestToJson(this);
}

@JsonSerializable(explicitToJson: true, includeIfNull: false)
class ComicPageRenderRequest {
  const ComicPageRenderRequest({
    this.promptOverride,
    this.steps,
  });

  factory ComicPageRenderRequest.fromJson(Map<String, dynamic> json) =>
      _$ComicPageRenderRequestFromJson(json);

  @JsonKey(name: 'prompt_override')
  final String? promptOverride;

  final int? steps;

  Map<String, dynamic> toJson() => _$ComicPageRenderRequestToJson(this);
}

