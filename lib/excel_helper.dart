import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExcelHelper {
  static Future<void> saveToExcel(String setName, Map<String, String> mappedData) async {
    // 1. Create the Excel object
    var excel = Excel.createExcel();
    
    // 2. Access the sheet (using the Set Name)
    Sheet sheetObject = excel[setName];

    // 3. Add the Headers (Keys from your mapping)
    List<CellValue> headers = mappedData.keys
        .map((e) => TextCellValue(e))
        .toList();
    sheetObject.appendRow(headers);

    // 4. Add the Data (Values from your mapping)
    List<CellValue> dataRow = mappedData.values
        .map((e) => TextCellValue(e))
        .toList();
    sheetObject.appendRow(dataRow);

    // 5. Save the file to the phone's documents folder
    final directory = await getApplicationDocumentsDirectory();
    String filePath = "${directory.path}/$setName.xlsx";
    
    final fileBytes = excel.save();
    if (fileBytes != null) {
      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);
        
      // 6. Share it immediately so Sujeet can send it to WhatsApp
      await Share.shareXFiles([XFile(filePath)], text: 'Extracted Data for $setName');
    }
  }
}