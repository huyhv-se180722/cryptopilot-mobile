import 'package:flutter/foundation.dart';

import '../../../core/json/json_read.dart';
import '../../market/domain/market.dart';

/// The community (SCR-24, SCR-25, SCR-27; A-64, T-133), read on backend
/// develop 03352518. Every enum refuses a value it does not know.

T _enum<T extends Enum>(List<T> values, String wire, String Function(T) of) {
  for (final value in values) {
    if (of(value) == wire) return value;
  }
  throw DecodeException('unknown value $wire');
}

/// The feed's tabs.
enum FeedTab {
  latest('LATEST'),
  trending('TRENDING'),
  mostLiked('MOST_LIKED'),
  saved('SAVED'),
  mine('MINE'),

  /// Posts of the members the caller follows (A-66, T-136).
  following('FOLLOWING');

  const FeedTab(this.wire);

  final String wire;
}

enum PostSentiment {
  bullish('BULLISH'),
  bearish('BEARISH');

  const PostSentiment(this.wire);

  final String wire;

  static PostSentiment decode(String wire) =>
      _enum(values, wire, (v) => v.wire);
}

enum PostType {
  text('TEXT'),
  video('VIDEO');

  const PostType(this.wire);

  final String wire;
}

enum OfficialCategory {
  announcement('ANNOUNCEMENT'),
  platformUpdate('PLATFORM_UPDATE'),
  education('EDUCATION');

  const OfficialCategory(this.wire);

  final String wire;
}

/// BR-47: HIDDEN and DELETED posts are not shown to other users.
enum PostStatus {
  published('PUBLISHED'),
  hidden('HIDDEN'),
  deleted('DELETED');

  const PostStatus(this.wire);

  final String wire;
}

enum MediaKind {
  image('IMAGE'),
  video('VIDEO');

  const MediaKind(this.wire);

  final String wire;
}

/// SCR-27 (BR-46): OTHER needs a description.
enum ReportReason {
  spam('SPAM'),
  scam('SCAM'),
  abuse('ABUSE'),
  misleading('MISLEADING'),
  other('OTHER');

  const ReportReason(this.wire);

  final String wire;
}

@immutable
class Author {
  const Author({required this.userId, this.displayName, this.avatarUrl});

  final String userId;
  final String? displayName;
  final String? avatarUrl;
}

@immutable
class PostMedia {
  const PostMedia({
    required this.publicId,
    required this.kind,
    required this.url,
    this.thumbnailUrl,
    this.width,
    this.height,
    this.durationSeconds,
  });

  final String publicId;
  final MediaKind kind;
  final String url;
  final String? thumbnailUrl;
  final int? width;
  final int? height;
  final int? durationSeconds;
}

/// What a feed card and the detail share; the reactions change in place.
@immutable
class Post {
  const Post({
    required this.id,
    required this.author,
    required this.title,
    required this.text,
    required this.type,
    required this.official,
    required this.status,
    required this.coins,
    required this.media,
    required this.likeCount,
    required this.commentCount,
    required this.bullishCount,
    required this.bearishCount,
    required this.likedByMe,
    required this.savedByMe,
    required this.mine,
    required this.createdAt,
    required this.updatedAt,
    this.editedAt,
    this.market,
    this.officialCategory,
    this.sentiment,
    this.myVote,
  });

  final String id;
  final Author author;
  final String title;

  /// The excerpt on a feed card, the whole content in the detail.
  final String text;
  final PostType type;
  final Market? market;
  final bool official;
  final OfficialCategory? officialCategory;
  final PostStatus status;
  final PostSentiment? sentiment;
  final List<String> coins;

  /// The cover on a feed card, every image or the video in the detail.
  final List<PostMedia> media;
  final int likeCount;
  final int commentCount;
  final int bullishCount;
  final int bearishCount;
  final PostSentiment? myVote;
  final bool likedByMe;
  final bool savedByMe;

  /// False on a feed card (the summary does not say).
  final bool mine;
  final DateTime createdAt;

  /// When it was last changed, by its author or by moderation.
  final DateTime updatedAt;

  /// When its author last saved an edit; null if never (backend #121).
  final DateTime? editedAt;

  /// Edited when its author's last edit is a minute past its creation (web).
  /// Not [updatedAt], which a hide or restore also moves.
  bool get edited =>
      editedAt != null && editedAt!.difference(createdAt).inSeconds > 60;

  Post copyWith({
    bool? likedByMe,
    int? likeCount,
    bool? savedByMe,
    int? commentCount,
    Vote? vote,
  }) => Post(
    id: id,
    author: author,
    title: title,
    text: text,
    type: type,
    market: market,
    official: official,
    officialCategory: officialCategory,
    status: status,
    sentiment: sentiment,
    coins: coins,
    media: media,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    bullishCount: vote?.bullishCount ?? bullishCount,
    bearishCount: vote?.bearishCount ?? bearishCount,
    myVote: vote == null ? myVote : vote.myVote,
    likedByMe: likedByMe ?? this.likedByMe,
    savedByMe: savedByMe ?? this.savedByMe,
    mine: mine,
    createdAt: createdAt,
    updatedAt: updatedAt,
    editedAt: editedAt,
  );
}

@immutable
class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.content,
    required this.deleted,
    required this.hidden,
    required this.likeCount,
    required this.likedByMe,
    required this.mine,
    required this.createdAt,
    required this.updatedAt,
    this.parentId,
    this.replies = const [],
  });

  final String id;
  final String postId;
  final String? parentId;
  final Author author;
  final String content;
  final bool deleted;
  final bool hidden;
  final int likeCount;
  final bool likedByMe;
  final bool mine;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// One level: a reply has none.
  final List<Comment> replies;

  Comment copyWith({
    bool? likedByMe,
    int? likeCount,
    String? content,
    DateTime? updatedAt,
    List<Comment>? replies,
  }) => Comment(
    id: id,
    postId: postId,
    parentId: parentId,
    author: author,
    content: content ?? this.content,
    deleted: deleted,
    hidden: hidden,
    likeCount: likeCount ?? this.likeCount,
    likedByMe: likedByMe ?? this.likedByMe,
    mine: mine,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    replies: replies ?? this.replies,
  );
}

/// A like or a save: whether it is on now and the new count.
@immutable
class Engagement {
  const Engagement({required this.active, required this.count});

  final bool active;
  final int count;
}

@immutable
class Vote {
  const Vote({
    required this.bullishCount,
    required this.bearishCount,
    this.myVote,
  });

  final PostSentiment? myVote;
  final int bullishCount;
  final int bearishCount;
}

@immutable
class CommunityPage<T> {
  const CommunityPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;
}

// Decoders.

int _int(Map<String, Object?> json, String key) => switch (json[key]) {
  final int value => value,
  _ => throw DecodeException('$key is not a whole number'),
};

int? _optionalInt(Map<String, Object?> json, String key) => switch (json[key]) {
  null => null,
  final int value => value,
  _ => throw DecodeException('$key is not a whole number'),
};

List<Object?> _list(Map<String, Object?> json, String key) =>
    switch (json[key]) {
      null => const [],
      final List<Object?> list => list,
      _ => throw DecodeException('$key is not a list'),
    };

Author decodeAuthor(Object? body) {
  final json = asJsonObject(body, 'author');
  return Author(
    userId: readString(json, 'userId'),
    displayName: readOptionalString(json, 'displayName'),
    avatarUrl: readOptionalString(json, 'avatarUrl'),
  );
}

PostMedia decodeMedia(Object? body) {
  final json = asJsonObject(body, 'media');
  return PostMedia(
    publicId: readString(json, 'publicId'),
    kind: _enum(MediaKind.values, readString(json, 'mediaType'), (v) => v.wire),
    url: readString(json, 'url'),
    thumbnailUrl: readOptionalString(json, 'thumbnailUrl'),
    width: _optionalInt(json, 'width'),
    height: _optionalInt(json, 'height'),
    durationSeconds: _optionalInt(json, 'durationSeconds'),
  );
}

/// A feed card (`PostSummaryResponse`) or the detail (`PostDetailResponse`).
Post decodePost(Object? body) {
  final json = asJsonObject(body, 'post');
  final detail = json.containsKey('content');
  final market = readOptionalString(json, 'marketType');
  final category = readOptionalString(json, 'officialCategory');
  final sentiment = readOptionalString(json, 'sentiment');
  final vote = readOptionalString(json, 'myVote');
  final cover = json['cover'];
  return Post(
    id: readString(json, 'id'),
    author: decodeAuthor(json['author']),
    title: readString(json, 'title'),
    text: readOptionalString(json, detail ? 'content' : 'excerpt') ?? '',
    type: _enum(PostType.values, readString(json, 'postType'), (v) => v.wire),
    market: market == null ? null : Market.decode(market),
    official: readBool(json, 'official'),
    officialCategory: category == null
        ? null
        : _enum(OfficialCategory.values, category, (v) => v.wire),
    status: _enum(PostStatus.values, readString(json, 'status'), (v) => v.wire),
    sentiment: sentiment == null ? null : PostSentiment.decode(sentiment),
    coins: [
      for (final coin in _list(json, 'coins'))
        switch (coin) {
          final String symbol => symbol,
          _ => throw const DecodeException('coins holds a non-string'),
        },
    ],
    media: detail
        ? [for (final item in _list(json, 'media')) decodeMedia(item)]
        : [if (cover != null) decodeMedia(cover)],
    likeCount: _int(json, 'likeCount'),
    commentCount: _int(json, 'commentCount'),
    bullishCount: _int(json, 'bullishCount'),
    bearishCount: _int(json, 'bearishCount'),
    myVote: vote == null ? null : PostSentiment.decode(vote),
    likedByMe: readBool(json, 'likedByMe'),
    savedByMe: readBool(json, 'savedByMe'),
    mine: detail && readBool(json, 'mine'),
    createdAt: readInstant(json, 'createdAt'),
    updatedAt: readInstant(json, 'updatedAt'),
    editedAt: readOptionalInstant(json, 'editedAt'),
  );
}

Comment decodeComment(Object? body) {
  final json = asJsonObject(body, 'comment');
  return Comment(
    id: readString(json, 'id'),
    postId: readString(json, 'postId'),
    parentId: readOptionalString(json, 'parentCommentId'),
    author: decodeAuthor(json['author']),
    content: readOptionalString(json, 'content') ?? '',
    deleted: readBool(json, 'deleted'),
    hidden: readBool(json, 'hidden'),
    likeCount: _int(json, 'likeCount'),
    likedByMe: readBool(json, 'likedByMe'),
    mine: readBool(json, 'mine'),
    createdAt: readInstant(json, 'createdAt'),
    updatedAt: readInstant(json, 'updatedAt'),
    replies: [for (final reply in _list(json, 'replies')) decodeComment(reply)],
  );
}

Engagement decodeEngagement(Object? body) {
  final json = asJsonObject(body, 'engagement');
  return Engagement(
    active: readBool(json, 'active'),
    count: _int(json, 'count'),
  );
}

Vote decodeVote(Object? body) {
  final json = asJsonObject(body, 'vote');
  final mine = readOptionalString(json, 'myVote');
  return Vote(
    myVote: mine == null ? null : PostSentiment.decode(mine),
    bullishCount: _int(json, 'bullishCount'),
    bearishCount: _int(json, 'bearishCount'),
  );
}

CommunityPage<T> _page<T>(Object? body, T Function(Object?) item) {
  final json = asJsonObject(body, 'page');
  return CommunityPage(
    items: [for (final entry in _list(json, 'items')) item(entry)],
    page: _int(json, 'page'),
    pageSize: _int(json, 'pageSize'),
    total: _int(json, 'total'),
  );
}

CommunityPage<Post> decodePostPage(Object? body) => _page(body, decodePost);

CommunityPage<Comment> decodeCommentPage(Object? body) =>
    _page(body, decodeComment);

// Writing (SCR-26, A-66, T-135).

/// The signed form of `POST /media/upload-signature` (D-98): the file goes
/// straight to [uploadUrl] with these fields, then the post names
/// [publicId].
@immutable
class UploadForm {
  const UploadForm({
    required this.uploadUrl,
    required this.apiKey,
    required this.timestamp,
    required this.signature,
    required this.publicId,
    required this.allowedFormats,
    required this.overwrite,
    required this.kind,
    required this.maxBytes,
    this.maxDurationSeconds,
  });

  final String uploadUrl;
  final String apiKey;
  final int timestamp;
  final String signature;
  final String publicId;
  final List<String> allowedFormats;
  final bool overwrite;
  final MediaKind kind;
  final int maxBytes;
  final int? maxDurationSeconds;
}

/// A file a post names: kept from the post or uploaded for it.
@immutable
class MediaRef {
  const MediaRef({required this.publicId, required this.kind});

  final String publicId;
  final MediaKind kind;

  Map<String, Object?> toJson() => {
    'publicId': publicId,
    'mediaType': kind.wire,
  };
}

/// What `POST /posts` and `PUT /posts/{id}` take (SRS 3.7.2): a title of
/// 5 to 150 characters, up to 10,000 of content, up to 5 coins, up to 4
/// images or one video (BR-44).
@immutable
class PostDraft {
  const PostDraft({
    required this.title,
    required this.content,
    this.market,
    this.coins = const [],
    this.media = const [],
    this.sentiment,
  });

  static const minTitle = 5;
  static const maxTitle = 150;
  static const maxContent = 10000;
  static const maxCoins = 5;
  static const maxImages = 4;

  final String title;
  final String content;
  final Market? market;
  final List<String> coins;
  final List<MediaRef> media;
  final PostSentiment? sentiment;

  Map<String, Object?> toJson() => {
    'title': title.trim(),
    'content': content.trim(),
    'marketType': ?market?.wire,
    'coins': coins,
    'media': [for (final m in media) m.toJson()],
    'sentiment': ?sentiment?.wire,
  };
}

UploadForm decodeUploadForm(Object? body) {
  final json = asJsonObject(body, 'upload form');
  final url = readString(json, 'uploadUrl');
  if (!url.startsWith('https://')) {
    throw const DecodeException('uploadUrl must be https');
  }
  return UploadForm(
    uploadUrl: url,
    apiKey: readString(json, 'apiKey'),
    timestamp: _int(json, 'timestamp'),
    signature: readString(json, 'signature'),
    publicId: readString(json, 'publicId'),
    allowedFormats: [
      for (final f in _list(json, 'allowedFormats'))
        switch (f) {
          final String format => format,
          _ => throw const DecodeException('allowedFormats holds a non-string'),
        },
    ],
    overwrite: readBool(json, 'overwrite'),
    kind: _enum(MediaKind.values, readString(json, 'mediaType'), (v) => v.wire),
    maxBytes: _int(json, 'maxBytes'),
    maxDurationSeconds: _optionalInt(json, 'maxDurationSeconds'),
  );
}

// Members (A-66, T-136; D-99).

/// A member page's head (`GET /community/members/{id}`).
@immutable
class MemberProfile {
  const MemberProfile({
    required this.author,
    required this.joinedAt,
    required this.posts,
    required this.likesReceived,
    required this.followers,
    required this.following,
    required this.followedByMe,
    required this.blockedByMe,
    required this.me,
    required this.influenceScore,
    required this.depthScore,
    this.bio,
    this.websiteUrl,
    this.bannerUrl,
  });

  final Author author;
  final DateTime joinedAt;
  final int posts;
  final int likesReceived;
  final int followers;
  final int following;
  final bool followedByMe;
  final bool blockedByMe;

  /// The caller's own page.
  final bool me;
  final double influenceScore;
  final double depthScore;
  final String? bio;
  final String? websiteUrl;
  final String? bannerUrl;

  MemberProfile copyWith({
    bool? followedByMe,
    int? followers,
    bool? blockedByMe,
  }) => MemberProfile(
    author: author,
    joinedAt: joinedAt,
    posts: posts,
    likesReceived: likesReceived,
    followers: followers ?? this.followers,
    following: following,
    followedByMe: followedByMe ?? this.followedByMe,
    blockedByMe: blockedByMe ?? this.blockedByMe,
    me: me,
    influenceScore: influenceScore,
    depthScore: depthScore,
    bio: bio,
    websiteUrl: websiteUrl,
    bannerUrl: bannerUrl,
  );
}

/// A comment on a member page, with the post it is on.
@immutable
class MemberComment {
  const MemberComment({
    required this.commentId,
    required this.postId,
    required this.reply,
    required this.content,
    required this.likes,
    required this.createdAt,
    required this.postTitle,
    this.postExcerpt,
  });

  final String commentId;
  final String postId;
  final bool reply;
  final String content;
  final int likes;
  final DateTime createdAt;
  final String postTitle;
  final String? postExcerpt;
}

/// A coin a member posts about, with its share of their posts.
@immutable
class TokenMention {
  const TokenMention({
    required this.symbol,
    required this.posts,
    required this.sharePercent,
    required this.bullishPosts,
    required this.bearishPosts,
    this.name,
  });

  final String symbol;
  final String? name;
  final int posts;
  final double sharePercent;
  final int bullishPosts;
  final int bearishPosts;
}

double _double(Map<String, Object?> json, String key) => switch (json[key]) {
  final num value => value.toDouble(),
  _ => throw DecodeException('$key is not a number'),
};

MemberProfile decodeMemberProfile(Object? body) {
  final json = asJsonObject(body, 'member');
  return MemberProfile(
    author: Author(
      userId: readString(json, 'userId'),
      displayName: readOptionalString(json, 'displayName'),
      avatarUrl: readOptionalString(json, 'avatarUrl'),
    ),
    joinedAt: readInstant(json, 'joinedAt'),
    posts: _int(json, 'posts'),
    likesReceived: _int(json, 'likesReceived'),
    followers: _int(json, 'followers'),
    following: _int(json, 'following'),
    followedByMe: readBool(json, 'followedByMe'),
    blockedByMe: readBool(json, 'blockedByMe'),
    me: readBool(json, 'me'),
    influenceScore: _double(json, 'influenceScore'),
    depthScore: _double(json, 'depthScore'),
    bio: readOptionalString(json, 'bio'),
    websiteUrl: readOptionalString(json, 'websiteUrl'),
    bannerUrl: readOptionalString(json, 'bannerUrl'),
  );
}

MemberComment decodeMemberComment(Object? body) {
  final json = asJsonObject(body, 'member comment');
  return MemberComment(
    commentId: readString(json, 'commentId'),
    postId: readString(json, 'postId'),
    reply: readBool(json, 'reply'),
    content: readOptionalString(json, 'content') ?? '',
    likes: _int(json, 'likes'),
    createdAt: readInstant(json, 'createdAt'),
    postTitle: readOptionalString(json, 'postTitle') ?? '',
    postExcerpt: readOptionalString(json, 'postExcerpt'),
  );
}

TokenMention decodeTokenMention(Object? body) {
  final json = asJsonObject(body, 'token mention');
  return TokenMention(
    symbol: readString(json, 'symbol'),
    name: readOptionalString(json, 'name'),
    posts: _int(json, 'posts'),
    sharePercent: _double(json, 'sharePercent'),
    bullishPosts: _int(json, 'bullishPosts'),
    bearishPosts: _int(json, 'bearishPosts'),
  );
}

List<T> decodeList<T>(Object? body, T Function(Object?) item) => switch (body) {
  final List<Object?> list => [for (final e in list) item(e)],
  _ => throw const DecodeException('not a list'),
};

CommunityPage<MemberComment> decodeMemberCommentPage(Object? body) =>
    _page(body, decodeMemberComment);

CommunityPage<Author> decodeAuthorPage(Object? body) =>
    _page(body, decodeAuthor);

// The member page of the caller (D-99): My Page and Edit profile.

/// The member page part of `GET /me/profile`: what Edit profile starts
/// from. The image keys, sent back unchanged, keep the current images.
@immutable
class OwnPageProfile {
  const OwnPageProfile({
    this.displayName,
    this.bio,
    this.websiteUrl,
    this.avatarUrl,
    this.bannerUrl,
    this.avatarPublicId,
    this.bannerPublicId,
  });

  final String? displayName;
  final String? bio;
  final String? websiteUrl;
  final String? avatarUrl;
  final String? bannerUrl;
  final String? avatarPublicId;
  final String? bannerPublicId;
}

OwnPageProfile decodeOwnPageProfile(Object? body) {
  final json = asJsonObject(body, 'profile');
  return OwnPageProfile(
    displayName: readOptionalString(json, 'displayName'),
    bio: readOptionalString(json, 'bio'),
    websiteUrl: readOptionalString(json, 'websiteUrl'),
    avatarUrl: readOptionalString(json, 'avatarUrl'),
    bannerUrl: readOptionalString(json, 'bannerUrl'),
    avatarPublicId: readOptionalString(json, 'avatarPublicId'),
    bannerPublicId: readOptionalString(json, 'bannerPublicId'),
  );
}

/// What `PUT /me/community-profile` takes: a replacement, every field sent;
/// null clears it (no avatar, the default banner).
@immutable
class PageProfileUpdate {
  const PageProfileUpdate({
    this.bio,
    this.websiteUrl,
    this.avatarPublicId,
    this.bannerPublicId,
  });

  /// Up to [bioMax] characters.
  final String? bio;

  /// One `https://` address of up to [linkMax] characters.
  final String? websiteUrl;
  final String? avatarPublicId;
  final String? bannerPublicId;

  static const bioMax = 300;
  static const linkMax = 200;

  /// The link rule of the server (`\s*|https://\S+`).
  static bool linkValid(String link) {
    final trimmed = link.trim();
    return trimmed.isEmpty ||
        (trimmed.length <= linkMax &&
            RegExp(r'^https://\S+$').hasMatch(trimmed));
  }

  Map<String, Object?> toJson() => {
    'bio': bio,
    'websiteUrl': websiteUrl,
    'avatarPublicId': avatarPublicId,
    'bannerPublicId': bannerPublicId,
  };
}

/// The signed form of `POST /me/profile-images/upload-signature`, in the
/// shape the storage upload takes: an image, never overwriting.
UploadForm decodeProfileImageForm(Object? body) {
  final json = asJsonObject(body, 'profile image form');
  final url = readString(json, 'uploadUrl');
  if (!url.startsWith('https://')) {
    throw const DecodeException('uploadUrl must be https');
  }
  return UploadForm(
    uploadUrl: url,
    apiKey: readString(json, 'apiKey'),
    timestamp: _int(json, 'timestamp'),
    signature: readString(json, 'signature'),
    publicId: readString(json, 'publicId'),
    allowedFormats: [
      for (final f in _list(json, 'allowedFormats'))
        switch (f) {
          final String format => format.toLowerCase(),
          _ => throw const DecodeException('allowedFormats holds a non-string'),
        },
    ],
    overwrite: false,
    kind: MediaKind.image,
    maxBytes: _int(json, 'maxBytes'),
  );
}
