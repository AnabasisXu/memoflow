import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:memos_flutter_app/data/api/memos_api.dart';
import 'package:memos_flutter_app/data/models/instance_profile.dart';
import 'package:memos_flutter_app/features/review/random_walk_models.dart';
import 'package:memos_flutter_app/features/review/random_walk_providers.dart';
import 'package:memos_flutter_app/state/tags/tag_color_lookup.dart';

void main() {
  group('collectExploreRandomWalkEntries', () {
    test('includes creatorRef and creatorFallback for explore memos', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        if (request.uri.path != '/api/v1/memos') {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
          return;
        }

        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode({
            'memos': [
              {
                'name': 'memos/explore-1',
                'creator': 'users/alice',
                'content': 'Explore memo',
                'visibility': 'PUBLIC',
                'pinned': false,
                'state': 'NORMAL',
                'createTime': DateTime.utc(2024, 1, 1, 8).toIso8601String(),
                'updateTime': DateTime.utc(2024, 1, 1, 8).toIso8601String(),
                'tags': <String>[],
                'attachments': <Object>[],
              },
            ],
            'nextPageToken': '',
          }),
        );
        await request.response.close();
      });

      final baseUrl = Uri.parse('http://127.0.0.1:${server.port}/');
      final api = MemosApi.unauthenticated(
        baseUrl,
        instanceProfile: InstanceProfile(
          version: '0.26.1',
          mode: 'prod',
          instanceUrl: baseUrl.toString(),
          owner: 'tester',
        ),
      );

      final entries = await collectExploreRandomWalkEntries(
        api: api,
        query: RandomWalkQuery(
          source: RandomWalkSourceScope.exploreMemos,
          selectedTagKeys: const [],
          dateStartSec: null,
          dateEndSecExclusive: null,
          sampleLimit: 10,
          sampleSeed: 7,
        ),
        tagColors: TagColorLookup(const []),
        includeProtected: false,
      );

      expect(entries, hasLength(1));
      expect(entries.single.memoOrigin, RandomWalkMemoOrigin.explore);
      expect(entries.single.creatorRef, 'users/alice');
      expect(entries.single.creatorFallback, 'alice');
    });
  });

}


