import 'package:flutter/material.dart';
import '../model/Proprietario.dart';
import '../services/proprietario_service.dart';

class ProprietariosPage extends StatefulWidget {
  const ProprietariosPage({super.key});

  @override
  State<ProprietariosPage> createState() => _ProprietariosPageState();
}

class _ProprietariosPageState extends State<ProprietariosPage> {
  final ProprietarioService _service = ProprietarioService();
  late Future<List<Proprietario>> _futureProprietarios;

  @override
  void initState() {
    super.initState();
    _futureProprietarios = _service.listarTodos();
  }

  // Recarrega a lista
  void _refresh() {
    setState(() {
      _futureProprietarios = _service.listarTodos();
    });
  }

  // Tela para adicionar ou editar proprietário
  Future<void> _showForm({Proprietario? proprietario}) async {
    final TextEditingController cpfController =
    TextEditingController(text: proprietario?.cpfCnpj ?? '');
    final TextEditingController nomeController =
    TextEditingController(text: proprietario?.nome ?? '');
    final TextEditingController enderecoController =
    TextEditingController(text: proprietario?.endereco ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(proprietario == null ? 'Novo Proprietário' : 'Editar Proprietário'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: cpfController, decoration: const InputDecoration(labelText: 'CPF/CNPJ')),
            TextField(controller: nomeController, decoration: const InputDecoration(labelText: 'Nome')),
            TextField(controller: enderecoController, decoration: const InputDecoration(labelText: 'Endereço')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (cpfController.text.isEmpty || nomeController.text.isEmpty || enderecoController.text.isEmpty) return;

              final p = Proprietario(
                id: proprietario?.id,
                cpfCnpj: cpfController.text,
                nome: nomeController.text,
                endereco: enderecoController.text,
              );

              if (proprietario == null) {
                await _service.salvar(p);
              } else {
                await _service.atualizar(p);
              }

              Navigator.pop(context);
              _refresh();
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  // Deletar proprietário
  void _delete(Proprietario p) async {
    await _service.deletar(p.id!);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proprietários')),
      body: FutureBuilder<List<Proprietario>>(
        future: _futureProprietarios,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum proprietário encontrado.'));
          }

          final proprietarios = snapshot.data!;
          return ListView.builder(
            itemCount: proprietarios.length,
            itemBuilder: (_, index) {
              final p = proprietarios[index];
              return ListTile(
                title: Text(p.nome),
                subtitle: Text(p.cpfCnpj),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _showForm(proprietario: p)),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(p)),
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
