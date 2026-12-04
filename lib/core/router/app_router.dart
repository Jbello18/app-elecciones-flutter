import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/auth_view_model.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/login_screen.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/register_screen.dart';
import 'package:app_elecciones_flutter/features/candidatos/presentation/candidato_form_screen.dart';
import 'package:app_elecciones_flutter/features/candidatos/presentation/candidatos_screen.dart';
import 'package:app_elecciones_flutter/features/estudiantes/presentation/estudiantes_screen.dart';
import 'package:app_elecciones_flutter/features/listas/presentation/lista_detalle_screen.dart';
import 'package:app_elecciones_flutter/features/listas/presentation/lista_electoral_form_screen.dart';
import 'package:app_elecciones_flutter/features/listas/presentation/listas_screen.dart';
import 'package:app_elecciones_flutter/features/votos/presentation/resultados_screen.dart';
import 'package:app_elecciones_flutter/features/votos/presentation/votacion_screen.dart';
import 'package:app_elecciones_flutter/features/votos/presentation/votos_view_model.dart';
import 'home_screen.dart';

class AppRouter {
  static GoRouter createRouter(
    AuthViewModel authViewModel,
    VotosViewModel votosViewModel,
  ) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: Listenable.merge([authViewModel, votosViewModel]),
      redirect: (context, state) {
        final isLoggedIn = authViewModel.isAuthenticated;
        final location = state.matchedLocation;
        final isAuthRoute = location == '/login' || location == '/register';

        if (!isLoggedIn && !isAuthRoute) {
          return '/login';
        }
        if (isLoggedIn && isAuthRoute) {
          return '/';
        }
        if (!isLoggedIn) {
          return null;
        }

        final isAdmin = authViewModel.user?.isAdmin ?? false;
        final isAdminRoute = location == '/estudiantes' ||
            location.startsWith('/listas') ||
            location.startsWith('/candidatos');

        if (isAdminRoute && !isAdmin) {
          return '/';
        }

        if (location == '/resultados' &&
            !isAdmin &&
            votosViewModel.votacionesAbiertas) {
          return '/';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (_, _) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/',
          builder: (_, _) => const HomeScreen(),
        ),
        GoRoute(
          path: '/estudiantes',
          builder: (_, _) => const EstudiantesScreen(),
        ),
        GoRoute(
          path: '/listas',
          builder: (_, _) => const ListasScreen(),
        ),
        GoRoute(
          path: '/listas/nueva',
          builder: (_, _) => const ListaElectoralFormScreen(),
        ),
        GoRoute(
          path: '/listas/editar/:id',
          builder: (_, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return ListaElectoralFormScreen(listaId: id);
          },
        ),
        GoRoute(
          path: '/listas/:id',
          builder: (_, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return ListaDetalleScreen(listaId: id);
          },
        ),
        GoRoute(
          path: '/candidatos',
          builder: (_, _) => const CandidatosScreen(),
        ),
        GoRoute(
          path: '/candidatos/nuevo',
          builder: (_, _) => const CandidatoFormScreen(),
        ),
        GoRoute(
          path: '/candidatos/editar/:id',
          builder: (_, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
            return CandidatoFormScreen(candidatoId: id);
          },
        ),
        GoRoute(
          path: '/votos',
          builder: (_, _) => const VotacionScreen(),
        ),
        GoRoute(
          path: '/resultados',
          builder: (_, _) => const ResultadosScreen(),
        ),
      ],
    );
  }
}