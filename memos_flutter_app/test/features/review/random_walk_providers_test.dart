import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memos_flutter_app/core/storage_read.dart';
import 'package:memos_flutter_app/data/api/memos_api.dart';
import 'package:memos_flutter_app/data/db/app_database.dart';
import 'package:memos_flutter_app/data/models/app_preferences.dart';
import 'package:memos_flutter_app/data/models/device_preferences.dart';
import 'package:memos_flutter_app/data/models/instance_profile.dart';
import 'package:memos_flutter_app/features/review/random_walk_models.dart';
import 'package:memos_flutter_app/features/review/random_walk_providers.dart';
import 'package:memos_flutter_app/state/settings/device_preferences_provider.dart';
import 'package:memos_flutter_app/state/settings/preferences_migration_service.dart';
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

class _MemoryDevicePreferencesRepository extends DevicePreferencesRepository {
  _MemoryDevicePreferencesRepository(this._prefs)
    : super(PreferencesMigrationService(const FlutterSecureStorage()));

  DevicePreferences _prefs;

  @override
  Future<StorageReadResult<DevicePreferences>> readWithStatus() async {
    return StorageReadResult.success(_prefs);
  }

  @override
  Future<DevicePreferences> read() async => _prefs;

  @override
  Future<void> write(DevicePreferences prefs) async {
    _prefs = prefs;
  }
}

class _TestDevicePreferencesController extends DevicePreferencesController {
  _TestDevicePreferencesController(Ref ref, this._repository)
    : super(
        ref,
        _repository,
        onLoaded: () {
          ref.read(devicePreferencesLoadedProvider.notifier).state = true;
        },
      ) {
    state = _repository._prefs;
  }

  final _MemoryDevicePreferencesRepository _repository;

  @override
  Future<void> reloadFromStorage() async {
    state = _repository._prefs;
  }
}
