import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/live_api.dart';
import '../../../core/providers/core_providers.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => !ref.watch(appConfigProvider).useMockData
      ? ApiProfile(ref.watch(dioProvider))
      : ProfileRepository(ref.watch(secureStoreProvider)),
);

final profileProvider = AsyncNotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() => ref.watch(profileRepositoryProvider).load();

  Future<void> save(UserProfile profile) async {
    await ref.read(profileRepositoryProvider).save(profile);
    state = AsyncData(profile);
  }

  Future<void> clear() async {
    await ref.read(profileRepositoryProvider).clear();
    state = const AsyncData(UserProfile());
  }
}
