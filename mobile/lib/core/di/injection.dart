import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/network/api_client.dart';
import 'package:tarag/core/network/connectivity_monitor.dart';
import 'package:tarag/core/offline/cache_then_network.dart';
import 'package:tarag/core/offline/gps_queue.dart';
import 'package:tarag/core/offline/outbox_processor.dart';
import 'package:tarag/core/offline/outbox_store.dart';
import 'package:tarag/core/offline/sync_coordinator.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/core/storage/secure_token_store.dart';
import 'package:tarag/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:tarag/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:tarag/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:tarag/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:tarag/features/catalog/domain/usecases/get_destination.dart';
import 'package:tarag/features/catalog/domain/usecases/list_destinations.dart';
import 'package:tarag/features/catalog/presentation/bloc/destination_detail_bloc.dart';
import 'package:tarag/features/catalog/presentation/cubit/catalog_list_cubit.dart';
import 'package:tarag/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tarag/features/auth/domain/repositories/auth_repository.dart';
import 'package:tarag/features/auth/domain/usecases/register_account.dart';
import 'package:tarag/features/auth/domain/usecases/request_password_reset.dart';
import 'package:tarag/features/auth/domain/usecases/reset_password.dart';
import 'package:tarag/features/auth/domain/usecases/restore_session.dart';
import 'package:tarag/features/auth/domain/usecases/sign_in.dart';
import 'package:tarag/features/auth/domain/usecases/sign_out.dart';
import 'package:tarag/features/auth/domain/usecases/sync_onboarding_draft.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/leaderboards/data/datasources/leaderboards_local_data_source.dart';
import 'package:tarag/features/whats_next/data/datasources/whats_next_local_data_source.dart';
import 'package:tarag/features/whats_next/data/datasources/whats_next_remote_data_source.dart';
import 'package:tarag/features/whats_next/data/repositories/whats_next_repository_impl.dart';
import 'package:tarag/features/whats_next/domain/repositories/whats_next_repository.dart';
import 'package:tarag/features/whats_next/domain/usecases/whats_next_usecases.dart';
import 'package:tarag/features/whats_next/presentation/pages/whats_next_page.dart';
import 'package:tarag/features/leaderboards/data/datasources/leaderboards_remote_data_source.dart';
import 'package:tarag/features/leaderboards/data/repositories/leaderboards_repository_impl.dart';
import 'package:tarag/features/leaderboards/domain/repositories/leaderboards_repository.dart';
import 'package:tarag/features/leaderboards/domain/usecases/leaderboard_usecases.dart';
import 'package:tarag/features/leaderboards/presentation/cubit/leaderboard_cubit.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:tarag/features/track_records/data/datasources/track_records_local_data_source.dart';
import 'package:tarag/features/track_records/data/datasources/track_records_remote_data_source.dart';
import 'package:tarag/features/track_records/data/repositories/track_records_repository_impl.dart';
import 'package:tarag/features/track_records/domain/repositories/track_records_repository.dart';
import 'package:tarag/features/track_records/domain/services/location_service.dart';
import 'package:tarag/features/track_records/domain/usecases/track_record_usecases.dart';
import 'package:tarag/features/track_records/presentation/bloc/check_in_bloc.dart';
import 'package:tarag/features/track_records/presentation/cubit/track_records_cubit.dart';
import 'package:tarag/features/community_sites/data/datasources/community_site_local_data_source.dart';
import 'package:tarag/features/community_sites/data/datasources/community_site_remote_data_source.dart';
import 'package:tarag/features/community_sites/data/repositories/community_site_repository_impl.dart';
import 'package:tarag/features/community_sites/domain/repositories/community_site_repository.dart';
import 'package:tarag/features/community_sites/domain/usecases/community_site_usecases.dart';
import 'package:tarag/features/community_sites/presentation/cubit/community_sites_cubit.dart';
import 'package:tarag/features/trail_twin/data/datasources/trail_twin_local_data_source.dart';
import 'package:tarag/features/trail_twin/data/datasources/trail_twin_remote_data_source.dart';
import 'package:tarag/features/trail_twin/data/repositories/trail_twin_repository_impl.dart';
import 'package:tarag/features/trail_twin/domain/repositories/trail_twin_repository.dart';
import 'package:tarag/features/trail_twin/domain/usecases/trail_twin_usecases.dart';
import 'package:tarag/features/trail_twin/presentation/cubit/trail_twin_cubit.dart';
import 'package:tarag/features/trip_rooms/data/datasources/trip_room_local_data_source.dart';
import 'package:tarag/features/trip_rooms/data/datasources/trip_room_remote_data_source.dart';
import 'package:tarag/features/trip_rooms/data/repositories/trip_room_repository_impl.dart';
import 'package:tarag/features/trip_rooms/domain/repositories/trip_room_repository.dart';
import 'package:tarag/features/trip_rooms/domain/usecases/trip_room_usecases.dart';
import 'package:tarag/features/trip_rooms/presentation/cubit/trip_room_cubit.dart';

final getIt = GetIt.instance;

String localApiBaseUrl() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://127.0.0.1:8000';
}

Future<void> configureDependencies({
  AppDatabase? database,
  String? baseUrl,
  http.Client? httpClient,
  SecureTokenStore? tokenStore,
}) async {
  if (getIt.isRegistered<AppDatabase>() ||
      getIt.isRegistered<ApiClient>() ||
      getIt.isRegistered<SecureTokenStore>()) {
    await getIt.reset();
  }

  getIt.registerLazySingleton<AppDatabase>(
    () => database ?? AppDatabase.open(),
  );
  getIt.registerLazySingleton<SecureTokenStore>(
    () => tokenStore ?? SecureTokenStore(),
  );
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      baseUrl: baseUrl ?? localApiBaseUrl(),
      httpClient: httpClient,
      readToken: getIt<SecureTokenStore>().read,
    ),
  );
  getIt.registerLazySingleton<ConnectivityMonitor>(ConnectivityPlusMonitor.new);
  getIt.registerLazySingleton(() => CacheThenNetwork(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => OutboxStore(getIt<AppDatabase>()));
  getIt.registerLazySingleton(() => GpsQueue(getIt<AppDatabase>()));
  getIt.registerLazySingleton(
    () => OutboxProcessor(
      store: getIt<OutboxStore>(),
      currentUserId: getIt<SecureTokenStore>().readUserId,
      send: (entry) async {
        if (entry.feature == trackRecordsFeature &&
            entry.operation == manualCheckInOperation) {
          await getIt<TrackRecordsRepositoryImpl>().syncManualEntry(entry);
          return;
        }
        throw const Failure(
          code: 'server_error',
          message: 'No outbox handler registered',
        );
      },
    ),
  );
  getIt.registerLazySingleton(
    () => SyncCoordinator(
      connectivity: getIt<ConnectivityMonitor>(),
      outbox: getIt<OutboxProcessor>(),
      gpsQueue: getIt<GpsQueue>(),
      currentUserId: getIt<SecureTokenStore>().readUserId,
      uploadGps: (capture) =>
          getIt<TrackRecordsRepositoryImpl>().uploadGpsCapture(capture),
      syncSaves: () => getIt<WhatsNextRepositoryImpl>().syncPendingSaves(),
    ),
  );
  getIt.registerLazySingleton(
    () => OnboardingLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(getIt<OnboardingLocalDataSource>()),
  );
  getIt.registerLazySingleton(
    () => LoadOnboardingDraft(getIt<OnboardingRepository>()),
  );
  getIt.registerLazySingleton(
    () => SaveOnboardingDraft(getIt<OnboardingRepository>()),
  );
  getIt.registerFactory(
    () => OnboardingCubit(
      loadDraft: getIt<LoadOnboardingDraft>(),
      saveDraft: getIt<SaveOnboardingDraft>(),
    ),
  );
  getIt.registerLazySingleton(() => AuthRemoteDataSource(getIt<ApiClient>()));
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: getIt<AuthRemoteDataSource>(),
      tokens: getIt<SecureTokenStore>(),
      onboarding: getIt<OnboardingRepository>(),
      onSignedOut: () async {
        await getIt<WhatsNextLocalDataSource>().clearUserData();
        await getIt<TrackRecordsLocalDataSource>().clearSynced();
        await getIt<LeaderboardsLocalDataSource>().clearMyRanks();
        await getIt<TripRoomLocalDataSource>().clearUserData();
        await getIt<CommunitySiteLocalDataSource>().clearDraft();
        await getIt<TrailTwinLocalDataSource>().clearUserData();
      },
    ),
  );
  getIt.registerLazySingleton(() => RestoreSession(getIt<AuthRepository>()));
  getIt.registerLazySingleton(
    () =>
        RegisterAccount(getIt<AuthRepository>(), getIt<LoadOnboardingDraft>()),
  );
  getIt.registerLazySingleton(() => SignIn(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => SignOut(getIt<AuthRepository>()));
  getIt.registerLazySingleton(
    () => SyncOnboardingDraft(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton(
    () => RequestPasswordReset(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton(() => ResetPassword(getIt<AuthRepository>()));
  getIt.registerLazySingleton(
    () => CatalogRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton(
    () => CatalogLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(
      remote: getIt<CatalogRemoteDataSource>(),
      local: getIt<CatalogLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton(
    () => ListDestinations(getIt<CatalogRepository>()),
  );
  getIt.registerLazySingleton(() => GetDestination(getIt<CatalogRepository>()));
  getIt.registerFactory(
    () => CatalogListCubit(listDestinations: getIt<ListDestinations>()),
  );
  getIt.registerFactory(
    () => DestinationDetailBloc(getDestination: getIt<GetDestination>()),
  );
  getIt.registerLazySingleton<LocationService>(StubLocationService.new);
  getIt.registerLazySingleton(
    () => TrackRecordsRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton(
    () => TrackRecordsLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton(
    () => TrackRecordsRepositoryImpl(
      remote: getIt<TrackRecordsRemoteDataSource>(),
      local: getIt<TrackRecordsLocalDataSource>(),
      outbox: getIt<OutboxStore>(),
      gpsQueue: getIt<GpsQueue>(),
      connectivity: getIt<ConnectivityMonitor>(),
      currentUserId: getIt<SecureTokenStore>().readUserId,
    ),
  );
  getIt.registerLazySingleton<TrackRecordsRepository>(
    () => getIt<TrackRecordsRepositoryImpl>(),
  );
  getIt.registerLazySingleton(
    () => LogManualVisit(getIt<TrackRecordsRepository>()),
  );
  getIt.registerLazySingleton(
    () => SubmitGpsCheckIn(getIt<TrackRecordsRepository>()),
  );
  getIt.registerLazySingleton(
    () => ListTrackRecords(getIt<TrackRecordsRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetTrackRecordStats(getIt<TrackRecordsRepository>()),
  );
  getIt.registerFactory(
    () => CheckInBloc(
      locationService: getIt<LocationService>(),
      logManualVisit: getIt<LogManualVisit>(),
      submitGpsCheckIn: getIt<SubmitGpsCheckIn>(),
    ),
  );
  getIt.registerFactory(
    () => TrackRecordsCubit(
      listTrackRecords: getIt<ListTrackRecords>(),
      getTrackRecordStats: getIt<GetTrackRecordStats>(),
    ),
  );
  getIt.registerLazySingleton(
    () => LeaderboardsRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton(
    () => LeaderboardsLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<LeaderboardsRepository>(
    () => LeaderboardsRepositoryImpl(
      remote: getIt<LeaderboardsRemoteDataSource>(),
      local: getIt<LeaderboardsLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton(
    () => GetLeaderboard(getIt<LeaderboardsRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetMyLeaderboardRank(getIt<LeaderboardsRepository>()),
  );
  getIt.registerFactory(
    () => LeaderboardCubit(
      getLeaderboard: getIt<GetLeaderboard>(),
      getMyLeaderboardRank: getIt<GetMyLeaderboardRank>(),
    ),
  );
  getIt.registerLazySingleton(
    () => WhatsNextRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton(
    () => WhatsNextLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton(
    () => WhatsNextRepositoryImpl(
      remote: getIt<WhatsNextRemoteDataSource>(),
      local: getIt<WhatsNextLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton<WhatsNextRepository>(
    () => getIt<WhatsNextRepositoryImpl>(),
  );
  getIt.registerLazySingleton(
    () => PickWhatsNext(getIt<WhatsNextRepository>()),
  );
  getIt.registerLazySingleton(
    () => FetchWhatsNextDestination(getIt<WhatsNextRepository>()),
  );
  getIt.registerLazySingleton(
    () => SaveWhatsNextDestination(getIt<WhatsNextRepository>()),
  );
  getIt.registerLazySingleton(
    () => UnsaveWhatsNextDestination(getIt<WhatsNextRepository>()),
  );
  getIt.registerLazySingleton(
    () => ListSavedDestinations(getIt<WhatsNextRepository>()),
  );
  getIt.registerFactory(
    () => WhatsNextCubit(
      pick: getIt<PickWhatsNext>(),
      fetchDestination: getIt<FetchWhatsNextDestination>(),
      save: getIt<SaveWhatsNextDestination>(),
      unsave: getIt<UnsaveWhatsNextDestination>(),
      listSaved: getIt<ListSavedDestinations>(),
    ),
  );
  getIt.registerLazySingleton(
    () => TripRoomRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton(
    () => TripRoomLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<TripRoomRepository>(
    () => TripRoomRepositoryImpl(
      remote: getIt<TripRoomRemoteDataSource>(),
      local: getIt<TripRoomLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton(
    () => GetMyTripRooms(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(() => GetTripRoom(getIt<TripRoomRepository>()));
  getIt.registerLazySingleton(
    () => CreateTripRoom(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(() => JoinTripRoom(getIt<TripRoomRepository>()));
  getIt.registerLazySingleton(() => LockTripRoom(getIt<TripRoomRepository>()));
  getIt.registerLazySingleton(
    () => CompleteTripRoom(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(
    () => CancelTripRoom(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(() => LeaveTripRoom(getIt<TripRoomRepository>()));
  getIt.registerLazySingleton(
    () => RotateTripRoomInvite(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(
    () => AddTripRoomAddon(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(
    () => SelectTripRoomAddon(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(
    () => DeselectTripRoomAddon(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(
    () => MarkTripAttendance(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(
    () => ConfirmTripAttendance(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(
    () => ReportTripMember(getIt<TripRoomRepository>()),
  );
  getIt.registerLazySingleton(() => BlockTripUser(getIt<TripRoomRepository>()));
  getIt.registerFactory(
    () => TripRoomsCubit(
      getMyRooms: getIt<GetMyTripRooms>(),
      create: getIt<CreateTripRoom>(),
      join: getIt<JoinTripRoom>(),
    ),
  );
  getIt.registerFactory(
    () => TripRoomCubit(
      getRoom: getIt<GetTripRoom>(),
      lock: getIt<LockTripRoom>(),
      complete: getIt<CompleteTripRoom>(),
      cancel: getIt<CancelTripRoom>(),
      leave: getIt<LeaveTripRoom>(),
      rotateInvite: getIt<RotateTripRoomInvite>(),
      addAddon: getIt<AddTripRoomAddon>(),
      selectAddon: getIt<SelectTripRoomAddon>(),
      deselectAddon: getIt<DeselectTripRoomAddon>(),
      markAttendance: getIt<MarkTripAttendance>(),
      confirmAttendance: getIt<ConfirmTripAttendance>(),
      report: getIt<ReportTripMember>(),
      block: getIt<BlockTripUser>(),
    ),
  );
  getIt.registerLazySingleton(
    () => CommunitySiteRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton(
    () => CommunitySiteLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<CommunitySiteRepository>(
    () => CommunitySiteRepositoryImpl(
      remote: getIt<CommunitySiteRemoteDataSource>(),
      local: getIt<CommunitySiteLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton(
    () => ListMySubmissions(getIt<CommunitySiteRepository>()),
  );
  getIt.registerLazySingleton(
    () => CheckNearbySites(getIt<CommunitySiteRepository>()),
  );
  getIt.registerLazySingleton(
    () => SubmitCommunitySite(getIt<CommunitySiteRepository>()),
  );
  getIt.registerLazySingleton(
    () => WithdrawCommunitySubmission(getIt<CommunitySiteRepository>()),
  );
  getIt.registerLazySingleton(
    () => ManageSubmissionDraft(getIt<CommunitySiteRepository>()),
  );
  getIt.registerFactory(
    () => CommunitySitesCubit(
      listMine: getIt<ListMySubmissions>(),
      checkNearby: getIt<CheckNearbySites>(),
      submit: getIt<SubmitCommunitySite>(),
      withdraw: getIt<WithdrawCommunitySubmission>(),
      draft: getIt<ManageSubmissionDraft>(),
    ),
  );
  getIt.registerLazySingleton(
    () => TrailTwinRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton(
    () => TrailTwinLocalDataSource(getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<TrailTwinRepository>(
    () => TrailTwinRepositoryImpl(
      remote: getIt<TrailTwinRemoteDataSource>(),
      local: getIt<TrailTwinLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton(
    () => LoadTrailTwin(getIt<TrailTwinRepository>()),
  );
  getIt.registerLazySingleton(
    () => UpdateTrailTwinPrivacy(getIt<TrailTwinRepository>()),
  );
  getIt.registerLazySingleton(
    () => ShareQuarterlyRecap(getIt<TrailTwinRepository>()),
  );
  getIt.registerFactory(
    () => TrailTwinCubit(
      load: getIt<LoadTrailTwin>(),
      updatePrivacy: getIt<UpdateTrailTwinPrivacy>(),
      share: getIt<ShareQuarterlyRecap>(),
    ),
  );
  getIt.registerLazySingleton(
    () => AuthBloc(
      restoreSession: getIt<RestoreSession>(),
      registerAccount: getIt<RegisterAccount>(),
      signIn: getIt<SignIn>(),
      signOut: getIt<SignOut>(),
      syncOnboarding: getIt<SyncOnboardingDraft>(),
      requestPasswordReset: getIt<RequestPasswordReset>(),
      resetPassword: getIt<ResetPassword>(),
      onboarding: getIt<OnboardingRepository>(),
    ),
  );
}
