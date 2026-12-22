import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/store/store_select_screen.dart';
import 'providers.dart';

const _authPages = {'/login', '/register'};

/// Where to send the user, or null to stay on [location].
String? appRedirect({
  required bool loggedIn,
  required String? activeStoreId,
  required String location,
  bool loading = false,
}) {
  if (loading) return location == '/splash' ? null : '/splash';
  if (!loggedIn) return _authPages.contains(location) ? null : '/login';
  if (activeStoreId == null) return location == '/store' ? null : '/store';
  if (_authPages.contains(location) || location == '/splash') return '/';
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(appUserProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final user = auth.value;
      final appUser = ref.read(appUserProvider);
      final loading = auth.isLoading || (user != null && appUser.isLoading);
      return appRedirect(
        loggedIn: user != null,
        activeStoreId: appUser.value?.activeStoreId,
        location: state.matchedLocation,
        loading: loading,
      );
    },
    routes: [
      GoRoute(
          path: '/splash',
          builder: (_, _) =>
              const Scaffold(body: Center(child: CircularProgressIndicator()))),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/store', builder: (_, _) => const StoreSelectScreen()),
      ...appRoutes,
    ],
  );
});

/// Routes of the signed-in part of the app (debtors, reports, settings).
final List<RouteBase> appRoutes = [
  GoRoute(path: '/', builder: (_, _) => const Scaffold()),
];
