import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:app_elecciones_flutter/core/widgets/state_views.dart';
import '../domain/lista_electoral.dart';
import 'listas_view_model.dart';

class ListaElectoralFormScreen extends StatefulWidget {
  final int? listaId;

  const ListaElectoralFormScreen({super.key, this.listaId});

  @override
  State<ListaElectoralFormScreen> createState() =>
      _ListaElectoralFormScreenState();
}

class _ListaElectoralFormScreenState extends State<ListaElectoralFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _numeroCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _presidenteCtrl = TextEditingController();
  final _vicepresidenteCtrl = TextEditingController();
  final _logoCtrl = TextEditingController();
  final _colorCtrl = TextEditingController(text: '#2468F2');

  bool _activa = true;
  bool _esVotoNulo = false;
  bool _cargandoInicial = false;
  String? _validationError;

  static const List<String> _coloresDisponibles = [
    '#2468F2',
    '#C0C0C0',
    '#FF0000',
    '#95151F',
    '#065F46',
    '#9333EA',
    '#F97316',
    '#EAB308',
    '#06B6D4',
    '#252525',
  ];

  bool get _esEdicion => widget.listaId != null && widget.listaId! > 0;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _cargarListaExistente());
    }
  }

  Future<void> _cargarListaExistente() async {
    setState(() => _cargandoInicial = true);
    final vm = context.read<ListasViewModel>();

    ListaElectoral? lista;
    if (vm.selectedLista?.id == widget.listaId) {
      lista = vm.selectedLista;
    } else {
      final encontradas = vm.listas.where((l) => l.id == widget.listaId);
      if (encontradas.isNotEmpty) {
        lista = encontradas.first;
      } else {
        await vm.cargarDetalleLista(widget.listaId!);
        lista = vm.selectedLista;
      }
    }

    if (!mounted) return;
    if (lista != null) {
      _nombreCtrl.text = lista.nombre;
      _numeroCtrl.text = lista.numero.toString();
      _descripcionCtrl.text = lista.descripcion ?? '';
      _presidenteCtrl.text = lista.presidente ?? '';
      _vicepresidenteCtrl.text = lista.vicepresidente ?? '';
      _logoCtrl.text = lista.logo;
      _colorCtrl.text = lista.color;
      _activa = lista.estado;
      _esVotoNulo = lista.nombre.trim().toLowerCase() == 'voto nulo';
    }
    setState(() => _cargandoInicial = false);
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _numeroCtrl.dispose();
    _descripcionCtrl.dispose();
    _presidenteCtrl.dispose();
    _vicepresidenteCtrl.dispose();
    _logoCtrl.dispose();
    _colorCtrl.dispose();
    super.dispose();
  }

  Color _parseHexColor(String hex) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final value = int.tryParse('FF$clean', radix: 16);
      if (value != null) return Color(value);
    }
    return Colors.grey;
  }

  Future<void> _guardar() async {
    setState(() => _validationError = null);
    if (!_formKey.currentState!.validate()) return;

    final nombreLimpio = _nombreCtrl.text.trim();
    final numeroLista = int.tryParse(_numeroCtrl.text.trim()) ?? 0;
    final presidente = _presidenteCtrl.text.trim();
    final vicepresidente = _vicepresidenteCtrl.text.trim();

    if (!_esVotoNulo &&
        presidente.toLowerCase() == vicepresidente.toLowerCase()) {
      setState(() {
        _validationError =
            'El presidente y el vicepresidente no pueden ser la misma persona.';
      });
      return;
    }

    final entidad = ListaElectoral(
      id: _esEdicion ? widget.listaId! : 0,
      nombre: nombreLimpio,
      numero: numeroLista,
      descripcion: _descripcionCtrl.text.trim().isEmpty
          ? null
          : _descripcionCtrl.text.trim(),
      presidente: _esVotoNulo ? null : presidente,
      vicepresidente: _esVotoNulo ? null : vicepresidente,
      logo: _logoCtrl.text.trim(),
      color: _colorCtrl.text.trim(),
      estado: _activa,
    );

    final vm = context.read<ListasViewModel>();
    final ok = await vm.guardarLista(entidad);
    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Lista electoral actualizada correctamente'
                : 'Lista electoral registrada correctamente',
          ),
        ),
      );
      context.pop();
    } else if (vm.saveError != null) {
      setState(() => _validationError = vm.saveError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ListasViewModel>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _esEdicion ? 'Editar lista electoral' : 'Registrar lista electoral',
        ),
      ),
      body: ResponsiveBody(
        maxWidth: 640,
        child: _cargandoInicial
            ? const LoadingView(message: 'Cargando datos de la lista...')
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Datos de la lista',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _nombreCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre de la lista *',
                                  hintText: 'Ej. Lista 1 - Juventud Activa',
                                ),
                                onChanged: (val) {
                                  if (val.trim().toLowerCase() == 'voto nulo') {
                                    setState(() => _esVotoNulo = true);
                                  }
                                },
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Escribe el nombre de la lista.'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _numeroCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: InputDecoration(
                                  labelText: _esVotoNulo
                                      ? 'Número de la lista'
                                      : 'Número de la lista *',
                                  hintText: 'Ej. 1',
                                ),
                                validator: (v) {
                                  if (_esVotoNulo) return null;
                                  final n = int.tryParse(v?.trim() ?? '');
                                  if (n == null || n <= 0) {
                                    return 'Introduce un número válido mayor a cero.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _descripcionCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Descripción o lema',
                                  hintText:
                                      'Ej. El futuro de nuestra institución lo construimos juntos.',
                                ),
                              ),
                              if (!_esVotoNulo) ...[
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _presidenteCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Presidente *',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Escribe el nombre del presidente.'
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _vicepresidenteCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Vicepresidente *',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Escribe el nombre del vicepresidente.'
                                          : null,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Logo de la lista (URL remota)',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _logoCtrl,
                                keyboardType: TextInputType.url,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'URL de imagen del logo (opcional)',
                                  hintText: 'https://.../logo.png',
                                  prefixIcon: Icon(Icons.image_outlined),
                                ),
                              ),
                              if (_logoCtrl.text.trim().isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Center(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      _logoCtrl.text.trim(),
                                      width: 84,
                                      height: 84,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 84,
                                        height: 84,
                                        color: colors.surfaceContainerHighest,
                                        child: const Icon(
                                          Icons.broken_image_outlined,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Color de la lista *',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 14,
                                runSpacing: 12,
                                children: _coloresDisponibles.map((codigo) {
                                  final seleccionado = _colorCtrl.text
                                          .trim()
                                          .toUpperCase() ==
                                      codigo.toUpperCase();
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _colorCtrl.text = codigo;
                                      });
                                    },
                                    child: Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: _parseHexColor(codigo),
                                        shape: BoxShape.circle,
                                        border: seleccionado
                                            ? Border.all(
                                                color: colors.onSurface,
                                                width: 3,
                                              )
                                            : null,
                                      ),
                                      child: seleccionado
                                          ? const Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 18,
                                            )
                                          : null,
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _colorCtrl,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Código hexadecimal del color',
                                  hintText: '#2468F2',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Selecciona un color para la lista.'
                                        : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: SwitchListTile(
                          title: const Text(
                            'Lista activa',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            _activa
                                ? 'Disponible para votación'
                                : 'Desactivada temporalmente',
                          ),
                          value: _activa,
                          onChanged: (val) => setState(() => _activa = val),
                        ),
                      ),
                      if (_validationError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _validationError!,
                          style: TextStyle(
                            color: colors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: vm.isSaving ? null : _guardar,
                        child: vm.isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                _esEdicion
                                    ? 'Guardar cambios'
                                    : 'Guardar lista',
                              ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: vm.isSaving ? null : () => context.pop(),
                        child: const Text('Cancelar'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}