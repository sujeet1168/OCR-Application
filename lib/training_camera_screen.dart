import 'dart:io';
import 'dart:convert'; // For jsonEncode
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'excel_helper.dart';

class TrainingCameraScreen extends StatefulWidget {
  final Map<String, dynamic> selectedSet;
  const TrainingCameraScreen({super.key, required this.selectedSet});

  @override
  State<TrainingCameraScreen> createState() => _TrainingCameraScreenState();
}

class _TrainingCameraScreenState extends State<TrainingCameraScreen> {
  CameraController? _controller;
  File? _selectedImage;
  RecognizedText? _recognizedText;
  bool _isProcessing = false;
  
  // These store the REAL size of the photo to fix your "Blue Box" scaling
  double _imageWidth = 1.0;
  double _imageHeight = 1.0;

  final TextRecognizer _textRecognizer = TextRecognizer();
  final ImagePicker _picker = ImagePicker();
  Map<String, String> mappedData = {};

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    _controller = CameraController(cameras[0], ResolutionPreset.max, enableAudio: false);
    await _controller!.initialize();
    if (mounted) setState(() {});
  }

  // --- 1. IMAGE PROCESSING ---
  Future<void> _processImage(String path) async {
    setState(() => _isProcessing = true);
    
    // Get real image dimensions for scaling
    final bytes = await File(path).readAsBytes();
    final decodedImage = await decodeImageFromList(bytes);
    
    final inputImage = InputImage.fromFilePath(path);
    final result = await _textRecognizer.processImage(inputImage);
    
    setState(() {
      _imageWidth = decodedImage.width.toDouble();
      _imageHeight = decodedImage.height.toDouble();
      _selectedImage = File(path);
      _recognizedText = result;
      _isProcessing = false;
    });
  }
String _cleanExtractedText(String text, {bool isNumeric = false}) {
  // 1. Remove common border noise like |, _, /, \, or $
  String cleaned = text.replaceAll(RegExp(r'[|_/\\$S]'), '');

  if (isNumeric) {
    // 2. For amounts, keep ONLY digits and the decimal point
    // This turns "65$.75" into "65.75" or "655.75"
    cleaned = cleaned.replaceAll(RegExp(r'[^0-9.]'), '');
    
    // 3. Fix cases where a border was read as a '5' or '1' if necessary, 
    // but usually, clearing non-digits is enough.
  }

  return cleaned.trim();
}
  // --- 2. FIELD SELECTION (The Menu) ---
// Change 'TextElement element' to 'TextLine line'
void _showFieldSelector(TextLine line) {
  // CLEAN THE TEXT BEFORE SHOWING IT
  final String cleanText = _cleanExtractedText(line.text);
  
  // If the line was just a border and became empty, don't show the menu
  if (cleanText.isEmpty) return;

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) => Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Assign Cleaned Text:", style: TextStyle(color: Colors.grey[600])),
          Text("'$cleanText'", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const Divider(),
          ...widget.selectedSet['fields'].map<Widget>((field) {
            return ListTile(
              title: Text(field),
              onTap: () {
                setState(() => mappedData[field] = cleanText); // Save cleaned version
                Navigator.pop(context);
              },
            );
          }).toList(),
        ],
      ),
    ),
  );
}

  // --- 3. SAVE LOGIC ---
  Future<void> _saveTrainingAndExcel() async {
    // 1. Save Excel
    await ExcelHelper.saveToExcel(widget.selectedSet['name'], mappedData);
    
    // 2. Save Template for Auto-matching next time
    final prefs = await SharedPreferences.getInstance();
    String templateData = jsonEncode(mappedData);
    await prefs.setString("template_${widget.selectedSet['name']}", templateData);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Success! Data saved to Excel."), backgroundColor: Colors.green),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedImage != null && _recognizedText != null) {
      return _buildTrainingUI();
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_controller!),
          _buildCameraOverlay(),
          if (_isProcessing) const Center(child: CircularProgressIndicator(color: Colors.white)),
        ],
      ),
    );
  }

  // --- 4. THE INTERACTIVE UI ---
  Widget _buildTrainingUI() {
    return Scaffold(
      appBar: AppBar(title: const Text("Tap Text to Map")),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenW = constraints.maxWidth;
          final double screenH = constraints.maxHeight;

          // Scaling Math: Screen Size / Real Image Size
          final double scaleX = screenW / _imageWidth;
          final double scaleY = screenH / _imageHeight;

          return Stack(
            children: [
              Image.file(_selectedImage!, fit: BoxFit.fill, width: screenW, height: screenH),

           ..._recognizedText!.blocks.expand((b) => b.lines).map((line) {
  final rect = line.boundingBox;
  
  return Positioned(
    // We multiply the raw ML Kit coordinates by the scale we calculated
    left: rect.left * scaleX,
    top: rect.top * scaleY,
    child: GestureDetector(
      onTap: () => _showFieldSelector(line), // Error is now fixed!
      child: Container(
        width: rect.width * scaleX,
        height: rect.height * scaleY,
        decoration: BoxDecoration(
          border: Border.all(
            color: mappedData.containsValue(line.text) ? Colors.green : Colors.blue.withOpacity(0.5),
            width: 2,
          ),
          color: mappedData.containsValue(line.text) ? Colors.green.withOpacity(0.3) : Colors.blue.withOpacity(0.1),
        ),
      ),
    ),
  );
}).toList(),

              // Save Button
              Positioned(
                bottom: 20, left: 20, right: 20,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: mappedData.isEmpty ? null : _saveTrainingAndExcel,
                  child: Text(
                    mappedData.length >= widget.selectedSet['fields'].length 
                      ? "SAVE & GENERATE EXCEL" 
                      : "MAP FIELDS (${mappedData.length}/${widget.selectedSet['fields'].length})",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCameraOverlay() {
    return Positioned(
      bottom: 40, left: 0, right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.photo_library, color: Colors.white, size: 35),
            onPressed: () async {
              final XFile? img = await _picker.pickImage(source: ImageSource.gallery);
              if (img != null) _processImage(img.path);
            },
          ),
          GestureDetector(
            onTap: () async {
              final img = await _controller!.takePicture();
              _processImage(img.path);
            },
            child: const CircleAvatar(radius: 35, backgroundColor: Colors.white, child: Icon(Icons.camera_alt, size: 40, color: Colors.black)),
          ),
          const SizedBox(width: 50),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textRecognizer.close();
    super.dispose();
  }
}