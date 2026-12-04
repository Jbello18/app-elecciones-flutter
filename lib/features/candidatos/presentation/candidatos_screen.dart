import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import '../domain/candidato.dart';
import 'candidatos_view_model.dart';

class CandidatosScreen extends StatefulWidget {
  const CandidatosScreen({super.key});

  @override
  State<CandidatosScreen> createState() => _CandidatosScreenState();
}

class _CandidatosScreenState extends State<CandidatosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CandidatosViewModel>().cargarDatos();
    });
  }

  Future<void> _confirmarEliminar(
    CandidatosViewModel vm,
    Candidato candidato,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar candidato'),
        content: Text(
          '¿Deseas eliminar a ${candidato.nombreCompleto} (${candidato.cargo})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado != true || !mounted) return;
    final error = await vm.eliminarCandidato(candidato.id);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidato eliminado correctamente.')),
      );
    }
  }

  Color _parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final value = int.tryParse('FF$clean', radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CandidatosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Candidatos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar candidatos',
            icon: const Icon(Icons.refresh),
            onPressed: vm.isLoading ? null : () => vm.cargarDatos(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/candidatos/nuevo'),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuevo candidato'),
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            if (!vm.isLoading &&
                vm.errorMessage == null &&
                vm.listasActivas.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Todas las listas'),
                      selected: vm.filtroListaId == null,
                      onSelected: (_) => vm.setFiltroLista(null),
                    ),
                    const SizedBox(width: 8),
                    ...vm.listasActivas.map(
                      (lista) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text('Lista #${lista.numero}'),
                          selected: vm.filtroListaId == lista.id,
                          onSelected: (_) => vm.setFiltroLista(
                            vm.filtroListaId == lista.id ? null : lista.id,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(child: _buildBody(context, vm)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CandidatosViewModel vm) {
    if (vm.isLoading) {
      return const LoadingView(message: 'Consultando candidatos...');
    }

    if (vm.errorMessage != null) {
      return ErrorRetryView(
        message: vm.errorMessage!,
        onRetry: vm.cargarDatos,
      );
    }

    final lista = vm.candidatos;
    if (lista.isEmpty) {
      return EmptyView(
        title: 'Sin candidatos registrados',
        subtitle: vm.filtroListaId == null
            ? 'Registra el Presidente y Vicepresidente de cada lista.'
            : 'Esta lista electoral aún no tiene candidatos asignados.',
        icon: Icons.how_to_reg_outlined,
        onRefresh: vm.cargarDatos,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;
        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.35,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: lista.length,
            itemBuilder: (_, index) => _CandidatoCard(
              candidato: lista[index],
              accentColor: _parseHexColor(
                lista[index].listaColor,
                Theme.of(context).colorScheme.primary,
              ),
              onEdit: () =>
                  context.push('/candidatos/editar/${lista[index].id}'),
              onDelete: () => _confirmarEliminar(vm, lista[index]),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: vm.cargarDatos,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: lista.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) => _CandidatoCard(
              candidato: lista[index],
              accentColor: _parseHexColor(
                lista[index].listaColor,
                Theme.of(context).colorScheme.primary,
              ),
              onEdit: () =>
                  context.push('/candidatos/editar/${lista[index].id}'),
              onDelete: () => _confirmarEliminar(vm, lista[index]),
            ),
          ),
        );
      },
    );
  }
}

class _CandidatoCard extends StatelessWidget {
  final Candidato candidato;
  final Color accentColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CandidatoCard({
    required this.candidato,
    required this.accentColor,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final listaLabel = candidato.listaNumero != null
        ? 'Lista #${candidato.listaNumero} • ${candidato.listaNombre ?? ''}'
        : 'Lista #${candidato.listaElectoralId}';

    return Card(
      elevation: 1.2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _CandidatoAvatar(
              fotoUrl: candidato.foto,
              iniciales: candidato.iniciales,
              accentColor: accentColor,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    candidato.nombreCompleto,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      candidato.cargo,
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    listaLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Editar candidato',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Eliminar candidato',
              icon: Icon(Icons.delete_outline, color: colors.error),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _CandidatoAvatar extends StatelessWidget {
  final String fotoUrl;
  final String iniciales;
  final Color accentColor;

  const _CandidatoAvatar({
    required this.fotoUrl,
    required this.iniciales,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    if (fotoUrl.trim().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          fotoUrl.trim(),
          width: 54,
          height: 54,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackAvatar(),
        ),
      );
    }
    return _fallbackAvatar();
  }

  Widget _fallbackAvatar() {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Text(
        iniciales,
        style: TextStyle(
          color: accentColor,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}