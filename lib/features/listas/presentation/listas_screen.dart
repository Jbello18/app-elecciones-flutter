import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import '../domain/lista_electoral.dart';
import 'listas_view_model.dart';

class ListasScreen extends StatefulWidget {
  const ListasScreen({super.key});

  @override
  State<ListasScreen> createState() => _ListasScreenState();
}

class _ListasScreenState extends State<ListasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ListasViewModel>().cargarListas();
    });
  }

  Color _parseHexColor(String hex, Color fallback) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final value = int.tryParse('FF$clean', radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ListasViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listas Electorales'),
        actions: [
          IconButton(
            tooltip: 'Actualizar listas electorales',
            icon: const Icon(Icons.refresh),
            onPressed: vm.isLoading ? null : () => vm.cargarListas(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/listas/nueva'),
        icon: const Icon(Icons.add),
        label: const Text('Nueva lista'),
      ),
      body: ResponsiveBody(child: _buildBody(vm)),
    );
  }

  Widget _buildBody(ListasViewModel vm) {
    if (vm.isLoading) {
      return const LoadingView(message: 'Consultando listas participantes...');
    }

    if (vm.errorMessage != null) {
      return ErrorRetryView(
        message: vm.errorMessage!,
        onRetry: vm.cargarListas,
      );
    }

    if (vm.listas.isEmpty) {
      return EmptyView(
        title: 'No hay listas registradas',
        subtitle: 'Aún no existen listas electorales activas en el servidor.',
        icon: Icons.ballot_outlined,
        onRefresh: vm.cargarListas,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;
        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: vm.listas.length,
            itemBuilder: (_, index) => _ListaCard(
              lista: vm.listas[index],
              accentColor: _parseHexColor(
                vm.listas[index].color,
                Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: vm.cargarListas,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: vm.listas.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) => _ListaCard(
              lista: vm.listas[index],
              accentColor: _parseHexColor(
                vm.listas[index].color,
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ListaCard extends StatelessWidget {
  final ListaElectoral lista;
  final Color accentColor;

  const _ListaCard({
    required this.lista,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          'Lista número ${lista.numero}, ${lista.nombre}. Toca para ver propuesta y detalles.',
      child: Card(
        elevation: 1.5,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/listas/${lista.id}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'L${lista.numero}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        lista.nombre,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (lista.presidente != null &&
                          lista.presidente!.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Pres.: ${lista.presidente}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        lista.descripcion ?? 'Sin propuesta registrada',
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}