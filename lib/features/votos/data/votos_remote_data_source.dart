import 'package:supabase_flutter/supabase_flutter.dart';
import 'voto_model.dart';

class VotosRemoteDataSource {
  final SupabaseClient _client;

  VotosRemoteDataSource(this._client);

  Future<List<VotoModel>> fetchVotos() async {
    final response = await _client
        .from('votos_registrados')
        .select(
          'id, lista_electoral_id, es_voto_nulo, fecha_hora, lista_electoral(nombre, numero, color)',
        )
        .order('fecha_hora', ascending: false);

    return (response as List)
        .map((item) => VotoModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> registrarVotoRpc({
    required int estudianteId,
    int? listaElectoralId,
    required bool esVotoNulo,
  }) async {
    await _client.rpc(
      'registrar_voto_anonimo',
      params: {
        'p_estudiante_id': estudianteId,
        'p_lista_electoral_id': esVotoNulo ? null : listaElectoralId,
        'p_es_voto_nulo': esVotoNulo,
      },
    );
  }
}