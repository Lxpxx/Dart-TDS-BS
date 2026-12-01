import 'package:flutter/material.dart';
import 'doador.dart';

class TelaDetalhes extends StatefulWidget {
  final Doador? doadorParaEditar;

  const TelaDetalhes({super.key, this.doadorParaEditar});

  @override
  State<TelaDetalhes> createState() => _TelaDetalhesState();
}

class _TelaDetalhesState extends State<TelaDetalhes> {
  final _nomeCtrl = TextEditingController();
  final _cpfCtrl = TextEditingController();
  final _rgCtrl = TextEditingController();
  final _anoNascCtrl = TextEditingController();
  final _tipoSangCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.doadorParaEditar != null) {
      final d = widget.doadorParaEditar!;
      _nomeCtrl.text = d.nome;
      _cpfCtrl.text = d.cpf;
      _rgCtrl.text = d.rg.toString();
      _anoNascCtrl.text = d.dataNascimento.year.toString();
      _tipoSangCtrl.text = d.tipoSanguineo;
      _obsCtrl.text = d.observacaoMedica ?? "";
    }
  }

  void _salvar() {
    final nome = _nomeCtrl.text.trim();
    final cpf = _cpfCtrl.text.trim();
    final rg = int.tryParse(_rgCtrl.text) ?? 0;
    final ano = int.tryParse(_anoNascCtrl.text) ?? 0;
    final tipoSang = _tipoSangCtrl.text.trim().toUpperCase();

    if (nome.isEmpty || cpf.isEmpty || ano == 0 || tipoSang.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Preencha todos os campos obrigatórios (*)!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final doadorResultante = Doador(
      nome: nome,
      cpf: cpf,
      rg: rg,
      dataNascimento: DateTime(ano, 1, 1),
      id: widget.doadorParaEditar?.id ?? DateTime.now().millisecondsSinceEpoch,
      tipoSanguineo: tipoSang,
      observacaoMedica: _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
    );

    if (!doadorResultante.verificarElegibilidade()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("ERRO (Regra de Negócio): Doador deve ter entre 18 e 69 anos!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context, doadorResultante);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.doadorParaEditar != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? "Editar Doador" : "Novo Doador"),
        backgroundColor: Colors.red.shade900,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(controller: _nomeCtrl, decoration: const InputDecoration(labelText: "Nome Completo *")),
            TextField(controller: _cpfCtrl, decoration: const InputDecoration(labelText: "CPF *")),
            TextField(controller: _rgCtrl, decoration: const InputDecoration(labelText: "RG (apenas números)"), keyboardType: TextInputType.number),
            TextField(controller: _anoNascCtrl, decoration: const InputDecoration(labelText: "Ano de Nascimento (ex: 1998) *"), keyboardType: TextInputType.number),
            TextField(controller: _tipoSangCtrl, decoration: const InputDecoration(labelText: "Tipo Sanguíneo (ex: O+) *")),
            TextField(controller: _obsCtrl, decoration: const InputDecoration(labelText: "Observação Médica (Opcional)")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _salvar,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade900, foregroundColor: Colors.white),
              child: Text(editando ? "Salvar Alterações" : "Cadastrar"),
            ),
          ],
        ),
      ),
    );
  }
}