import 'package:application/features/anibla/data/middle_models/request/animes_query.dart';
import 'package:application/features/anibla/data/models/data/history_item.dart';
import 'package:application/shared/mixins/safe_call.dart';
import 'package:application/shared/models/api_response.dart';
import 'package:application/core/resources/cache_entry.dart';
import 'package:application/features/anibla/data/enums/media_type.dart';
import 'package:application/features/anibla/data/models/local/saved_anime.dart';
import 'package:application/features/anibla/data/models/main/anime.dart';
import 'package:application/features/anibla/data/middle_models/response/big_response.dart';
import 'package:application/features/anibla/data/source/local/saved_ids_local.dart';
import 'package:application/features/anibla/data/source/network/anime_api.dart';
import 'package:application/features/anibla/data/source/local/history_local.dart';
import 'package:application/core/network/errors/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:retrofit/retrofit.dart';

class AnimeRepository with SafeCall {
  final AnimeApi _animeApi;
  final HistoryLocal _historyLocal;
  final SavedLocal _savedLocal;
  AnimeRepository(this._animeApi, this._historyLocal, this._savedLocal);

  final Map<String, CacheEntry<Anime>> _cache = {};

  Future<Either<Failure, Anime>> getSerie(MediaType type, String slug) => safeCall(() async {
    final cached = _cache[slug];
    if (cached != null && !cached.isExpired) return cached.data;
    final httpResponse = await _animeApi.getSerie(type.jsonValue, slug);
    if (httpResponse.data.success) {
      final data = httpResponse.data.data.copyWith(type: type);
      _cache[slug] = CacheEntry(data);
      await _historyLocal.saveToHistory(httpResponse.data.data);
      return data;
    }
    throw httpResponse.response;
  });

  Future<Either<Failure, BigResponse<Anime>>> getHomeAnimes(AnimesQuery query) =>
      safeHttpCall(() => _animeApi.getHomeAnimes(query));

  Future<Either<Failure, bool>> saveMedia(String id, MediaType type) => safeCall(() async {
    late HttpResponse<ApiResponse> response;
    if (type.isSerie) response = await _animeApi.saveSeries({"media": id});
    if (type.isMovie) response = await _animeApi.saveMovies({"media": id});
    if (response.data.success) {
      await _savedLocal.saveMedia(id);
      return true;
    }
    throw response.response;
  });

  Future<Either<Failure, bool>> unsaveMedia(String id, MediaType type) => safeCall(() async {
    late HttpResponse<ApiResponse> response;
    if (type.isSerie) response = await _animeApi.unsaveSeries(id);
    if (type.isMovie) response = await _animeApi.unsaveMovies(id);
    if (response.data.success) {
      await _savedLocal.unsaveMedia(id);
      return true;
    }
    throw ExceptionMapper.mapResponseToDio(response.response);
  });

  Future<Either<Failure, SavedAnimes>> getSaveMedias() => safeCall(() async {
    final movieRes = await _animeApi.getSavedMovies();
    final serieRes = await _animeApi.getSavedSeries();
    final movies = movieRes.data.data.map((e) => e.anime).toList();
    final series = serieRes.data.data.map((e) => e.anime).toList();
    await _savedLocal.fullChange((movies + series).map((e) => e.id).toList());

    return SavedAnimes(movies: movies, series: series);
  });

  Future<Either<Failure, List<HistoryItem>>> getWatchHistory() => safeCall(() async {
    final resp = await _animeApi.getWatchHistory();
    return resp.data.data.items;
  });

  Future<Either<Failure, BigResponse<Anime>>> getAnimes(AnimesQuery req) =>
      safeHttpCall(() => _animeApi.getMedias(req.type, req));
}
