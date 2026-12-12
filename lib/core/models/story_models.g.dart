// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoryBrief _$StoryBriefFromJson(Map<String, dynamic> json) => StoryBrief(
  id: json['id'] as String?,
  title: json['title'] as String?,
  initialIdea: json['initial_idea'] as String?,
  genre: (json['genre'] as List<dynamic>?)?.map((e) => e as String).toList(),
  status: $enumDecodeNullable(_$StoryStatusEnumMap, json['status']),
  currentStage: $enumDecodeNullable(
    _$CreationStageEnumMap,
    json['current_stage'],
  ),
  creationMode: $enumDecodeNullable(
    _$CreationModeEnumMap,
    json['creation_mode'],
  ),
  artStyle: json['art_style'] as String?,
  coverAssetId: json['cover_asset_id'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$StoryBriefToJson(StoryBrief instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'initial_idea': instance.initialIdea,
      'genre': instance.genre,
      'status': _$StoryStatusEnumMap[instance.status],
      'current_stage': _$CreationStageEnumMap[instance.currentStage],
      'creation_mode': _$CreationModeEnumMap[instance.creationMode],
      'art_style': instance.artStyle,
      'cover_asset_id': instance.coverAssetId,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$StoryStatusEnumMap = {
  StoryStatus.draft: 'draft',
  StoryStatus.active: 'active',
  StoryStatus.paused: 'paused',
  StoryStatus.completed: 'completed',
  StoryStatus.archived: 'archived',
};

const _$CreationStageEnumMap = {
  CreationStage.discovery: 'discovery',
  CreationStage.concept: 'concept',
  CreationStage.characters: 'characters',
  CreationStage.worldbuilding: 'worldbuilding',
  CreationStage.outline: 'outline',
  CreationStage.chapters: 'chapters',
  CreationStage.storyboard: 'storyboard',
  CreationStage.artwork: 'artwork',
  CreationStage.editing: 'editing',
  CreationStage.export: 'export',
};

const _$CreationModeEnumMap = {
  CreationMode.guided: 'guided',
  CreationMode.advanced: 'advanced',
};

StoryFull _$StoryFullFromJson(Map<String, dynamic> json) => StoryFull(
  id: json['id'] as String?,
  ownerId: json['owner_id'] as String?,
  title: json['title'] as String?,
  initialIdea: json['initial_idea'] as String?,
  logline: json['logline'] as String?,
  synopsis: json['synopsis'] as String?,
  genre: (json['genre'] as List<dynamic>?)?.map((e) => e as String).toList(),
  tone: (json['tone'] as List<dynamic>?)?.map((e) => e as String).toList(),
  themes: (json['themes'] as List<dynamic>?)?.map((e) => e as String).toList(),
  status: $enumDecodeNullable(_$StoryStatusEnumMap, json['status']),
  currentStage: $enumDecodeNullable(
    _$CreationStageEnumMap,
    json['current_stage'],
  ),
  creationMode: $enumDecodeNullable(
    _$CreationModeEnumMap,
    json['creation_mode'],
  ),
  visibility: $enumDecodeNullable(_$VisibilityEnumMap, json['visibility']),
  artStyle: json['art_style'] as String?,
  targetAudience: json['target_audience'] as String?,
  storySettings: json['story_settings'] as Map<String, dynamic>?,
  coverAssetId: json['cover_asset_id'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  concept: json['concept'] == null
      ? null
      : ConceptRead.fromJson(json['concept'] as Map<String, dynamic>),
  characters: (json['characters'] as List<dynamic>?)
      ?.map((e) => CharacterRead.fromJson(e as Map<String, dynamic>))
      .toList(),
  relationships: (json['relationships'] as List<dynamic>?)
      ?.map(
        (e) => CharacterRelationshipRead.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  world: json['world'] == null
      ? null
      : WorldFull.fromJson(json['world'] as Map<String, dynamic>),
  arcs: (json['arcs'] as List<dynamic>?)
      ?.map((e) => ArcRead.fromJson(e as Map<String, dynamic>))
      .toList(),
  chapters: (json['chapters'] as List<dynamic>?)
      ?.map((e) => ChapterFull.fromJson(e as Map<String, dynamic>))
      .toList(),
  decisions: (json['decisions'] as List<dynamic>?)
      ?.map((e) => DecisionRead.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$StoryFullToJson(StoryFull instance) => <String, dynamic>{
  'id': instance.id,
  'owner_id': instance.ownerId,
  'title': instance.title,
  'initial_idea': instance.initialIdea,
  'logline': instance.logline,
  'synopsis': instance.synopsis,
  'genre': instance.genre,
  'tone': instance.tone,
  'themes': instance.themes,
  'status': _$StoryStatusEnumMap[instance.status],
  'current_stage': _$CreationStageEnumMap[instance.currentStage],
  'creation_mode': _$CreationModeEnumMap[instance.creationMode],
  'visibility': _$VisibilityEnumMap[instance.visibility],
  'art_style': instance.artStyle,
  'target_audience': instance.targetAudience,
  'story_settings': instance.storySettings,
  'cover_asset_id': instance.coverAssetId,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'concept': instance.concept?.toJson(),
  'characters': instance.characters?.map((e) => e.toJson()).toList(),
  'relationships': instance.relationships?.map((e) => e.toJson()).toList(),
  'world': instance.world?.toJson(),
  'arcs': instance.arcs?.map((e) => e.toJson()).toList(),
  'chapters': instance.chapters?.map((e) => e.toJson()).toList(),
  'decisions': instance.decisions?.map((e) => e.toJson()).toList(),
};

const _$VisibilityEnumMap = {
  Visibility.private: 'private',
  Visibility.unlisted: 'unlisted',
  Visibility.public: 'public',
};

StoryJob _$StoryJobFromJson(Map<String, dynamic> json) => StoryJob(
  jobId: json['job_id'] as String?,
  jobType: json['job_type'] as String?,
  status: json['status'] as String?,
);

Map<String, dynamic> _$StoryJobToJson(StoryJob instance) => <String, dynamic>{
  'job_id': instance.jobId,
  'job_type': instance.jobType,
  'status': instance.status,
};

AIJobRead _$AIJobReadFromJson(Map<String, dynamic> json) => AIJobRead(
  id: json['id'] as String?,
  userId: json['user_id'] as String?,
  storyId: json['story_id'] as String?,
  jobType: json['job_type'] as String?,
  status: json['status'] as String?,
  inputPayload: json['input_payload'] as Map<String, dynamic>?,
  outputPayload: json['output_payload'] as Map<String, dynamic>?,
  errorMessage: json['error_message'] as String?,
  startedAt: json['started_at'] == null
      ? null
      : DateTime.parse(json['started_at'] as String),
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$AIJobReadToJson(AIJobRead instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'story_id': instance.storyId,
  'job_type': instance.jobType,
  'status': instance.status,
  'input_payload': instance.inputPayload,
  'output_payload': instance.outputPayload,
  'error_message': instance.errorMessage,
  'started_at': instance.startedAt?.toIso8601String(),
  'completed_at': instance.completedAt?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

StoryChatResponse _$StoryChatResponseFromJson(Map<String, dynamic> json) =>
    StoryChatResponse(
      reply: json['reply'] as String?,
      mode: $enumDecodeNullable(_$CreationModeEnumMap, json['mode']),
      toolCallsMade: (json['tool_calls_made'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      jobs: (json['jobs'] as List<dynamic>?)
          ?.map((e) => StoryJob.fromJson(e as Map<String, dynamic>))
          .toList(),
      suggestedActions: (json['suggested_actions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      story: json['story'] == null
          ? null
          : StoryFull.fromJson(json['story'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$StoryChatResponseToJson(StoryChatResponse instance) =>
    <String, dynamic>{
      'reply': instance.reply,
      'mode': _$CreationModeEnumMap[instance.mode],
      'tool_calls_made': instance.toolCallsMade,
      'jobs': instance.jobs?.map((e) => e.toJson()).toList(),
      'suggested_actions': instance.suggestedActions,
      'story': instance.story?.toJson(),
    };

ConversationMessageRead _$ConversationMessageReadFromJson(
  Map<String, dynamic> json,
) => ConversationMessageRead(
  id: json['id'] as String?,
  conversationId: json['conversation_id'] as String?,
  role: $enumDecodeNullable(_$ConversationRoleEnumMap, json['role']),
  messageType: $enumDecodeNullable(_$MessageTypeEnumMap, json['message_type']),
  content: json['content'] as String?,
  structuredData: json['structured_data'] as Map<String, dynamic>?,
  sequenceNumber: (json['sequence_number'] as num?)?.toInt(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ConversationMessageReadToJson(
  ConversationMessageRead instance,
) => <String, dynamic>{
  'id': instance.id,
  'conversation_id': instance.conversationId,
  'role': _$ConversationRoleEnumMap[instance.role],
  'message_type': _$MessageTypeEnumMap[instance.messageType],
  'content': instance.content,
  'structured_data': instance.structuredData,
  'sequence_number': instance.sequenceNumber,
  'created_at': instance.createdAt?.toIso8601String(),
};

const _$ConversationRoleEnumMap = {
  ConversationRole.user: 'user',
  ConversationRole.assistant: 'assistant',
  ConversationRole.system: 'system',
};

const _$MessageTypeEnumMap = {
  MessageType.text: 'text',
  MessageType.question: 'question',
  MessageType.suggestion: 'suggestion',
  MessageType.structuredOutput: 'structured_output',
  MessageType.action: 'action',
};

ConceptRead _$ConceptReadFromJson(Map<String, dynamic> json) => ConceptRead(
  id: json['id'] as String?,
  storyId: json['story_id'] as String?,
  version: (json['version'] as num?)?.toInt(),
  isCurrent: json['is_current'] as bool?,
  premise: json['premise'] as String?,
  logline: json['logline'] as String?,
  synopsis: json['synopsis'] as String?,
  genre: (json['genre'] as List<dynamic>?)?.map((e) => e as String).toList(),
  tone: (json['tone'] as List<dynamic>?)?.map((e) => e as String).toList(),
  themes: (json['themes'] as List<dynamic>?)?.map((e) => e as String).toList(),
  targetAudience: json['target_audience'] as String?,
  creativeDirection: json['creative_direction'] as Map<String, dynamic>?,
  approvalStatus: $enumDecodeNullable(
    _$ApprovalStatusEnumMap,
    json['approval_status'],
  ),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ConceptReadToJson(ConceptRead instance) =>
    <String, dynamic>{
      'id': instance.id,
      'story_id': instance.storyId,
      'version': instance.version,
      'is_current': instance.isCurrent,
      'premise': instance.premise,
      'logline': instance.logline,
      'synopsis': instance.synopsis,
      'genre': instance.genre,
      'tone': instance.tone,
      'themes': instance.themes,
      'target_audience': instance.targetAudience,
      'creative_direction': instance.creativeDirection,
      'approval_status': _$ApprovalStatusEnumMap[instance.approvalStatus],
      'created_at': instance.createdAt?.toIso8601String(),
    };

const _$ApprovalStatusEnumMap = {
  ApprovalStatus.pending: 'pending',
  ApprovalStatus.approved: 'approved',
  ApprovalStatus.rejected: 'rejected',
  ApprovalStatus.revisionRequested: 'revision_requested',
};

CharacterRead _$CharacterReadFromJson(Map<String, dynamic> json) =>
    CharacterRead(
      id: json['id'] as String?,
      storyId: json['story_id'] as String?,
      name: json['name'] as String?,
      role: $enumDecodeNullable(_$CharacterRoleEnumMap, json['role']),
      status: $enumDecodeNullable(_$CharacterStatusEnumMap, json['status']),
      age: (json['age'] as num?)?.toInt(),
      shortDescription: json['short_description'] as String?,
      backstory: json['backstory'] as String?,
      personality: json['personality'] as Map<String, dynamic>?,
      appearance: json['appearance'] as Map<String, dynamic>?,
      sortOrder: (json['sort_order'] as num?)?.toInt(),
      references: (json['references'] as List<dynamic>?)
          ?.map(
            (e) => CharacterReferenceRead.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$CharacterReadToJson(CharacterRead instance) =>
    <String, dynamic>{
      'id': instance.id,
      'story_id': instance.storyId,
      'name': instance.name,
      'role': _$CharacterRoleEnumMap[instance.role],
      'status': _$CharacterStatusEnumMap[instance.status],
      'age': instance.age,
      'short_description': instance.shortDescription,
      'backstory': instance.backstory,
      'personality': instance.personality,
      'appearance': instance.appearance,
      'sort_order': instance.sortOrder,
      'references': instance.references?.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$CharacterRoleEnumMap = {
  CharacterRole.protagonist: 'protagonist',
  CharacterRole.antagonist: 'antagonist',
  CharacterRole.supporting: 'supporting',
  CharacterRole.background: 'background',
};

const _$CharacterStatusEnumMap = {
  CharacterStatus.draft: 'draft',
  CharacterStatus.approved: 'approved',
  CharacterStatus.archived: 'archived',
};

CharacterReferenceRead _$CharacterReferenceReadFromJson(
  Map<String, dynamic> json,
) => CharacterReferenceRead(
  id: json['id'] as String?,
  characterId: json['character_id'] as String?,
  assetId: json['asset_id'] as String?,
  assetUrl: json['asset_url'] as String?,
  referenceType: json['reference_type'] as String?,
  viewType: json['view_type'] as String?,
  isCanonical: json['is_canonical'] as bool?,
  approvalStatus: $enumDecodeNullable(
    _$ApprovalStatusEnumMap,
    json['approval_status'],
  ),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$CharacterReferenceReadToJson(
  CharacterReferenceRead instance,
) => <String, dynamic>{
  'id': instance.id,
  'character_id': instance.characterId,
  'asset_id': instance.assetId,
  'asset_url': instance.assetUrl,
  'reference_type': instance.referenceType,
  'view_type': instance.viewType,
  'is_canonical': instance.isCanonical,
  'approval_status': _$ApprovalStatusEnumMap[instance.approvalStatus],
  'created_at': instance.createdAt?.toIso8601String(),
};

CharacterRelationshipRead _$CharacterRelationshipReadFromJson(
  Map<String, dynamic> json,
) => CharacterRelationshipRead(
  id: json['id'] as String?,
  storyId: json['story_id'] as String?,
  characterAId: json['character_a_id'] as String?,
  characterBId: json['character_b_id'] as String?,
  relationshipType: json['relationship_type'] as String?,
  description: json['description'] as String?,
  relationshipState: json['relationship_state'] as Map<String, dynamic>?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$CharacterRelationshipReadToJson(
  CharacterRelationshipRead instance,
) => <String, dynamic>{
  'id': instance.id,
  'story_id': instance.storyId,
  'character_a_id': instance.characterAId,
  'character_b_id': instance.characterBId,
  'relationship_type': instance.relationshipType,
  'description': instance.description,
  'relationship_state': instance.relationshipState,
  'created_at': instance.createdAt?.toIso8601String(),
};

WorldFull _$WorldFullFromJson(Map<String, dynamic> json) => WorldFull(
  id: json['id'] as String?,
  storyId: json['story_id'] as String?,
  name: json['name'] as String?,
  description: json['description'] as String?,
  worldType: json['world_type'] as String?,
  rules: json['rules'] as Map<String, dynamic>?,
  history: json['history'] as Map<String, dynamic>?,
  culture: json['culture'] as Map<String, dynamic>?,
  technology: json['technology'] as Map<String, dynamic>?,
  locations: (json['locations'] as List<dynamic>?)
      ?.map((e) => LocationRead.fromJson(e as Map<String, dynamic>))
      .toList(),
  lore: (json['lore'] as List<dynamic>?)
      ?.map((e) => LoreRead.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$WorldFullToJson(WorldFull instance) => <String, dynamic>{
  'id': instance.id,
  'story_id': instance.storyId,
  'name': instance.name,
  'description': instance.description,
  'world_type': instance.worldType,
  'rules': instance.rules,
  'history': instance.history,
  'culture': instance.culture,
  'technology': instance.technology,
  'locations': instance.locations?.map((e) => e.toJson()).toList(),
  'lore': instance.lore?.map((e) => e.toJson()).toList(),
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

LocationRead _$LocationReadFromJson(Map<String, dynamic> json) => LocationRead(
  id: json['id'] as String?,
  worldId: json['world_id'] as String?,
  name: json['name'] as String?,
  description: json['description'] as String?,
  locationType: json['location_type'] as String?,
  visualDescription: json['visual_description'] as Map<String, dynamic>?,
  continuityNotes: json['continuity_notes'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$LocationReadToJson(LocationRead instance) =>
    <String, dynamic>{
      'id': instance.id,
      'world_id': instance.worldId,
      'name': instance.name,
      'description': instance.description,
      'location_type': instance.locationType,
      'visual_description': instance.visualDescription,
      'continuity_notes': instance.continuityNotes,
      'created_at': instance.createdAt?.toIso8601String(),
    };

LoreRead _$LoreReadFromJson(Map<String, dynamic> json) => LoreRead(
  id: json['id'] as String?,
  worldId: json['world_id'] as String?,
  category: json['category'] as String?,
  title: json['title'] as String?,
  content: json['content'] as Map<String, dynamic>?,
  isCanonical: json['is_canonical'] as bool?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$LoreReadToJson(LoreRead instance) => <String, dynamic>{
  'id': instance.id,
  'world_id': instance.worldId,
  'category': instance.category,
  'title': instance.title,
  'content': instance.content,
  'is_canonical': instance.isCanonical,
  'created_at': instance.createdAt?.toIso8601String(),
};

ArcRead _$ArcReadFromJson(Map<String, dynamic> json) => ArcRead(
  id: json['id'] as String?,
  storyId: json['story_id'] as String?,
  title: json['title'] as String?,
  arcType: json['arc_type'] as String?,
  description: json['description'] as String?,
  beginning: json['beginning'] as Map<String, dynamic>?,
  middle: json['middle'] as Map<String, dynamic>?,
  ending: json['ending'] as Map<String, dynamic>?,
  status: $enumDecodeNullable(_$ApprovalStatusEnumMap, json['status']),
  sortOrder: (json['sort_order'] as num?)?.toInt(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ArcReadToJson(ArcRead instance) => <String, dynamic>{
  'id': instance.id,
  'story_id': instance.storyId,
  'title': instance.title,
  'arc_type': instance.arcType,
  'description': instance.description,
  'beginning': instance.beginning,
  'middle': instance.middle,
  'ending': instance.ending,
  'status': _$ApprovalStatusEnumMap[instance.status],
  'sort_order': instance.sortOrder,
  'created_at': instance.createdAt?.toIso8601String(),
};

ChapterFull _$ChapterFullFromJson(Map<String, dynamic> json) => ChapterFull(
  id: json['id'] as String?,
  storyId: json['story_id'] as String?,
  arcId: json['arc_id'] as String?,
  title: json['title'] as String?,
  chapterNumber: (json['chapter_number'] as num?)?.toInt(),
  synopsis: json['synopsis'] as String?,
  openingHook: json['opening_hook'] as String?,
  closingHook: json['closing_hook'] as String?,
  status: $enumDecodeNullable(_$ChapterStatusEnumMap, json['status']),
  approvalStatus: $enumDecodeNullable(
    _$ApprovalStatusEnumMap,
    json['approval_status'],
  ),
  scenes: (json['scenes'] as List<dynamic>?)
      ?.map((e) => SceneRead.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ChapterFullToJson(ChapterFull instance) =>
    <String, dynamic>{
      'id': instance.id,
      'story_id': instance.storyId,
      'arc_id': instance.arcId,
      'title': instance.title,
      'chapter_number': instance.chapterNumber,
      'synopsis': instance.synopsis,
      'opening_hook': instance.openingHook,
      'closing_hook': instance.closingHook,
      'status': _$ChapterStatusEnumMap[instance.status],
      'approval_status': _$ApprovalStatusEnumMap[instance.approvalStatus],
      'scenes': instance.scenes?.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$ChapterStatusEnumMap = {
  ChapterStatus.draft: 'draft',
  ChapterStatus.inProgress: 'in_progress',
  ChapterStatus.completed: 'completed',
  ChapterStatus.approved: 'approved',
};

SceneRead _$SceneReadFromJson(Map<String, dynamic> json) => SceneRead(
  id: json['id'] as String?,
  chapterId: json['chapter_id'] as String?,
  title: json['title'] as String?,
  sceneNumber: (json['scene_number'] as num?)?.toInt(),
  synopsis: json['synopsis'] as String?,
  locationId: json['location_id'] as String?,
  status: $enumDecodeNullable(_$SceneStatusEnumMap, json['status']),
  approvalStatus: $enumDecodeNullable(
    _$ApprovalStatusEnumMap,
    json['approval_status'],
  ),
  content: json['content'] as Map<String, dynamic>?,
  emotionalTone: json['emotional_tone'] as String?,
  continuityNotes: json['continuity_notes'] as String?,
  page: json['page'] == null
      ? null
      : ComicPageFull.fromJson(json['page'] as Map<String, dynamic>),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$SceneReadToJson(SceneRead instance) => <String, dynamic>{
  'id': instance.id,
  'chapter_id': instance.chapterId,
  'title': instance.title,
  'scene_number': instance.sceneNumber,
  'synopsis': instance.synopsis,
  'location_id': instance.locationId,
  'status': _$SceneStatusEnumMap[instance.status],
  'approval_status': _$ApprovalStatusEnumMap[instance.approvalStatus],
  'content': instance.content,
  'emotional_tone': instance.emotionalTone,
  'continuity_notes': instance.continuityNotes,
  'page': instance.page?.toJson(),
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

const _$SceneStatusEnumMap = {
  SceneStatus.draft: 'draft',
  SceneStatus.ready: 'ready',
  SceneStatus.approved: 'approved',
  SceneStatus.inProduction: 'in_production',
  SceneStatus.completed: 'completed',
};

ComicPageFull _$ComicPageFullFromJson(Map<String, dynamic> json) =>
    ComicPageFull(
      id: json['id'] as String?,
      sceneId: json['scene_id'] as String?,
      chapterId: json['chapter_id'] as String?,
      pageNumber: (json['page_number'] as num?)?.toInt(),
      pageLayout: json['page_layout'] as Map<String, dynamic>?,
      generationPrompt: json['generation_prompt'] as String?,
      renderedAssetId: json['rendered_asset_id'] as String?,
      renderedAssetUrl: json['rendered_asset_url'] as String?,
      status: json['status'] as String?,
      revisionNumber: (json['revision_number'] as num?)?.toInt(),
      panels: (json['panels'] as List<dynamic>?)
          ?.map((e) => ComicPanelRead.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ComicPageFullToJson(ComicPageFull instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scene_id': instance.sceneId,
      'chapter_id': instance.chapterId,
      'page_number': instance.pageNumber,
      'page_layout': instance.pageLayout,
      'generation_prompt': instance.generationPrompt,
      'rendered_asset_id': instance.renderedAssetId,
      'rendered_asset_url': instance.renderedAssetUrl,
      'status': instance.status,
      'revision_number': instance.revisionNumber,
      'panels': instance.panels?.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

ComicPanelRead _$ComicPanelReadFromJson(Map<String, dynamic> json) =>
    ComicPanelRead(
      id: json['id'] as String?,
      pageId: json['page_id'] as String?,
      panelNumber: (json['panel_number'] as num?)?.toInt(),
      description: json['description'] as String?,
      cameraAngle: json['camera_angle'] as String?,
      cameraDistance: json['camera_distance'] as String?,
      charactersPresent: (json['characters_present'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      actions: (json['actions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      expressions: json['expressions'] as Map<String, dynamic>?,
      layout: json['layout'] as Map<String, dynamic>?,
      continuityNotes: json['continuity_notes'] as String?,
      status: $enumDecodeNullable(_$PanelStatusEnumMap, json['status']),
      approvalStatus: $enumDecodeNullable(
        _$ApprovalStatusEnumMap,
        json['approval_status'],
      ),
      dialogue: (json['dialogue'] as List<dynamic>?)
          ?.map((e) => PanelDialogueRead.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ComicPanelReadToJson(ComicPanelRead instance) =>
    <String, dynamic>{
      'id': instance.id,
      'page_id': instance.pageId,
      'panel_number': instance.panelNumber,
      'description': instance.description,
      'camera_angle': instance.cameraAngle,
      'camera_distance': instance.cameraDistance,
      'characters_present': instance.charactersPresent,
      'actions': instance.actions,
      'expressions': instance.expressions,
      'layout': instance.layout,
      'continuity_notes': instance.continuityNotes,
      'status': _$PanelStatusEnumMap[instance.status],
      'approval_status': _$ApprovalStatusEnumMap[instance.approvalStatus],
      'dialogue': instance.dialogue?.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

const _$PanelStatusEnumMap = {
  PanelStatus.planned: 'planned',
  PanelStatus.ready: 'ready',
  PanelStatus.generating: 'generating',
  PanelStatus.generated: 'generated',
  PanelStatus.approved: 'approved',
  PanelStatus.failed: 'failed',
};

PanelDialogueRead _$PanelDialogueReadFromJson(Map<String, dynamic> json) =>
    PanelDialogueRead(
      id: json['id'] as String?,
      panelId: json['panel_id'] as String?,
      characterId: json['character_id'] as String?,
      dialogueType: json['dialogue_type'] as String?,
      text: json['text'] as String?,
      sequenceNumber: (json['sequence_number'] as num?)?.toInt(),
      bubbleStyle: json['bubble_style'] as String?,
      position: json['position'] as Map<String, dynamic>?,
      style: json['style'] as Map<String, dynamic>?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$PanelDialogueReadToJson(PanelDialogueRead instance) =>
    <String, dynamic>{
      'id': instance.id,
      'panel_id': instance.panelId,
      'character_id': instance.characterId,
      'dialogue_type': instance.dialogueType,
      'text': instance.text,
      'sequence_number': instance.sequenceNumber,
      'bubble_style': instance.bubbleStyle,
      'position': instance.position,
      'style': instance.style,
      'created_at': instance.createdAt?.toIso8601String(),
    };

DecisionRead _$DecisionReadFromJson(Map<String, dynamic> json) => DecisionRead(
  id: json['id'] as String?,
  storyId: json['story_id'] as String?,
  decisionType: json['decision_type'] as String?,
  decisionKey: json['decision_key'] as String?,
  value: json['value'] as Map<String, dynamic>?,
  status: $enumDecodeNullable(_$DecisionStatusEnumMap, json['status']),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$DecisionReadToJson(DecisionRead instance) =>
    <String, dynamic>{
      'id': instance.id,
      'story_id': instance.storyId,
      'decision_type': instance.decisionType,
      'decision_key': instance.decisionKey,
      'value': instance.value,
      'status': _$DecisionStatusEnumMap[instance.status],
      'created_at': instance.createdAt?.toIso8601String(),
    };

const _$DecisionStatusEnumMap = {
  DecisionStatus.proposed: 'proposed',
  DecisionStatus.approved: 'approved',
  DecisionStatus.rejected: 'rejected',
  DecisionStatus.superseded: 'superseded',
};
