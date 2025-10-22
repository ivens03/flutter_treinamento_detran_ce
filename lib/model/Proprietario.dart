class Proprietario {
  int? id;
  String cpfCnpj;
  String nome;
  String endereco;

  Proprietario({
    this.id,
    required this.cpfCnpj,
    required this.nome,
    required this.endereco,
  });

  // Converte JSON do backend em objeto Proprietario
  factory Proprietario.fromJson(Map<String, dynamic> json) {
    return Proprietario(
      id: json['id'],
      cpfCnpj: json['cpfCnpj'],
      nome: json['nome'],
      endereco: json['endereco'],
    );
  }

  // Converte objeto Proprietario em JSON para enviar ao backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cpfCnpj': cpfCnpj,
      'nome': nome,
      'endereco': endereco,
    };
  }
}
