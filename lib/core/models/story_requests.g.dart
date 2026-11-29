// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_requests.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoryCreate _$StoryCreateFromJson(Map<String, dynamic> json) => StoryCreate(
  title: json['title'] as String?,
  initialIdea: json['initial_idea'] as String?,
  creationMode: $enumDecodeNullable(
    _$CreationModeEnumMap,
    json['creation_mode'],
  ),
);

Map<String, dynamic> _$StoryCreateToJson(StoryCreate instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'initial_idea': ?instance.initialIdea,
      'creation_mode': ?_$CreationModeEnumMap[instance.creationMode],
    };

const _$CreationModeEnumMap = {
  CreationMode.guided: 'guided',
  CreationMode.advanced: 'advanced',
};

StoryUpdate _$StoryUpdateFromJson(Map<String, dynamic> json) => StoryUpdate(
  title: json['title'] as String?,
  logline: json['logline'] as String?,
  synopsis: json['synopsis'] as String?,
  genre: (json['genre'] as List<dynamic>?)?.map((e) => e as String).toList(),
  tone: (json['tone'] as List<dynamic>?)?.map((e) => e as String).toList(),
  themes: (json['themes'] as List<dynamic>?)?.map((e) => e as String).toList(),
  artStyle: json['art_style'] as String?,
  targetAudience: json['target_audience'] as String?,
  creationMode: $enumDecodeNullable(
    _$CreationModeEnumMap,
    json['creation_mode'],
  ),
  visibility: $enumDecodeNullable(_$VisibilityEnumMap, json['visibility']),
  storySettings: json['story_settings'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$StoryUpdateToJson(StoryUpdate instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'logline': ?instance.logline,
      'synopsis': ?instance.synopsis,
      'genre': ?instance.genre,
      'tone': ?instance.tone,
      'themes': ?instance.themes,
      'art_style': ?instance.artStyle,
      'target_audience': ?instance.targetAudience,
      'creation_mode': ?_$CreationModeEnumMap[instance.creationMode],
      'visibility': ?_$VisibilityEnumMap[instance.visibility],
      'story_settings': ?instance.storySettings,
    };

const _$VisibilityEnumMap = {
  Visibility.private: 'private',
  Visibility.unlisted: 'unlisted',
  Visibility.public: 'public',
};

StoryChatRequest _$StoryChatRequestFromJson(Map<String, dynamic> json) =>
    StoryChatRequest(
      message: json['message'] as String?,
      mode: $enumDecodeNullable(_$CreationModeEnumMap, json['mode']),
    );

Map<String, dynamic> _$StoryChatRequestToJson(StoryChatRequest instance) =>
    <String, dynamic>{
      'message': ?instance.message,
      'mode': ?_$CreationModeEnumMap[instance.mode],
    };

CharacterReferenceGenerateRequest _$CharacterReferenceGenerateRequestFromJson(
  Map<String, dynamic> json,
) => CharacterReferenceGenerateRequest(
  promptOverride: json['prompt_override'] as String?,
  viewType: json['view_type'] as String?,
  steps: (json['steps'] as num?)?.toInt(),
  isCanonical: json['is_canonical'] as bool?,
);

Map<String, dynamic> _$CharacterReferenceGenerateRequestToJson(
  CharacterReferenceGenerateRequest instance,
) => <String, dynamic>{
  'prompt_override': ?instance.promptOverride,
  'view_type': ?instance.viewType,
  'steps': ?instance.steps,
  'is_canonical': ?instance.isCanonical,
};

ComicPageRenderRequest _$ComicPageRenderRequestFromJson(
  Map<String, dynamic> json,
) => ComicPageRenderRequest(
  promptOverride: json['prompt_override'] as String?,
  steps: (json['steps'] as num?)?.toInt(),
);

Map<String, dynamic> _$ComicPageRenderRequestToJson(
  ComicPageRenderRequest instance,
) => <String, dynamic>{
  'prompt_override': ?instance.promptOverride,
  'steps': ?instance.steps,
};
