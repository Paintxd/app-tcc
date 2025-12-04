import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:food_analyzer/presentation/camera/camera_component.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;

import '../../configuration/upload_image.dart';
import '../check_result/check_result_view.dart';
import '../widgets/button_full_widget.dart';

class OpenCamera extends StatefulWidget {
  const OpenCamera({super.key});

  @override
  State<OpenCamera> createState() => _OpenCameraState();
}

class _OpenCameraState extends State<OpenCamera> with WidgetsBindingObserver {
  CameraController? controller;
  bool _loading = true;

  bool _cameraPermissionIsGranted = false;
  late CameraDescription _currentCamera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _handleCameraPermission();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed && !_cameraPermissionIsGranted) {
      final permissionStatus = await Permission.camera.status;
      if (permissionStatus.isGranted) {
        await _handleCameraPermission();
      }
      _setLoadingComponent(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _buildComponent()),
    );
  }

  Widget _buildComponent() {
    if (!_loading) {
      if (controller != null && controller!.value.isInitialized && _cameraPermissionIsGranted) {
        return CameraComponent(
          cameraController: controller!,
          onTakePhoto: _takePicture,
        );
      }
      if (!_cameraPermissionIsGranted) {
        return _cameraNotGrantedComponent();
      }
    }
    return Center(child: CircularProgressIndicator());
  }

  Future<void> _handleCameraPermission() async {
    final permissionStatus = await Permission.camera.request();
    if (permissionStatus.isGranted) {
      _cameraPermissionIsGranted = true;
      await _configureCameras();
    } else {
      _cameraPermissionIsGranted = false;
    }
    _setLoadingComponent(false);
  }

  Future<void> _configureCameras() async {
    try {
      final cameras = await availableCameras();
      _currentCamera = cameras.first;
      await _handleCamera();
    } on Exception catch (_) {}
  }

  Future<void> _handleCamera() async {
    try {
      controller = CameraController(
        _currentCamera,
        ResolutionPreset.max,
        enableAudio: false,
      );
      if (controller == null) return;
      await controller!.initialize();
      if (!mounted) {
        return;
      }
      controller!.setFlashMode(FlashMode.off);
      await controller!.lockCaptureOrientation(
        DeviceOrientation.portraitUp,
      );
      setState(() {});
    } catch (_) {}
  }

  void _setLoadingComponent(bool status) {
    setState(() {
      _loading = status;
    });
  }

  Widget _cameraNotGrantedComponent() {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
          padding: EdgeInsets.symmetric(horizontal: 24),
          width: size.width,
          child: ElevatedButton(
              onPressed: () {
                _setLoadingComponent(true);
                openAppSettings();
              },
              child: Text('Abrir Permissões'))),
    );
  }

  Future<void> _takePicture() async {
    try {
      _showAlertDialogLoading();
      // Tira a foto e obtém o arquivo
      final imageFile = await controller!.takePicture();

      // Lê os bytes da imagem capturada
      final imageBytes = await File(imageFile.path).readAsBytes();

      // Comprime a imagem (recebe Uint8List)
      final imageFileCompressed = await compressImage(imageBytes);
      if (imageFileCompressed == null) {
        Navigator.of(context).pop();
        throw Exception('Erro ao comprimir a imagem.');
      }

      // Cria um arquivo temporário com a imagem comprimida
      final tempFile = await _createFileFromBytes(imageFileCompressed);

      // Converte para base64
      final imageBase64 = toBase64(tempFile.path);

      // Chama edição/crop
      await _setEdition(imageFileCompressed, tempFile.path);

      // Exemplo de navegação para página de confirmação (ajuste conforme sua implementação)
      // unawaited(Navigator.of(context).push(
      //   MaterialPageRoute<void>(
      //     builder: (context) => ConfirmImagePage(
      //       appImageResult: AppImageResult(
      //         imageBase64: imageBase64,
      //         imageFile: tempFile.path,
      //       ),
      //       preConfirmImageFunction: () {},
      //     ),
      //   ),
      // ));
    } catch (e) {
      Navigator.of(context).pop();
      _dialogError(context);
    }
  }

  // Future<void> _takePicture() async {
  //   try {
  //     _showAlertDialogLoading();
  //     var imageFile = await controller!.takePicture();
  //     var imageFileCompressed = await compressImage(
  //       imageFile.path,
  //     );
  //     if (imageFileCompressed == null) {
  //       Navigator.of(context).pop();
  //       throw Exception('Erro ao comprimir a imagem.');
  //     }
  //     var imageBase64 = toBase64(imageFileCompressed.path);
  //     Navigator.pop(context);
  //     _setEdition(
  //       await imageFileCompressed.readAsBytes(),
  //       imageFileCompressed.path,
  //     );
  //     unawaited(Navigator.of(context).push(
  //       MaterialPageRoute<void>(
  //         builder: (context) => ConfirmImagePage(
  //           appImageResult: AppImageResult(
  //             imageBase64: imageBase64,
  //             imageFile: imageFile.path,
  //           ),
  //           preConfirmImageFunction: () {},
  //         ),
  //       ),
  //     ));
  //   } on Exception catch (_) {
  //     throw Exception('Erro ao tirar foto.');
  //   }
  // }

  Future<File> _createFileFromBytes(Uint8List bytes) async {
    final tempDir = await getTemporaryDirectory();
    final imagePath = '${tempDir.path}/image.jpg';
    final file = await File(imagePath).writeAsBytes(bytes);
    return file;
  }

  Future<void> _setEdition(Uint8List? bytes, String? filePath) async {
    try {
      late File file;
      file = await _createFileFromBytes(bytes!);

      final croppedFile = await ImageCropper().cropImage(
        sourcePath: file.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Editar imagem',
            toolbarColor: Colors.green,
            toolbarWidgetColor: Colors.white,
            showCropGrid: true,
            lockAspectRatio: false,
            initAspectRatio: CropAspectRatioPreset.square,
            activeControlsWidgetColor: Colors.green,
          ),
          IOSUiSettings(
            title: 'Editar imagem',
            doneButtonTitle: 'Concluir',
            cancelButtonTitle: 'Cancelar',
            rotateClockwiseButtonHidden: true,
            showCancelConfirmationDialog: true,
            showActivitySheetOnDone: false,
            hidesNavigationBar: true,
          ),
        ],
      );
      final croppedBytes = await croppedFile?.readAsBytes();
      if (croppedBytes == null) {
        _dialogError(context);
        return;
      }

      final result = await compressImage(croppedBytes);
      if (result == null) {
        _dialogError(context);
        return;
      }
      var fileCompress = await _createFileFromBytes(result);

      var imageUrl = await UploadImage().saveImage(fileCompress.path);
      print(imageUrl);
      Navigator.pop(context);

      Navigator.pop(context);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => CheckResultView(imageBase64: croppedBytes, imageUrl: imageUrl),
        ),
      );
    } catch (e) {
      _dialogError(context);
    }
  }

  Future<void> _dialogError(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Erro inesperado'),
          content: const Text('Ocorreu um erro insperado, por favor tente novamente mais tarde',
              style: TextStyle(fontWeight: FontWeight.bold)),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  static const _maxLength = 2000000;

  Future<Uint8List?> compressImage(Uint8List imageBytes) async {
    var encoded = imageBytes;
    var length = encoded.lengthInBytes;
    var factor = _maxLength / length;
    var image = await compute(_decodeImage, encoded);
    if (image == null) {
      return null;
    }
    while (length > _maxLength) {
      final newWidth = (image!.width * factor).toInt();
      image = img.copyResize(
        image,
        width: newWidth,
      );
      encoded = _encodeImage(image);
      length = encoded.lengthInBytes;
      factor = _maxLength / length;
    }
    final encodedImage = _encodeImage(image!);
    return encodedImage;
  }

  static img.Image? _decodeImage(Uint8List original) {
    return img.decodeImage(original);
  }

  Uint8List _encodeImage(img.Image original) {
    final croppedList = img.encodeJpg(original, quality: 75);
    final croppedBytes = Uint8List.fromList(croppedList);
    return croppedBytes;
  }

  static String toBase64(String filePath) {
    var bytes = File(filePath).readAsBytesSync();
    var data = base64.encode(bytes);
    return 'data:image/jpeg;base64,$data';
  }

  void _showAlertDialogLoading() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SizedBox(
            height: 100,
            child: Column(
              children: const [
                SizedBox(height: 20),
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text(
                  'Carregando...',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppImageResult {
  final String? imageBase64;
  final String? imageFile;

  AppImageResult({this.imageBase64, this.imageFile});
}
