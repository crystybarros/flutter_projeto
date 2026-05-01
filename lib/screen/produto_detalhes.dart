import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/produto.dart';
import 'dart:io';

class ProdutoDetalhes extends StatelessWidget {
  const ProdutoDetalhes({
    super.key,
    required this.produto,
    required this.onVoltar,
  });

  final Produto produto;
  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(produto.nome),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onVoltar,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (produto.imagem.isNotEmpty)
              produto.imagem.startsWith('http')
                  ? Image.network(produto.imagem, height: 150)
                  : Image.file(File(produto.imagem), height: 150),

            const SizedBox(height: 16),

            Text("Descrição: ${produto.descricao}"),
            Text("Marca: ${produto.marca}"),
            Text("Peso: ${produto.peso}"),
            Text("Código de Barras: ${produto.codigoBarras}"),
          ],
        ),
      ),
    );
  }
}
