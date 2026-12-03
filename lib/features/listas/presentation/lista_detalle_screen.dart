import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import 'listas_view_model.dart';

class ListaDetalleScreen extends StatefulWidget {
  final int listaId;

  const ListaDetalleScreen({super.key, required this.listaId});

  @override
  State<ListaDetalleScreen> createState() => _ListaDetalleScreenState();
}

class _ListaDetalleScreenState extends State<ListaDetalleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ListasViewModel>().cargarDetalleLista(widget.listaId);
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
        title: Text('Detalle Lista #${widget.listaId}'),
        actions: [
          if (vm.selectedLista != null)
            IconButton(
              tooltip: 'Editar lista electoral',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/listas/editar/${widget.listaId}'),
            ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 680,
        child: _buildBody(context, vm),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ListasViewModel vm) {
    if (vm.isLoadingDetail) {
      return const LoadingView(message: 'Cargando información de la lista...');
    }

    if (vm.detailError != null) {
      return ErrorRetryView(
        message: vm.detailError!,
        onRetry: () => vm.cargarDetalleLista(widget.listaId),
      );
    }

    final lista = vm.selectedLista;
    if (lista == null) {
      return const EmptyView(title: 'Lista no encontrada');
    }

    final accentColor = _parseHexColor(
      lista.color,
      Theme.of(context).colorScheme.primary,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                if (lista.logo.trim().startsWith('http'))
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      lista.logo.trim(),
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _NumeroBadge(
                        numero: lista.numero,
                        accentColor: accentColor,
                      ),
                    ),
                  )
                else
                  _NumeroBadge(
                    numero: lista.numero,
                    accentColor: accentColor,
                  ),
                const SizedBox(height: 14),
                Text(
                  lista.nombre,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(
                    lista.estado ? 'Lista Habilitada' : 'Lista Inhabilitada',
                  ),
                ),
              ],
            ),
          ),
          if ((lista.presidente != null && lista.presidente!.isNotEmpty) ||
              (lista.vicepresidente != null &&
                  lista.vicepresidente!.isNotEmpty)) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Binomio Directivo',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    if (lista.presidente != null &&
                        lista.presidente!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(lista.presidente!),
                        subtitle: const Text('Presidente/a'),
                      ),
                    ],
                    if (lista.vicepresidente != null &&
                        lista.vicepresidente!.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading:
                            const CircleAvatar(child: Icon(Icons.person_outline)),
                        title: Text(lista.vicepresidente!),
                        subtitle: const Text('Vicepresidente/a'),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Plan de Trabajo / Propuesta',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    (lista.descripcion != null &&
                            lista.descripcion!.trim().isNotEmpty)
                        ? lista.descripcion!
                        : 'Esta lista aún no ha registrado una descripción detallada.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumeroBadge extends StatelessWidget {
  final int numero;
  final Color accentColor;

  const _NumeroBadge({required this.numero, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 34,
      backgroundColor: Colors.white,
      child: Text(
        '$numero',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: accentColor,
        ),
      ),
    );
  }
}