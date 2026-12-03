import 'package:supabase_flutter/supabase_flutter.dart';
import 'candidato_model.dart';

class CandidatosRemoteDataSource {
  final SupabaseClient _client;

  CandidatosRemoteDataSource(this._client);

  Future<List<CandidatoModel>> fetchCandidatos() async {
    final response = await _client
        .from('candidatos')
        .select(
          'id, nombres, apellidos, cargo, foto, lista_electoral_id, lista_electoral(nombre, numero, color)',
        )
        .order('lista_electoral_id', ascending: true)
        .order('cargo', ascending: true);

    return (response as List)
        .map((item) => CandidatoModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<CandidatoModel>> fetchByLista(int listaElectoralId) async {
    final response = await _client
        .from('candidatos')
        .select(
          'id, nombres, apellidos, cargo, foto, lista_electoral_id, lista_electoral(nombre, numero, color)',
        )
        .eq('lista_electoral_id', listaElectoralId)
        .order('apellidos', ascending: true);

    return (response as List)
        .map((item) => CandidatoModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> insertCandidato(CandidatoModel model) async {
    await _client.from('candidatos').insert(model.toPayloadJson());
  }

  Future<void> updateCandidato(CandidatoModel model) async {
    await _client
        .from('candidatos')
        .update(model.toPayloadJson())
        .eq('id', model.id);
  }

  Future<void> deleteCandidato(int id) async {
    await _client.from('candidatos').delete().eq('id', id);
  }
}