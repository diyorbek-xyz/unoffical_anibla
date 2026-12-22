import 'package:application/core/network/clients/anibla_client.dart';
import 'package:application/core/network/clients/mano_client.dart';
import 'package:application/core/network/clients/neutral_client.dart';
import 'package:application/core/network/interceptors/mano_interceptor.dart';
import 'package:application/features/anibla/data/models/main/anibla_profile.dart';
import 'package:application/features/anibla/presentation/controllers/anime_feed_controller.dart';
import 'package:application/features/anibla/presentation/controllers/comment_controller.dart';
import 'package:application/features/anibla/presentation/controllers/timer_controller.dart';
import 'package:application/features/mano/data/models/main/book.dart';
import 'package:application/features/mano/data/repository/book_repository.dart';
import 'package:application/features/mano/data/repository/mano_profile_repository.dart';
import 'package:application/features/mano/data/source/local/books_local.dart';
import 'package:application/features/mano/data/source/network/books_api.dart';
import 'package:application/features/mano/data/source/network/mano_notification_api.dart';
import 'package:application/features/mano/data/source/network/mano_profile_api.dart';
import 'package:application/features/auth/data/source/remote/mano_auth_api.dart';
import 'package:application/features/mano/presentation/controllers/book_controller.dart';
import 'package:application/features/mano/presentation/controllers/mano_profile_controller.dart';
import 'package:application/features/player/presentation/controller/player_controller.dart';
import 'package:application/features/polished/controller/media_controller.dart';
import 'package:application/features/polished/controller/media_search_controller.dart';
import 'package:application/shared/utils/utils.dart';
import 'package:application/features/anibla/data/models/data/carousel_item.dart';
import 'package:application/features/anibla/data/models/main/anime.dart';
import 'package:application/features/anibla/data/models/misc/premieres.dart';
import 'package:application/features/anibla/data/repositories/profile_repository.dart';
import 'package:application/features/anibla/data/source/local/profile_local.dart';
import 'package:application/features/anibla/data/source/local/saved_ids_local.dart';
import 'package:application/features/anibla/presentation/controllers/anime_controller.dart';
import 'package:application/features/anibla/data/source/local/search_history_local.dart';
import 'package:application/features/anibla/presentation/controllers/explore_controller.dart';
import 'package:application/features/player/data/model/service/download_models.dart';
import 'package:application/features/player/data/model/timeline_model.dart';
import 'package:application/features/player/data/services/download_service.dart';
import 'package:application/features/player/data/source/local/downloads.dart';
import 'package:application/features/player/data/source/local/timeline.dart';
import 'package:application/features/anibla/data/source/network/notifications_api.dart';
import 'package:application/features/anibla/data/source/network/plans_api.dart';
import 'package:application/features/anibla/presentation/controllers/profile_controller.dart';
import 'package:application/features/anibla/presentation/controllers/slider_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_video_caching/flutter_video_caching.dart' as video_caching;
import 'package:path_provider/path_provider.dart';
import 'package:application/features/anibla/data/repositories/anime_repository.dart';
import 'package:application/features/anibla/data/repositories/episode_repository.dart';
import 'package:application/features/anibla/data/repositories/season_repository.dart';
import 'package:application/features/anibla/data/source/network/anime_api.dart';
import 'package:application/features/anibla/data/source/network/episode_api.dart';
import 'package:application/features/anibla/data/source/network/season_api.dart';
import 'package:application/features/anibla/data/source/network/video_api.dart';
import 'package:application/features/anibla/data/repositories/comment_repository.dart';
import 'package:application/features/anibla/data/source/network/comment_api.dart';
import 'package:application/features/anibla/data/repositories/explore_repository.dart';
import 'package:application/features/anibla/data/source/local/history_local.dart';
import 'package:application/features/anibla/data/source/network/explore_api.dart';
import 'package:application/features/anibla/data/source/network/genre_api.dart';
import 'package:application/features/anibla/data/source/local/slider_local.dart';
import 'package:application/core/network/interceptors/auth_interceptor.dart';
import 'package:application/core/network/interceptors/error_interceptor.dart';
import 'package:application/features/auth/data/repository/auth_repository_impl.dart';
import 'package:application/features/auth/data/source/local/auth_storage.dart';
import 'package:application/features/auth/data/source/remote/auth_api.dart';
import 'package:application/features/auth/domain/repository/auth_repository.dart';
import 'package:application/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:application/features/anibla/data/repositories/premieres_repository.dart';
import 'package:application/features/anibla/data/source/local/premieres_local.dart';
import 'package:application/features/anibla/data/source/network/premieres_api.dart';
import 'package:application/features/anibla/data/source/network/profile_api.dart';
import 'package:application/features/anibla/data/repositories/slider_repository.dart';
import 'package:application/features/anibla/data/source/network/slider_api.dart';
import 'package:application/hive_registrar.g.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:media_kit/media_kit.dart';

final sl = GetIt.instance;

Future<void> setupHive() async {
  final cacheDir = await getApplicationCacheDirectory();
  await Hive.initFlutter("${cacheDir.path}/boxes/");
  Hive.registerAdapters();
  await Hive.deleteBoxFromDisk("cacheBox");
}

Future<void> setupMiscs() async {
  MediaKit.ensureInitialized();
  // await dotenv.load(fileName: '.env');
  await video_caching.VideoProxy.init();
  await Utils.initFullscreen();
  await initializeDateFormatting('uz');
}

Future<void> initializeDependencies() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupMiscs();
  await setupHive();

  // Open boxes;
  final calendarBox = await Hive.openBox<Premieres>("calendarBox");
  final profileBox = await Hive.openBox<AniblaProfile>("profileBox");
  final sliderBox = await Hive.openBox<CarouselItem>("sliderBox");
  final historyBox = await Hive.openBox<Anime>("historyBox");
  final timelineBox = await Hive.openBox<TimelineModel>("timelineBox");
  final downloadsBox = await Hive.openBox<DownloadTask>("downloadTaskBox");
  final savedMediaIdBox = await Hive.openBox<String>("savedMediaIdBox");
  final searchHistory = await Hive.openBox<String>("searchHistory");
  final booksBox = await Hive.openBox<Book>("booksBox");

  await Utils.closeSplashScreen();

  // Register / Setup network logic;
  sl
    ..registerSingleton<FlutterSecureStorage>(FlutterSecureStorage())
    ..registerSingleton<AuthStorage>(AuthStorageImpl(sl()));

  final errorInterceptor = ErrorInterceptor();
  final neutralClient = NeutralClient()..interceptors.add(errorInterceptor);
  sl.registerSingleton<NeutralClient>(neutralClient);

  final authInterceptor = AuthInterceptor(sl(), sl());
  final manoInterceptor = ManoInterceptor(sl(), sl());
  final aniblaClient = AniblaClient();
  final manoClient = ManoClient();
  aniblaClient.interceptors.addAll([errorInterceptor, authInterceptor]);
  manoClient.interceptors.addAll([errorInterceptor, manoInterceptor]);

  sl
    // Register local storages;
    ..registerSingleton<Box<Book>>(booksBox)
    ..registerSingleton<Box<String>>(searchHistory)
    ..registerSingleton<Box<Premieres>>(calendarBox)
    ..registerSingleton<Box<CarouselItem>>(sliderBox)
    ..registerSingleton<Box<AniblaProfile>>(profileBox)
    ..registerSingleton<Box<TimelineModel>>(timelineBox)
    ..registerSingleton<Box<DownloadTask>>(downloadsBox)
    ..registerSingleton<Box<Anime>>(historyBox, instanceName: "history")
    ..registerSingleton<Box<String>>(savedMediaIdBox, instanceName: "saved")
    // Register miscs;
    ..registerSingleton<AniblaClient>(aniblaClient)
    ..registerSingleton<ManoClient>(manoClient)
    ..registerSingleton<DotEnv>(dotenv)
    // Register remote Api Services;
    ..registerSingleton<AuthApi>(AuthApi(sl()))
    ..registerSingleton<AnimeApi>(AnimeApi(sl()))
    ..registerSingleton<GenreApi>(GenreApi(sl()))
    ..registerSingleton<VideoApi>(VideoApi(sl()))
    ..registerSingleton<PlansApi>(PlansApi(sl()))
    ..registerSingleton<BooksApi>(BooksApi(sl()))
    ..registerSingleton<SliderApi>(SliderApi(sl()))
    ..registerSingleton<SeasonApi>(SeasonApi(sl()))
    ..registerSingleton<EpisodeApi>(EpisodeApi(sl()))
    ..registerSingleton<ProfileApi>(ProfileApi(sl()))
    ..registerSingleton<CommentApi>(CommentApi(sl()))
    ..registerSingleton<ManoAuthApi>(ManoAuthApi(sl()))
    ..registerSingleton<PremieresApi>(PremieresApi(sl()))
    ..registerSingleton<ManoProfileApi>(ManoProfileApi(sl()))
    ..registerSingleton<AniblaExploreApi>(AniblaExploreApi(sl()))
    ..registerSingleton<DownloadsLocal>(DownloadsLocalImpl(sl()))
    ..registerSingleton<NotificationsApi>(NotificationsApi(sl()))
    ..registerSingleton<ManoNotificationApi>(ManoNotificationApi(sl()))
    ..registerSingleton<HlsDownloadService>(HlsDownloadService(sl(), sl()))
    // Register Local Storage Services;
    ..registerSingleton<Timeline>(TimelineImpl(sl()))
    ..registerSingleton<BooksLocal>(BooksLocalImpl(sl()))
    ..registerSingleton<SliderLocal>(SliderLocalImpl(sl()))
    ..registerSingleton<ProfileLocal>(ProfileLocalImpl(sl()))
    ..registerSingleton<PremieresLocal>(PremieresLocalImpl(sl()))
    ..registerSingleton<SearchHistoryLocal>(SearchHistoryLocalImpl(sl()))
    ..registerSingleton<SavedLocal>(SavedLocalImpl(sl(instanceName: 'saved')))
    ..registerSingleton<HistoryLocal>(HistoryLocalImpl(sl(instanceName: 'history')))
    // Register Repositories;
    ..registerLazySingleton<SeasonRepository>(() => SeasonRepository(sl()))
    ..registerLazySingleton<BookRepository>(() => BookRepository(sl(), sl()))
    ..registerLazySingleton<CommentRepository>(() => CommentRepository(sl()))
    ..registerLazySingleton<SliderRepository>(() => SliderRepository(sl(), sl()))
    ..registerLazySingleton<AnimeRepository>(() => AnimeRepository(sl(), sl(), sl()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl(), sl(), sl()))
    ..registerLazySingleton<PremieresRepository>(() => PremieresRepository(sl(), sl()))
    ..registerLazySingleton<ExploreRepository>(() => ExploreRepository(sl(), sl(), sl()))
    ..registerLazySingleton<EpisodeRepository>(() => EpisodeRepository(sl(), sl(), sl()))
    ..registerLazySingleton<ManoProfileRepository>(() => ManoProfileRepository(sl(), sl()))
    ..registerLazySingleton<ProfileRepository>(() => ProfileRepository(sl(), sl(), sl(), sl(), sl()))
    // Register State managers;
    ..registerFactory<AuthBloc>(() => AuthBloc(sl()))
    // Register Signal controllers;
    ..registerLazySingleton<BookController>(() => BookController(sl()))
    ..registerLazySingleton<TimerController>(() => TimerController(sl()))
    ..registerLazySingleton<SliderController>(() => SliderController(sl()))
    ..registerLazySingleton<ProfileController>(() => ProfileController(sl()))
    ..registerLazySingleton<PlayerController>(() => PlayerController(sl(), sl()))
    ..registerLazySingleton<AnimeFeedController>(() => AnimeFeedController(sl()))
    ..registerLazySingleton<GetVideoCallback>(() => sl<MediaController>().getVideo)
    ..registerLazySingleton<ExploreController>(() => ExploreController(sl(), sl()))
    ..registerLazySingleton<CommentController>(() => CommentController(sl(), sl()))
    ..registerFactory<MediaSearchController>(() => MediaSearchController(sl(), sl()))
    ..registerLazySingleton<AnimeController>(() => AnimeController(sl(), sl(), sl()))
    ..registerLazySingleton<MediaController>(() => MediaController(sl(), sl(), sl(), sl()))
    ..registerLazySingleton<ManoProfileController>(() => ManoProfileController(sl(), sl()));
}
