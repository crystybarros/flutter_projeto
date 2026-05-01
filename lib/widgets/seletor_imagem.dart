import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/imagem_service.dart';

class SeletorImagem extends StatelessWidget {
  final File? imagemAtual;
  final String? imagemExistente;
  final ValueChanged<File> quandoImagemSelecionada;

  const SeletorImagem({
    super.key,
    required this.imagemAtual,
    required this.quandoImagemSelecionada,
    this.imagemExistente,
  });

  Future<void> _abrirOpcoes(BuildContext context) async {
    final service = ImagemService();

    Future<void> selecionarImagemGaleria() async {
      Navigator.pop(context);
      final img = await service.pegarDaGaleria();
      if (img != null) quandoImagemSelecionada(img);
    }

    Future<void> abrirCamera() async {
      Navigator.pop(context);
      final img = await service.tirarFoto();
      if (img != null) quandoImagemSelecionada(img);
    }

    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Câmera"),
              onTap: abrirCamera,
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Galeria'),
              onTap: selecionarImagemGaleria,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (imagemAtual != null) {
      imageProvider = FileImage(imagemAtual!);
    } else if (imagemExistente != null &&
        imagemExistente!.isNotEmpty &&
        imagemExistente!.startsWith('http')) {
      imageProvider = NetworkImage(imagemExistente!);
    }

    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blueGrey),
            borderRadius: BorderRadius.circular(8),
            image: imageProvider != null
                ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
                : null,
          ),
          child: imageProvider == null
              ? const Center(child: Text("Nenhuma imagem selecionada"))
              : null,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: IconButton(
            onPressed: () => _abrirOpcoes(context),
            icon: const Icon(Icons.edit),
          ),
        ),
      ],
    );
  }
}
