import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

late List<CameraDescription> cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: CameraScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  bool isProcessing = false;
  String rawText = "";
  List<String> extractedIngredients = [];

  // Your ingredient dataset
  List<String> ingredientDataset = [
    "sugar", "milk", "cocoa", "salt", "wheat", "butter",
    "emulsifier", "vanilla", "water", "oil", "soy", "almond"
  ];

  final textRecognizer = TextRecognizer();

  @override
  void initState() {
    super.initState();
    _controller = CameraController(cameras[0], ResolutionPreset.medium);
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  Future<void> scanImage() async {
    if (isProcessing) return;
    isProcessing = true;

    final image = await _controller.takePicture();
    final inputImage = InputImage.fromFilePath(image.path);

    final recognizedText =
        await textRecognizer.processImage(inputImage);

    String text = recognizedText.text.toLowerCase();

    List<String> found = ingredientDataset
        .where((ing) => text.contains(ing))
        .toList();

    setState(() {
      rawText = text;
      extractedIngredients = found;
    });

    isProcessing = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Ingredient OCR")),
  body: SingleChildScrollView(
  child: Column(
    children: [
      AspectRatio(
        aspectRatio: _controller.value.aspectRatio,
        child: CameraPreview(_controller),
      ),
      ElevatedButton(
        onPressed: scanImage,
        child: const Text("Scan Label"),
      ),
      const SizedBox(height: 10),
      const Text("Detected Ingredients:",
          style: TextStyle(fontWeight: FontWeight.bold)),
      ...extractedIngredients.map((e) => Text("• $e")),
    ],
  ),
),

    );
  }
}
