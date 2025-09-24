import 'package:flutter/material.dart';
import '../controller/contact_controller.dart';
import '../controller/scanner_controller.dart';
import '../models/contact_model.dart';
import '../services/storage_info_services.dart';
import '../widgets/contact_card.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScannerController scannerController = ScannerController();
  final ContactController contactController = ContactController();
  final LocalStorageService localStorageService = LocalStorageService();

  bool _isInitializing = false;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();


  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await contactController.loadVisitors();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    if (_isInitializing) return;

    setState(() {
      _isInitializing = true;
    });

    try {
      scannerController.resumeCamera();
    } catch (e) {
      print("Camera initialization error: $e");
    } finally {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'COMEX Scanner',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1976D2),
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.delete_outline, size: 24),
        //     onPressed: _showDeleteConfirmationDialog,
        //     tooltip: 'Clear all contacts',
        //   ),
        // ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
              Color(0xFFE3F2FD),
            ],
          ),
        ),
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                automaticallyImplyLeading: false,
                expandedHeight: MediaQuery.of(context).size.height * 0.4,
                pinned: false,
                floating: false,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      // Camera preview
                      AnimatedBuilder(
                        animation: scannerController,
                        builder: (context, child) {
                          if (!scannerController.isScanning) {
                            return _buildScannerPausedUI();
                          }
                          return MobileScanner(
                            controller: scannerController.mobileScannerController,
                            onDetect: (capture) =>
                                scannerController.onDetect(capture, context),
                            errorBuilder: (context, error) {
                              return _buildCameraErrorUI(error);
                            },
                          );
                        },
                      ),

                      if (scannerController.isScanning) _buildScannerOverlay(),

                      // Torch toggle button
                      if (scannerController.isScanning)
                        Positioned(
                          top: 40,
                          right: 16,
                          child: IconButton(
                            icon: Icon(
                              Icons.flashlight_on,
                              color: Colors.white,
                              size: 28,
                            ),
                            onPressed: () {
                              scannerController.toggleFlash();
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: Column(
            children: [
              // Scanning status indicator
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: AnimatedBuilder(
                  animation: scannerController,
                  builder: (context, child) {
                    if (_isInitializing) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Initializing Camera...',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      );
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          scannerController.isScanning
                              ? Icons.qr_code_scanner
                              : Icons.pause_circle,
                          color: scannerController.isScanning
                              ? Colors.green
                              : Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          scannerController.isScanning
                              ? 'Scanning...'
                              : 'Scanner Paused',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: scannerController.isScanning
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Visitors title
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.1),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Visitors',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[800],
                      ),
                    ),
                    AnimatedBuilder(
                      animation: contactController,
                      builder: (context, child) {
                        return Text(
                          '${contactController.visitors.length}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.blue[700],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Visitors list
              Expanded(
                child: RefreshIndicator(
                  key: _refreshIndicatorKey,
                  onRefresh: () async {
                    // Refresh visitors from API
                    await contactController.refreshVisitors();
                    // No need for setState(), AnimatedBuilder handles UI updates
                  },
                  color: const Color(0xFF1976D2),
                  backgroundColor: Colors.white,
                  child: AnimatedBuilder(
                    animation: contactController,
                    builder: (context, child) {
                      if (contactController.isLoading) {
                        return _buildLoadingUI();
                      }

                      if (contactController.visitors.isEmpty) {
                        return _buildEmptyStateUI();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: contactController.visitors.length,
                        itemBuilder: (context, index) {
                          final visitor = contactController.visitors[index];
                          return ContactCard(visitor: visitor);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () async {
      //     if (_isInitializing) return;
      //
      //     setState(() {
      //       _isInitializing = true;
      //     });
      //
      //     try {
      //       scannerController.resumeCamera();
      //       ScaffoldMessenger.of(context).showSnackBar(
      //         SnackBar(
      //           content: const Text('Scanning activated'),
      //           duration: const Duration(seconds: 1),
      //           behavior: SnackBarBehavior.floating,
      //           backgroundColor: Colors.green,
      //           shape: RoundedRectangleBorder(
      //             borderRadius: BorderRadius.circular(8),
      //           ),
      //         ),
      //       );
      //     } catch (e) {
      //       ScaffoldMessenger.of(context).showSnackBar(
      //         SnackBar(
      //           content: Text('Failed to start camera: $e'),
      //           duration: const Duration(seconds: 2),
      //           backgroundColor: Colors.red,
      //           shape: RoundedRectangleBorder(
      //             borderRadius: BorderRadius.circular(8),
      //           ),
      //         ),
      //       );
      //     } finally {
      //       setState(() {
      //         _isInitializing = false;
      //       });
      //     }
      //   },
      //   backgroundColor: const Color(0xFF1976D2),
      //   foregroundColor: Colors.white,
      //   child: const Icon(Icons.qr_code_scanner, size: 28),
      //   shape: RoundedRectangleBorder(
      //     borderRadius: BorderRadius.circular(16),
      //   ),
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildScannerPausedUI() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF1976D2).withOpacity(0.7),
            const Color(0xFF42A5F5).withOpacity(0.7),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt_outlined, size: 50, color: Colors.white),
            const SizedBox(height: 16),
            const Text(
              "Scanner Paused",
              style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              "Tap the scan button to resume",
              style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraErrorUI(dynamic error) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF1976D2).withOpacity(0.7),
            const Color(0xFF42A5F5).withOpacity(0.7),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.white),
            const SizedBox(height: 16),
            const Text(
              'Camera Error',
              style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Please check camera permissions',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.white.withOpacity(0.5),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.all(40),
      child: CustomPaint(
        painter: _ScannerOverlayPainter(),
      ),
    );
  }

  Widget _buildLoadingUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF1976D2)),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading contacts...',
            style: TextStyle(color: Colors.blue[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.contact_page, size: 60, color: Colors.blue[300]),
          const SizedBox(height: 16),
          Text(
            'No visitors yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.blue[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan a QR code to add your first visitor',
            style: TextStyle(color: Colors.blue[500]),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear All Contacts?', style: TextStyle(color: Color(0xFF1976D2))),
          content: const Text('This will remove all scanned contacts. This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                contactController.clearVisitors();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('All contacts cleared'),
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              },
              child: const Text('Clear', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Draw border
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Draw corners
    final cornerLength = 20.0;

    // Top left corner
    canvas.drawLine(const Offset(0, 0), Offset(cornerLength, 0), paint);
    canvas.drawLine(const Offset(0, 0), Offset(0, cornerLength), paint);

    // Top right corner
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - cornerLength, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cornerLength), paint);

    // Bottom left corner
    canvas.drawLine(Offset(0, size.height), Offset(cornerLength, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - cornerLength), paint);

    // Bottom right corner
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - cornerLength, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - cornerLength), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}