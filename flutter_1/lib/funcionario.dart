import 'pessoa.dart';
class Funcionario extends Pessoa {
  final int id;
  final String cargo;
  final double salario;

  Funcionario({
    required super.nome,
    required super.cpf,
    required super.rg,
    required super.dataNascimento,
    required this.id,
    required this.cargo,
    required this.salario,
  });

  @override
  void cadastrar() {
    print("Funcionário $nome registado na equipa.");
  }

@override
  Map<String, dynamic> toMap() {
    return {
      'tipo': 'funcionario',
      'nome': nome,
      'cpf': cpf,
      'rg': rg,
      'dataNascimento': dataNascimento.toIso8601String(),
      'id': id,
      'cargo': cargo,
      'salario': salario,
    };
  }

  factory Funcionario.fromMap(Map<String, dynamic> map) {
    return Funcionario(
      nome: map['nome'],
      cpf: map['cpf'],
      rg: map['rg'],
      dataNascimento: DateTime.parse(map['dataNascimento']),
      id: map['id'],
      cargo: map['cargo'],
      salario: (map['salario'] as num).toDouble(),
    );
  }
}