import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'data_screen.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  bool scanned = false;

  void _processQRCode(String rawData) {
    try {
      // Split by commas
      List<String> parts = rawData.split(',');
      // Decode %20, %40 etc.
      List<String> decoded = parts.map((e) => Uri.decodeComponent(e.trim())).toList();

      // Prepare structured map
      Map<String, String> data = {
        "id": decoded.isNotEmpty ? decoded[0] : "",
        "empCode": decoded.length > 1 ? decoded[1] : "",
        "name": decoded.length > 3 ? "${decoded[3]} ${decoded[4]}" : "",
        "designation": decoded.length > 5 ? decoded[5] : "",
        "company": decoded.length > 6 ? decoded[6] : "",
        "address": decoded.length > 7 ? decoded[7] : "",
        "email": decoded.length > 9 ? decoded[9] : "",
        "phone": decoded.length > 10 ? decoded[10] : "",
      };

      // Navigate to next page with data
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => DataPage(data: data)),
      );
    } catch (e) {
      debugPrint("Error parsing QR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("QR Scanner")),
      body: MobileScanner(
        onDetect: (capture) {
          if (!scanned) {
            final List<Barcode> barcodes = capture.barcodes;
            for (final barcode in barcodes) {
              if (barcode.rawValue != null) {
                setState(() => scanned = true);
                _processQRCode(barcode.rawValue!);
              }
            }
          }
        },
      ),
    );
  }
}