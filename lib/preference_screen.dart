import 'package:flutter/material.dart';
import 'training_camera_screen.dart'; // Make sure the filename matches exactly

class PreferenceScreen extends StatefulWidget {
  const PreferenceScreen({super.key});

  @override
  State<PreferenceScreen> createState() => _PreferenceScreenState();
}

class _PreferenceScreenState extends State<PreferenceScreen> {
  // Structure: A list of sets, each set has a list of custom fields
  List<Map<String, dynamic>> extractionSets = [
    {
      "name": "General",
      "fields": ["Total", "Date"],
      "isTrained": true,
    },
  ];

  int selectedSetIndex = 0;
  final TextEditingController _fieldController = TextEditingController();
  final TextEditingController _setNameController = TextEditingController();

  void _addNewSet() {
    if (extractionSets.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Maximum 5 sets allowed")),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("New Extraction Set"),
        content: TextField(
          controller: _setNameController,
          decoration: const InputDecoration(hintText: "e.g. Office, Grocery"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              if (_setNameController.text.isNotEmpty) {
                setState(() {
                  extractionSets.add({
                    "name": _setNameController.text,
                    "fields": [],
                    "isTrained": false,
                  });
                  _setNameController.clear();
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  void _addField() {
    if (_fieldController.text.isNotEmpty) {
      setState(() {
        extractionSets[selectedSetIndex]['fields'].add(_fieldController.text);
        _fieldController.clear();
      });
    }
  }
  

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevents back swipe to subscription
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFF),
        appBar: AppBar(
          automaticallyImplyLeading: false, // Removes back button
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text("Configure Extraction", style: TextStyle(color: Color(0xFF1A237E), fontWeight: FontWeight.bold)),
          actions: [
            if (extractionSets.length < 5)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: TextButton.icon(
                  onPressed: _addNewSet,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text("New Set"),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF448AFF)),
                ),
              )
          ],
        ),
        body: Column(
          children: [
            // 1. Horizontal Set Tabs (Vibrant Design)
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: extractionSets.length,
                itemBuilder: (context, index) {
                  bool isSelected = selectedSetIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => selectedSetIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        gradient: isSelected 
                            ? const LinearGradient(colors: [Color(0xFF448AFF), Color(0xFF00E5FF)])
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: isSelected 
                            ? [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8)] 
                            : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4)],
                      ),
                      child: Center(
                        child: Text(
                          extractionSets[index]['name'],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.blueGrey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // 2. Field Management Section
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Fields for ${extractionSets[selectedSetIndex]['name']}", 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A237E))),
                    const SizedBox(height: 15),
                    
                    // Add New Field Input
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _fieldController,
                            decoration: InputDecoration(
                              hintText: "Add field (e.g. Tax, Vendor)",
                              filled: true,
                              fillColor: const Color(0xFFF0F4FF),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton.filled(
                          onPressed: _addField,
                          icon: const Icon(Icons.add),
                          style: IconButton.styleFrom(backgroundColor: const Color(0xFF7C4DFF)),
                        )
                      ],
                    ),
                    const SizedBox(height: 20),

                    // List of Fields
                    Expanded(
                      child: ListView.builder(
                        itemCount: extractionSets[selectedSetIndex]['fields'].length,
                        itemBuilder: (context, fIndex) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              dense: true,
                              leading: const Icon(Icons.label_important_outline, color: Color(0xFF448AFF)),
                              title: Text(extractionSets[selectedSetIndex]['fields'][fIndex]),
                              trailing: IconButton(
                                icon: const Icon(Icons.close, size: 18, color: Colors.redAccent),
                                onPressed: () {
                                  setState(() {
                                    extractionSets[selectedSetIndex]['fields'].removeAt(fIndex);
                                  });
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),
                    _buildScanButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  

 Widget _buildScanButton() {
  bool isTrained = extractionSets[selectedSetIndex]['isTrained'];
  bool hasFields = extractionSets[selectedSetIndex]['fields'].isNotEmpty;

  return SizedBox(
    width: double.infinity,
    height: 60,
    child: ElevatedButton.icon(
      onPressed: !hasFields ? null : () async {
        // NAVIGATE to the Training Camera and wait for a result
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TrainingCameraScreen(
              selectedSet: extractionSets[selectedSetIndex],
            ),
          ),
        );

        // If training was successful (result is true), update the UI
        if (result == true) {
          setState(() {
            extractionSets[selectedSetIndex]['isTrained'] = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Training Complete! Ready for Auto-Scan.")),
          );
        }
      },
      icon: Icon(isTrained ? Icons.document_scanner : Icons.model_training),
      label: Text(isTrained ? "SCAN BILL NOW" : "TRAIN NEW SET"),
      style: ElevatedButton.styleFrom(
        backgroundColor: isTrained ? const Color(0xFF00C853) : const Color(0xFF448AFF),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
  );
}
}