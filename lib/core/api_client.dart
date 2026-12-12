import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:storylua/core/dio.dart';

import 'models/models.dart';

part 'api_client.g.dart';

/// Retrofit REST API client for StoryLua backend endpoints.
@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String? baseUrl}) = _ApiClient;

  /// Registers a new user account (with or without email/password) and returns a JWT.
  @POST('/auth/register')
  Future<BaseResponse<TokenResponse>> register(
    @Body() RegisterRequest request,
  );

  /// Authenticates with email/user ID (as username) and password to receive a JWT.
  @POST('/auth/login')
  @FormUrlEncoded()
  Future<TokenResponse> login({
    @Field('username') required String username,
    @Field('password') String password = '',
    @Field('grant_type') String? grantType,
    @Field('scope') String scope = '',
    @Field('client_id') String? clientId,
    @Field('client_secret') String? clientSecret,
  });

  /// Returns the authenticated user's profile.
  @GET('/users/me')
  Future<BaseResponse<User>> getCurrentUser();

  /// Creates a new story.
  @POST('/stories')
  Future<BaseResponse<StoryFull>> createStory(
    @Body() StoryCreate request,
  );

  /// Lists stories owned by the current user.
  @GET('/stories')
  Future<BaseResponse<PaginatedData<StoryBrief>>> listStories({
    @Query('page') int page=1,
    @Query('per_page') int perPage=20,
  });

  /// Fetches a full story by ID.
  @GET('/stories/{story_id}')
  Future<BaseResponse<StoryFull>> getStory(
    @Path('story_id') String storyId,
  );

  /// Partially updates a story.
  @PATCH('/stories/{story_id}')
  Future<BaseResponse<StoryFull>> updateStory(
    @Path('story_id') String storyId,
    @Body() StoryUpdate request,
  );

  /// Deletes a story by ID.
  @DELETE('/stories/{story_id}')
  Future<BaseResponse<dynamic>> deleteStory(
    @Path('story_id') String storyId,
  );

  /// Sends a chat message to the story AI agent.
  @POST('/stories/{story_id}/chat')
  Future<BaseResponse<StoryChatResponse>> chatWithStoryAi(
    @Path('story_id') String storyId,
    @Body() StoryChatRequest request,
  );

  /// Lists paginated conversation messages for a story.
  @GET('/stories/{story_id}/messages')
  Future<BaseResponse<PaginatedData<ConversationMessageRead>>>
      listStoryMessages(
    @Path('story_id') String storyId, {
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  });

  /// Generates a character reference image for a story character.
  @POST('/stories/{story_id}/characters/{character_id}/reference')
  Future<BaseResponse<CharacterReferenceRead>> generateCharacterReference(
    @Path('story_id') String storyId,
    @Path('character_id') String characterId,
    @Body() CharacterReferenceGenerateRequest request,
  );

  /// Deletes a character and all its references and assets.
  @DELETE('/stories/{story_id}/characters/{character_id}')
  Future<BaseResponse<dynamic>> deleteCharacter(
    @Path('story_id') String storyId,
    @Path('character_id') String characterId,
  );

  /// Renders a comic page for a story scene.
  @POST('/stories/{story_id}/scenes/{scene_id}/page/render')
  Future<BaseResponse<ComicPageFull>> renderComicPage(
    @Path('story_id') String storyId,
    @Path('scene_id') String sceneId,
    @Body() ComicPageRenderRequest request,
  );

  /// Deletes a scene and all its comic page, panels, storyboards, and assets.
  @DELETE('/stories/{story_id}/scenes/{scene_id}')
  Future<BaseResponse<dynamic>> deleteScene(
    @Path('story_id') String storyId,
    @Path('scene_id') String sceneId,
  );

  /// Fetches the current status, output payload, or error of a background AI job.
  @GET('/stories/{story_id}/jobs/{job_id}')
  Future<BaseResponse<AIJobRead>> getStoryAiJob(
    @Path('story_id') String storyId,
    @Path('job_id') String jobId,
  );
}



/// Riverpod provider for [ApiClient].
final Provider<ApiClient> apiClientProvider = Provider<ApiClient>(
  (Ref ref) => ApiClient(ref.watch(dioProvider)),
);

