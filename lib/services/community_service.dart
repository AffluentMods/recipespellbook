import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'auth_service.dart';
import 'community_blocks.dart';
import '../models/recipe_pair.dart';
import '../utils/friendly_error.dart';
import '../utils/app_text.dart';

// ════════════════════════════════════════════
//  CONSTANTS
// ════════════════════════════════════════════

/// Minimum recipes a cookbook needs before it can be published to community.
/// Single source of truth — if you change this, l10n strings using
/// `communityPublishInfo` / `communityNeedMinRecipes` should be regenerated.
const int kMinPublishRecipes = 5;

// ════════════════════════════════════════════
//  MODELS
// ════════════════════════════════════════════

class CommunityPublisher {
  final String id;
  final String? name;
  final String? avatarUrl;

  const CommunityPublisher({required this.id, this.name, this.avatarUrl});

  factory CommunityPublisher.fromJson(Map<String, dynamic> json) => CommunityPublisher(
    id: json['id'] as String,
    name: json['name'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
  );

  String get displayName => name ?? AppText.current.communityAnonymousChef;
}

class CommunityListItem {
  final String id;
  final String title;
  final String? description;
  final String? imagePath;
  final int recipeCount;
  final int downloadCount;
  final int imageCount;
  final int totalImageBytes;
  final double averageRating;
  final int ratingCount;
  final String? tags;
  /// 'cookbook' (default) or 'recipe' (single-recipe upload). On the
  /// display side the latter skips cookbook framing.
  final String kind;
  final DateTime createdAt;
  final CommunityPublisher publisher;

  const CommunityListItem({
    required this.id, required this.title, this.description, this.imagePath,
    required this.recipeCount, required this.downloadCount,
    this.imageCount = 0, this.totalImageBytes = 0,
    this.averageRating = 0, this.ratingCount = 0,
    this.tags,
    this.kind = 'cookbook',
    required this.createdAt, required this.publisher,
  });

  factory CommunityListItem.fromJson(Map<String, dynamic> json) => CommunityListItem(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    imagePath: json['imagePath'] as String?,
    recipeCount: json['recipeCount'] as int? ?? 0,
    downloadCount: json['downloadCount'] as int? ?? 0,
    imageCount: json['imageCount'] as int? ?? 0,
    totalImageBytes: (json['totalImageBytes'] as num?)?.toInt() ?? 0,
    averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
    ratingCount: json['ratingCount'] as int? ?? 0,
    tags: json['tags'] as String?,
    kind: json['kind'] as String? ?? 'cookbook',
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    publisher: CommunityPublisher.fromJson(json['publisher'] as Map<String, dynamic>),
  );

  /// Split comma-separated tags into list.
  List<String> get tagList =>
      tags?.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList() ?? [];

  /// Whether this publication has any images.
  bool get hasImages => imageCount > 0;

  /// True when this is a single-recipe upload.
  bool get isSingleRecipe => kind == 'recipe';
}

class CommunityDetail {
  final String id;
  final String title;
  final String? description;
  final String? imagePath;
  final int recipeCount;
  final int downloadCount;
  final int imageCount;
  final int totalImageBytes;
  final double averageRating;
  final int ratingCount;
  final String? tags;
  /// 'cookbook' or 'recipe'. See [CommunityListItem.kind].
  final String kind;
  final DateTime createdAt;
  final CommunityPublisher publisher;
  final List<CommunityRecipe> recipes;

  /// The content version these recipes are at (goes up when the publisher
  /// updates the cookbook). Null from a server older than versions.
  final int? version;

  const CommunityDetail({
    required this.id, required this.title, this.description, this.imagePath,
    required this.recipeCount, required this.downloadCount,
    this.imageCount = 0, this.totalImageBytes = 0,
    this.averageRating = 0, this.ratingCount = 0,
    this.tags,
    this.kind = 'cookbook',
    required this.createdAt, required this.publisher, required this.recipes,
    this.version,
  });

  factory CommunityDetail.fromJson(Map<String, dynamic> json) => CommunityDetail(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    imagePath: json['imagePath'] as String?,
    recipeCount: json['recipeCount'] as int? ?? 0,
    downloadCount: json['downloadCount'] as int? ?? 0,
    imageCount: json['imageCount'] as int? ?? 0,
    totalImageBytes: (json['totalImageBytes'] as num?)?.toInt() ?? 0,
    averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
    ratingCount: json['ratingCount'] as int? ?? 0,
    tags: json['tags'] as String?,
    kind: json['kind'] as String? ?? 'cookbook',
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    publisher: CommunityPublisher.fromJson(json['publisher'] as Map<String, dynamic>),
    recipes: (json['recipes'] as List?)?.map((r) => CommunityRecipe.fromJson(r as Map<String, dynamic>)).toList() ?? [],
    version: (json['version'] as num?)?.toInt(),
  );

  List<String> get tagList =>
      tags?.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList() ?? [];

  bool get hasImages => imageCount > 0;

  /// True when this is a single-recipe upload.
  bool get isSingleRecipe => kind == 'recipe';

  /// Human-readable download size.
  String get downloadSizeLabel {
    if (totalImageBytes <= 0) return AppText.current.communityDownloadTextOnly;
    if (totalImageBytes < 1024 * 1024) {
      return '~${(totalImageBytes / 1024).toStringAsFixed(0)} KB';
    }
    return '~${(totalImageBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Where one publication's content stands, from POST /v1/community/versions.
class CommunityVersion {
  final int version;
  final String? publisherId;
  final DateTime? contentUpdatedAt;

  const CommunityVersion({required this.version, this.publisherId, this.contentUpdatedAt});

  static CommunityVersion? fromJson(Map<String, dynamic> json) {
    final version = (json['version'] as num?)?.toInt();
    if (version == null) return null;
    return CommunityVersion(
      version: version,
      publisherId: json['publisherId'] as String?,
      contentUpdatedAt: DateTime.tryParse(json['contentUpdatedAt'] as String? ?? ''),
    );
  }
}

class CommunityRecipe {
  /// Server-side recipe id. Needed for "I cooked this" + per-recipe download.
  final String? id;
  final String title;
  final String? description;
  final String? servings;
  final int? prepTimeMinutes;
  final int? cookTimeMinutes;
  final String? sourceUrl;
  final String? imagePath;
  final String? categoryId;
  final String? courseId;
  final int? rating;
  final String? notes;
  final String? nutritionJson;
  final List<CommunityIngredient> ingredients;
  final List<CommunityStep> steps;
  final List<String> tags;
  final List<CommunityRecipeLink> recipeLinks;
  final CommunityRecipePair? pair;
  /// Distinct-user "I cooked this" count. Surfaced on detail screens.
  final int cookCount;

  const CommunityRecipe({
    this.id,
    required this.title, this.description, this.servings,
    this.prepTimeMinutes, this.cookTimeMinutes, this.sourceUrl,
    this.imagePath, this.categoryId, this.courseId,
    this.rating, this.notes, this.nutritionJson,
    required this.ingredients, required this.steps, required this.tags,
    this.recipeLinks = const [],
    this.pair,
    this.cookCount = 0,
  });

  factory CommunityRecipe.fromJson(Map<String, dynamic> json) => CommunityRecipe(
    id: json['id'] as String?,
    title: json['title'] as String? ?? AppText.current.untitled,
    description: json['description'] as String?,
    servings: json['servings'] as String?,
    prepTimeMinutes: json['prepTimeMinutes'] as int?,
    cookTimeMinutes: json['cookTimeMinutes'] as int?,
    sourceUrl: json['sourceUrl'] as String?,
    imagePath: json['imagePath'] as String?,
    categoryId: json['categoryId'] as String?,
    courseId: json['courseId'] as String?,
    rating: json['rating'] as int?,
    notes: json['notes'] as String?,
    nutritionJson: json['nutritionJson'] as String?,
    ingredients: (json['ingredients'] as List?)?.map((i) => CommunityIngredient.fromJson(i as Map<String, dynamic>)).toList() ?? [],
    steps: (json['steps'] as List?)?.map((s) => CommunityStep.fromJson(s as Map<String, dynamic>)).toList() ?? [],
    tags: (json['tags'] as List?)?.map((t) => t.toString()).toList() ?? [],
    recipeLinks: (json['recipeLinks'] as List?)?.map((l) => CommunityRecipeLink.fromJson(l as Map<String, dynamic>)).toList() ?? [],
    pair: CommunityRecipePair.fromJson(json['pair']),
    cookCount: (json['cookCount'] as num?)?.toInt() ?? 0,
  );
}

/// One half of an "At home | Chef" pair in a Community cookbook publication.
/// [withIndex] is the partner recipe's index (`sortOrder`) in the publication.
class CommunityRecipePair {
  final int withIndex;
  final PairRole role;

  const CommunityRecipePair({
    required this.withIndex,
    required this.role,
  });

  /// Wire string (`'home'` or `'chef'`).
  String get asRole => role.wire;

  static CommunityRecipePair? fromJson(Object? json) {
    if (json is! Map) return null;
    final rawIndex = json['withIndex'];
    final role = PairRole.fromWire(json['as']);
    if (rawIndex is! int || rawIndex < 0 || role == null) return null;
    return CommunityRecipePair(withIndex: rawIndex, role: role);
  }

  Map<String, dynamic> toJson() => {
        'withIndex': withIndex,
        'as': role.wire,
      };

  @override
  bool operator ==(Object other) =>
      other is CommunityRecipePair &&
      other.withIndex == withIndex &&
      other.role == role;

  @override
  int get hashCode => Object.hash(withIndex, role);

  @override
  String toString() => 'CommunityRecipePair(withIndex: $withIndex, as: ${role.wire})';
}

class CommunityRecipeLink {
  final int ingredientIndex;
  final int linkedRecipeIndex;
  final double scale;

  const CommunityRecipeLink({
    required this.ingredientIndex,
    required this.linkedRecipeIndex,
    this.scale = 1.0,
  });

  factory CommunityRecipeLink.fromJson(Map<String, dynamic> json) => CommunityRecipeLink(
    ingredientIndex: json['ingredientIndex'] as int? ?? 0,
    linkedRecipeIndex: json['linkedRecipeIndex'] as int? ?? 0,
    scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
  );
}

class CommunityIngredient {
  final int sortOrder;
  final String? amount;
  final String? unit;
  final String name;
  final String? notes;

  const CommunityIngredient({required this.sortOrder, this.amount, this.unit, required this.name, this.notes});

  factory CommunityIngredient.fromJson(Map<String, dynamic> json) => CommunityIngredient(
    sortOrder: json['sortOrder'] as int? ?? 0,
    amount: json['amount'] as String?,
    unit: json['unit'] as String?,
    name: json['name'] as String? ?? '',
    notes: json['notes'] as String?,
  );
}

class CommunityStep {
  final int sortOrder;
  final String instruction;
  final int? durationMinutes;
  final String? imagePath;
  final String? notes;

  const CommunityStep({required this.sortOrder, required this.instruction, this.durationMinutes, this.imagePath, this.notes});

  factory CommunityStep.fromJson(Map<String, dynamic> json) => CommunityStep(
    sortOrder: json['sortOrder'] as int? ?? 0,
    instruction: json['instruction'] as String? ?? '',
    durationMinutes: json['durationMinutes'] as int?,
    imagePath: json['imagePath'] as String?,
    notes: json['notes'] as String?,
  );
}

class CommunityFeedResult {
  final List<CommunityListItem> publications;
  final int page;
  final int total;
  final int totalPages;

  const CommunityFeedResult({
    required this.publications, required this.page,
    required this.total, required this.totalPages,
  });
}

/// A single recipe from the community recipe feed.
class CommunityRecipeFeedItem {
  final String? id;
  final String title;
  final String? description;
  final String? imagePath;
  final String? servings;
  final int? prepTimeMinutes;
  final int? cookTimeMinutes;
  final String? courseId;
  final int downloadCount;
  /// Distinct-user "I cooked this" count from the feed payload.
  final int cookCount;
  /// Publication date — drives the "New this week" badge (≤7 days old).
  final DateTime? createdAt;
  final List<String> tags;
  final List<CommunityIngredient> ingredients;
  final List<CommunityStep> steps;
  final CommunityRecipeCookbookInfo cookbook;

  const CommunityRecipeFeedItem({
    this.id, required this.title, this.description, this.imagePath,
    this.servings, this.prepTimeMinutes, this.cookTimeMinutes,
    this.courseId, this.downloadCount = 0, this.cookCount = 0,
    this.createdAt,
    this.tags = const [],
    this.ingredients = const [], this.steps = const [],
    required this.cookbook,
  });

  /// True when this publication is at most 7 days old.
  bool get isNewThisWeek =>
      createdAt != null &&
      DateTime.now().difference(createdAt!) <= const Duration(days: 7);

  factory CommunityRecipeFeedItem.fromJson(Map<String, dynamic> json) {
    final cb = json['cookbook'] as Map<String, dynamic>? ?? {};
    final pub = cb['publisher'] as Map<String, dynamic>? ?? {};
    return CommunityRecipeFeedItem(
      id: json['id'] as String?,
      title: json['title'] as String? ?? AppText.current.untitled,
      description: json['description'] as String?,
      imagePath: json['imagePath'] as String?,
      servings: json['servings']?.toString(),
      prepTimeMinutes: json['prepTimeMinutes'] as int?,
      cookTimeMinutes: json['cookTimeMinutes'] as int?,
      downloadCount: json['downloadCount'] as int? ?? 0,
      cookCount: (json['cookCount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      courseId: json['courseId'] as String?,
      tags: (json['tags'] as List?)?.map((t) => t.toString()).toList() ?? [],
      ingredients: (json['ingredients'] as List?)
          ?.map((i) => CommunityIngredient.fromJson(i as Map<String, dynamic>))
          .toList() ?? [],
      steps: (json['steps'] as List?)
          ?.map((s) => CommunityStep.fromJson(s as Map<String, dynamic>))
          .toList() ?? [],
      cookbook: CommunityRecipeCookbookInfo(
        id: cb['id'] as String? ?? '',
        title: cb['title'] as String? ?? '',
        publisherId: pub['id'] as String?,
        publisherName: pub['name'] as String? ?? AppText.current.communityAnonymousChef,
        publisherAvatarUrl: pub['avatarUrl'] as String?,
        kind: cb['kind'] as String? ?? 'cookbook',
      ),
    );
  }
}

class CommunityRecipeCookbookInfo {
  final String id;
  final String title;
  final String? publisherId;
  final String publisherName;
  final String? publisherAvatarUrl;
  /// Source publication kind — 'cookbook' or 'recipe'. When 'recipe',
  /// cookbook framing (View cookbook, cookbook title row) is hidden.
  final String kind;

  const CommunityRecipeCookbookInfo({
    required this.id, required this.title,
    this.publisherId,
    required this.publisherName, this.publisherAvatarUrl,
    this.kind = 'cookbook',
  });

  bool get isSingleRecipe => kind == 'recipe';
}

class CommunityRecipeFeedResult {
  final List<CommunityRecipeFeedItem> recipes;
  final int page;
  final int total;
  final int totalPages;

  const CommunityRecipeFeedResult({
    required this.recipes, required this.page,
    required this.total, required this.totalPages,
  });
}

class MyPublication {
  final String id;
  final String title;
  final String? description;
  final String? imagePath;
  final int recipeCount;
  final int downloadCount;
  final int imageCount;
  final double averageRating;
  final int ratingCount;
  final String? tags;
  final String kind;
  final String status; // published | pending_review | removed
  final bool isRemoved;
  final DateTime createdAt;

  /// When the server last changed it, if the server says (older API
  /// versions only send [createdAt]).
  final DateTime? updatedAt;

  const MyPublication({
    required this.id, required this.title, this.description, this.imagePath,
    required this.recipeCount, required this.downloadCount,
    this.imageCount = 0, this.averageRating = 0, this.ratingCount = 0,
    this.tags, this.kind = 'cookbook', this.status = 'published',
    required this.isRemoved, required this.createdAt, this.updatedAt,
  });

  factory MyPublication.fromJson(Map<String, dynamic> json) => MyPublication(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    imagePath: json['imagePath'] as String?,
    recipeCount: json['recipeCount'] as int? ?? 0,
    downloadCount: json['downloadCount'] as int? ?? 0,
    imageCount: json['imageCount'] as int? ?? 0,
    averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
    ratingCount: json['ratingCount'] as int? ?? 0,
    tags: json['tags'] as String?,
    kind: json['kind'] as String? ?? 'cookbook',
    status: json['status'] as String? ?? 'published',
    isRemoved: json['isRemoved'] as bool? ?? false,
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
  );

  bool get isSingleRecipe => kind == 'recipe';
}

/// Server-side state of a "I cooked this" reaction on a community recipe.
class CookedState {
  final bool cooked;
  final int cookCount;
  const CookedState({required this.cooked, required this.cookCount});
}

/// Creator I follow, plus a preview of their latest publication.
class FollowedCreator {
  final String id;
  final String name;
  final String? avatarUrl;
  final DateTime followedAt;
  final FollowedCreatorPub? latestPublication;

  const FollowedCreator({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.followedAt,
    this.latestPublication,
  });

  factory FollowedCreator.fromJson(Map<String, dynamic> json) => FollowedCreator(
    id: json['id'] as String,
    name: (json['name'] as String?) ?? AppText.current.communityAnonymousChef,
    avatarUrl: json['avatarUrl'] as String?,
    followedAt: DateTime.tryParse(json['followedAt'] as String? ?? '') ?? DateTime.now(),
    latestPublication: json['latestPublication'] is Map<String, dynamic>
        ? FollowedCreatorPub.fromJson(json['latestPublication'] as Map<String, dynamic>)
        : null,
  );
}

/// Lightweight publication preview returned by /me/follows.
class FollowedCreatorPub {
  final String id;
  final String title;
  final String? imagePath;
  final String kind;
  final DateTime createdAt;

  const FollowedCreatorPub({
    required this.id,
    required this.title,
    this.imagePath,
    this.kind = 'cookbook',
    required this.createdAt,
  });

  factory FollowedCreatorPub.fromJson(Map<String, dynamic> json) => FollowedCreatorPub(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    imagePath: json['imagePath'] as String?,
    kind: json['kind'] as String? ?? 'cookbook',
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );

  bool get isSingleRecipe => kind == 'recipe';
}

/// Community tag from the server (legacy curated tags endpoint).
class CommunityTag {
  final String id;
  final String name;
  final String emoji;

  const CommunityTag({required this.id, required this.name, required this.emoji});

  factory CommunityTag.fromJson(Map<String, dynamic> json) => CommunityTag(
    id: json['id'] as String,
    name: json['name'] as String,
    emoji: json['emoji'] as String,
  );
}

/// Dynamic community tag from the trending/search endpoints.
class CommunityTagItem {
  final String tagName;
  final String displayName;
  final String? emoji;
  final bool isCurated;
  final int useCount;

  const CommunityTagItem({
    required this.tagName,
    required this.displayName,
    this.emoji,
    this.isCurated = false,
    this.useCount = 0,
  });

  factory CommunityTagItem.fromJson(Map<String, dynamic> json) => CommunityTagItem(
    tagName: json['tagName'] as String,
    displayName: json['displayName'] as String? ?? json['tagName'] as String,
    emoji: json['emoji'] as String?,
    isCurated: json['isCurated'] as bool? ?? false,
    useCount: json['useCount'] as int? ?? 0,
  );

  String get displayEmoji => emoji ?? '#';
}

/// Upload status returned from the backend.
class UploadStatus {
  final bool canUpload;
  final bool activeUpload;
  /// Another publish holds the account's upload lock right now (a stale
  /// lock is not reported). Older servers only send [activeUpload].
  final bool locked;
  final DateTime? lockExpiresAt;
  final int bytesToday;
  final int dailyLimitBytes;
  final int maxCookbookBytes;

  const UploadStatus({
    required this.canUpload, required this.activeUpload,
    this.locked = false, this.lockExpiresAt,
    required this.bytesToday, required this.dailyLimitBytes,
    required this.maxCookbookBytes,
  });

  factory UploadStatus.fromJson(Map<String, dynamic> json) => UploadStatus(
    canUpload: json['canUpload'] as bool? ?? true,
    activeUpload: json['activeUpload'] as bool? ?? false,
    locked: json['locked'] as bool? ?? json['activeUpload'] as bool? ?? false,
    lockExpiresAt: DateTime.tryParse(json['lockExpiresAt'] as String? ?? ''),
    bytesToday: (json['bytesToday'] as num?)?.toInt() ?? 0,
    dailyLimitBytes: (json['dailyLimitBytes'] as num?)?.toInt() ?? 2147483647,
    maxCookbookBytes: (json['maxCookbookBytes'] as num?)?.toInt() ?? 524288000,
  );
}

// ════════════════════════════════════════════
//  CREATOR PROFILE
// ════════════════════════════════════════════

class CreatorProfile {
  final String id;
  final String name;
  final String? avatarUrl;
  final DateTime memberSince;
  final int totalRecipes;
  final int totalDownloads;
  final int totalCookbooks;
  final double averageRating;
  final int followerCount;
  final int followingCount;
  final bool isFollowing;
  final List<CommunityListItem> publications;

  const CreatorProfile({
    required this.id, required this.name, this.avatarUrl,
    required this.memberSince, required this.totalRecipes,
    required this.totalDownloads, required this.totalCookbooks,
    required this.averageRating,
    this.followerCount = 0, this.followingCount = 0, this.isFollowing = false,
    required this.publications,
  });

  factory CreatorProfile.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    final stats = json['stats'] as Map<String, dynamic>;
    final pubs = (json['publications'] as List?)
        ?.map((p) => CommunityListItem.fromJson({
          ...p as Map<String, dynamic>,
          'publisher': user,
        }))
        .toList() ?? [];

    return CreatorProfile(
      id: user['id'] as String,
      name: user['name'] as String? ?? AppText.current.communityAnonymousChef,
      avatarUrl: user['avatarUrl'] as String?,
      memberSince: DateTime.parse(user['memberSince'] as String),
      totalRecipes: stats['totalRecipes'] as int? ?? 0,
      totalDownloads: stats['totalDownloads'] as int? ?? 0,
      totalCookbooks: stats['totalCookbooks'] as int? ?? 0,
      averageRating: (stats['averageRating'] as num?)?.toDouble() ?? 0,
      followerCount: stats['followerCount'] as int? ?? 0,
      followingCount: stats['followingCount'] as int? ?? 0,
      isFollowing: json['isFollowing'] as bool? ?? false,
      publications: pubs,
    );
  }
}

// ════════════════════════════════════════════
//  PUBLISH PROGRESS TRACKING
// ════════════════════════════════════════════

class PublishProgress {
  final String status; // 'preparing' | 'uploading' | 'publishing' | 'done' | 'error'
  final int uploadedImages;
  final int totalImages;
  final int skippedImages;
  final String? errorMessage;
  final String? publicationId;

  /// Seconds left of a photo rate limit wait; 0 while uploading.
  final int waitSeconds;

  /// Recipes whose photos moderation turned down (left out of the publication).
  final List<String> rejectedRecipes;

  /// With status 'error': recipes whose photos did not upload, so nothing
  /// was published. The publish screen offers to retry just those photos.
  final List<String> failedRecipes;

  /// Recipes whose photos are in a format this device cannot read (HEIC or
  /// AVIF without a decoder): left out of the publication.
  final List<String> unsupportedRecipes;

  /// With status 'done': photos the server did not keep (it only keeps the
  /// publisher's own Community uploads), and the recipes they belong to.
  /// They are sent again with the next update.
  final int droppedPhotos;
  final List<String> droppedRecipes;

  /// With status 'done': it is held until someone looked at it.
  final bool underReview;

  const PublishProgress({
    required this.status,
    this.uploadedImages = 0,
    this.totalImages = 0,
    this.skippedImages = 0,
    this.errorMessage,
    this.publicationId,
    this.waitSeconds = 0,
    this.rejectedRecipes = const [],
    this.failedRecipes = const [],
    this.unsupportedRecipes = const [],
    this.droppedPhotos = 0,
    this.droppedRecipes = const [],
    this.underReview = false,
  });

  PublishProgress copyWith({
    String? status,
    int? uploadedImages,
    int? totalImages,
    int? skippedImages,
    String? errorMessage,
    String? publicationId,
    int? waitSeconds,
    List<String>? rejectedRecipes,
    List<String>? failedRecipes,
    List<String>? unsupportedRecipes,
    int? droppedPhotos,
    List<String>? droppedRecipes,
  }) => PublishProgress(
    status: status ?? this.status,
    uploadedImages: uploadedImages ?? this.uploadedImages,
    totalImages: totalImages ?? this.totalImages,
    skippedImages: skippedImages ?? this.skippedImages,
    errorMessage: errorMessage ?? this.errorMessage,
    publicationId: publicationId ?? this.publicationId,
    waitSeconds: waitSeconds ?? this.waitSeconds,
    rejectedRecipes: rejectedRecipes ?? this.rejectedRecipes,
    failedRecipes: failedRecipes ?? this.failedRecipes,
    unsupportedRecipes: unsupportedRecipes ?? this.unsupportedRecipes,
    droppedPhotos: droppedPhotos ?? this.droppedPhotos,
    droppedRecipes: droppedRecipes ?? this.droppedRecipes,
    underReview: underReview,
  );
}

/// How a POST /v1/community went. [replayed]: the server answered a publish
/// key an earlier try already used with the publication that try made
/// (200), so it carries what that try sent. [droppedImagePaths]: photo paths
/// the server left out of the publication (it only keeps the publisher's
/// own Community uploads).
typedef CommunityPublishResult = ({
  bool success,
  String? error,
  String? publicationId,
  String? status,
  Duration? retryAfter,
  bool replayed,
  List<String> droppedImagePaths,
});

/// Global publish progress notifier — listened to by publish screen and my publications.
final publishProgressNotifier = ValueNotifier<PublishProgress?>(null);

// ════════════════════════════════════════════
//  SERVICE
// ════════════════════════════════════════════

class CommunityService {
  CommunityService._();
  static final instance = CommunityService._();

  final _auth = AuthService.instance;

  /// People you blocked are left out of everything below, also when the
  /// server does not know about the block.
  final _blocks = CommunityBlocks.instance;
  static const _deviceIdKey = 'community_device_id';

  String? _deviceId;

  /// Get or create a persistent device ID for download tracking.
  Future<String> getDeviceId() async {
    if (_deviceId != null) return _deviceId!;
    final prefs = await SharedPreferences.getInstance();
    _deviceId = prefs.getString(_deviceIdKey);
    if (_deviceId == null) {
      _deviceId = const Uuid().v4();
      await prefs.setString(_deviceIdKey, _deviceId!);
    }
    return _deviceId!;
  }

  /// Build public image URL for community images.
  /// [pubId] — publication ID, [serverPath] — server path like "userId/hash.jpg".
  static String communityImageUrl(String pubId, String serverPath) {
    final base = AuthService.instance.apiBaseUrl;
    final cleanPubId = Uri.encodeComponent(pubId);
    final segments = serverPath
        .split('/')
        .where((s) => s.isNotEmpty && s != '.' && s != '..')
        .map(Uri.encodeComponent)
        .join('/');
    return '$base/v1/web/images/community/$cleanPubId/$segments';
  }

  // ────────────────────────────────────
  //  Tags
  // ────────────────────────────────────

  List<CommunityTag>? _cachedTags;

  /// Fetch available community tags (legacy curated list).
  Future<List<CommunityTag>> getTags() async {
    if (_cachedTags != null) return _cachedTags!;
    try {
      final r = await _auth.get('/v1/community/tags');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        _cachedTags = (data['tags'] as List)
            .map((t) => CommunityTag.fromJson(t as Map<String, dynamic>))
            .toList();
        return _cachedTags!;
      }
    } catch (e) {
      debugPrint('[Community] getTags: $e');
    }
    return [];
  }

  /// Fetch trending community tags (dynamic, from CommunityTag table).
  Future<List<CommunityTagItem>> getTrendingTags({int limit = 8, String context = 'all'}) async {
    try {
      final r = await _auth.get('/v1/community/tags/trending?limit=$limit&context=${Uri.encodeQueryComponent(context)}');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['tags'] as List)
            .map((t) => CommunityTagItem.fromJson(t as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('[Community] getTrendingTags: $e');
    }
    return [];
  }

  /// Search community tags by name.
  Future<List<CommunityTagItem>> searchTags(String query, {int limit = 10}) async {
    try {
      final r = await _auth.get('/v1/community/tags/search?q=${Uri.encodeComponent(query)}&limit=$limit');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['tags'] as List)
            .map((t) => CommunityTagItem.fromJson(t as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('[Community] searchTags: $e');
    }
    return [];
  }

  // ────────────────────────────────────
  //  Browse
  // ────────────────────────────────────

  /// Fetch the community feed.
  /// [sort]: 'recent', 'popular', 'downloads', 'top_rated'
  Future<CommunityFeedResult?> browse({
    String sort = 'recent',
    int page = 1,
    int limit = 20,
    String? query,
    List<String>? tags,
    bool? hasImages,
    double? minRating,
  }) async {
    try {
      final params = <String, String>{
        'sort': sort,
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (query != null && query.isNotEmpty) params['q'] = query;
      if (tags != null && tags.isNotEmpty) params['tags'] = tags.join(',');
      if (hasImages == true) params['hasImages'] = '1';
      if (minRating != null && minRating > 0) params['minRating'] = minRating.toString();

      final queryString = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
      final r = await _auth.get('/v1/community?$queryString');

      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        await _blocks.ensureLoaded();
        return CommunityFeedResult(
          publications: (data['publications'] as List)
              .map((p) => CommunityListItem.fromJson(p as Map<String, dynamic>))
              .where((p) => !_blocks.isBlocked(p.publisher.id))
              .toList(),
          page: data['page'] as int? ?? 1,
          total: data['total'] as int? ?? 0,
          totalPages: data['totalPages'] as int? ?? 1,
        );
      }
    } catch (e) {
      debugPrint('[Community] browse: $e');
    }
    return null;
  }

  /// Fetch individual recipes from across all community cookbooks.
  /// [sort]: 'recent', 'popular', 'random'
  Future<CommunityRecipeFeedResult?> browseRecipes({
    String sort = 'recent',
    int page = 1,
    int limit = 20,
    String? query,
    List<String>? tags,
    bool? hasImages,
  }) async {
    try {
      final params = <String, String>{
        'sort': sort,
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (query != null && query.isNotEmpty) params['q'] = query;
      if (tags != null && tags.isNotEmpty) params['tags'] = tags.join(',');
      if (hasImages == true) params['hasImages'] = '1';

      final queryString = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
      final r = await _auth.get('/v1/community/recipes?$queryString');

      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        await _blocks.ensureLoaded();
        return CommunityRecipeFeedResult(
          recipes: (data['recipes'] as List)
              .map((p) => CommunityRecipeFeedItem.fromJson(p as Map<String, dynamic>))
              .where((r) => !_blocks.isBlocked(r.cookbook.publisherId))
              .toList(),
          page: data['page'] as int? ?? 1,
          total: data['total'] as int? ?? 0,
          totalPages: data['totalPages'] as int? ?? 1,
        );
      }
    } catch (e) {
      debugPrint('[Community] browseRecipes: $e');
    }
    return null;
  }

  /// Fetch full details of a publication.
  Future<CommunityDetail?> getPublication(String id) async => (await fetchPublication(id)).detail;

  /// Full details of a publication, telling "it is not there" ([notFound]:
  /// unpublished, removed or under review) apart from "it did not load"
  /// (offline, server error), where both leave [detail] null.
  Future<({CommunityDetail? detail, bool notFound})> fetchPublication(String id) async {
    try {
      final r = await _auth.get('/v1/community/${Uri.encodeComponent(id)}');
      if (r.statusCode == 200) {
        return (detail: CommunityDetail.fromJson(jsonDecode(r.body)), notFound: false);
      }
      return (detail: null, notFound: r.statusCode == 404 || r.statusCode == 410);
    } catch (e) {
      debugPrint('[Community] getPublication: $e');
    }
    return (detail: null, notFound: false);
  }

  // ────────────────────────────────────
  //  Creator Profile
  // ────────────────────────────────────

  /// Fetch a creator's public profile with their publications.
  Future<CreatorProfile?> getCreatorProfile(String userId) async {
    try {
      final r = await _auth.get('/v1/community/creator/${Uri.encodeComponent(userId)}');
      if (r.statusCode == 200) {
        return CreatorProfile.fromJson(jsonDecode(r.body));
      }
    } catch (e) {
      debugPrint('[Community] getCreatorProfile: $e');
    }
    return null;
  }

  // ────────────────────────────────────
  //  Follow / Unfollow
  // ────────────────────────────────────

  /// Follow a creator. Returns the new follow state and follower count, or
  /// null when it did not go through (offline, signed out, server error).
  Future<({bool following, int followerCount})?> followCreator(String userId) async {
    try {
      final r = await _auth.post('/v1/community/creator/${Uri.encodeComponent(userId)}/follow', {});
      if (r.statusCode == 200) return _followState(jsonDecode(r.body));
    } catch (e) {
      debugPrint('[Community] follow: $e');
    }
    return null;
  }

  /// Unfollow a creator. Returns the new follow state and follower count,
  /// or null when it did not go through, so a failure never looks like a
  /// successful unfollow.
  Future<({bool following, int followerCount})?> unfollowCreator(String userId) async {
    try {
      final r = await _auth.delete('/v1/community/creator/${Uri.encodeComponent(userId)}/follow');
      if (r.statusCode == 200) return _followState(jsonDecode(r.body));
    } catch (e) {
      debugPrint('[Community] unfollow: $e');
    }
    return null;
  }

  static ({bool following, int followerCount})? _followState(Object? data) {
    if (data is! Map) return null;
    final following = data['following'];
    final count = data['followerCount'];
    if (following is! bool || count is! num) return null;
    return (following: following, followerCount: count.toInt());
  }

  // ────────────────────────────────────
  //  Download
  // ────────────────────────────────────

  /// Download a published cookbook. Tracks unique download by device.
  /// Returns the full recipe data for local import.
  Future<CommunityDetail?> download(String publicationId) async {
    try {
      final deviceId = await getDeviceId();
      final r = await _auth.post('/v1/community/${Uri.encodeComponent(publicationId)}/download', {
        'deviceId': deviceId,
      });
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        // download endpoint returns same shape as detail
        return CommunityDetail.fromJson({
          ...data,
          'recipeCount': (data['recipes'] as List?)?.length ?? 0,
          'downloadCount': 0, // not returned from download endpoint
          'createdAt': DateTime.now().toIso8601String(),
          'publisher': data['publisher'] ?? {'id': data['publisherId'] ?? '', 'name': AppText.current.communityAnonymousChef},
        });
      }
    } catch (e) {
      debugPrint('[Community] download: $e');
    }
    return null;
  }

  /// Most ids the server takes in one [getVersions] request.
  static const versionsChunk = 200;

  /// The current content version of each of [publicationIds], from
  /// POST /v1/community/versions (200 ids per request). A publication that
  /// was removed, unpublished or is under review is left out. Null when the
  /// server can't be reached or doesn't have the endpoint yet (404): the
  /// caller just tries again another time.
  Future<Map<String, CommunityVersion>?> getVersions(List<String> publicationIds) async {
    final ids = publicationIds.toSet().toList();
    final out = <String, CommunityVersion>{};
    try {
      for (var start = 0; start < ids.length; start += versionsChunk) {
        final chunk = ids.sublist(start, (start + versionsChunk).clamp(0, ids.length));
        final r = await _auth.post('/v1/community/versions', {'ids': chunk});
        if (r.statusCode != 200) {
          debugPrint('[Community] getVersions: HTTP ${r.statusCode}');
          return null;
        }
        final versions = (jsonDecode(r.body) as Map<String, dynamic>)['versions'];
        if (versions is! Map) return null;
        versions.forEach((id, value) {
          final v = value is Map ? CommunityVersion.fromJson(value.cast<String, dynamic>()) : null;
          if (id is String && v != null) out[id] = v;
        });
      }
    } catch (e) {
      debugPrint('[Community] getVersions: $e');
      return null;
    }
    return out;
  }

  /// Track download of a single community recipe.
  Future<void> trackRecipeDownload(String recipeId) async {
    try {
      await _auth.post('/v1/community/recipes/${Uri.encodeComponent(recipeId)}/download', {});
    } catch (e) {
      debugPrint('[Community] trackRecipeDownload: $e');
    }
  }

  // ────────────────────────────────────
  //  "I cooked this" reactions
  // ────────────────────────────────────

  /// Toggle the current user's "cooked" reaction on a community recipe.
  /// Pass [cooked]: true to set, false to clear. Returns the updated
  /// state from the server, or a null state on failure. `sessionExpired`
  /// is true when the server answered 401: this device's sign-in is no
  /// longer accepted, so the caller should ask the user to sign in again
  /// instead of showing a generic error.
  Future<({CookedState? state, bool sessionExpired})> setRecipeCooked(
      String recipeId, bool cooked) async {
    try {
      final r = await _auth.post(
        '/v1/community/recipes/${Uri.encodeComponent(recipeId)}/cooked',
        {'cooked': cooked},
      );
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body) as Map<String, dynamic>;
        return (
          state: CookedState(
            cooked: data['cooked'] as bool? ?? cooked,
            cookCount: (data['cookCount'] as num?)?.toInt() ?? 0,
          ),
          sessionExpired: false,
        );
      }
      if (r.statusCode == 401) return (state: null, sessionExpired: true);
      debugPrint('[Community] setRecipeCooked: HTTP ${r.statusCode}');
    } catch (e) {
      debugPrint('[Community] setRecipeCooked: $e');
    }
    return (state: null, sessionExpired: false);
  }

  /// Get current "cooked" state for a recipe (and total count). Works
  /// without auth — `cooked` will be false for signed-out callers.
  Future<CookedState?> getRecipeCookedState(String recipeId) async {
    try {
      final r = await _auth.get('/v1/community/recipes/${Uri.encodeComponent(recipeId)}/cooked');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body) as Map<String, dynamic>;
        return CookedState(
          cooked: data['cooked'] as bool? ?? false,
          cookCount: (data['cookCount'] as num?)?.toInt() ?? 0,
        );
      }
    } catch (e) {
      debugPrint('[Community] getRecipeCookedState: $e');
    }
    return null;
  }

  // ────────────────────────────────────
  //  Replace publication recipes (republish-to-update content)
  // ────────────────────────────────────

  /// Atomically replace the recipes of a publication the caller owns.
  /// Keeps download counts, ratings, and follower notifications intact.
  Future<bool> replacePublicationRecipes(
    String publicationId, {
    required List<Map<String, dynamic>> recipes,
    int? imageCount,
    int? totalImageBytes,
    String? imagePath,
  }) async {
    final result = await replacePublicationRecipesResult(
      publicationId,
      recipes: recipes,
      imageCount: imageCount,
      totalImageBytes: totalImageBytes,
      imagePath: imagePath,
    );
    return result.ok;
  }

  /// [replacePublicationRecipes], also telling a rate limit (429) apart:
  /// [retryAfter] is then how long until the server takes requests again.
  /// [dropped] holds the photo paths the server left out of the update.
  /// [status] is where the publication stands now ('pending_review' when the
  /// update is held). [clearCover] takes its public cover away; without an
  /// [imagePath] it otherwise keeps the one it has.
  Future<({bool ok, Duration? retryAfter, List<String> dropped, String? status})> replacePublicationRecipesResult(
    String publicationId, {
    required List<Map<String, dynamic>> recipes,
    int? imageCount,
    int? totalImageBytes,
    String? imagePath,
    bool clearCover = false,
  }) async {
    try {
      final r = await _auth.put('/v1/community/${Uri.encodeComponent(publicationId)}/recipes', {
        'recipes': recipes,
        if (imageCount != null) 'imageCount': imageCount,
        if (totalImageBytes != null) 'totalImageBytes': totalImageBytes,
        if (imagePath != null) 'imagePath': imagePath,
        if (clearCover) 'clearCover': true,
      }, timeout: publishTimeout);
      if (r.statusCode == 200) {
        return (ok: true, retryAfter: null, dropped: droppedImagePathsIn(r.body), status: _statusIn(r.body));
      }
      if (r.statusCode == 429) {
        // Retry-After, else the standard RateLimit-Reset, else a minute.
        final seconds = int.tryParse(r.headers['retry-after']?.trim() ?? '') ??
            int.tryParse(r.headers['ratelimit-reset']?.trim() ?? '') ??
            60;
        return (ok: false, retryAfter: Duration(seconds: seconds.clamp(1, 3600)), dropped: const <String>[], status: null);
      }
    } catch (e) {
      debugPrint('[Community] replacePublicationRecipes: $e');
    }
    return (ok: false, retryAfter: null, dropped: const <String>[], status: null);
  }

  /// The publication's status in an answer; null from a server that does not
  /// say.
  static String? _statusIn(String body) {
    try {
      final data = jsonDecode(body);
      final status = data is Map ? data['status'] : null;
      return status is String ? status : null;
    } catch (_) {
      return null;
    }
  }

  /// The `droppedImagePaths` of a publish or update answer: photos the
  /// server would not keep, as they were sent. Empty when there are none.
  @visibleForTesting
  static List<String> droppedImagePathsIn(String body) {
    try {
      final data = jsonDecode(body);
      final list = data is Map ? data['droppedImagePaths'] : null;
      if (list is! List) return const [];
      return [
        for (final path in list)
          if (path is String && path.isNotEmpty) path,
      ];
    } catch (_) {
      return const [];
    }
  }

  // ────────────────────────────────────
  //  Publish source mapping (local-only)
  // ────────────────────────────────────
  //
  // Publishing is a snapshot — the server doesn't track which local
  // cookbook / recipe a publication came from. To let "Update published
  // version" push the right content without making the user re-pick, we
  // remember the source locally on the device that published. Stored as
  // a JSON map { publicationId: { "kind": "recipe|cookbook", "sourceId": "..." } }.
  // Falls back gracefully (picker / message) when the mapping is absent,
  // e.g. when republishing from a different device.

  static const _publishSourceKey = 'communityPublishSources';

  static Future<void> recordPublishSource(
    String publicationId, {
    required String kind,
    required String sourceId,
  }) async {
    if (publicationId.isEmpty || sourceId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_publishSourceKey);
      final map = raw != null
          ? (jsonDecode(raw) as Map<String, dynamic>)
          : <String, dynamic>{};
      map[publicationId] = {'kind': kind, 'sourceId': sourceId};
      await prefs.setString(_publishSourceKey, jsonEncode(map));
    } catch (e) {
      debugPrint('[Community] recordPublishSource: $e');
    }
  }

  static Future<({String kind, String sourceId})?> lookupPublishSource(
    String publicationId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_publishSourceKey);
      if (raw == null) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final entry = map[publicationId];
      if (entry is Map) {
        final kind = entry['kind'] as String?;
        final sourceId = entry['sourceId'] as String?;
        if (kind != null && sourceId != null && sourceId.isNotEmpty) {
          return (kind: kind, sourceId: sourceId);
        }
      }
    } catch (e) {
      debugPrint('[Community] lookupPublishSource: $e');
    }
    return null;
  }

  /// Every local cookbook this device published from. Updates from the
  /// Community never touch these: their owner publishes them.
  static Future<Set<String>> publishSourceCookbookIds() async {
    final ids = <String>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_publishSourceKey);
      if (raw == null) return ids;
      for (final entry in (jsonDecode(raw) as Map<String, dynamic>).values) {
        if (entry is Map && entry['kind'] == 'cookbook' && entry['sourceId'] is String) {
          ids.add(entry['sourceId'] as String);
        }
      }
    } catch (e) {
      debugPrint('[Community] publishSourceCookbookIds: $e');
    }
    return ids;
  }

  /// Forgets everything this device kept about [publicationId]: its
  /// source, what was last sent ([PublishSnapshot]) and its photos.
  static Future<void> removePublishSource(String publicationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_publishSourceKey);
      if (raw != null) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        if (map.remove(publicationId) != null) {
          await prefs.setString(_publishSourceKey, jsonEncode(map));
        }
      }
    } catch (e) {
      debugPrint('[Community] removePublishSource: $e');
    }
    await PublishSnapshot.remove(publicationId);
    await PublishedPhotos.remove(publicationId);
  }

  // ────────────────────────────────────
  //  Publish keys (local-only)
  // ────────────────────────────────────
  //
  // One key per local cookbook or recipe while its publish has not gone
  // through, sent as `publishKey`. A retry after a timeout reuses it, so
  // the server returns the publication the first try made instead of
  // publishing twice. Dropped after a success.

  static const _publishKeysKey = 'communityPublishKeys';

  /// The key for [sourceKey] (e.g. `cookbook:<id>`), made on first use.
  static Future<String> publishKeyFor(String sourceKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_publishKeysKey);
      final map = raw != null ? (jsonDecode(raw) as Map<String, dynamic>) : <String, dynamic>{};
      final existing = map[sourceKey];
      if (existing is String && existing.isNotEmpty) return existing;
      final key = const Uuid().v4();
      map[sourceKey] = key;
      await prefs.setString(_publishKeysKey, jsonEncode(map));
      return key;
    } catch (e) {
      debugPrint('[Community] publishKeyFor: $e');
      return const Uuid().v4();
    }
  }

  static Future<void> clearPublishKey(String sourceKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_publishKeysKey);
      if (raw == null) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (map.remove(sourceKey) != null) {
        await prefs.setString(_publishKeysKey, jsonEncode(map));
      }
      final sentRaw = prefs.getString(_publishKeySentKey);
      if (sentRaw != null) {
        final sent = jsonDecode(sentRaw) as Map<String, dynamic>;
        if (sent.remove(sourceKey) != null) await prefs.setString(_publishKeySentKey, jsonEncode(sent));
      }
    } catch (e) {
      debugPrint('[Community] clearPublishKey: $e');
    }
  }

  // What went out under each key: the fingerprint of the content every try
  // with it sent, or "*" once tries sent different content.
  static const _publishKeySentKey = 'communityPublishKeySent';

  /// The key for [sourceKey] for a try that sends [contentHash], and
  /// whether every try under that key sent exactly this content. When not,
  /// a "same key, here is the publication" answer may carry content from an
  /// earlier try (one that timed out here but went through), so the caller
  /// must bring the publication up to date.
  static Future<({String key, bool sameContent})> publishKeyForContent(String sourceKey, String contentHash) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keysRaw = prefs.getString(_publishKeysKey);
      final keys = keysRaw != null ? (jsonDecode(keysRaw) as Map<String, dynamic>) : <String, dynamic>{};
      final sentRaw = prefs.getString(_publishKeySentKey);
      final sent = sentRaw != null ? (jsonDecode(sentRaw) as Map<String, dynamic>) : <String, dynamic>{};
      final existing = keys[sourceKey];
      if (existing is String && existing.isNotEmpty) {
        // A key from before this was recorded may have sent anything.
        final same = sent[sourceKey] == contentHash;
        if (!same && sent[sourceKey] != '*') {
          sent[sourceKey] = '*';
          await prefs.setString(_publishKeySentKey, jsonEncode(sent));
        }
        return (key: existing, sameContent: same);
      }
      final key = const Uuid().v4();
      keys[sourceKey] = key;
      sent[sourceKey] = contentHash;
      await prefs.setString(_publishKeysKey, jsonEncode(keys));
      await prefs.setString(_publishKeySentKey, jsonEncode(sent));
      return (key: key, sameContent: true);
    } catch (e) {
      debugPrint('[Community] publishKeyForContent: $e');
      return (key: const Uuid().v4(), sameContent: true);
    }
  }

  // ────────────────────────────────────
  //  Upload Status
  // ────────────────────────────────────

  /// Check if user can upload (rate limits, active uploads).
  Future<UploadStatus?> getUploadStatus() async {
    try {
      final r = await _auth.get('/v1/community/me/upload-status');
      if (r.statusCode == 200) {
        return UploadStatus.fromJson(jsonDecode(r.body));
      }
    } catch (e) {
      debugPrint('[Community] getUploadStatus: $e');
    }
    return null;
  }

  // ────────────────────────────────────
  //  Publish
  // ────────────────────────────────────

  /// A publish carries every recipe inline; a big cookbook takes the server
  /// far longer than the usual 15 s request timeout.
  static const publishTimeout = Duration(seconds: 120);

  /// Publish a cookbook to the community feed.
  ///
  /// Sends all cookbook + recipe data inline so the server doesn't need to
  /// look anything up.  [title] is required; [recipes] must be a JSON-ready
  /// list of maps (see CommunityPublishScreen for how they're built).
  /// [publishKey] makes a retry safe: the server answers a repeated key with
  /// the publication it already made (200) instead of making another.
  /// A 429 that carries `Retry-After` is the account's upload lock (another
  /// publish still being processed) and comes back as [retryAfter]; one
  /// without it (the daily limit) is a plain failure. `replayed` is that 200:
  /// the publication carries what the earlier try sent.
  Future<CommunityPublishResult> publish({
    required String title,
    String? description,
    String? imagePath,
    required List<Map<String, dynamic>> recipes,
    int imageCount = 0,
    int totalImageBytes = 0,
    String? tags,
    /// 'cookbook' (default) or 'recipe' for single-recipe uploads.
    String kind = 'cookbook',
    String? publishKey,
  }) async {
    try {
      final r = await _auth.post('/v1/community', {
        'title': title,
        if (description != null) 'description': description,
        if (imagePath != null) 'imagePath': imagePath,
        'recipes': recipes,
        'imageCount': imageCount,
        'totalImageBytes': totalImageBytes,
        if (tags != null) 'tags': tags,
        'kind': kind,
        if (publishKey != null) 'publishKey': publishKey,
      }, timeout: publishTimeout);
      // 201 is a new publication, 200 the one an earlier try with the same
      // publishKey already made.
      if (r.statusCode == 201 || r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (
          success: true,
          error: null,
          publicationId: data['id'] as String?,
          status: data['status'] as String?,
          retryAfter: null,
          replayed: r.statusCode == 200,
          droppedImagePaths: droppedImagePathsIn(r.body),
        );
      }
      final retryAfter = r.statusCode == 429 ? int.tryParse(r.headers['retry-after']?.trim() ?? '') : null;
      return (
        success: false,
        error: _parseError(r),
        publicationId: null,
        status: null,
        retryAfter: retryAfter != null && retryAfter > 0 ? Duration(seconds: retryAfter) : null,
        replayed: false,
        droppedImagePaths: const <String>[],
      );
    } catch (e) {
      debugPrint('[Community] publish: $e');
      // No error text of its own: the screen says it in the user's language.
      return (
        success: false,
        error: null,
        publicationId: null,
        status: null,
        retryAfter: null,
        replayed: false,
        droppedImagePaths: const <String>[],
      );
    }
  }

  // ────────────────────────────────────
  //  Rate
  // ────────────────────────────────────

  /// Rate a publication (1-5 stars). Returns updated rating info.
  Future<({double averageRating, int ratingCount, int yourRating})?> rate(
    String publicationId,
    int rating,
  ) async {
    try {
      final r = await _auth.post('/v1/community/${Uri.encodeComponent(publicationId)}/rate', {
        'rating': rating,
      });
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (
          averageRating: (data['averageRating'] as num).toDouble(),
          ratingCount: data['ratingCount'] as int,
          yourRating: data['yourRating'] as int,
        );
      }
    } catch (e) {
      debugPrint('[Community] rate: $e');
    }
    return null;
  }

  /// Get my rating for a publication.
  Future<int?> getMyRating(String publicationId) async {
    try {
      final r = await _auth.get('/v1/community/${Uri.encodeComponent(publicationId)}/my-rating');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return data['rating'] as int?;
      }
    } catch (e) {
      debugPrint('[Community] getMyRating: $e');
    }
    return null;
  }

  // ────────────────────────────────────
  //  Update publication
  // ────────────────────────────────────

  /// Update a publication's title, description and/or tags.
  /// Pass empty string for [tags] to clear all tags.
  /// Pass empty string for [description] to clear description.
  Future<bool> updatePublication(String publicationId, {String? title, String? description, String? tags}) async =>
      (await updatePublicationResult(publicationId, title: title, description: description, tags: tags)).ok;

  /// [updatePublication], with where the publication stands now:
  /// 'pending_review' when the change is held until someone looked at it.
  Future<({bool ok, String? status})> updatePublicationResult(
    String publicationId, {
    String? title,
    String? description,
    String? tags,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (tags != null) body['tags'] = tags;

      final r = await _auth.patch('/v1/community/${Uri.encodeComponent(publicationId)}', body);
      if (r.statusCode == 200) return (ok: true, status: _statusIn(r.body));
    } catch (e) {
      debugPrint('[Community] updatePublication: $e');
    }
    return (ok: false, status: null);
  }

  // ────────────────────────────────────
  //  My Publications
  // ────────────────────────────────────

  /// List creators the current user follows. Returns one entry per
  /// followed creator, each with their latest publication preview.
  Future<List<FollowedCreator>> getMyFollows({int limit = 50}) async {
    try {
      final r = await _auth.get('/v1/community/me/follows?limit=$limit');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        await _blocks.ensureLoaded();
        return (data['creators'] as List)
            .map((c) => FollowedCreator.fromJson(c as Map<String, dynamic>))
            .where((c) => !_blocks.isBlocked(c.id))
            .toList();
      }
    } catch (e) {
      debugPrint('[Community] getMyFollows: $e');
    }
    return [];
  }

  /// Get my published cookbooks (empty when they can't be loaded).
  Future<List<MyPublication>> getMyPublications() async => await fetchMyPublications() ?? [];

  /// My published cookbooks, or null when they could not be loaded
  /// (offline, server error), so a failure never reads as "none yet".
  Future<List<MyPublication>?> fetchMyPublications() async {
    try {
      final r = await _auth.get('/v1/community/me/publications');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['publications'] as List)
            .map((p) => MyPublication.fromJson(p as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('[Community] getMyPublications: $e');
    }
    return null;
  }

  /// Unpublish one of my cookbooks.
  Future<bool> unpublish(String publicationId) async {
    try {
      final r = await _auth.delete('/v1/community/${Uri.encodeComponent(publicationId)}');
      return r.statusCode == 200;
    } catch (e) {
      logError('Community', e);
    }
    return false;
  }

  // ────────────────────────────────────
  //  Report
  // ────────────────────────────────────

  /// Report an account/creator, with an optional [note] in their own words.
  /// Returns a record with success and optional error string.
  Future<({bool success, String? error})> reportAccount(String userId, String reason, {String? note}) async {
    try {
      final r = await _auth.post('/v1/community/creator/${Uri.encodeComponent(userId)}/report', {
        'reason': reason,
        if (note != null) 'note': note,
      });
      if (r.statusCode == 200) return (success: true, error: null);
      // Parse error
      try {
        final data = jsonDecode(r.body);
        return (success: false, error: data['error'] as String?);
      } catch (_) {}
      // No error text of its own: the screen says it in the user's language.
      return (success: false, error: null);
    } catch (_) {
      return (success: false, error: null);
    }
  }

  /// Report a publication, with an optional [note] in their own words.
  Future<bool> report(String publicationId, String reason, {String? note}) async {
    try {
      final r = await _auth.post('/v1/community/${Uri.encodeComponent(publicationId)}/report', {
        'reason': reason,
        // An older server calls the note "details".
        if (note != null) ...{'note': note, 'details': note},
      });
      return r.statusCode == 200;
    } catch (e) {
      logError('Community', e);
    }
    return false;
  }

  String _parseError(dynamic response) {
    try {
      return jsonDecode(response.body)['error'] ?? 'Unknown error';
    } catch (_) { return 'Request failed'; }
  }
}

// ════════════════════════════════════════════
//  WHAT WAS LAST SENT (local-only)
// ════════════════════════════════════════════

/// What this device last sent to a cookbook publication, so My Publications
/// can tell whether the local cookbook changed since. Saved after a publish
/// or an update goes through; kept in SharedPreferences as
/// { publicationId: { h, n, img, o, x, t } }.
class PublishSnapshot {
  static const prefsKey = 'communityPublishSnapshots';

  /// Fingerprint of the recipes, photos and cover that were sent
  /// (`PreparedPublish.contentHash`).
  final String hash;

  /// The cookbook's name at that time.
  final String? name;

  /// Whether photos were included.
  final bool includeImages;

  /// Whether the person chose to include their own notes. Snapshots from
  /// before that choice existed read as false: notes stay private unless
  /// the person says otherwise.
  final bool includeNotes;

  /// Sub-recipes from other cookbooks that were offered, and the ones of
  /// those that went in. A sub-recipe linked later is new and goes in, as
  /// the publish sheet would have it.
  final List<String> externalRecipeIds;
  final List<String> includedExternalIds;

  final DateTime at;

  const PublishSnapshot({
    required this.hash,
    required this.name,
    required this.includeImages,
    this.includeNotes = false,
    this.externalRecipeIds = const [],
    this.includedExternalIds = const [],
    required this.at,
  });

  Map<String, dynamic> toJson() => {
        'h': hash,
        if (name != null) 'n': name,
        'img': includeImages,
        if (includeNotes) 'nt': true,
        if (externalRecipeIds.isNotEmpty) 'o': externalRecipeIds,
        if (includedExternalIds.isNotEmpty) 'x': includedExternalIds,
        't': at.millisecondsSinceEpoch,
      };

  static PublishSnapshot? fromJson(Object? json) {
    if (json is! Map) return null;
    final hash = json['h'];
    if (hash is! String || hash.isEmpty) return null;
    List<String> ids(Object? v) => v is List ? v.whereType<String>().toList() : const [];
    return PublishSnapshot(
      hash: hash,
      name: json['n'] as String?,
      includeImages: json['img'] as bool? ?? true,
      includeNotes: json['nt'] == true,
      externalRecipeIds: ids(json['o']),
      includedExternalIds: ids(json['x']),
      at: DateTime.fromMillisecondsSinceEpoch((json['t'] as num?)?.toInt() ?? 0),
    );
  }

  static Future<PublishSnapshot?> lookup(String publicationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(prefsKey);
      if (raw == null) return null;
      return fromJson((jsonDecode(raw) as Map<String, dynamic>)[publicationId]);
    } catch (e) {
      debugPrint('[Community] PublishSnapshot.lookup: $e');
      return null;
    }
  }

  static Future<void> save(String publicationId, PublishSnapshot snapshot) async {
    if (publicationId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      // No await between the read and the write, so two saves can't lose
      // each other's entry.
      final raw = prefs.getString(prefsKey);
      final map = raw != null ? (jsonDecode(raw) as Map<String, dynamic>) : <String, dynamic>{};
      map[publicationId] = snapshot.toJson();
      await prefs.setString(prefsKey, jsonEncode(map));
    } catch (e) {
      debugPrint('[Community] PublishSnapshot.save: $e');
    }
  }

  static Future<void> remove(String publicationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(prefsKey);
      if (raw == null) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (map.remove(publicationId) != null) {
        await prefs.setString(prefsKey, jsonEncode(map));
      }
    } catch (e) {
      debugPrint('[Community] PublishSnapshot.remove: $e');
    }
  }
}

/// The photos a publication's last publish or update from this device
/// used, by the same key as `CommunityUploadedPhotos` (account, path, size,
/// modified time), to their server path and size. The next update of that
/// publication reuses them instead of sending them again: the live
/// publication still points at them, so the server keeps them. Replaced
/// after every update; one SharedPreferences entry per publication.
class PublishedPhotos {
  static const prefsKeyPrefix = 'communityPublishedPhotos:';

  static Future<Map<String, ({String serverPath, int bytes})>> load(String publicationId) async {
    final photos = <String, ({String serverPath, int bytes})>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$prefsKeyPrefix$publicationId');
      if (raw == null) return photos;
      (jsonDecode(raw) as Map<String, dynamic>).forEach((key, value) {
        final serverPath = value is Map ? value['p'] : null;
        if (serverPath is String && serverPath.isNotEmpty) {
          photos[key] = (serverPath: serverPath, bytes: ((value as Map)['b'] as num?)?.toInt() ?? 0);
        }
      });
    } catch (e) {
      debugPrint('[Community] PublishedPhotos.load: $e');
    }
    return photos;
  }

  static Future<void> save(String publicationId, Map<String, ({String serverPath, int bytes})> photos) async {
    if (publicationId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (photos.isEmpty) {
        await prefs.remove('$prefsKeyPrefix$publicationId');
        return;
      }
      await prefs.setString('$prefsKeyPrefix$publicationId', jsonEncode({
        for (final e in photos.entries) e.key: {'p': e.value.serverPath, 'b': e.value.bytes},
      }));
    } catch (e) {
      debugPrint('[Community] PublishedPhotos.save: $e');
    }
  }

  static Future<void> remove(String publicationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$prefsKeyPrefix$publicationId');
    } catch (e) {
      debugPrint('[Community] PublishedPhotos.remove: $e');
    }
  }
}
