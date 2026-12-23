import '../entities/app_update.dart';

/// Source of the latest published app release.
abstract interface class UpdateRepository {
  /// Fetches the latest release; throws when the manifest is unreachable or
  /// malformed.
  Future<AppUpdate> fetchLatest();
}
