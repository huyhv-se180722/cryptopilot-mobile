// System test (T-174): a community post published, commented, liked and
// deleted (SCR-19, SCR-20, SCR-21) against a running backend. Every step is
// read back from the server; the post is deleted at the end.
//
//   flutter test integration_test/community_test.dart -d emulator-5554 \
//     --dart-define=LOGIN_EMAIL=... --dart-define=LOGIN_PASSWORD=...

import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/features/community/data/community_api.dart';
import 'package:cryptopilot_mobile/features/community/domain/community.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/system_driver.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('community post: publish, comment, like, delete', (tester) async {
    final t = SystemDriver(tester);
    final l = t.l;
    await t.launchSignedIn();
    final community = t.container.read(communityApiProvider);
    final tag = runTag();
    final title = '$tag system test post';
    const content = 'Automated system test. It deletes itself.';

    // SCR-21: publish from the community tab.
    await t.go('/community');
    await t.push('/community/new');
    await t.typeInto('composer-title', title);
    await t.typeInto('composer-content', content);
    await t.tapKey('composer-publish');
    t.check('MSG33 shown', await t.waitFor(find.text(l.msg33), seconds: 15));
    final postId = await t.idAfter('/community/');
    t.check('post published and opened', postId != null, t.location);
    if (postId == null) t.finish();

    final published = await t.io(community.post(postId!));
    t.check(
      'server has the post as written',
      published.title == title &&
          published.text == content &&
          published.mine &&
          published.status == PostStatus.published,
      '${published.status.wire} "${published.title}"',
    );
    await t.mustSee(find.byKey(const Key('post-detail')), 'post page');

    // SCR-20: a comment.
    final remark = '$tag comment';
    await t.typeInto('comment-input', remark);
    await t.tapKey('comment-send');
    Comment? comment;
    t.check(
      'server has the comment',
      await t.serverShows(() => community.comments(postId), (page) {
        for (final c in page.items) {
          if (c.content == remark) {
            comment = c;
            return true;
          }
        }
        return false;
      }),
    );
    if (comment == null) t.finish();
    final commentId = comment!.id;
    await t.mustSee(find.byKey(Key('comment-$commentId')), 'comment shown');

    // Like the post and the comment.
    await t.scrollIn('post-detail', 'post-like');
    await t.tapKey('post-like');
    t.check(
      'server counts the like on the post',
      await t.serverShows(
        () => community.post(postId),
        (p) => p.likedByMe && p.likeCount >= 1,
      ),
    );
    await t.scrollIn('post-detail', 'comment-like-$commentId');
    await t.tapKey('comment-like-$commentId');
    t.check(
      'server counts the like on the comment',
      await t.serverShows(
        () => community.comments(postId),
        (page) => page.items.any((c) => c.id == commentId && c.likedByMe),
      ),
    );

    // Delete the comment.
    await t.scrollIn('post-detail', 'comment-menu-$commentId');
    await t.tapKey('comment-menu-$commentId');
    await t.tapKey('comment-delete-$commentId');
    await t.tapKey('confirm-delete');
    t.check(
      'server no longer shows the comment',
      await t.serverShows(
        () => community.comments(postId),
        (page) => page.items.every((c) => c.id != commentId || c.deleted),
      ),
    );

    // Delete the post: Back to the feed, gone on the server.
    await t.tapKey('post-menu');
    await t.tapKey('post-delete');
    await t.tapKey('confirm-delete');
    t.check(
      'back on the feed after the delete',
      await t.waitFor(find.byKey(const Key('community-feed'))),
      t.location,
    );
    await t.settle(1500);
    Object? outcome;
    try {
      outcome = await t.io(community.post(postId));
    } on ApiFailure catch (failure) {
      outcome = failure;
    }
    t.check(
      'server no longer serves the post',
      (outcome is ProblemFailure && outcome.problem.status == 404) ||
          (outcome is Post && outcome.status == PostStatus.deleted),
      '$outcome',
    );
    t.check('post gone from the feed', find.text(title).evaluate().isEmpty);

    t.finish();
  });
}
