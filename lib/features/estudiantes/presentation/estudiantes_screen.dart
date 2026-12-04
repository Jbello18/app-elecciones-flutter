import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import '../domain/estudiante.dart';
import 'estudiantes_view_model.dart';

class EstudiantesScreen extends StatefulWidget {
  const EstudiantesScreen({super.key});

  @override
  State<EstudiantesScreen> createState() => _EstudiantesScreenState();
}

class _EstudiantesScreenState extends State<EstudiantesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EstudiantesViewModel>().cargarEstudiantes();
    });
  }

  void _abrirFormulario({Estudiante? estudiante}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EstudianteFormSheet(estudiante: estudiante),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstudiantesViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Padrón de Estudiantes'),
        actions: [
          IconButton(
            tooltip: 'Actualizar padrón',
            icon: const Icon(Icons.refresh),
            onPressed: vm.isLoading ? null : () => vm.cargarEstudiantes(),
          ),
        ],
      ),
      floatingActionButton: Semantics(
        button: true,
        label: 'Registrar nuevo estudiante en el padrón',
        child: FloatingActionButton.extended(
          onPressed: () => _abrirFormulario(),
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Nuevo estudiante'),
        ),
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: vm.setSearchQuery,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre, cédula o curso...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            if (!vm.isLoading && vm.errorMessage == null && vm.totalPadron > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _ResumenChip(
                      label: 'Total: ${vm.totalPadron}',
                      icon: Icons.groups_outlined,
                    ),
                    _ResumenChip(
                      label: 'Habilitados: ${vm.totalHabilitados}',
                      icon: Icons.check_circle_outline,
                    ),
                    _ResumenChip(
                      label: 'Votaron: ${vm.totalVotaron}',
                      icon: Icons.how_to_vote_outlined,
                    ),
                    if (vm.totalInhabilitados > 0)
                      _ResumenChip(
                        label: 'Inhabilitados: ${vm.totalInhabilitados}',
                        icon: Icons.block_outlined,
                      ),
                  ],
                ),
              ),
            Expanded(child: _buildBody(vm)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(EstudiantesViewModel vm) {
    if (vm.isLoading) {
      return const LoadingView(message: 'Consultando padrón electoral...');
    }

    if (vm.errorMessage != null) {
      return ErrorRetryView(
        message: vm.errorMessage!,
        onRetry: vm.cargarEstudiantes,
      );
    }

    final lista = vm.estudiantes;
    if (lista.isEmpty) {
      return EmptyView(
        title: 'No se encontraron estudiantes',
        subtitle: vm.searchQuery.isEmpty
            ? 'Aún no hay estudiantes registrados en Supabase.'
            : 'Ningún estudiante coincide con "${vm.searchQuery}".',
        icon: Icons.school_outlined,
        onRefresh: vm.cargarEstudiantes,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;
        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: lista.length,
            itemBuilder: (_, index) => _EstudianteCard(
              estudiante: lista[index],
              onEdit: () => _abrirFormulario(estudiante: lista[index]),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: vm.cargarEstudiantes,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: lista.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) => _EstudianteCard(
              estudiante: lista[index],
              onEdit: () => _abrirFormulario(estudiante: lista[index]),
            ),
          ),
        );
      },
    );
  }
}

class _ResumenChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _ResumenChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _EstudianteCard extends StatelessWidget {
  final Estudiante estudiante;
  final VoidCallback onEdit;

  const _EstudianteCard({
    required this.estudiante,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final String estadoTexto;
    final Color badgeBg;
    final Color badgeFg;

    if (!estudiante.estado) {
      estadoTexto = 'Inhabilitado';
      badgeBg = colors.errorContainer;
      badgeFg = colors.onErrorContainer;
    } else if (estudiante.voto) {
      estadoTexto = 'Ya votó';
      badgeBg = colors.secondaryContainer;
      badgeFg = colors.onSecondaryContainer;
    } else {
      estadoTexto = 'Habilitado';
      badgeBg = Colors.green.shade100;
      badgeFg = Colors.green.shade900;
    }

    return Semantics(
      button: true,
      label:
          'Estudiante ${estudiante.nombreCompleto}, cédula ${estudiante.cedula}, curso ${estudiante.curso}, estado $estadoTexto. Toca para editar.',
      child: Card(
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Text('${estudiante.numeroLista}'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        estudiante.nombreCompleto,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'CI: ${estudiante.cedula} • ${estudiante.curso}',
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    estadoTexto,
                    style: TextStyle(
                      color: badgeFg,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EstudianteFormSheet extends StatefulWidget {
  final Estudiante? estudiante;

  const _EstudianteFormSheet({this.estudiante});

  @override
  State<_EstudianteFormSheet> createState() => _EstudianteFormSheetState();
}

class _EstudianteFormSheetState extends State<_EstudianteFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _cedulaCtrl;
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidoCtrl;
  late final TextEditingController _cursoCtrl;
  late final TextEditingController _numeroListaCtrl;
  late bool _habilitado;
  String? _formError;

  bool get _esEdicion => widget.estudiante != null;

  @override
  void initState() {
    super.initState();
    final e = widget.estudiante;
    _cedulaCtrl = TextEditingController(text: e?.cedula ?? '');
    _nombreCtrl = TextEditingController(text: e?.nombre ?? '');
    _apellidoCtrl = TextEditingController(text: e?.apellido ?? '');
    _cursoCtrl = TextEditingController(text: e?.curso ?? '');
    _numeroListaCtrl =
        TextEditingController(text: e != null ? '${e.numeroLista}' : '1');
    _habilitado = e?.estado ?? true;
  }

  @override
  void dispose() {
    _cedulaCtrl.dispose();
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _cursoCtrl.dispose();
    _numeroListaCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _formError = null);

    final vm = context.read<EstudiantesViewModel>();
    final String? error;

    if (_esEdicion) {
      error = await vm.actualizarEstudiante(
        id: widget.estudiante!.id,
        cedula: _cedulaCtrl.text,
        nombre: _nombreCtrl.text,
        apellido: _apellidoCtrl.text,
        curso: _cursoCtrl.text,
        numeroLista: int.parse(_numeroListaCtrl.text.trim()),
        estado: _habilitado,
      );
    } else {
      error = await vm.registrarEstudiante(
        cedula: _cedulaCtrl.text,
        nombre: _nombreCtrl.text,
        apellido: _apellidoCtrl.text,
        curso: _cursoCtrl.text,
        numeroLista: int.parse(_numeroListaCtrl.text.trim()),
        estado: _habilitado,
      );
    }

    if (!mounted) return;
    if (error != null) {
      setState(() => _formError = error);
    } else {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Datos del estudiante actualizados en el servidor.'
                : 'Estudiante registrado correctamente en el servidor.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmarEliminar() async {
    final est = widget.estudiante;
    if (est == null) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar estudiante'),
        content: Text(
          '¿Seguro que deseas eliminar a ${est.nombreCompleto} del padrón electoral?',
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

    final vm = context.read<EstudiantesViewModel>();
    final error = await vm.eliminarEstudiante(est);
    if (!mounted) return;

    if (error != null) {
      setState(() => _formError = error);
    } else {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estudiante eliminado del padrón.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<EstudiantesViewModel>().isSaving;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _esEdicion ? 'Editar Estudiante' : 'Registrar Estudiante',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (_esEdicion && !widget.estudiante!.voto)
                    IconButton(
                      tooltip: 'Eliminar estudiante del padrón',
                      icon: Icon(Icons.delete_outline, color: colors.error),
                      onPressed: isSaving ? null : _confirmarEliminar,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_formError != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _formError!,
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _cedulaCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  labelText: 'Cédula (10 dígitos)',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().length != 10) {
                    return 'La cédula debe tener exactamente 10 dígitos';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nombreCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Nombres'),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Ingresa el nombre'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _apellidoCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Apellidos'),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Ingresa el apellido'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _cursoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Curso / Paralelo',
                        hintText: 'Ej. 3ro Bachillerato A',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa el curso'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _numeroListaCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'N° Lista'),
                      validator: (v) {
                        final num = int.tryParse(v ?? '');
                        if (num == null || num <= 0) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Habilitado para sufragar'),
                subtitle: Text(
                  _habilitado
                      ? 'Puede emitir su voto en la urna'
                      : 'Bloqueado para votación',
                ),
                value: _habilitado,
                onChanged: isSaving
                    ? null
                    : (val) => setState(() => _habilitado = val),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: isSaving ? null : _guardar,
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _esEdicion ? 'Guardar cambios' : 'Guardar en el padrón',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}