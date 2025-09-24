import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/storage_info_services.dart';
import '../view/contact_form.dart';
import '../widgets/contact_card.dart';
import 'contact_controller.dart';

class ScannerController with ChangeNotifier {
  Barcode? scannedResult;
  bool _isScanning = false;
  bool _isTorchOn = false;
  bool _isCameraInitialized = false;

  final MobileScannerController mobileScannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    formats: [BarcodeFormat.qrCode],
    autoStart: false,
  );

  bool get isScanning => _isScanning;
  bool get isTorchOn => _isTorchOn;

  // Initialize camera method
  Future<void> initializeCamera() async {
    try {
      await mobileScannerController.start();
      _isScanning = true;
      _isCameraInitialized = true;
      notifyListeners();
    } catch (e) {
      _isScanning = false;
      _isCameraInitialized = false;
      notifyListeners();
      rethrow;
    }
  }

  // void onDetect(BarcodeCapture capture, BuildContext context) {
  //   final List<Barcode> barcodes = capture.barcodes;
  //
  //   if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
  //     scannedResult = barcodes.first;
  //     _isScanning = false;
  //     notifyListeners();
  //     processScannedData(barcodes.first.rawValue!, context);
  //   }
  // }

  void onDetect(BarcodeCapture capture, BuildContext context) {
    final String rawValue = capture.barcodes.first.rawValue ?? "";

    if (rawValue.isEmpty) return;

    // Example: 33641, 130710006791, , MOHAMED, BOUJAL, Business%20Development%20Director, Petro%20Infotech%20Private%20Limited, India, , boujal.mohamed%40petroinfotech.com, %2B919562213072,
    final parts = rawValue.split(',');

    final scannedData = {
      "id": parts.isNotEmpty ? parts[0].trim() : "",
      "empId": parts.length > 1 ? parts[1].trim() : "",
      "name": (parts.length > 3 ? "${parts[3].trim()} ${parts[4].trim()}" : "").trim(),
      "designation": parts.length > 5 ? parts[5].trim() : "",
      "company": parts.length > 6 ? parts[6].trim() : "",
      "address": parts.length > 7 ? parts[7].trim() : "",
      "email": parts.length > 9 ? parts[9].trim() : "",
      "phone": parts.length > 10 ? parts[10].trim() : "",
    };

    final contactController = ContactController();
    // Navigate to form and pass the data
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ContactFormScreen(scannedData: scannedData,
          onVisitorSaved: (newVisitor) {
            // Add the new visitor to the controller
            contactController.addVisitor(newVisitor);
          },),
      ),
    );
  }

  void processScannedData(String data, BuildContext context) {
    try {
      final parsedData = _parseScannedData(data);
      // Stop scanning before navigating away
      pauseCamera();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ContactFormScreen(scannedData: parsedData),
        ),
      ).then((_) {
        // Resume camera when returning from contact form
        resumeCamera();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid QR code format'),
          backgroundColor: Colors.red,
        ),
      );
      // Resume scanning after error
      resumeCamera();
    }
  }

  Map<String, dynamic> _parseScannedData(String data) {
    final lines = data.split('\n');
    final Map<String, dynamic> result = {};

    for (final line in lines) {
      final parts = line.split(':');
      if (parts.length >= 2) {
        result[parts[0].trim()] = parts[1].trim();
      } else if (line.contains(',')) {
        // Handle CSV format like your example
        final csvParts = line.split(',');
        if (csvParts.length >= 10) {
          // Map CSV positions to fields based on your example
          result['id'] = csvParts[1]?.trim() ?? '';
          result['name'] = '${csvParts[3]?.trim() ?? ''} ${csvParts[4]?.trim() ?? ''}';
          result['designation'] = csvParts[5].trim();
          result['company'] = csvParts[5]?.trim() ?? '';
          result['address'] = csvParts[6]?.trim() ?? '';
          result['email'] = csvParts[9]?.trim() ?? '';
          result['phone'] = csvParts[10]?.trim() ?? '';
        }
      }
    }
    // Decode URL encoded values
    result.forEach((key, value) {
      if (value is String) {
        try {
          result[key] = Uri.decodeComponent(value);
        } catch (e) {
          // If decoding fails, keep original value
          print("Failed to decode $key: $value");
        }
      }
    });
    return result;
  }

  void toggleFlash() {
    try {
      mobileScannerController.toggleTorch();
      _isTorchOn = !_isTorchOn;
      notifyListeners();
    } catch (e) {
      print("Error toggling flash: $e");
    }
  }

  void resumeCamera() {
    try {
      mobileScannerController.start();
      _isScanning = true;
      scannedResult = null;
      notifyListeners();
    } catch (e) {
      _isScanning = false;
      notifyListeners();
    }
  }

  void pauseCamera() {
    mobileScannerController.stop();
    _isScanning = false;
    notifyListeners();
  }

  @override
  void dispose() {
    mobileScannerController.dispose();
    super.dispose();
  }
}