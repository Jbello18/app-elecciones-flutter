import 'package:supabase_flutter/supabase_flutter.dart';
import 'estudiante_model.dart';

class EstudiantesRemoteDataSource {
  final SupabaseClient _client;

  EstudiantesRemoteDataSource(this._client);

  Future<List<EstudianteModel>> fetchEstudiantes() async {
    final response = await _client
        .from('estudiantes')
        .select()
        .order('curso', ascending: true)
        .order('numero_lista', ascending: true);

    return (response as List)
        .map((item) => EstudianteModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> insertEstudiante(EstudianteModel model) async {
    await _client.from('estudiantes').insert(model.toInsertJson());
  }

  Future<void> updateEstudiante(EstudianteModel model) async {
    await _client
        .from('estudiantes')
        .update(model.toUpdateJson())
        .eq('id', model.id);
  }

  Future<void> deleteEstudiante(int id) async {
    await _client.from('estudiantes').delete().eq('id', id);
  }
}