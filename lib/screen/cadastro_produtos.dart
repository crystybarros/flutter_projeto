import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/produto.dart';
import 'package:flutter_application_1/screen/leitorCodigoBarras.dart';
import 'package:flutter_application_1/services/produtos_service.dart';
import 'package:flutter_application_1/services/session_service.dart';
import 'package:flutter_application_1/widgets/seletor_imagem.dart';
import 'dart:io';

// Widget principal da tela de cadastro/edição
class CadastroProdutos extends StatefulWidget {
  final Produto? produto;
  // Se for null = novo produto
  // Se tiver valor = edição de produto existente

  const CadastroProdutos({super.key, this.produto});

  @override
  State<CadastroProdutos> createState() => _CadastroProdutosState();
}

class _CadastroProdutosState extends State<CadastroProdutos> {
  // Chave do formulário (usada para validação futuramente)
  final _formKey = GlobalKey<FormState>();

  // Serviço que conversa com a API
  final _service = ProdutosService();

  // Controllers dos campos de texto
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _codigoBarrasController = TextEditingController();
  final _marcaController = TextEditingController();

  // Variáveis de estado
  int _categoriaSelecionada = 1;
  int _status = 1; // 1 = ativo, 0 = inativo
  bool _carregando = false;

  // Imagem
  File? _imagemSelecionada;
  String? _imagemExistente;

  @override
  void initState() {
    super.initState();

    // Se for edição, preenche os campos com os dados do produto
    if (widget.produto != null) {
      _nomeController.text = widget.produto!.nome;
      _descricaoController.text = widget.produto!.descricao;
      _marcaController.text = widget.produto!.marca;
      _codigoBarrasController.text = widget.produto!.codigoBarras;

      _imagemExistente = widget.produto!.imagem;

      // Se tiver imagem salva, tenta carregar
      _imagemSelecionada = widget.produto!.imagem.isNotEmpty
          ? File(widget.produto!.imagem)
          : null;

      _categoriaSelecionada = widget.produto!.categoria;
      _status = widget.produto!.status;
    }
  }

  @override
  void dispose() {
    // Libera memória dos controllers
    _nomeController.dispose();
    _descricaoController.dispose();
    _codigoBarrasController.dispose();
    _marcaController.dispose();
    super.dispose();
  }

  // Abre a tela de leitura de código de barras
  Future<void> _lerCodigoBarras() async {
    final String? resultado = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const leitorCodigoBarras()),
    );

    // Se retornou valor, preenche o campo
    _codigoBarrasController.text = resultado?.isNotEmpty == true
        ? resultado!
        : '';
  }

  // Função principal de salvar (cadastrar ou atualizar)
  void _cadastrarProduto() async {
    // Pega o token do usuário logado
    String token = await SessionService().obterToken();

    setState(() => _carregando = true);

    try {
      // Cria objeto Produto com dados do formulário
      final produto = Produto(
        id: widget.produto?.id ?? 0,
        nome: _nomeController.text,
        descricao: _descricaoController.text,
        categoria: _categoriaSelecionada,
        codigoBarras: _codigoBarrasController.text,
        marca: _marcaController.text,
        imagem: _imagemSelecionada != null
            ? _imagemSelecionada!.path
            : _imagemExistente ?? '',
        status: _status,
      );

      String resultado;

      // Se não existe produto → cadastra
      if (widget.produto == null) {
        resultado = await _service.cadastrarProdutoComImagem(
          token: token,
          produto: produto,
          imagemFile: _imagemSelecionada,
        );
      }
      // Senão → atualiza
      else {
        resultado = await _service.atualizarProdutoComImagem(
          token: token,
          id: widget.produto!.id,
          produto: produto,
          imagemFile: _imagemSelecionada,
        );
      }

      setState(() => _carregando = false);

      // Mostra mensagem na tela
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resultado),
            backgroundColor: resultado.contains("sucesso")
                ? Colors.green
                : Colors.red,
          ),
        );

        // Se deu certo, volta para tela anterior
        if (resultado.contains("sucesso")) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      // Se der erro
      setState(() => _carregando = false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Verifica se é edição ou cadastro
    final bool isEditing = widget.produto != null;
    final titulo = isEditing ? 'Editar Produto' : 'Novo Produto';

    return Scaffold(
      appBar: AppBar(title: Text(titulo), backgroundColor: Colors.deepPurple),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),

        child: Form(
          key: _formKey,

          child: Column(
            children: [
              // Seleção de imagem
              SeletorImagem(
                imagemAtual: _imagemSelecionada,
                imagemExistente: _imagemExistente,
                quandoImagemSelecionada: (img) {
                  setState(() {
                    _imagemSelecionada = img;
                    _imagemExistente = null;
                  });
                },
              ),

              // Campo código de barras + botão de scanner
              TextFormField(
                controller: _codigoBarrasController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  suffix: TextButton(
                    onPressed: _lerCodigoBarras,
                    child: const Icon(Icons.qr_code_scanner),
                  ),
                  labelText: 'Codigo de Barras',
                ),
              ),

              // Nome
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  labelText: 'Nome do Produto',
                ),
              ),

              // Descrição
              TextFormField(
                controller: _descricaoController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  labelText: 'Descrição do produto',
                ),
              ),

              // Marca
              TextFormField(
                controller: _marcaController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  labelText: 'Marca',
                ),
              ),

              // Categoria (dropdown)
              DropdownButtonFormField(
                initialValue: _categoriaSelecionada.toString(),
                items: const [
                  DropdownMenuItem(value: '1', child: Text('Eletrônicos')),
                  DropdownMenuItem(value: '2', child: Text('Roupas')),
                  DropdownMenuItem(value: '3', child: Text('Alimentos')),
                ],
                decoration: InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _categoriaSelecionada = value != null
                        ? int.parse(value)
                        : 1;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Switch ativo/inativo
              SwitchListTile(
                title: const Text('Produto ativo'),
                value: _status == 1,
                onChanged: (value) {
                  setState(() => _status = value ? 1 : 0);
                },
              ),

              const SizedBox(height: 16),

              // Botão salvar
              SizedBox(
                height: 40,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _cadastrarProduto,
                  child: _carregando
                      ? const CircularProgressIndicator()
                      : Text(isEditing ? 'Atualizar' : 'Cadastrar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
