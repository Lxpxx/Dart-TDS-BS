import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pessoa.dart';
import 'doador.dart';
import 'funcionario.dart';
import 'tela_detalhes.dart';

void main() {
  runApp(const BancoSangueApp());
}

class BancoSangueApp extends StatelessWidget {
  const BancoSangueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Banco de Sangue',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 49, 116, 240),
        ),
        useMaterial3: true,
      ),
      home: const ListaPessoasTela(),
    );
  }
}

class ListaPessoasTela extends StatefulWidget {
  const ListaPessoasTela({super.key});

  @override
  State<ListaPessoasTela> createState() => _ListaPessoasTelaState();
}

class _ListaPessoasTelaState extends State<ListaPessoasTela> {
  List<Pessoa> listaPessoas = [];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  // Carrega dados salvos; se for a primeira vez abrindo o app, carrega os 5 iniciais
  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? listaJson = prefs.getStringList('pessoas_salvas');

    if (listaJson != null && listaJson.isNotEmpty) {
      setState(() {
        listaPessoas = listaJson.map((item) {
          final map = jsonDecode(item);
          if (map['tipo'] == 'doador') {
            return Doador.fromMap(map);
          } else {
            return Funcionario.fromMap(map);
          }
        }).toList();
      });
    } else {
      setState(() {
        listaPessoas = [
          Doador(
            nome: "Ana Silva",
            cpf: "111.111.111-11",
            rg: 1234567,
            dataNascimento: DateTime(1998, 5, 14),
            id: 1,
            tipoSanguineo: "O+",
            observacaoMedica: "Doadora frequente",
          ),
          Doador(
            nome: "João Pedro",
            cpf: "222.222.222-22",
            rg: 7654321,
            dataNascimento: DateTime(2012, 8, 20), // Menor de idade (inelegível)
            id: 2,
            tipoSanguineo: "A-",
          ),
          Funcionario(
            nome: "Carlos Souza",
            cpf: "333.333.333-33",
            rg: 1122334,
            dataNascimento: DateTime(1985, 2, 10),
            id: 3,
            cargo: "Enfermeiro Chefe",
            salario: 4200.00,
          ),
          Doador(
            nome: "Mariana Costa",
            cpf: "444.444.444-44",
            rg: 4433221,
            dataNascimento: DateTime(1992, 11, 30),
            id: 4,
            tipoSanguineo: "AB+",
          ),
          Funcionario(
            nome: "Roberto Lima",
            cpf: "555.555.555-55",
            rg: 9988776,
            dataNascimento: DateTime(1979, 7, 5),
            id: 5,
            cargo: "Técnico de Laboratório",
            salario: 2800.00,
          ),
        ];
      });
      _salvarDados();
    }
  }

  // Salva a lista convertida para texto JSON no shared_preferences
  Future<void> _salvarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaJson =
        listaPessoas.map((p) => jsonEncode(p.toMap())).toList();
    await prefs.setStringList('pessoas_salvas', listaJson);
  }

  // Abre a TelaDetalhes para cadastrar novo doador ou editar um existente
  Future<void> _abrirFormulario({Doador? doadorExistente, int? index}) async {
    final resultado = await Navigator.push<Doador>(
      context,
      MaterialPageRoute(
        builder: (context) => TelaDetalhes(doadorParaEditar: doadorExistente),
      ),
    );

    if (resultado != null) {
      setState(() {
        if (index != null) {
          listaPessoas[index] = resultado;
        } else {
          listaPessoas.add(resultado);
        }
      });
      _salvarDados();
    }
  }

  // Extra: Confirmação antes de excluir
  void _confirmarExclusao(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmar Exclusão"),
        content: Text("Deseja realmente remover ${listaPessoas[index].nome}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                listaPessoas.removeAt(index);
              });
              _salvarDados();
              Navigator.pop(ctx);
            },
            child: const Text("Excluir", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalDoadores = listaPessoas.whereType<Doador>().length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sistema de Banco de Sangue"),
        backgroundColor: const Color.fromARGB(255, 49, 116, 240),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Extra: Resumo no topo
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.blue.shade50,
            child: Text(
              "Total de Registros: ${listaPessoas.length}  |  Doadores: $totalDoadores",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 49, 116, 240),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Lista principal
          Expanded(
            child: ListView.builder(
              itemCount: listaPessoas.length,
              itemBuilder: (context, index) {
                final pessoa = listaPessoas[index];

                // Downcast (is)
                String detalhes = "";
                if (pessoa is Doador) {
                  String status = pessoa.verificarElegibilidade()
                      ? "Elegível"
                      : "Inelegível (Idade)";
                  String obs = pessoa.observacaoMedica ?? "Sem observações";
                  detalhes =
                      "Doador | Tipo: ${pessoa.tipoSanguineo} | Status: $status\nObs: $obs";
                } else if (pessoa is Funcionario) {
                  detalhes =
                      "Funcionário | Cargo: ${pessoa.cargo}\nSalário: R\$ ${pessoa.salario.toStringAsFixed(2)}";
                }

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  elevation: 2,
                  child: ListTile(
                    leading: Icon(
                      pessoa is Doador ? Icons.bloodtype : Icons.badge,
                      color: pessoa is Doador ? Colors.red : Colors.blueGrey,
                      size: 32,
                    ),
                    title: Text(
                      pessoa.nome,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("CPF: ${pessoa.cpf}\n$detalhes"),
                    isThreeLine: true,
                    // Extra: Tocar num Doador abre a TelaDetalhes para editar
                    onTap: pessoa is Doador
                        ? () => _abrirFormulario(
                              doadorExistente: pessoa,
                              index: index,
                            )
                        : null,
                    // Botão de remover com confirmação
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.grey),
                      onPressed: () => _confirmarExclusao(index),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        backgroundColor: const Color.fromARGB(255, 49, 116, 240),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}