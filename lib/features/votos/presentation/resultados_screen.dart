import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'votos_view_model.dart';

class ResultadosScreen extends StatefulWidget {
  const ResultadosScreen({super.key});

  @override
  State<ResultadosScreen> createState() => _ResultadosScreenState();
}

class _ResultadosScreenState extends State<ResultadosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VotosViewModel>().cargarDatosVotacion();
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
    final vm = context.watch<VotosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultados y Escrutinio'),
        actions: [
          IconButton(
            tooltip: 'Actualizar escrutinio',
            icon: const Icon(Icons.refresh),
            onPressed: vm.isLoading ? null : () => vm.cargarDatosVotacion(),
          ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 820,
        child: _buildBody(context, vm),
      ),
    );
  }

  Widget _buildBody(BuildContext context, VotosViewModel vm) {
    if (vm.isLoading) {
      return const LoadingView(
        message: 'Calculando escrutinio desde Supabase...',
      );
    }

    if (vm.errorMessage != null) {
      return ErrorRetryView(
        message: vm.errorMessage!,
        onRetry: vm.cargarDatosVotacion,
      );
    }

    final conteo = vm.conteoPorLista;
    final listasOrdenadas = List<ListaElectoral>.from(vm.listasActivas)
      ..sort((a, b) {
        final votosB = conteo[b.id] ?? 0;
        final votosA = conteo[a.id] ?? 0;
        if (votosB != votosA) return votosB.compareTo(votosA);
        return a.numero.compareTo(b.numero);
      });

    return RefreshIndicator(
      onRefresh: vm.cargarDatosVotacion,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ResultadosResumenSection(vm: vm),
          const SizedBox(height: 16),
          _VotosPorListaSection(
            listasOrdenadas: listasOrdenadas,
            conteoPorLista: conteo,
            totalVotos: vm.totalVotos,
            totalVotosNulos: vm.totalVotosNulos,
            parseHexColor: _parseHexColor,
          ),
        ],
      ),
    );
  }
}

class _ResultadosResumenSection extends StatelessWidget {
  final VotosViewModel vm;

  const _ResultadosResumenSection({required this.vm});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final participacionStr =
        '${vm.porcentajeParticipacion.toStringAsFixed(1)}%';

    return Card(
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  'Resumen General del Proceso',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    label: 'Votos Emitidos',
                    value: '${vm.totalVotos}',
                    icon: Icons.how_to_vote_outlined,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiTile(
                    label: 'Opciones Activas',
                    value: '${vm.listasActivas.length + 1}',
                    icon: Icons.ballot_outlined,
                    color: colors.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    label: 'Participación',
                    value: participacionStr,
                    icon: Icons.pie_chart_outline,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiTile(
                    label: 'Abstención',
                    value: '${vm.abstencion} / ${vm.totalPadronActivo}',
                    icon: Icons.person_off_outlined,
                    color: Colors.orange.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: vm.totalPadronActivo == 0
                    ? 0
                    : (vm.totalVotos / vm.totalPadronActivo).clamp(0.0, 1.0),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _VotosPorListaSection extends StatelessWidget {
  final List<ListaElectoral> listasOrdenadas;
  final Map<int, int> conteoPorLista;
  final int totalVotos;
  final int totalVotosNulos;
  final Color Function(String hex, Color fallback) parseHexColor;

  const _VotosPorListaSection({
    required this.listasOrdenadas,
    required this.conteoPorLista,
    required this.totalVotos,
    required this.totalVotosNulos,
    required this.parseHexColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final nuloRatio = totalVotos == 0 ? 0.0 : totalVotosNulos / totalVotos;
    final nuloPct = (nuloRatio * 100).toStringAsFixed(1);

    return Card(
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Votos por Lista Electoral',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 14),
            if (listasOrdenadas.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No existen listas electorales activas.'),
              )
            else
              ...List.generate(listasOrdenadas.length, (index) {
                final lista = listasOrdenadas[index];
                final votos = conteoPorLista[lista.id] ?? 0;
                final ratio = totalVotos == 0 ? 0.0 : votos / totalVotos;
                final pct = (ratio * 100).toStringAsFixed(1);
                final accent = parseHexColor(lista.color, colors.primary);
                final esPrimero = index == 0 && votos > 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: esPrimero
                        ? accent.withValues(alpha: 0.08)
                        : colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: esPrimero
                          ? accent
                          : colors.outlineVariant.withValues(alpha: 0.5),
                      width: esPrimero ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: accent,
                            child: Text(
                              'L${lista.numero}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        lista.nombre,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (esPrimero)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Text(
                                          '1° Lugar',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (lista.presidente != null &&
                                    lista.presidente!.trim().isNotEmpty)
                                  Text(
                                    'Pres.: ${lista.presidente}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$votos votos',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$pct%',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: ratio.clamp(0.0, 1.0),
                          minHeight: 9,
                          color: accent,
                          backgroundColor: accent.withValues(alpha: 0.18),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Votos Nulos',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text('$totalVotosNulos votos ($nuloPct%)'),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: nuloRatio.clamp(0.0, 1.0),
                minHeight: 8,
                color: colors.outline,
                backgroundColor: colors.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}