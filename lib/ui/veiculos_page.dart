import 'package:flutter/material.dart';

import '../model/Proprietario.dart';
import '../model/Veiculo.dart';
import '../services/veiculo_service.dart';
import '../services/proprietario_service.dart';

class VeiculosPage extends StatefulWidget {
  const VeiculosPage({super.key});

  @override
  State<VeiculosPage> createState() => _VeiculosPageState();
}

class _VeiculosPageState extends State<VeiculosPage> {
  final VeiculoService _veiculoService = VeiculoService();
  final ProprietarioService _proprietarioService = ProprietarioService();

  late Future<List<Veiculo>> _futureVeiculos;
  late Future<List<Proprietario>> _futureProprietarios;

  @override
  void initState() {
    super.initState();
    _futureVeiculos = _veiculoService.listarTodos();
    _futureProprietarios = _proprietarioService.listarTodos();
  }

  // Recarrega a lista de veículos
  void _refresh() {
    setState(() {
      _futureVeiculos = _veiculoService.listarTodos();
    });
  }

  // Formulário para adicionar/editar veículo
  Future<void> _showForm({Veiculo? veiculo}) async {
    final TextEditingController placaController =
    TextEditingController(text: veiculo?.placa ?? '');
    final TextEditingController renavamController =
    TextEditingController(text: veiculo?.renavam ?? '');

    // Usamos apenas o ID do proprietário
    int? selectedProprietarioId = veiculo?.proprietario.id;

    final proprietarios = await _futureProprietarios;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(veiculo == null ? 'Novo Veículo' : 'Editar Veículo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: placaController, decoration: const InputDecoration(labelText: 'Placa')),
              TextField(controller: renavamController, decoration: const InputDecoration(labelText: 'Renavam')),
              DropdownButton<int>(
                value: selectedProprietarioId,
                hint: const Text('Selecione o proprietário'),
                isExpanded: true,
                items: proprietarios.map((p) {
                  return DropdownMenuItem<int>(
                    value: p.id,
                    child: Text(p.nome),
                  );
                }).toList(),
                onChanged: (id) {
                  setState(() {
                    selectedProprietarioId = id;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (placaController.text.isEmpty ||
                    renavamController.text.isEmpty ||
                    selectedProprietarioId == null) return;

                // Recupera o objeto Proprietario pelo ID selecionado
                final pSelecionado = proprietarios.firstWhere((p) => p.id == selectedProprietarioId);

                final v = Veiculo(
                  id: veiculo?.id,
                  placa: placaController.text,
                  renavam: renavamController.text,
                  proprietario: pSelecionado,
                );

                if (veiculo == null) {
                  await _veiculoService.salvar(v);
                } else {
                  await _veiculoService.atualizar(v);
                }

                Navigator.pop(context);
                _refresh();
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }


  // Deletar veículo
  void _delete(Veiculo v) async {
    await _veiculoService.deletar(v.id!);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Veículos')),
      body: FutureBuilder<List<Veiculo>>(
        future: _futureVeiculos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum veículo encontrado.'));
          }

          final veiculos = snapshot.data!;
          return ListView.builder(
            itemCount: veiculos.length,
            itemBuilder: (_, index) {
              final v = veiculos[index];
              return ListTile(
                title: Text(v.placa),
                subtitle: Text('Proprietário: ${v.proprietario.nome}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _showForm(veiculo: v)),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(v)),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
