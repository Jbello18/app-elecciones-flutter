import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import 'candidatos_view_model.dart';

class CandidatoFormScreen extends StatefulWidget {
  final int? candidatoId;

  const CandidatoFormScreen({super.key, this.candidatoId});

  @override
  State<CandidatoFormScreen> createState() => _CandidatoFormScreenState();
}

class _CandidatoFormScreenState extends State<CandidatoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombresCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _fotoCtrl = TextEditingController();

  String? _cargoSeleccionado;
  int? _listaSeleccionadaId;
  bool _inicializado = false;
  String? _formError;

  bool get _esEdicion => widget.candidatoId != null && widget.candidatoId! > 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<CandidatosViewModel>();
      if (vm.listasActivas.isEmpty) {
        await vm.cargarDatos();
      }
      if (!mounted) return;
      _cargarDatosEdicion(vm);
    });
  }

  void _cargarDatosEdicion(CandidatosViewModel vm) {
    if (_inicializado) return;
    _inicializado = true;

    if (_esEdicion) {
      final candidato = vm.buscarPorId(widget.candidatoId!);
      if (candidato != null) {
        setState(() {
          _nombresCtrl.text = candidato.nombres;
          _apellidosCtrl.text = candidato.apellidos;
          _fotoCtrl.text = candidato.foto;
          _cargoSeleccionado = candidato.cargo;
          _listaSeleccionadaId = candidato.listaElectoralId;
        });
      }
    }
  }

  @override
  void dispose() {
    _nombresCtrl.dispose();
    _apellidosCtrl.dispose();
    _fotoCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _formError = null);

    final vm = context.read<CandidatosViewModel>();
    final error = await vm.guardarCandidato(
      id: _esEdicion ? widget.candidatoId : null,
      nombres: _nombresCtrl.text,
      apellidos: _apellidosCtrl.text,
      cargo: _cargoSeleccionado ?? '',
      foto: _fotoCtrl.text,
      listaElectoralId: _listaSeleccionadaId,
    );

    if (!mounted) return;
    if (error != null) {
      setState(() => _formError = error);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Candidato actualizado en Supabase.'
                : 'Candidato registrado correctamente.',
          ),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CandidatosViewModel>();
    final colors = Theme.of(context).colorScheme;
    final fotoUrl = _fotoCtrl.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Candidato' : 'Registrar Candidato'),
      ),
      body: ResponsiveBody(
        maxWidth: 640,
        child: vm.isLoading
            ? const LoadingView(message: 'Cargando listas electorales...')
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                        const SizedBox(height: 16),
                      ],
                      if (vm.listasActivas.isEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Primero debes registrar al menos una lista electoral activa.',
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _nombresCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nombres',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Ingresa los nombres'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _apellidosCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Apellidos',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Ingresa los apellidos'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _cargoSeleccionado,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Cargo / Dignidad',
                          prefixIcon: Icon(Icons.workspace_premium_outlined),
                        ),
                        items: CandidatosViewModel.cargosDisponibles
                            .map(
                              (cargo) => DropdownMenuItem(
                                value: cargo,
                                child: Text(cargo),
                              ),
                            )
                            .toList(),
                        onChanged: vm.isSaving
                            ? null
                            : (val) => setState(() => _cargoSeleccionado = val),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Selecciona un cargo' : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<int>(
                        initialValue: vm.listasActivas
                                .any((l) => l.id == _listaSeleccionadaId)
                            ? _listaSeleccionadaId
                            : null,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Lista Electoral',
                          prefixIcon: Icon(Icons.ballot_outlined),
                        ),
                        items: vm.listasActivas
                            .map(
                              (lista) => DropdownMenuItem(
                                value: lista.id,
                                child: Text(
                                  'Lista #${lista.numero} - ${lista.nombre}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: vm.isSaving
                            ? null
                            : (val) =>
                                setState(() => _listaSeleccionadaId = val),
                        validator: (v) =>
                            v == null ? 'Selecciona una lista electoral' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _fotoCtrl,
                        keyboardType: TextInputType.url,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'URL de fotografía (opcional)',
                          hintText: 'https://...',
                          prefixIcon: Icon(Icons.image_outlined),
                        ),
                      ),
                      if (fotoUrl.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              fotoUrl,
                              width: 130,
                              height: 130,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 130,
                                height: 130,
                                color: colors.surfaceContainerHighest,
                                child: const Icon(
                                  Icons.broken_image_outlined,
                                  size: 36,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed:
                            (vm.isSaving || vm.listasActivas.isEmpty)
                                ? null
                                : _guardar,
                        icon: vm.isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _esEdicion
                              ? 'Actualizar candidato'
                              : 'Guardar candidato',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}