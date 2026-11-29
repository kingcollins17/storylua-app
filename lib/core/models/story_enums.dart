import 'package:json_annotation/json_annotation.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum ApprovalStatus {
  pending,
  approved,
  rejected,
  revisionRequested,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum ChapterStatus {
  draft,
  inProgress,
  completed,
  approved,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum CharacterRole {
  protagonist,
  antagonist,
  supporting,
  background,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum CharacterStatus {
  draft,
  approved,
  archived,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum ConversationRole {
  user,
  assistant,
  system,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum CreationMode {
  guided,
  advanced,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum CreationStage {
  discovery,
  concept,
  characters,
  worldbuilding,
  outline,
  chapters,
  storyboard,
  artwork,
  editing,
  export,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum DecisionStatus {
  proposed,
  approved,
  rejected,
  superseded,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum MessageType {
  text,
  question,
  suggestion,
  structuredOutput,
  action,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum PanelStatus {
  planned,
  ready,
  generating,
  generated,
  approved,
  failed,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum SceneStatus {
  draft,
  ready,
  approved,
  inProduction,
  completed,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum StoryStatus {
  draft,
  active,
  paused,
  completed,
  archived,
}

@JsonEnum(fieldRename: FieldRename.snake)
enum Visibility {
  private,
  unlisted,
  public,
}

