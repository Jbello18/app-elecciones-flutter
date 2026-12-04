import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/auth_view_model.dart';
import 'package:app_elecciones_flutter/features/votos/presentation/votos_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VotosViewModel>().cargarDatosVotacion();
    });
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas salir de tu cuenta actual?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthViewModel>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final votosVm = context.watch<VotosViewModel>();
    final user = authVm.user;
    final isAdmin = user?.isAdmin ?? false;
    final puedeVerResultados = isAdmin || !votosVm.votacionesAbiertas;
    final colors = Theme.of(context).colorScheme;

    final allModules = [
      const _ModuleItem(
        title: 'Estudiantes (Padrón)',
        subtitle: 'Consultar padrón electoral, editar y habilitar votantes',
        icon: Icons.school_rounded,
        color: Colors.indigo,
        route: '/estudiantes',
        adminOnly: true,
      ),
      const _ModuleItem(
        title: 'Listas Electorales',
        subtitle: 'Gestionar listas participantes, binomios y propuestas',
        icon: Icons.ballot_rounded,
        color: Colors.teal,
        route: '/listas',
        adminOnly: true,
      ),
      const _ModuleItem(
        title: 'Candidatos',
        subtitle: 'Registrar presidente y vicepresidente por lista electoral',
        icon: Icons.how_to_reg_rounded,
        color: Colors.blue,
        route: '/candidatos',
        adminOnly: true,
      ),
      const _ModuleItem(
        title: 'Urna de Votación',
        subtitle: 'Registrar sufragios anónimos y auditoría en tiempo real',
        icon: Icons.how_to_vote_rounded,
        color: Colors.deepOrange,
        route: '/votos',
      ),
      const _ModuleItem(
        title: 'Resultados y Escrutinio',
        subtitle: 'Porcentajes de participación, abstención y conteo por lista',
        icon: Icons.bar_chart_rounded,
        color: Colors.purple,
        route: '/resultados',
        requiresClosedVotingForStudent: true,
      ),
    ];

    final modules = allModules.where((m) {
      if (m.adminOnly && !isAdmin) return false;
      if (m.requiresClosedVotingForStudent && !puedeVerResultados) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Electoral'),
        actions: [
          IconButton(
            tooltip: 'Actualizar estadísticas',
            icon: const Icon(Icons.refresh_rounded),
            onPressed:
                votosVm.isLoading ? null : () => votosVm.cargarDatosVotacion(),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded),
            onPressed: authVm.isLoading ? null : () => _confirmLogout(context),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: RefreshIndicator(
          onRefresh: votosVm.cargarDatosVotacion,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _WelcomeElectionCard(
                  userName: user?.fullName,
                  userEmail: user?.email ?? '',
                  roleLabel: isAdmin ? 'Administrador' : 'Estudiante',
                  votacionesAbiertas: votosVm.votacionesAbiertas,
                  colors: colors,
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 14),
                  Card(
                    child: SwitchListTile(
                      secondary: Icon(
                        votosVm.votacionesAbiertas
                            ? Icons.lock_open_rounded
                            : Icons.lock_rounded,
                        color: votosVm.votacionesAbiertas
                            ? Colors.green
                            : Colors.red,
                      ),
                      title: const Text('Estado de la votación'),
                      subtitle: Text(
                        votosVm.votacionesAbiertas
                            ? 'Abierta (resultados ocultos para estudiantes)'
                            : 'Cerrada (resultados visibles para todos)',
                      ),
                      value: votosVm.votacionesAbiertas,
                      onChanged: votosVm.setVotacionesAbiertas,
                    ),
                  ),
                ] else if (votosVm.votacionesAbiertas) ...[
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.info_outline_rounded,
                        color: colors.primary,
                      ),
                      title: const Text('Resultados en reserva'),
                      subtitle: const Text(
                        'Podrás consultar el escrutinio cuando el administrador cierre las votaciones.',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Resumen en Vivo',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (votosVm.isLoading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _DashboardStatisticsGrid(votosVm: votosVm),
                const SizedBox(height: 24),
                Text(
                  'Módulos del Sistema',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 650;
                    if (isWide) {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.3,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: modules.length,
                        itemBuilder: (_, i) => _ModuleCard(item: modules[i]),
                      );
                    }

                    return Column(
                      children: modules
                          .map(
                            (m) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ModuleCard(item: m),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeElectionCard extends StatelessWidget {
  final String? userName;
  final String userEmail;
  final String roleLabel;
  final bool votacionesAbiertas;
  final ColorScheme colors;

  const _WelcomeElectionCard({
    required this.userName,
    required this.userEmail,
    required this.roleLabel,
    required this.votacionesAbiertas,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  child: const Icon(Icons.verified_user_rounded),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName?.isNotEmpty == true
                            ? 'Bienvenido, $userName'
                            : 'Sesión activa',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colors.onPrimaryContainer,
                                ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userEmail,
                        style: TextStyle(color: colors.onPrimaryContainer),
                      ),
                      const SizedBox(height: 6),
                      Chip(
                        label: Text('Rol: $roleLabel'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: votacionesAbiertas ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      votacionesAbiertas
                          ? 'Proceso Electoral Activo • Sincronizado con Supabase'
                          : 'Votaciones Cerradas • Escrutinio Disponible',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardStatisticsGrid extends StatelessWidget {
  final VotosViewModel votosVm;

  const _DashboardStatisticsGrid({required this.votosVm});

  @override
  Widget build(BuildContext context) {
    final stats = [
      _StatData(
        label: 'Empadronados',
        value: '${votosVm.totalPadronActivo}',
        icon: Icons.groups_rounded,
        color: Colors.indigo,
      ),
      _StatData(
        label: 'Votos Emitidos',
        value: '${votosVm.totalVotos}',
        icon: Icons.how_to_vote_rounded,
        color: Colors.deepOrange,
      ),
      _StatData(
        label: 'Participación',
        value: '${votosVm.porcentajeParticipacion.toStringAsFixed(1)}%',
        icon: Icons.pie_chart_rounded,
        color: Colors.teal,
      ),
      _StatData(
        label: 'Listas Activas',
        value: '${votosVm.listasActivas.length}',
        icon: Icons.ballot_rounded,
        color: Colors.purple,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 4 : 2,
            childAspectRatio: isWide ? 1.55 : 1.5,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: stats.length,
          itemBuilder: (_, index) => _StatisticCard(stat: stats[index]),
        );
      },
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _StatisticCard extends StatelessWidget {
  final _StatData stat;

  const _StatisticCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: stat.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(stat.icon, color: stat.color, size: 18),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      stat.value,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: stat.color,
                          ),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              stat.label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  final bool adminOnly;
  final bool requiresClosedVotingForStudent;

  const _ModuleItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
    this.adminOnly = false,
    this.requiresClosedVotingForStudent = false,
  });
}

class _ModuleCard extends StatelessWidget {
  final _ModuleItem item;

  const _ModuleCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${item.title}. ${item.subtitle}',
      child: Card(
        elevation: 1.5,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(item.route),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(item.icon, color: item.color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}