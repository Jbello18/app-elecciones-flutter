import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiante.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'votos_view_model.dart';

class VotacionScreen extends StatefulWidget {
  const VotacionScreen({super.key});

  @override
  State<VotacionScreen> createState() => _VotacionScreenState();
}

class _VotacionScreenState extends State<VotacionScreen> {
  Estudiante? _selectedEstudiante;
  ListaElectoral? _selectedLista;
  bool _esVotoNulo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VotosViewModel>().cargarDatosVotacion();
    });
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  Future<void> _confirmarVoto(VotosViewModel vm) async {
    if (_selectedEstudiante == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un estudiante habilitado.')),
      );
      return;
    }
    if (!_esVotoNulo && _selectedLista == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una lista o marca Voto Nulo.'),
        ),
      );
      return;
    }

    final error = await vm.emitirVoto(
      estudiante: _selectedEstudiante!,
      listaElectoralId: _selectedLista?.id,
      esVotoNulo: _esVotoNulo,
    );

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } else {
      setState(() {
        _selectedEstudiante = null;
        _selectedLista = null;
        _esVotoNulo = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Voto anónimo registrado en el servidor remoto.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VotosViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Votación y Resultados'),
        actions: [
          IconButton(
            tooltip: 'Sincronizar votos con servidor',
            icon: const Icon(Icons.refresh),
            onPressed: vm.isLoading ? null : () => vm.cargarDatosVotacion(),
          ),
        ],
      ),
      body: ResponsiveBody(child: _buildBody(context, vm)),
    );
  }

  Widget _buildBody(BuildContext context, VotosViewModel vm) {
    if (vm.isLoading) {
      return const LoadingView(
        message: 'Sincronizando urna electrónica con Supabase...',
      );
    }

    if (vm.errorMessage != null) {
      return ErrorRetryView(
        message: vm.errorMessage!,
        onRetry: vm.cargarDatosVotacion,
      );
    }

    // Asegurar que el estudiante seleccionado siga disponible tras recargar
    if (_selectedEstudiante != null &&
        !vm.estudiantesHabilitados.any((e) => e.id == _selectedEstudiante!.id)) {
      _selectedEstudiante = null;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final formWidget = _buildUrnaCard(context, vm);
        final resultadosWidget = _buildResultadosCard(context, vm);

        if (isWide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: formWidget),
                const SizedBox(width: 16),
                Expanded(child: resultadosWidget),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: vm.cargarDatosVotacion,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              formWidget,
              const SizedBox(height: 16),
              resultadosWidget,
            ],
          ),
        );
      },
    );
  }

  Widget _buildUrnaCard(BuildContext context, VotosViewModel vm) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.how_to_vote, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Registrar Sufragio (Transacción)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (vm.estudiantesHabilitados.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Todos los estudiantes habilitados ya ejercieron su voto.',
                ),
              )
            else
              DropdownButtonFormField<Estudiante>(
                initialValue: _selectedEstudiante,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Estudiante habilitado',
                  prefixIcon: Icon(Icons.person_search_outlined),
                ),
                items: vm.estudiantesHabilitados.map((est) {
                  return DropdownMenuItem(
                    value: est,
                    child: Text(
                      '${est.nombreCompleto} (${est.cedula})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: vm.isSubmitting
                    ? null
                    : (val) => setState(() => _selectedEstudiante = val),
              ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Emitir Voto Nulo'),
              subtitle: const Text('Registra papeleta anónima sin lista'),
              value: _esVotoNulo,
              onChanged: vm.isSubmitting
                  ? null
                  : (val) => setState(() {
                        _esVotoNulo = val;
                        if (val) _selectedLista = null;
                      }),
            ),
            if (!_esVotoNulo) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<ListaElectoral>(
                initialValue: _selectedLista,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Lista Electoral',
                  prefixIcon: Icon(Icons.ballot_outlined),
                ),
                items: vm.listasActivas.map((lista) {
                  return DropdownMenuItem(
                    value: lista,
                    child: Text(
                      'Lista #${lista.numero} - ${lista.nombre}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: vm.isSubmitting
                    ? null
                    : (val) => setState(() => _selectedLista = val),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: (vm.isSubmitting || vm.estudiantesHabilitados.isEmpty)
                  ? null
                  : () => _confirmarVoto(vm),
              icon: vm.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: const Text('Confirmar y Registrar Voto'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultadosCard(BuildContext context, VotosViewModel vm) {
    final conteo = vm.conteoPorLista;

    return Card(
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resultados en Tiempo Real (${vm.votos.length} votos)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...vm.listasActivas.map((lista) {
              final cantidad = conteo[lista.id] ?? 0;
              final ratio =
                  vm.votos.isEmpty ? 0.0 : cantidad / vm.votos.length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Lista #${lista.numero} - ${lista.nombre}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text('$cantidad votos'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              );
            }),
            Text(
              'Votos nulos: ${vm.totalVotosNulos}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Divider(height: 28),
            Text(
              'Registro Remoto de Papeletas (Auditoría)',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            if (vm.votos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Aún no existen votos registrados en Supabase.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: vm.votos.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, index) {
                  final voto = vm.votos[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      child: Text('#${voto.id}'),
                    ),
                    title: Text(voto.etiqueta),
                    subtitle: Text(
                      'Emitido: ${_formatDateTime(voto.fechaHora)}',
                    ),
                    trailing: const Icon(
                      Icons.verified_outlined,
                      color: Colors.green,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}