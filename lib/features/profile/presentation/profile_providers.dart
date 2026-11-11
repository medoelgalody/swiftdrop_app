import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/providers.dart';
import '../../../core/errors/app_exception.dart';
import '../data/profile_photo_store.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';
import '../domain/profile.dart';

final profileProvider = FutureProvider.autoDispose<UserProfile>(
  (ref) => ref.watch(profileRepositoryProvider).getProfile(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(preferencesStoreProvider)),
);

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._repository) : super(_repository.load());

  final SettingsRepository _repository;

  Future<void> save(AppSettings settings) async {
    await _repository.save(settings);
    state = settings;
  }

  Future<void> reset() async {
    await _repository.reset();
    state = const AppSettings();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(ref.watch(settingsRepositoryProvider)),
);

final profilePhotoStoreProvider = Provider<ProfilePhotoStore>(
  (ref) => ProfilePhotoStore(ref.watch(preferencesStoreProvider)),
);

/// The photo is keyed by email so two accounts on the same device never share
/// an avatar.
final profilePhotoProvider =
    AsyncNotifierProvider.family<ProfilePhotoController, Uint8List?, String>(
  ProfilePhotoController.new,
);

class ProfilePhotoController extends FamilyAsyncNotifier<Uint8List?, String> {
  static const _maxBytes = 5 * 1024 * 1024;

  @override
  Future<Uint8List?> build(String email) async =>
      ref.watch(profilePhotoStoreProvider).read(email);

  Future<bool> pickFromGallery() => _pick(ImageSource.gallery);

  Future<bool> takePhoto() => _pick(ImageSource.camera);

  Future<bool> remove() async {
    await ref.read(profilePhotoStoreProvider).remove(arg);
    state = const AsyncData(null);
    return true;
  }

  Future<bool> _pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    if (picked == null) return false;

    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      throw AppException(ErrorKind.validation,
          'That image could not be read. Try another one.');
    }
    if (bytes.length > _maxBytes) {
      throw AppException(
          ErrorKind.validation, 'Please choose an image smaller than 5 MB.');
    }

    await ref.read(profilePhotoStoreProvider).save(arg, bytes);
    state = AsyncData(bytes);
    return true;
  }
}
