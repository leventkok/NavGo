import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/data/auth_session.dart';
import 'package:navgo_mobile/data/auth_token_store.dart';
import 'package:navgo_mobile/data/session_repository.dart';
import 'package:navgo_mobile/views/auth/auth_view.dart';
import 'package:navgo_mobile/views/explore/explore_view.dart';
import 'package:navgo_mobile/views/onboarding/onboarding_view.dart';
import 'package:navgo_mobile/views/plan/plan_view.dart';
import 'package:navgo_mobile/views/profile/profile_view.dart';
import 'package:navgo_mobile/views/route_map/route_map_args.dart';
import 'package:navgo_mobile/views/route_map/route_map_view.dart';
import 'package:navgo_mobile/views/splash/splash_view.dart';
import 'package:navgo_mobile/views/trips/create_route_view.dart';
import 'package:navgo_mobile/views/trips/itinerary_detail_view.dart';
import 'package:navgo_mobile/views/trips/trips_view.dart';
import 'package:navgo_mobile/widgets/navgo_shell.dart';

class NavGoRoutes {
  static const splash = '/';
  static const auth = '/auth';
  static const onboarding = '/onboarding';
  static const plan = '/plan';
  static const trips = '/trips';
  static const explore = '/explore';
  static const profile = '/profile';

  static GoRouter createRouter(SessionRepository session) {
    return GoRouter(
      initialLocation: splash,
      refreshListenable: AuthSession.changes,
      redirect: (context, state) async {
        final loc = state.matchedLocation;
        if (loc == splash) return null;

        final token = await AuthTokenStore.readToken();
        final signedIn = token != null && token.isNotEmpty;
        final onboardingDone = session.onboardingComplete;

        if (!signedIn) {
          return loc == auth ? null : auth;
        }
        if (loc == auth) {
          return onboardingDone ? plan : onboarding;
        }
        if (!onboardingDone && loc != onboarding) return onboarding;
        if (onboardingDone && loc == onboarding) return plan;
        return null;
      },
      routes: [
        GoRoute(
          path: splash,
          builder: (context, state) => SplashView(session: session),
        ),
        GoRoute(
          path: auth,
          builder: (context, state) => AuthView(session: session),
        ),
        GoRoute(
          path: onboarding,
          builder: (context, state) => OnboardingView(session: session),
        ),
        GoRoute(
          path: '/r/:slug',
          builder: (context, state) {
            final slug = state.pathParameters['slug']!;
            return ItineraryDetailView(shareSlug: slug);
          },
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return NavGoShell(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: plan,
                  builder: (context, state) => PlanView(session: session),
                  routes: [
                    GoRoute(
                      path: 'route-map',
                      builder: (context, state) {
                        final args = state.extra as RouteMapArgs;
                        return RouteMapView(args: args);
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: trips,
                  builder: (context, state) => const TripsView(),
                  routes: [
                    GoRoute(
                      path: 'create',
                      builder: (context, state) => const CreateRouteView(),
                    ),
                    GoRoute(
                      path: 'detail/:id',
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        return ItineraryDetailView(itineraryId: id);
                      },
                    ),
                    GoRoute(
                      path: 'r/:slug',
                      builder: (context, state) {
                        final slug = state.pathParameters['slug']!;
                        return ItineraryDetailView(shareSlug: slug);
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: explore,
                  builder: (context, state) => ExploreView(session: session),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: profile,
                  builder: (context, state) => ProfileView(session: session),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
