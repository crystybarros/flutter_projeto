import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_1/model/produto.dart';
import 'package:http/http.dart' as http;

class ProdutosService {
  static const String _baseUrl = 'https://api.liliaborges.com.br/api';

  // =========================
  // LISTAR PRODUTOS
  // =========================
  Future<List<Produto>> listarProdutos(String token) async {
    // Monta a URL: /produtos
    final url = Uri.parse('$_baseUrl/produtos');
    // Faz requisição GET para buscar produtos
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    // Se deu certo (status 200 até 299)
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> produtos = jsonDecode(response.body);
      return produtos.map((item) => Produto.fromJson(item)).toList();
    }
    return [];
  }

  /// =========================
  // CADASTRAR PRODUTO
  // =========================
  Future<String> cadastrarProdutoComImagem({
    required String token,
    //required int id,
    required Produto produto,
    File? imagemFile,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/produtos');

      // Cria requisição do tipo multipart (permite enviar arquivo + dados)
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });
      request.fields['nome'] = produto.nome;
      request.fields['descricao'] = produto.descricao;
      request.fields['categoria_id'] = produto.categoria.toString();
      request.fields['codigo_barras'] = produto.codigoBarras;
      request.fields['marca'] = produto.marca;
      request.fields['peso'] = produto.peso;
      request.fields['ativo'] = produto.status.toString();

      if (imagemFile != null) {
        var stream = http.ByteStream(imagemFile.openRead());
        var length = await imagemFile.length();

        var multipartFile = http.MultipartFile(
          'imagem',
          stream,
          length,
          filename: imagemFile.path.split('/').last,
        );

        request.files.add(multipartFile);
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return 'Produto cadastrado com sucesso!';
      } else {
        return 'Erro ao cadastrar produto: $responseBody';
      }
    } catch (e) {
      return 'Erro ao cadastrar produto: $e';
    }
  }

   // =========================
  // ATUALIZAR PRODUTO
  // =========================
  Future<String> atualizarProdutoComImagem({
    required String token,
    required int id,
    required Produto produto,
    File? imagemFile,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/produtos/$id');
      var request = http.MultipartRequest('PUT', url);
      request.fields['_method'] = 'PUT';

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.fields['nome'] = produto.nome;
      request.fields['descricao'] = produto.descricao;
      request.fields['categoria_id'] = produto.categoria.toString();
      request.fields['codigo_barras'] = produto.codigoBarras;
      request.fields['marca'] = produto.marca;
      request.fields['peso'] = produto.peso;
      request.fields['ativo'] = produto.status.toString();

      if (imagemFile != null) {
        var stream = http.ByteStream(imagemFile.openRead());
        var length = await imagemFile.length();

        var multipartFile = http.MultipartFile(
          'imagem',
          stream,
          length,
          filename: imagemFile.path.split('/').last,
        );

        request.files.add(multipartFile);
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return 'Produto atualizado com sucesso!';
      } else {
        return 'Erro: ${response.statusCode} $responseBody';
      }
    } catch (e) {
      return 'Erro ao atualizar: $e';
    }
  }
}
