// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comic_studio_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ComicStudioState {

/// The full story data including characters, world, arcs, chapters, and scenes.
 StoryFull get story;/// Ordered list of conversation messages with the story AI assistant.
 List<ConversationMessageRead> get conversations;/// Whether a `chatAI` request is currently in flight.
 bool get isSendingMessage;/// Whether a background refresh of the story and messages is in progress.
 bool get isRefreshing;/// Whether older conversation messages are currently being paginated.
 bool get isLoadingMoreMessages;/// Whether a story metadata update (`PATCH /stories/{id}`) is in progress.
 bool get isUpdatingStory;/// Whether a character reference image is currently being generated.
 bool get isGeneratingReference;/// Whether a comic page is currently being rendered.
 bool get isRenderingPage;/// Current page index for paginated conversation messages.
 int get currentMessagesPage;/// Whether additional pages of conversation messages are available.
 bool get hasMoreMessages;/// Transient error message from the last failed action, if any.
 String? get errorMessage;
/// Create a copy of ComicStudioState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComicStudioStateCopyWith<ComicStudioState> get copyWith => _$ComicStudioStateCopyWithImpl<ComicStudioState>(this as ComicStudioState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComicStudioState&&(identical(other.story, story) || other.story == story)&&const DeepCollectionEquality().equals(other.conversations, conversations)&&(identical(other.isSendingMessage, isSendingMessage) || other.isSendingMessage == isSendingMessage)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingMoreMessages, isLoadingMoreMessages) || other.isLoadingMoreMessages == isLoadingMoreMessages)&&(identical(other.isUpdatingStory, isUpdatingStory) || other.isUpdatingStory == isUpdatingStory)&&(identical(other.isGeneratingReference, isGeneratingReference) || other.isGeneratingReference == isGeneratingReference)&&(identical(other.isRenderingPage, isRenderingPage) || other.isRenderingPage == isRenderingPage)&&(identical(other.currentMessagesPage, currentMessagesPage) || other.currentMessagesPage == currentMessagesPage)&&(identical(other.hasMoreMessages, hasMoreMessages) || other.hasMoreMessages == hasMoreMessages)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,story,const DeepCollectionEquality().hash(conversations),isSendingMessage,isRefreshing,isLoadingMoreMessages,isUpdatingStory,isGeneratingReference,isRenderingPage,currentMessagesPage,hasMoreMessages,errorMessage);

@override
String toString() {
  return 'ComicStudioState(story: $story, conversations: $conversations, isSendingMessage: $isSendingMessage, isRefreshing: $isRefreshing, isLoadingMoreMessages: $isLoadingMoreMessages, isUpdatingStory: $isUpdatingStory, isGeneratingReference: $isGeneratingReference, isRenderingPage: $isRenderingPage, currentMessagesPage: $currentMessagesPage, hasMoreMessages: $hasMoreMessages, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $ComicStudioStateCopyWith<$Res>  {
  factory $ComicStudioStateCopyWith(ComicStudioState value, $Res Function(ComicStudioState) _then) = _$ComicStudioStateCopyWithImpl;
@useResult
$Res call({
 StoryFull story, List<ConversationMessageRead> conversations, bool isSendingMessage, bool isRefreshing, bool isLoadingMoreMessages, bool isUpdatingStory, bool isGeneratingReference, bool isRenderingPage, int currentMessagesPage, bool hasMoreMessages, String? errorMessage
});




}
/// @nodoc
class _$ComicStudioStateCopyWithImpl<$Res>
    implements $ComicStudioStateCopyWith<$Res> {
  _$ComicStudioStateCopyWithImpl(this._self, this._then);

  final ComicStudioState _self;
  final $Res Function(ComicStudioState) _then;

/// Create a copy of ComicStudioState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? story = null,Object? conversations = null,Object? isSendingMessage = null,Object? isRefreshing = null,Object? isLoadingMoreMessages = null,Object? isUpdatingStory = null,Object? isGeneratingReference = null,Object? isRenderingPage = null,Object? currentMessagesPage = null,Object? hasMoreMessages = null,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
story: null == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as StoryFull,conversations: null == conversations ? _self.conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationMessageRead>,isSendingMessage: null == isSendingMessage ? _self.isSendingMessage : isSendingMessage // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMoreMessages: null == isLoadingMoreMessages ? _self.isLoadingMoreMessages : isLoadingMoreMessages // ignore: cast_nullable_to_non_nullable
as bool,isUpdatingStory: null == isUpdatingStory ? _self.isUpdatingStory : isUpdatingStory // ignore: cast_nullable_to_non_nullable
as bool,isGeneratingReference: null == isGeneratingReference ? _self.isGeneratingReference : isGeneratingReference // ignore: cast_nullable_to_non_nullable
as bool,isRenderingPage: null == isRenderingPage ? _self.isRenderingPage : isRenderingPage // ignore: cast_nullable_to_non_nullable
as bool,currentMessagesPage: null == currentMessagesPage ? _self.currentMessagesPage : currentMessagesPage // ignore: cast_nullable_to_non_nullable
as int,hasMoreMessages: null == hasMoreMessages ? _self.hasMoreMessages : hasMoreMessages // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ComicStudioState].
extension ComicStudioStatePatterns on ComicStudioState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ComicStudioState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ComicStudioState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ComicStudioState value)  $default,){
final _that = this;
switch (_that) {
case _ComicStudioState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ComicStudioState value)?  $default,){
final _that = this;
switch (_that) {
case _ComicStudioState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StoryFull story,  List<ConversationMessageRead> conversations,  bool isSendingMessage,  bool isRefreshing,  bool isLoadingMoreMessages,  bool isUpdatingStory,  bool isGeneratingReference,  bool isRenderingPage,  int currentMessagesPage,  bool hasMoreMessages,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ComicStudioState() when $default != null:
return $default(_that.story,_that.conversations,_that.isSendingMessage,_that.isRefreshing,_that.isLoadingMoreMessages,_that.isUpdatingStory,_that.isGeneratingReference,_that.isRenderingPage,_that.currentMessagesPage,_that.hasMoreMessages,_that.errorMessage);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StoryFull story,  List<ConversationMessageRead> conversations,  bool isSendingMessage,  bool isRefreshing,  bool isLoadingMoreMessages,  bool isUpdatingStory,  bool isGeneratingReference,  bool isRenderingPage,  int currentMessagesPage,  bool hasMoreMessages,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _ComicStudioState():
return $default(_that.story,_that.conversations,_that.isSendingMessage,_that.isRefreshing,_that.isLoadingMoreMessages,_that.isUpdatingStory,_that.isGeneratingReference,_that.isRenderingPage,_that.currentMessagesPage,_that.hasMoreMessages,_that.errorMessage);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StoryFull story,  List<ConversationMessageRead> conversations,  bool isSendingMessage,  bool isRefreshing,  bool isLoadingMoreMessages,  bool isUpdatingStory,  bool isGeneratingReference,  bool isRenderingPage,  int currentMessagesPage,  bool hasMoreMessages,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _ComicStudioState() when $default != null:
return $default(_that.story,_that.conversations,_that.isSendingMessage,_that.isRefreshing,_that.isLoadingMoreMessages,_that.isUpdatingStory,_that.isGeneratingReference,_that.isRenderingPage,_that.currentMessagesPage,_that.hasMoreMessages,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _ComicStudioState implements ComicStudioState {
  const _ComicStudioState({required this.story, final  List<ConversationMessageRead> conversations = const <ConversationMessageRead>[], this.isSendingMessage = false, this.isRefreshing = false, this.isLoadingMoreMessages = false, this.isUpdatingStory = false, this.isGeneratingReference = false, this.isRenderingPage = false, this.currentMessagesPage = 1, this.hasMoreMessages = false, this.errorMessage}): _conversations = conversations;
  

/// The full story data including characters, world, arcs, chapters, and scenes.
@override final  StoryFull story;
/// Ordered list of conversation messages with the story AI assistant.
 final  List<ConversationMessageRead> _conversations;
/// Ordered list of conversation messages with the story AI assistant.
@override@JsonKey() List<ConversationMessageRead> get conversations {
  if (_conversations is EqualUnmodifiableListView) return _conversations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conversations);
}

/// Whether a `chatAI` request is currently in flight.
@override@JsonKey() final  bool isSendingMessage;
/// Whether a background refresh of the story and messages is in progress.
@override@JsonKey() final  bool isRefreshing;
/// Whether older conversation messages are currently being paginated.
@override@JsonKey() final  bool isLoadingMoreMessages;
/// Whether a story metadata update (`PATCH /stories/{id}`) is in progress.
@override@JsonKey() final  bool isUpdatingStory;
/// Whether a character reference image is currently being generated.
@override@JsonKey() final  bool isGeneratingReference;
/// Whether a comic page is currently being rendered.
@override@JsonKey() final  bool isRenderingPage;
/// Current page index for paginated conversation messages.
@override@JsonKey() final  int currentMessagesPage;
/// Whether additional pages of conversation messages are available.
@override@JsonKey() final  bool hasMoreMessages;
/// Transient error message from the last failed action, if any.
@override final  String? errorMessage;

/// Create a copy of ComicStudioState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComicStudioStateCopyWith<_ComicStudioState> get copyWith => __$ComicStudioStateCopyWithImpl<_ComicStudioState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ComicStudioState&&(identical(other.story, story) || other.story == story)&&const DeepCollectionEquality().equals(other._conversations, _conversations)&&(identical(other.isSendingMessage, isSendingMessage) || other.isSendingMessage == isSendingMessage)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingMoreMessages, isLoadingMoreMessages) || other.isLoadingMoreMessages == isLoadingMoreMessages)&&(identical(other.isUpdatingStory, isUpdatingStory) || other.isUpdatingStory == isUpdatingStory)&&(identical(other.isGeneratingReference, isGeneratingReference) || other.isGeneratingReference == isGeneratingReference)&&(identical(other.isRenderingPage, isRenderingPage) || other.isRenderingPage == isRenderingPage)&&(identical(other.currentMessagesPage, currentMessagesPage) || other.currentMessagesPage == currentMessagesPage)&&(identical(other.hasMoreMessages, hasMoreMessages) || other.hasMoreMessages == hasMoreMessages)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,story,const DeepCollectionEquality().hash(_conversations),isSendingMessage,isRefreshing,isLoadingMoreMessages,isUpdatingStory,isGeneratingReference,isRenderingPage,currentMessagesPage,hasMoreMessages,errorMessage);

@override
String toString() {
  return 'ComicStudioState(story: $story, conversations: $conversations, isSendingMessage: $isSendingMessage, isRefreshing: $isRefreshing, isLoadingMoreMessages: $isLoadingMoreMessages, isUpdatingStory: $isUpdatingStory, isGeneratingReference: $isGeneratingReference, isRenderingPage: $isRenderingPage, currentMessagesPage: $currentMessagesPage, hasMoreMessages: $hasMoreMessages, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$ComicStudioStateCopyWith<$Res> implements $ComicStudioStateCopyWith<$Res> {
  factory _$ComicStudioStateCopyWith(_ComicStudioState value, $Res Function(_ComicStudioState) _then) = __$ComicStudioStateCopyWithImpl;
@override @useResult
$Res call({
 StoryFull story, List<ConversationMessageRead> conversations, bool isSendingMessage, bool isRefreshing, bool isLoadingMoreMessages, bool isUpdatingStory, bool isGeneratingReference, bool isRenderingPage, int currentMessagesPage, bool hasMoreMessages, String? errorMessage
});




}
/// @nodoc
class __$ComicStudioStateCopyWithImpl<$Res>
    implements _$ComicStudioStateCopyWith<$Res> {
  __$ComicStudioStateCopyWithImpl(this._self, this._then);

  final _ComicStudioState _self;
  final $Res Function(_ComicStudioState) _then;

/// Create a copy of ComicStudioState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? story = null,Object? conversations = null,Object? isSendingMessage = null,Object? isRefreshing = null,Object? isLoadingMoreMessages = null,Object? isUpdatingStory = null,Object? isGeneratingReference = null,Object? isRenderingPage = null,Object? currentMessagesPage = null,Object? hasMoreMessages = null,Object? errorMessage = freezed,}) {
  return _then(_ComicStudioState(
story: null == story ? _self.story : story // ignore: cast_nullable_to_non_nullable
as StoryFull,conversations: null == conversations ? _self._conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationMessageRead>,isSendingMessage: null == isSendingMessage ? _self.isSendingMessage : isSendingMessage // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMoreMessages: null == isLoadingMoreMessages ? _self.isLoadingMoreMessages : isLoadingMoreMessages // ignore: cast_nullable_to_non_nullable
as bool,isUpdatingStory: null == isUpdatingStory ? _self.isUpdatingStory : isUpdatingStory // ignore: cast_nullable_to_non_nullable
as bool,isGeneratingReference: null == isGeneratingReference ? _self.isGeneratingReference : isGeneratingReference // ignore: cast_nullable_to_non_nullable
as bool,isRenderingPage: null == isRenderingPage ? _self.isRenderingPage : isRenderingPage // ignore: cast_nullable_to_non_nullable
as bool,currentMessagesPage: null == currentMessagesPage ? _self.currentMessagesPage : currentMessagesPage // ignore: cast_nullable_to_non_nullable
as int,hasMoreMessages: null == hasMoreMessages ? _self.hasMoreMessages : hasMoreMessages // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
