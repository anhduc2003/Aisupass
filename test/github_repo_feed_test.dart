import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('empty feed has no pages and no error', () {
    const GithubRepoFeed feed = GithubRepoFeed.empty();

    expect(feed.repos, isEmpty);
    expect(feed.page, 0);
    expect(feed.hasMore, isFalse);
    expect(feed.loadingMore, isFalse);
    expect(feed.loadMoreError, isNull);
  });

  test('copyWith keeps the previous load error unless it is replaced', () {
    const GithubRepoFeed feed = GithubRepoFeed(
      repos: <GithubRepo>[],
      page: 2,
      hasMore: true,
      loadMoreError: 'boom',
    );

    expect(feed.copyWith(loadingMore: true).loadMoreError, 'boom');
    expect(feed.copyWith(hasMore: false).loadMoreError, 'boom');
    expect(feed.copyWith(loadMoreError: 'next').loadMoreError, 'next');
    expect(feed.copyWith(loadMoreError: null).loadMoreError, isNull);
  });
}
