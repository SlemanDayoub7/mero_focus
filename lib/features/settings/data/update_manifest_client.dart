import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/entities/app_update.dart';
import '../domain/repositories/update_repository.dart';

/// Fetches the static update manifest.
///
/// The website manifest is tried first; the copy attached to the latest GitHub
/// release is the fallback so update checks keep working if the website is
/// down or not redeployed yet. The manifest is tiny and cache-friendly, so the
/// app does not depend on the GitHub API (and its rate limits). Relative
/// download entries resolve against the manifest URL; entries on GitHub
/// Releases are already absolute.
class UpdateManifestClient implements UpdateRepository {
  UpdateManifestClient({
    Uri? manifestUri,
    List<Uri>? manifestUris,
    HttpClient Function()? clientFactory,
  }) : manifestUris =
           manifestUris ??
           (manifestUri != null ? <Uri>[manifestUri] : defaultManifestUris),
       _clientFactory = clientFactory ?? HttpClient.new;

  static const String _manifestUrlDefine = String.fromEnvironment(
    'UPDATE_MANIFEST_URL',
  );

  /// The primary manifest is published next to the APK on the website;
  /// `--dart-define=UPDATE_MANIFEST_URL=...` overrides the sources (used for
  /// local testing).
  static final List<Uri> defaultManifestUris = _manifestUrlDefine.isNotEmpty
      ? <Uri>[Uri.parse(_manifestUrlDefine)]
      : <Uri>[
          Uri.parse('https://merofocussite.vercel.app/downloads/latest.json'),
          Uri.parse(
            'https://github.com/SlemanDayoub7/mero_focus/releases/latest/download/latest.json',
          ),
        ];

  static const Duration _timeout = Duration(seconds: 4);

  final List<Uri> manifestUris;
  final HttpClient Function() _clientFactory;

  /// The primary manifest URL.
  Uri get manifestUri => manifestUris.first;

  @override
  Future<AppUpdate> fetchLatest() async {
    Object? lastError;
    for (final uri in manifestUris) {
      final client = _clientFactory();
      client.connectionTimeout = _timeout;
      try {
        final request = await client.getUrl(uri).timeout(_timeout);
        request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
        final response = await request.close().timeout(_timeout);
        if (response.statusCode != HttpStatus.ok) {
          throw HttpException(
            'Update manifest returned HTTP ${response.statusCode}',
            uri: uri,
          );
        }
        final body = await response
            .transform(utf8.decoder)
            .join()
            .timeout(_timeout);
        return parseAppUpdate(body, baseUri: uri);
      } catch (error) {
        lastError = error;
      } finally {
        client.close(force: true);
      }
    }
    throw lastError ?? StateError('No update manifest sources configured');
  }

  /// Parses a manifest body. Throws [FormatException] when required fields
  /// are missing or have the wrong shape.
  static AppUpdate parseAppUpdate(String body, {required Uri baseUri}) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Update manifest must be a JSON object');
    }

    final version = decoded['version'];
    if (version is! String || version.trim().isEmpty) {
      throw const FormatException('Update manifest is missing version');
    }

    final build = decoded['build'];
    if (build is! int || build <= 0) {
      throw const FormatException('Update manifest is missing build');
    }

    final mandatory = decoded['mandatory'] ?? false;
    if (mandatory is! bool) {
      throw const FormatException('Update manifest mandatory must be a bool');
    }

    final minSupportedBuild = decoded['minSupportedBuild'] ?? 0;
    if (minSupportedBuild is! int || minSupportedBuild < 0) {
      throw const FormatException(
        'Update manifest minSupportedBuild must be a positive integer',
      );
    }

    final notes = <String, String>{};
    final rawNotes = decoded['notes'];
    if (rawNotes != null) {
      if (rawNotes is! Map) {
        throw const FormatException('Update manifest notes must be an object');
      }
      for (final entry in rawNotes.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is! String || value is! String) {
          throw const FormatException(
            'Update manifest notes must map languages to text',
          );
        }
        notes[key] = value;
      }
    }

    final downloads = <String, String>{};
    final rawDownloads = decoded['downloads'];
    if (rawDownloads is! Map) {
      throw const FormatException(
        'Update manifest downloads must be an object',
      );
    }
    for (final entry in rawDownloads.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key is! String || value is! String || value.trim().isEmpty) {
        throw const FormatException(
          'Update manifest downloads must map ABIs to URLs',
        );
      }
      final resolved = baseUri.resolve(value.trim());
      if (!resolved.isScheme('https') && !resolved.isScheme('http')) {
        throw const FormatException('Update manifest download must be a URL');
      }
      downloads[key] = resolved.toString();
    }
    if (downloads.isEmpty) {
      throw const FormatException('Update manifest has no downloads');
    }

    return AppUpdate(
      version: version.trim(),
      build: build,
      mandatory: mandatory,
      minSupportedBuild: minSupportedBuild,
      notes: Map.unmodifiable(notes),
      downloads: Map.unmodifiable(downloads),
    );
  }
}
