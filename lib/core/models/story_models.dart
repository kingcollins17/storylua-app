import 'package:json_annotation/json_annotation.dart';

import 'story_enums.dart';

part 'story_models.g.dart';

@JsonSerializable(explicitToJson: true)
class StoryBrief {
  const StoryBrief({
    this.id,
    this.title,
    this.initialIdea,
    this.genre,
    this.status,
    this.currentStage,
    this.creationMode,
    this.artStyle,
    this.coverAssetId,
    this.createdAt,
    this.updatedAt,
  });

  factory StoryBrief.fromJson(Map<String, dynamic> json) =>
      _$StoryBriefFromJson(json);

  final String? id;
  final String? title;

  @JsonKey(name: 'initial_idea')
  final String? initialIdea;

  final List<String>? genre;

  final StoryStatus? status;

  @JsonKey(name: 'current_stage')
  final CreationStage? currentStage;

  @JsonKey(name: 'creation_mode')
  final CreationMode? creationMode;

  @JsonKey(name: 'art_style')
  final String? artStyle;

  @JsonKey(name: 'cover_asset_id')
  final String? coverAssetId;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$StoryBriefToJson(this);
}

@JsonSerializable(explicitToJson: true)
class StoryFull {
  const StoryFull({
    this.id,
    this.ownerId,
    this.title,
    this.initialIdea,
    this.logline,
    this.synopsis,
    this.genre,
    this.tone,
    this.themes,
    this.status,
    this.currentStage,
    this.creationMode,
    this.visibility,
    this.artStyle,
    this.targetAudience,
    this.storySettings,
    this.coverAssetId,
    this.createdAt,
    this.updatedAt,
    this.concept,
    this.characters,
    this.relationships,
    this.world,
    this.arcs,
    this.chapters,
    this.decisions,
  });

  factory StoryFull.fromJson(Map<String, dynamic> json) =>
      _$StoryFullFromJson(json);

  final String? id;

  @JsonKey(name: 'owner_id')
  final String? ownerId;

  final String? title;

  @JsonKey(name: 'initial_idea')
  final String? initialIdea;

  final String? logline;
  final String? synopsis;
  final List<String>? genre;
  final List<String>? tone;
  final List<String>? themes;
  final StoryStatus? status;

  @JsonKey(name: 'current_stage')
  final CreationStage? currentStage;

  @JsonKey(name: 'creation_mode')
  final CreationMode? creationMode;

  final Visibility? visibility;

  @JsonKey(name: 'art_style')
  final String? artStyle;

  @JsonKey(name: 'target_audience')
  final String? targetAudience;

  @JsonKey(name: 'story_settings')
  final Map<String, dynamic>? storySettings;

  @JsonKey(name: 'cover_asset_id')
  final String? coverAssetId;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  final ConceptRead? concept;
  final List<CharacterRead>? characters;
  final List<CharacterRelationshipRead>? relationships;
  final WorldFull? world;
  final List<ArcRead>? arcs;
  final List<ChapterFull>? chapters;
  final List<DecisionRead>? decisions;

  Map<String, dynamic> toJson() => _$StoryFullToJson(this);
}

@JsonSerializable(explicitToJson: true)
class StoryJob {
  const StoryJob({
    this.jobId,
    this.jobType,
    this.status,
  });

  factory StoryJob.fromJson(Map<String, dynamic> json) =>
      _$StoryJobFromJson(json);

  @JsonKey(name: 'job_id')
  final String? jobId;

  @JsonKey(name: 'job_type')
  final String? jobType;

  final String? status;

  Map<String, dynamic> toJson() => _$StoryJobToJson(this);
}

/// Full status and result payload for a background AI job.
@JsonSerializable(explicitToJson: true)
class AIJobRead {
  const AIJobRead({
    this.id,
    this.userId,
    this.storyId,
    this.jobType,
    this.status,
    this.inputPayload,
    this.outputPayload,
    this.errorMessage,
    this.startedAt,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory AIJobRead.fromJson(Map<String, dynamic> json) =>
      _$AIJobReadFromJson(json);

  final String? id;

  @JsonKey(name: 'user_id')
  final String? userId;

  @JsonKey(name: 'story_id')
  final String? storyId;

  /// Background job type (`JobType`).
  ///
  /// Possible values:
  /// - `story_discovery`
  /// - `concept_generation`
  /// - `character_generation`
  /// - `character_image`
  /// - `outline_generation`
  /// - `scene_generation`
  /// - `storyboard_generation`
  /// - `panel_image_generation`
  /// - `panel_regeneration`
  /// - `comic_render`
  /// - `export`
  @JsonKey(name: 'job_type')
  final String? jobType;

  /// Current job execution status (`JobStatus`).
  ///
  /// Possible values:
  /// - `queued`
  /// - `running`
  /// - `succeeded`
  /// - `failed`
  /// - `cancelled`
  final String? status;

  @JsonKey(name: 'input_payload')
  final Map<String, dynamic>? inputPayload;

  @JsonKey(name: 'output_payload')
  final Map<String, dynamic>? outputPayload;

  @JsonKey(name: 'error_message')
  final String? errorMessage;

  @JsonKey(name: 'started_at')
  final DateTime? startedAt;

  @JsonKey(name: 'completed_at')
  final DateTime? completedAt;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$AIJobReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class StoryChatResponse {
  const StoryChatResponse({
    this.reply,
    this.mode,
    this.toolCallsMade,
    this.jobs,
    this.suggestedActions,
    this.story,
  });

  factory StoryChatResponse.fromJson(Map<String, dynamic> json) =>
      _$StoryChatResponseFromJson(json);

  final String? reply;
  final CreationMode? mode;

  @JsonKey(name: 'tool_calls_made')
  final List<String>? toolCallsMade;

  final List<StoryJob>? jobs;

  @JsonKey(name: 'suggested_actions')
  final List<String>? suggestedActions;

  final StoryFull? story;

  Map<String, dynamic> toJson() => _$StoryChatResponseToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ConversationMessageRead {
  const ConversationMessageRead({
    this.id,
    this.conversationId,
    this.role,
    this.messageType,
    this.content,
    this.structuredData,
    this.sequenceNumber,
    this.createdAt,
  });

  factory ConversationMessageRead.fromJson(Map<String, dynamic> json) =>
      _$ConversationMessageReadFromJson(json);

  final String? id;

  @JsonKey(name: 'conversation_id')
  final String? conversationId;

  final ConversationRole? role;

  @JsonKey(name: 'message_type')
  final MessageType? messageType;

  final String? content;

  @JsonKey(name: 'structured_data')
  final Map<String, dynamic>? structuredData;

  @JsonKey(name: 'sequence_number')
  final int? sequenceNumber;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$ConversationMessageReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ConceptRead {
  const ConceptRead({
    this.id,
    this.storyId,
    this.version,
    this.isCurrent,
    this.premise,
    this.logline,
    this.synopsis,
    this.genre,
    this.tone,
    this.themes,
    this.targetAudience,
    this.creativeDirection,
    this.approvalStatus,
    this.createdAt,
  });

  factory ConceptRead.fromJson(Map<String, dynamic> json) =>
      _$ConceptReadFromJson(json);

  final String? id;

  @JsonKey(name: 'story_id')
  final String? storyId;

  final int? version;

  @JsonKey(name: 'is_current')
  final bool? isCurrent;

  final String? premise;
  final String? logline;
  final String? synopsis;
  final List<String>? genre;
  final List<String>? tone;
  final List<String>? themes;

  @JsonKey(name: 'target_audience')
  final String? targetAudience;

  @JsonKey(name: 'creative_direction')
  final Map<String, dynamic>? creativeDirection;

  @JsonKey(name: 'approval_status')
  final ApprovalStatus? approvalStatus;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$ConceptReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CharacterRead {
  const CharacterRead({
    this.id,
    this.storyId,
    this.name,
    this.role,
    this.status,
    this.age,
    this.shortDescription,
    this.backstory,
    this.personality,
    this.appearance,
    this.sortOrder,
    this.references,
    this.createdAt,
    this.updatedAt,
  });

  factory CharacterRead.fromJson(Map<String, dynamic> json) =>
      _$CharacterReadFromJson(json);

  final String? id;

  @JsonKey(name: 'story_id')
  final String? storyId;

  final String? name;
  final CharacterRole? role;
  final CharacterStatus? status;
  final int? age;

  @JsonKey(name: 'short_description')
  final String? shortDescription;

  final String? backstory;
  final Map<String, dynamic>? personality;
  final Map<String, dynamic>? appearance;

  @JsonKey(name: 'sort_order')
  final int? sortOrder;

  final List<CharacterReferenceRead>? references;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$CharacterReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CharacterReferenceRead {
  const CharacterReferenceRead({
    this.id,
    this.characterId,
    this.assetId,
    this.assetUrl,
    this.referenceType,
    this.viewType,
    this.isCanonical,
    this.approvalStatus,
    this.createdAt,
  });

  factory CharacterReferenceRead.fromJson(Map<String, dynamic> json) =>
      _$CharacterReferenceReadFromJson(json);

  final String? id;

  @JsonKey(name: 'character_id')
  final String? characterId;

  @JsonKey(name: 'asset_id')
  final String? assetId;

  @JsonKey(name: 'asset_url')
  final String? assetUrl;

  @JsonKey(name: 'reference_type')
  final String? referenceType;

  @JsonKey(name: 'view_type')
  final String? viewType;

  @JsonKey(name: 'is_canonical')
  final bool? isCanonical;

  @JsonKey(name: 'approval_status')
  final ApprovalStatus? approvalStatus;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$CharacterReferenceReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CharacterRelationshipRead {
  const CharacterRelationshipRead({
    this.id,
    this.storyId,
    this.characterAId,
    this.characterBId,
    this.relationshipType,
    this.description,
    this.relationshipState,
    this.createdAt,
  });

  factory CharacterRelationshipRead.fromJson(Map<String, dynamic> json) =>
      _$CharacterRelationshipReadFromJson(json);

  final String? id;

  @JsonKey(name: 'story_id')
  final String? storyId;

  @JsonKey(name: 'character_a_id')
  final String? characterAId;

  @JsonKey(name: 'character_b_id')
  final String? characterBId;

  @JsonKey(name: 'relationship_type')
  final String? relationshipType;

  final String? description;

  @JsonKey(name: 'relationship_state')
  final Map<String, dynamic>? relationshipState;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$CharacterRelationshipReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class WorldFull {
  const WorldFull({
    this.id,
    this.storyId,
    this.name,
    this.description,
    this.worldType,
    this.rules,
    this.history,
    this.culture,
    this.technology,
    this.locations,
    this.lore,
    this.createdAt,
    this.updatedAt,
  });

  factory WorldFull.fromJson(Map<String, dynamic> json) =>
      _$WorldFullFromJson(json);

  final String? id;

  @JsonKey(name: 'story_id')
  final String? storyId;

  final String? name;
  final String? description;

  @JsonKey(name: 'world_type')
  final String? worldType;

  final Map<String, dynamic>? rules;
  final Map<String, dynamic>? history;
  final Map<String, dynamic>? culture;
  final Map<String, dynamic>? technology;
  final List<LocationRead>? locations;
  final List<LoreRead>? lore;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$WorldFullToJson(this);
}

@JsonSerializable(explicitToJson: true)
class LocationRead {
  const LocationRead({
    this.id,
    this.worldId,
    this.name,
    this.description,
    this.locationType,
    this.visualDescription,
    this.continuityNotes,
    this.createdAt,
  });

  factory LocationRead.fromJson(Map<String, dynamic> json) =>
      _$LocationReadFromJson(json);

  final String? id;

  @JsonKey(name: 'world_id')
  final String? worldId;

  final String? name;
  final String? description;

  @JsonKey(name: 'location_type')
  final String? locationType;

  @JsonKey(name: 'visual_description')
  final Map<String, dynamic>? visualDescription;

  @JsonKey(name: 'continuity_notes')
  final String? continuityNotes;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$LocationReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class LoreRead {
  const LoreRead({
    this.id,
    this.worldId,
    this.category,
    this.title,
    this.content,
    this.isCanonical,
    this.createdAt,
  });

  factory LoreRead.fromJson(Map<String, dynamic> json) =>
      _$LoreReadFromJson(json);

  final String? id;

  @JsonKey(name: 'world_id')
  final String? worldId;

  final String? category;
  final String? title;
  final Map<String, dynamic>? content;

  @JsonKey(name: 'is_canonical')
  final bool? isCanonical;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$LoreReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ArcRead {
  const ArcRead({
    this.id,
    this.storyId,
    this.title,
    this.arcType,
    this.description,
    this.beginning,
    this.middle,
    this.ending,
    this.status,
    this.sortOrder,
    this.createdAt,
  });

  factory ArcRead.fromJson(Map<String, dynamic> json) =>
      _$ArcReadFromJson(json);

  final String? id;

  @JsonKey(name: 'story_id')
  final String? storyId;

  final String? title;

  @JsonKey(name: 'arc_type')
  final String? arcType;

  final String? description;
  final Map<String, dynamic>? beginning;
  final Map<String, dynamic>? middle;
  final Map<String, dynamic>? ending;
  final ApprovalStatus? status;

  @JsonKey(name: 'sort_order')
  final int? sortOrder;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$ArcReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ChapterFull {
  const ChapterFull({
    this.id,
    this.storyId,
    this.arcId,
    this.title,
    this.chapterNumber,
    this.synopsis,
    this.openingHook,
    this.closingHook,
    this.status,
    this.approvalStatus,
    this.scenes,
    this.createdAt,
    this.updatedAt,
  });

  factory ChapterFull.fromJson(Map<String, dynamic> json) =>
      _$ChapterFullFromJson(json);

  final String? id;

  @JsonKey(name: 'story_id')
  final String? storyId;

  @JsonKey(name: 'arc_id')
  final String? arcId;

  final String? title;

  @JsonKey(name: 'chapter_number')
  final int? chapterNumber;

  final String? synopsis;

  @JsonKey(name: 'opening_hook')
  final String? openingHook;

  @JsonKey(name: 'closing_hook')
  final String? closingHook;

  final ChapterStatus? status;

  @JsonKey(name: 'approval_status')
  final ApprovalStatus? approvalStatus;

  final List<SceneRead>? scenes;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$ChapterFullToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SceneRead {
  const SceneRead({
    this.id,
    this.chapterId,
    this.title,
    this.sceneNumber,
    this.synopsis,
    this.locationId,
    this.status,
    this.approvalStatus,
    this.content,
    this.emotionalTone,
    this.continuityNotes,
    this.page,
    this.createdAt,
    this.updatedAt,
  });

  factory SceneRead.fromJson(Map<String, dynamic> json) =>
      _$SceneReadFromJson(json);

  final String? id;

  @JsonKey(name: 'chapter_id')
  final String? chapterId;

  final String? title;

  @JsonKey(name: 'scene_number')
  final int? sceneNumber;

  final String? synopsis;

  @JsonKey(name: 'location_id')
  final String? locationId;

  final SceneStatus? status;

  @JsonKey(name: 'approval_status')
  final ApprovalStatus? approvalStatus;

  final Map<String, dynamic>? content;

  @JsonKey(name: 'emotional_tone')
  final String? emotionalTone;

  @JsonKey(name: 'continuity_notes')
  final String? continuityNotes;

  final ComicPageFull? page;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$SceneReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ComicPageFull {
  const ComicPageFull({
    this.id,
    this.sceneId,
    this.chapterId,
    this.pageNumber,
    this.pageLayout,
    this.generationPrompt,
    this.renderedAssetId,
    this.renderedAssetUrl,
    this.status,
    this.revisionNumber,
    this.panels,
    this.createdAt,
    this.updatedAt,
  });

  factory ComicPageFull.fromJson(Map<String, dynamic> json) =>
      _$ComicPageFullFromJson(json);

  final String? id;

  @JsonKey(name: 'scene_id')
  final String? sceneId;

  @JsonKey(name: 'chapter_id')
  final String? chapterId;

  @JsonKey(name: 'page_number')
  final int? pageNumber;

  @JsonKey(name: 'page_layout')
  final Map<String, dynamic>? pageLayout;

  @JsonKey(name: 'generation_prompt')
  final String? generationPrompt;

  @JsonKey(name: 'rendered_asset_id')
  final String? renderedAssetId;

  @JsonKey(name: 'rendered_asset_url')
  final String? renderedAssetUrl;

  final String? status;

  @JsonKey(name: 'revision_number')
  final int? revisionNumber;

  final List<ComicPanelRead>? panels;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$ComicPageFullToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ComicPanelRead {
  const ComicPanelRead({
    this.id,
    this.pageId,
    this.panelNumber,
    this.description,
    this.cameraAngle,
    this.cameraDistance,
    this.charactersPresent,
    this.actions,
    this.expressions,
    this.layout,
    this.continuityNotes,
    this.status,
    this.approvalStatus,
    this.dialogue,
    this.createdAt,
    this.updatedAt,
  });

  factory ComicPanelRead.fromJson(Map<String, dynamic> json) =>
      _$ComicPanelReadFromJson(json);

  final String? id;

  @JsonKey(name: 'page_id')
  final String? pageId;

  @JsonKey(name: 'panel_number')
  final int? panelNumber;

  final String? description;

  @JsonKey(name: 'camera_angle')
  final String? cameraAngle;

  @JsonKey(name: 'camera_distance')
  final String? cameraDistance;

  @JsonKey(name: 'characters_present')
  final List<String>? charactersPresent;

  final List<String>? actions;
  final Map<String, dynamic>? expressions;
  final Map<String, dynamic>? layout;

  @JsonKey(name: 'continuity_notes')
  final String? continuityNotes;

  final PanelStatus? status;

  @JsonKey(name: 'approval_status')
  final ApprovalStatus? approvalStatus;

  final List<PanelDialogueRead>? dialogue;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$ComicPanelReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PanelDialogueRead {
  const PanelDialogueRead({
    this.id,
    this.panelId,
    this.characterId,
    this.dialogueType,
    this.text,
    this.sequenceNumber,
    this.bubbleStyle,
    this.position,
    this.style,
    this.createdAt,
  });

  factory PanelDialogueRead.fromJson(Map<String, dynamic> json) =>
      _$PanelDialogueReadFromJson(json);

  final String? id;

  @JsonKey(name: 'panel_id')
  final String? panelId;

  @JsonKey(name: 'character_id')
  final String? characterId;

  @JsonKey(name: 'dialogue_type')
  final String? dialogueType;

  final String? text;

  @JsonKey(name: 'sequence_number')
  final int? sequenceNumber;

  @JsonKey(name: 'bubble_style')
  final String? bubbleStyle;

  final Map<String, dynamic>? position;
  final Map<String, dynamic>? style;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$PanelDialogueReadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class DecisionRead {
  const DecisionRead({
    this.id,
    this.storyId,
    this.decisionType,
    this.decisionKey,
    this.value,
    this.status,
    this.createdAt,
  });

  factory DecisionRead.fromJson(Map<String, dynamic> json) =>
      _$DecisionReadFromJson(json);

  final String? id;

  @JsonKey(name: 'story_id')
  final String? storyId;

  @JsonKey(name: 'decision_type')
  final String? decisionType;

  @JsonKey(name: 'decision_key')
  final String? decisionKey;

  final Map<String, dynamic>? value;
  final DecisionStatus? status;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$DecisionReadToJson(this);
}

