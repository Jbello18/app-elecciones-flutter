import 'package:go_router/go_router.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/auth_view_model.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/login_screen.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/register_screen.dart';
import 'package:app_elecciones_flutter/features/estudiantes/presentation/estudiantes_screen.dart';
import 'package:app_elecciones_flutter/features/listas/presentation/lista_detalle_screen.dart';
import 'package:app_elecciones_flutter/features/listas/presentation/listas_screen.dart';
import 'package:app_elecciones_flutter/features/votos/presentation/votacion_screen.dart';
import 'home_screen.dart';

class AppRouter {
  static GoRouter createRouter(AuthViewModel authViewModel) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authViewModel,
      redirect: (context, state) {
        final isLoggedIn = authViewModel.isAuthenticated;
        final location = state.matchedLocation;
        final isAuthRoute = location == '/login' || location == '/register';

        // Protección de rutas privadas: redirige a /login si no hay sesión
        if (!isLoggedIn && !isAuthRoute) {
          return '/login';
        }
        // Si ya tiene sesión activa, redirige al panel principal
        if (isLoggedIn && isAuthRoute) {
          return '/';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (_, __) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (_, __) => const HomeScreen(),
        ),
        GoRoute(
          path: '/estudiantes',
          builder: (_, __) => const EstudiantesScreen(),
        ),
        GoRoute(
          path: '/listas',
          builder: (_, __) => const ListasScreen(),
        ),
        GoRoute(
          path: '/listas/:id',
          builder: (_, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return ListaDetalleScreen(listaId: id);
          },
        ),
        GoRoute(
          path: '/votos',
          builder: (_, __) => const VotacionScreen(),
        ),
      ],
    );
  }
}