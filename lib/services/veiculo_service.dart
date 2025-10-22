import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/Veiculo.dart';


class VeiculoService {
  static const String baseUrl = 'http://10.0.2.2:8080/veiculos';

  // LISTAR todos
  Future<List<Veiculo>> listarTodos() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((json) => Veiculo.fromJson(json)).toList();
    } else {
      throw Exception('Erro ao listar veículos: ${response.statusCode}');
    }
  }

  // BUSCAR por ID
  Future<Veiculo> buscarPorId(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode == 200) {
      return Veiculo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erro ao buscar veículo: ${response.statusCode}');
    }
  }

  // SALVAR novo veículo
  Future<Veiculo> salvar(Veiculo veiculo) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(veiculo.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Veiculo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erro ao salvar veículo: ${response.statusCode}');
    }
  }

  // ATUALIZAR veículo
  Future<Veiculo> atualizar(Veiculo veiculo) async {
    if (veiculo.id == null) {
      throw Exception('ID do veículo é nulo.');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/${veiculo.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(veiculo.toJson()),
    );

    if (response.statusCode == 200) {
      return Veiculo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erro ao atualizar veículo: ${response.statusCode}');
    }
  }

  // DELETAR veículo
  Future<void> deletar(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Erro ao deletar veículo: ${response.statusCode}');
    }
  }
}
