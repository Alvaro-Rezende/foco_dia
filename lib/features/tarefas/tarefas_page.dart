import 'dart:io';

import 'package:flutter/material.dart';

import '../anexos/imagem_service.dart';
import 'tarefa_model.dart';
import 'tarefas_view_model.dart';

class TarefasPage extends StatefulWidget {
  final TarefasViewModel viewModel;
  final ImagemService imagemService;
  final Future<void> Function() onLogout;

  const TarefasPage({
    super.key,
    required this.viewModel,
    required this.imagemService,
    required this.onLogout,
  });

  @override
  State<TarefasPage> createState() => _TarefasPageState();
}

class _TarefasPageState extends State<TarefasPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.carregarTudo();
  }

  void _mostrarSnack(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _abrirDialogoNovaTarefa() async {
    final controller = TextEditingController();
    String? caminhoFoto;
    String? avisoPermissao;
    bool bloqueadoPermanente = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nova Tarefa'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('campo_titulo_tarefa'),
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'Descrição da tarefa',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('botao_anexar_foto'),
                  onPressed: () async {
                    final res = await widget.imagemService.capturarFotoCamera();
                    setDialogState(() {
                      if (res.status == StatusAnexo.sucesso) {
                        caminhoFoto = res.caminhoLocal;
                        avisoPermissao = null;
                        bloqueadoPermanente = false;
                      } else if (res.status == StatusAnexo.permissaoNegada) {
                        avisoPermissao = 'Permissão de câmera negada. Você pode salvar sem foto.';
                      } else if (res.status ==
                          StatusAnexo.negadaPermanentemente) {
                        avisoPermissao = 'Câmera bloqueada nas configurações. Salve sem foto ou libere o acesso.';
                        bloqueadoPermanente = true;
                      }
                    });
                  },
                  icon: const Icon(Icons.camera_alt),
                  label: Text(
                    caminhoFoto != null
                        ? 'Foto anexada ✓'
                        : 'Anexar foto (opcional)',
                  ),
                ),
                if (avisoPermissao != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    avisoPermissao!,
                    style: const TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                  if (bloqueadoPermanente)
                    TextButton(
                      onPressed: () =>
                          widget.imagemService.abrirConfiguracoesApp(),
                      child: const Text('Abrir Configurações'),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await widget.imagemService.removerArquivoLocal(caminhoFoto);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              key: const Key('botao_salvar_tarefa'),
              onPressed: () async {
                final titulo = controller.text.trim();
                if (titulo.isEmpty) return;
                Navigator.pop(ctx);
                final erro = await widget.viewModel.adicionarTarefa(
                  titulo,
                  caminhoFoto: caminhoFoto,
                );
                if (erro != null) _mostrarSnack(erro);
              },
              child: Text(
                avisoPermissao != null ? 'Salvar sem foto' : 'Salvar',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirDialogoEditar(Tarefa tarefa) async {
    final controller = TextEditingController(text: tarefa.titulo);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Tarefa'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final novo = controller.text.trim();
              if (novo.isEmpty) return;
              Navigator.pop(ctx);
              final erro = await widget.viewModel.editarTitulo(tarefa, novo);
              if (erro != null) _mostrarSnack(erro);
            },
            child: const Text('Atualizar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FocoDia'),
        actions: [
          IconButton(
            key: const Key('botao_atualizar'),
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () => widget.viewModel.carregarTudo(),
          ),
          IconButton(
            key: const Key('botao_logout'),
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => widget.onLogout(),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return Column(
            children: [
              _buildCardClima(),
              Expanded(child: _buildConteudoTarefas()),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('fab_nova_tarefa'),
        onPressed: _abrirDialogoNovaTarefa,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCardClima() {
    final clima = widget.viewModel.clima;
    final erroClima = widget.viewModel.erroClima;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.wb_sunny_outlined, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: clima != null
                  ? Text(
                      'Lavras: ${clima.temperatura.toStringAsFixed(1)}°C • ${clima.descricao}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    )
                  : Text(
                      erroClima ?? 'Consultando previsão do tempo...',
                      style: TextStyle(
                        color: erroClima != null
                            ? Colors.red
                            : Colors.grey[700],
                      ),
                    ),
            ),
            if (erroClima != null)
              TextButton(
                onPressed: () => widget.viewModel.carregarClima(),
                child: const Text('Tentar novamente'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildConteudoTarefas() {
    final state = widget.viewModel.state;

    if (state is TarefasLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is TarefasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(state.mensagem, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('botao_retry_tarefas'),
                onPressed: () => widget.viewModel.carregarTarefas(),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is TarefasEmpty) {
      return Center(
        child: Text(
          state.isOffline
              ? 'Modo offline: nenhuma tarefa salva localmente.'
              : 'Nenhuma tarefa cadastrada. Toque no + para começar!',
          textAlign: TextAlign.center,
        ),
      );
    }

    final success = state as TarefasSuccess;
    return Column(
      children: [
        if (success.isOffline)
          Container(
            width: double.infinity,
            color: Colors.amber.shade200,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: Text(
              'Modo offline — dados salvos às ${success.horarioCache ?? "--:--"}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: success.tarefas.length,
            itemBuilder: (context, index) {
              final tarefa = success.tarefas[index];
              final temFoto =
                  tarefa.caminhoFotoLocal != null &&
                  File(tarefa.caminhoFotoLocal!).existsSync();

              return ListTile(
                leading: Checkbox(
                  value: tarefa.concluida,
                  onChanged: (_) async {
                    final erro = await widget.viewModel.alternarConclusao(
                      tarefa,
                    );
                    if (erro != null) _mostrarSnack(erro);
                  },
                ),
                title: Text(
                  tarefa.titulo,
                  style: TextStyle(
                    decoration: tarefa.concluida
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: temFoto ? const Text('Com foto anexada 📷') : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _abrirDialogoEditar(tarefa),
                    ),
                    IconButton(
                      key: Key('excluir_${tarefa.titulo}'),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        final erro = await widget.viewModel.excluirTarefa(
                          tarefa,
                        );
                        if (erro != null) _mostrarSnack(erro);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
