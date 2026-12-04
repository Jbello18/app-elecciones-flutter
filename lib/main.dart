import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/config/supabase_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_remote_data_source.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_view_model.dart';
import 'features/candidatos/data/candidatos_remote_data_source.dart';
import 'features/candidatos/data/candidatos_repository_impl.dart';
import 'features/candidatos/domain/candidatos_repository.dart';
import 'features/candidatos/presentation/candidatos_view_model.dart';
import 'features/estudiantes/data/estudiantes_remote_data_source.dart';
import 'features/estudiantes/data/estudiantes_repository_impl.dart';
import 'features/estudiantes/domain/estudiantes_repository.dart';
import 'features/estudiantes/presentation/estudiantes_view_model.dart';
import 'features/listas/data/listas_remote_data_source.dart';
import 'features/listas/data/listas_repository_impl.dart';
import 'features/listas/domain/listas_repository.dart';
import 'features/listas/presentation/listas_view_model.dart';
import 'features/votos/data/votos_remote_data_source.dart';
import 'features/votos/data/votos_repository_impl.dart';
import 'features/votos/domain/registrar_voto_use_case.dart';
import 'features/votos/domain/votos_repository.dart';
import 'features/votos/presentation/votos_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();

  final client = SupabaseConfig.client;

  // Capa de Datos (RemoteDataSources + Repositorios)
  final AuthRepository authRepository =
      AuthRepositoryImpl(AuthRemoteDataSource(client));
  final EstudiantesRepository estudiantesRepository =
      EstudiantesRepositoryImpl(EstudiantesRemoteDataSource(client));
  final ListasRepository listasRepository =
      ListasRepositoryImpl(ListasRemoteDataSource(client));
  final CandidatosRepository candidatosRepository =
      CandidatosRepositoryImpl(CandidatosRemoteDataSource(client));
  final VotosRepository votosRepository =
      VotosRepositoryImpl(VotosRemoteDataSource(client));

  // Capa de Dominio (Casos de uso)
  final registrarVotoUseCase = RegistrarVotoUseCase(votosRepository);

  // ViewModels y Router protegido por sesión, rol y estado de votación
  final authViewModel = AuthViewModel(authRepository);
  final votosViewModel = VotosViewModel(
    votosRepository,
    estudiantesRepository,
    listasRepository,
    registrarVotoUseCase,
  );
  final router = AppRouter.createRouter(authViewModel, votosViewModel);

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<EstudiantesRepository>.value(value: estudiantesRepository),
        Provider<ListasRepository>.value(value: listasRepository),
        Provider<CandidatosRepository>.value(value: candidatosRepository),
        Provider<VotosRepository>.value(value: votosRepository),
        ChangeNotifierProvider<AuthViewModel>.value(value: authViewModel),
        ChangeNotifierProvider<EstudiantesViewModel>(
          create: (_) => EstudiantesViewModel(estudiantesRepository),
        ),
        ChangeNotifierProvider<ListasViewModel>(
          create: (_) => ListasViewModel(listasRepository),
        ),
        ChangeNotifierProvider<CandidatosViewModel>(
          create: (_) => CandidatosViewModel(
            candidatosRepository,
            listasRepository,
          ),
        ),
        ChangeNotifierProvider<VotosViewModel>.value(value: votosViewModel),
      ],
      child: EleccionesApp(router: router),
    ),
  );
}

class EleccionesApp extends StatelessWidget {
  final GoRouter router;

  const EleccionesApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Elecciones Escolares',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}