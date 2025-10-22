import 'Proprietario.dart';

class Veiculo {
  int? id;
  String placa;
  String renavam;
  Proprietario proprietario;

  Veiculo({
    this.id,
    required this.placa,
    required this.renavam,
    required this.proprietario,
  });

  factory Veiculo.fromJson(Map<String, dynamic> json) {
    return Veiculo(
      id: json['id'],
      placa: json['placa'],
      renavam: json['renavam'],
      proprietario: Proprietario.fromJson(json['proprietario']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'placa': placa,
      'renavam': renavam,
      'proprietario': proprietario.toJson(),
    };
  }
}
