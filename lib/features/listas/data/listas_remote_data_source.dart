import 'package:supabase_flutter/supabase_flutter.dart';
import 'lista_electoral_model.dart';

class ListasRemoteDataSource {
  final SupabaseClient _client;

  ListasRemoteDataSource(this._client);

  Future<List<ListaElectoralModel>> fetchListas() async {
    final response = await _client
        .from('lista_electoral')
        .select()
        .order('numero', ascending: true);

    return (response as List)
        .map(
          (item) => ListaElectoralModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<ListaElectoralModel> fetchListaById(int id) async {
    final response = await _client
        .from('lista_electoral')
        .select()
        .eq('id', id)
        .single();

    return ListaElectoralModel.fromJson(response);
  }

  Future<void> insertLista(ListaElectoralModel model) async {
    await _client.from('lista_electoral').insert(model.toPayload());
  }

  Future<void> updateLista(ListaElectoralModel model) async {
    await _client
        .from('lista_electoral')
        .update(model.toPayload())
        .eq('id', model.id);
  }
}