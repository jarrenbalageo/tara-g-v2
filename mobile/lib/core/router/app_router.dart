import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/widgets/app_shell_page.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/auth/presentation/pages/auth_gate_page.dart';
import 'package:tarag/features/auth/presentation/pages/consent_page.dart';
import 'package:tarag/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:tarag/features/auth/presentation/pages/privacy_notice_page.dart';
import 'package:tarag/features/catalog/presentation/pages/destination_detail_page.dart';
import 'package:tarag/features/auth/presentation/pages/register_page.dart';
import 'package:tarag/features/auth/presentation/pages/reset_password_page.dart';
import 'package:tarag/features/auth/presentation/pages/sign_in_page.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:tarag/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:tarag/features/track_records/presentation/pages/check_in_page.dart';
import 'package:tarag/features/track_records/presentation/pages/track_records_page.dart';
import 'package:tarag/features/community_sites/presentation/pages/community_submissions_page.dart';
import 'package:tarag/features/community_sites/presentation/pages/submit_site_page.dart';
import 'package:tarag/features/trail_twin/presentation/pages/trail_twin_page.dart';
import 'package:tarag/features/trip_rooms/presentation/pages/create_trip_room_page.dart';
import 'package:tarag/features/trip_rooms/presentation/pages/trip_room_detail_page.dart';
import 'package:tarag/features/trip_rooms/presentation/pages/trip_rooms_page.dart';

class AppRouter {
  static const home = '/';
  static const auth = '/auth';
  static const register = '/auth/register';
  static const consent = '/auth/consent';
  static const signIn = '/auth/sign-in';
  static const forgotPassword = '/auth/forgot-password';
  static const resetPassword = '/auth/reset-password';
  static const privacy = '/auth/privacy';
  static const destinations = '/destinations';
  static const trackRecords = '/track-records';
  static const trips = '/trip-rooms';
  static const tripRoomNew = '/trip-rooms/new';
  static const communitySites = '/community-sites';
  static const communitySiteNew = '/community-sites/new';
  static const trailTwin = '/trail-twin';

  static String destination(String id) => '$destinations/$id';

  static String checkIn(String id) => '$destinations/$id/check-in';

  static String tripRoom(String id) => '$trips/$id';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '';
    if (name == trackRecords) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const TrackRecordsPage(),
      );
    }
    if (name == trips) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const TripRoomsPage(),
      );
    }
    if (name == communitySites) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const CommunitySubmissionsPage(),
      );
    }
    if (name == communitySiteNew) {
      return MaterialPageRoute<bool>(
        settings: settings,
        builder: (_) => const SubmitSitePage(),
      );
    }
    if (name == trailTwin) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const TrailTwinPage(),
      );
    }
    if (name == tripRoomNew) {
      final args = settings.arguments;
      final map = args is Map ? args : const {};
      final destinationId = '${map['destinationId'] ?? ''}';
      final destinationName = '${map['destinationName'] ?? ''}';
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => CreateTripRoomPage(
          destinationId: destinationId.isEmpty ? null : destinationId,
          destinationName: destinationName.isEmpty ? null : destinationName,
        ),
      );
    }
    if (name.startsWith('$trips/')) {
      final id = Uri.decodeComponent(name.substring(trips.length + 1));
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => TripRoomDetailPage(roomId: id),
      );
    }
    if (name.startsWith('$destinations/') && name.endsWith('/check-in')) {
      final rawId = name.substring(
        destinations.length + 1,
        name.length - '/check-in'.length,
      );
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => CheckInPage(destinationId: Uri.decodeComponent(rawId)),
      );
    }
    if (name.startsWith('$destinations/')) {
      final id = Uri.decodeComponent(name.substring(destinations.length + 1));
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => DestinationDetailPage(id: id),
      );
    }
    switch (settings.name) {
      case auth:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthGatePage(),
        );
      case register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterPage(),
        );
      case consent:
        final draft = settings.arguments;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ConsentPage(
            draft: draft is RegisterDraft
                ? draft
                : const RegisterDraft(displayName: '', email: '', password: ''),
          ),
        );
      case signIn:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SignInPage(),
        );
      case forgotPassword:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ForgotPasswordPage(),
        );
      case resetPassword:
        final email = settings.arguments;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              ResetPasswordPage(email: email is String ? email : ''),
        );
      case privacy:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PrivacyNoticePage(),
        );
      case home:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const _LaunchGate(),
        );
    }
  }
}

class _LaunchGate extends StatelessWidget {
  const _LaunchGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
          case AuthStatus.submitting:
            return const Scaffold(body: SizedBox.shrink());
          case AuthStatus.authenticated:
            return const AppShellPage();
          case AuthStatus.unauthenticated:
          case AuthStatus.failure:
            return const _OnboardingLaunch();
        }
      },
    );
  }
}

class _OnboardingLaunch extends StatefulWidget {
  const _OnboardingLaunch();

  @override
  State<_OnboardingLaunch> createState() => _OnboardingLaunchState();
}

class _OnboardingLaunchState extends State<_OnboardingLaunch> {
  late final Future<OnboardingDraft?> _draft = _load();

  Future<OnboardingDraft?> _load() async {
    try {
      return await getIt<LoadOnboardingDraft>()();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<OnboardingDraft?>(
      future: _draft,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: SizedBox.shrink());
        }
        final draft = snapshot.data;
        if (draft != null && draft.completedLocally) {
          return const AuthGatePage();
        }
        return BlocProvider(
          create: (_) {
            final cubit = getIt<OnboardingCubit>();
            if (draft != null) cubit.adopt(draft);
            return cubit..restore();
          },
          child: const OnboardingPage(),
        );
      },
    );
  }
}
