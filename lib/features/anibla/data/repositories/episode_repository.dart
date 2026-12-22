import 'package:application/core/resources/cache_entry.dart';
import 'package:application/features/anibla/data/models/main/episode.dart';
import 'package:application/features/anibla/data/models/data/video.dart';
import 'package:application/features/anibla/data/source/network/episode_api.dart';
import 'package:application/features/anibla/data/source/network/video_api.dart';
import 'package:application/features/player/data/source/local/downloads.dart';
import 'package:application/core/network/errors/failure.dart';
import 'package:application/shared/mixins/safe_call.dart';
import 'package:dartz/dartz.dart';

class EpisodeRepository with SafeCall {
  final EpisodeApi episodeApi;
  final VideoApi videoApi;
  final DownloadsLocal downloadsLocal;
  EpisodeRepository(this.episodeApi, this.videoApi, this.downloadsLocal);

  final Map<String, CacheEntry<List<Episode>>> _cache = {};

  Future<Either<Failure, List<Episode>>> getEpisodes(String animeSlug, String seasonSlug) => safeCall(() async {
    final cache = _cache[animeSlug];
    if (cache != null && !cache.isExpired) return cache.data;
    final httResponse = await episodeApi.getEpisodes(animeSlug, seasonSlug);
    if (!httResponse.data.success) throw ExceptionMapper.mapResponseToDio(httResponse.response);
    final data = httResponse.data.data;
    _cache[animeSlug] = CacheEntry(data);
    return data;
  });

  Future<Either<Failure, Video>> getVideo(String path) => safeHttpCall(() => videoApi.getVideo(path));

  Future<Either<Failure, List<Episode>>> getDownloadedEpisodes() => throw UnimplementedError();
}
