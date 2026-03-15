import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/contacts/presentation/screens/home_screen.dart';
import '../../features/contacts/presentation/screens/search_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuthPage = location == '/login' || location == '/register';
      final isProtectedPage =
          location == '/home' ||
          location == '/search' ||
          location == '/splash' ||
          location.startsWith('/chat/');

      if (authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading) {
        return location == '/splash' ? null : '/splash';
      }

      if (authState.isAuthenticated) {
        if (location == '/splash' || isAuthPage) {
          return '/home';
        }
        return null;
      }

      if (isProtectedPage || !isAuthPage) {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/chat/:userId',
        builder: (context, state) {
          final userId = int.parse(state.pathParameters['userId']!);
          final extra = state.extra as Map<String, dynamic>?;
          final name = (extra?['name'] as String?) ?? 'Chat';
          return ChatScreen(otherUserId: userId, otherUserName: name);
        },
      ),
    ],
  );
});
