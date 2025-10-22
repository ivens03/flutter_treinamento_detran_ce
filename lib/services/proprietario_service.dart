import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/Proprietario.dart';

class ProprietarioService {
  // URL base do backend
  static const String baseUrl = 'http://10.0.2.2:8080/proprietarios';

  // LISTAR todos
  Future<List<Proprietario>> listarTodos() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Proprietario.fromJson(json)).toList();
    } else {
      throw Exception('Erro ao listar proprietários: ${response.statusCode}');
    }
  }

  // BUSCAR por ID
  Future<Proprietario> buscarPorId(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return Proprietario.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erro ao buscar proprietário: ${response.statusCode}');
    }
  }

  // SALVAR novo
  Future<Proprietario> salvar(Proprietario proprietario) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(proprietario.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Proprietario.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erro ao salvar proprietário: ${response.statusCode}');
    }
  }

  // ATUALIZAR
  Future<Proprietario> atualizar(Proprietario proprietario) async {
    if (proprietario.id == null) {
      throw Exception('ID do proprietário é nulo.');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/${proprietario.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(proprietario.toJson()),
    );

    if (response.statusCode == 200) {
      return Proprietario.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erro ao atualizar proprietário: ${response.statusCode}');
    }
  }

  // DELETAR
  Future<void> deletar(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Erro ao deletar proprietário: ${response.statusCode}');
    }
  }
}
