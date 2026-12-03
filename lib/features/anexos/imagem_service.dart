import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum StatusAnexo { sucesso, cancelado, permissaoNegada, negadaPermanentemente }

class ResultadoAnexo {
  final StatusAnexo status;
  final String? caminhoLocal;

  const ResultadoAnexo({required this.status, this.caminhoLocal});
}

class ImagemService {
  final ImagePicker _picker;

  ImagemService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  Future<ResultadoAnexo> capturarFotoCamera() async {
    final status = await Permission.camera.request();

    if (status.isPermanentlyDenied) {
      return const ResultadoAnexo(status: StatusAnexo.negadaPermanentemente);
    }
    if (!status.isGranted) {
      return const ResultadoAnexo(status: StatusAnexo.permissaoNegada);
    }

    final XFile? foto = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
      maxWidth: 1024,
    );

    if (foto == null) {
      return const ResultadoAnexo(status: StatusAnexo.cancelado);
    }

    return ResultadoAnexo(status: StatusAnexo.sucesso, caminhoLocal: foto.path);
  }

  Future<bool> abrirConfiguracoesApp() => openAppSettings();

  /// Descarta a cópia local quando o anexo ou a tarefa é removida (retenção mínima).
  Future<void> removerArquivoLocal(String? caminho) async {
    if (caminho == null || caminho.isEmpty) return;
    final file = File(caminho);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
