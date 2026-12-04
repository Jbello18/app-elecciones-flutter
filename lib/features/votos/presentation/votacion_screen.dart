import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import 'package:app_elecciones_flutter/features/auth/presentation/auth_view_model.dart';
import 'package:app_elecciones_flutter/features/estudiantes/domain/estudiante.dart';
import 'package:app_elecciones_flutter/features/listas/domain/lista_electoral.dart';
import 'votos_view_model.dart';

class VotacionScreen extends StatefulWidget {
  const VotacionScreen({super.key});

  @override
  State<VotacionScreen> createState() => _VotacionScreenState();
}

class _VotacionScreenState extends State<VotacionScreen> {
  final TextEditingController _cedulaController = TextEditingController();
  Estudiante? _selectedEstudiante;
  Estudiante? _estudianteValidado;
  String? _validacionError;
  ListaElectoral? _selectedLista;
  bool _esVotoNulo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VotosViewModel>().cargarDatosVotacion();
    });
  }

  @override
  void dispose() {
    _cedulaController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  void _verificarCedulaEstudiante(VotosViewModel vm) {
    final cedulaIngresada = _cedulaController.text.trim();
    if (cedulaIngresada.isEmpty) {
      setState(() {
        _estudianteValidado = null;
        _validacionError = 'Ingresa tu número de cédula para validar tu voto.';
      });
      return;
    }

    Estudiante? encontrado;
    for (final est in vm.estudiantesHabilitados) {
      if (est.cedula.trim() == cedulaIngresada) {
        encontrado = est;
        break;
      }
    }

    setState(() {
      if (encontrado != null) {
        _estudianteValidado = encontrado;
        _validacionError = null;
      } else {
        _estudianteValidado = null;
        _validacionError =
            'No se encontró un estudiante habilitado con esa cédula o ya registró su voto.';
      }
    });
  }

  Future<void> _confirmarVoto(VotosViewModel vm, bool isAdmin) async {
    final votante = isAdmin ? _selectedEstudiante : _estudianteValidado;

    if (votante == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAdmin
                ? 'Selecciona un estudiante habilitado.'
                : 'Primero valida tu cédula en el padrón habilitado.',
          ),
        ),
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
      estudiante: votante,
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
      _cedulaController.clear();
      setState(() {
        _selectedEstudiante = null;
        _estudianteValidado = null;
        _validacionError = null;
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
    final isAdmin = context.watch<AuthViewModel>().user?.isAdmin ?? false;
    final puedeVerResultados = isAdmin || !vm.votacionesAbiertas;

    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Votación y Resultados' : 'Urna de Votación'),
        actions: [
          IconButton(
            tooltip: 'Sincronizar votos con servidor',
            icon: const Icon(Icons.refresh),
            onPressed: vm.isLoading ? null : () => vm.cargarDatosVotacion(),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: _buildBody(
          context,
          vm,
          isAdmin: isAdmin,
          puedeVerResultados: puedeVerResultados,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    VotosViewModel vm, {
    required bool isAdmin,
    required bool puedeVerResultados,
  }) {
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

    if (_selectedEstudiante != null &&
        !vm.estudiantesHabilitados.any((e) => e.id == _selectedEstudiante!.id)) {
      _selectedEstudiante = null;
    }

    if (_estudianteValidado != null &&
        !vm.estudiantesHabilitados.any((e) => e.id == _estudianteValidado!.id)) {
      _estudianteValidado = null;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final formWidget = _buildUrnaCard(context, vm, isAdmin: isAdmin);
        final resultadosWidget = puedeVerResultados
            ? _buildResultadosCard(context, vm, isAdmin: isAdmin)
            : _buildResultadosBloqueadosCard(context);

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

  Widget _buildUrnaCard(
    BuildContext context,
    VotosViewModel vm, {
    required bool isAdmin,
  }) {
    final colors = Theme.of(context).colorScheme;
    final votanteListo =
        isAdmin ? _selectedEstudiante != null : _estudianteValidado != null;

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
                    isAdmin
                        ? 'Registrar Sufragio (Mesa / Admin)'
                        : 'Registrar Mi Voto',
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
            if (!vm.votacionesAbiertas)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Las votaciones están cerradas. Ya no se pueden emitir nuevos votos.',
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            if (isAdmin) ...[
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
                  onChanged: (vm.isSubmitting || !vm.votacionesAbiertas)
                      ? null
                      : (val) => setState(() => _selectedEstudiante = val),
                ),
            ] else ...[
              TextField(
                controller: _cedulaController,
                keyboardType: TextInputType.number,
                enabled: !vm.isSubmitting && vm.votacionesAbiertas,
                decoration: InputDecoration(
                  labelText: 'Tu número de cédula',
                  hintText: 'Ej. 1314567890',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  suffixIcon: IconButton(
                    tooltip: 'Validar cédula',
                    icon: const Icon(Icons.verified_user_outlined),
                    onPressed: (vm.isSubmitting || !vm.votacionesAbiertas)
                        ? null
                        : () => _verificarCedulaEstudiante(vm),
                  ),
                ),
                onSubmitted: (_) => _verificarCedulaEstudiante(vm),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: (vm.isSubmitting || !vm.votacionesAbiertas)
                      ? null
                      : () => _verificarCedulaEstudiante(vm),
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Validar mi habilitación'),
                ),
              ),
              if (_validacionError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _validacionError!,
                    style: TextStyle(color: colors.error, fontSize: 13),
                  ),
                ),
              if (_estudianteValidado != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Habilitado: ${_estudianteValidado!.nombreCompleto} (${_estudianteValidado!.curso})',
                    style: TextStyle(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Emitir Voto Nulo'),
              subtitle: const Text('Registra papeleta anónima sin lista'),
              value: _esVotoNulo,
              onChanged: (vm.isSubmitting || !vm.votacionesAbiertas)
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
                onChanged: (vm.isSubmitting || !vm.votacionesAbiertas)
                    ? null
                    : (val) => setState(() => _selectedLista = val),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: (!vm.votacionesAbiertas ||
                      vm.isSubmitting ||
                      !votanteListo)
                  ? null
                  : () => _confirmarVoto(vm, isAdmin),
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

  Widget _buildResultadosBloqueadosCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.lock_clock_rounded, size: 48, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              'Resultados reservados hasta el cierre',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Mientras las votaciones estén abiertas, los estudiantes no pueden ver el conteo de votos ni la auditoría.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultadosCard(
    BuildContext context,
    VotosViewModel vm, {
    required bool isAdmin,
  }) {
    final conteo = vm.conteoPorLista;

    return Card(
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resultados (${vm.votos.length} votos)',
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
            if (isAdmin) ...[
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
          ],
        ),
      ),
    );
  }
}