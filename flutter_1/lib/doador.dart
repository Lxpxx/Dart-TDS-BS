import 'pessoa.dart';

class Doador extends Pessoa {
  // Atributos
  final int id;
  final String tipoSanguineo;
  final String? observacaoMedica; // pd ser nulo

  // Construtor
  Doador({
    required super.nome,
    required super.cpf,
    required super.rg,
    required super.dataNascimento,
    required this.id,
    required this.tipoSanguineo,
    this.observacaoMedica,
  });

  bool verificarElegibilidade() {
    final hoje = DateTime.now();
    int idade = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) {
      idade--;
    }
    return idade >= 18 && idade <= 69;
  }

  @override
  void cadastrar() {
    print("Doador $nome registrado no banco de sangue.");
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'tipo': 'doador',
      'nome': nome,
      'cpf': cpf,
      'rg': rg,
      'dataNascimento': dataNascimento.toIso8601String(),
      'id': id,
      'tipoSanguineo': tipoSanguineo,
      'observacaoMedica': observacaoMedica,
    };
  }

  factory Doador.fromMap(Map<String, dynamic> map) {
    return Doador(
      nome: map['nome'],
      cpf: map['cpf'],
      rg: map['rg'],
      dataNascimento: DateTime.parse(map['dataNascimento']),
      id: map['id'],
      tipoSanguineo: map['tipoSanguineo'],
      observacaoMedica: map['observacaoMedica'],
    );
  }
}
