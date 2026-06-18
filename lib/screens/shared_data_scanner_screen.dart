import '../providers/health_provider.dart'; 
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // ✅ Added Riverpod import
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/shared_data_payload.dart';

// ✅ FIXED: Changed to ConsumerStatefulWidget
class SharedDataScannerScreen extends ConsumerStatefulWidget {
  const SharedDataScannerScreen({super.key});

  @override
  ConsumerState<SharedDataScannerScreen> createState() => _SharedDataScannerScreenState();
}

// ✅ FIXED: Changed to ConsumerState to expose the global 'ref' object
class _SharedDataScannerScreenState extends ConsumerState<SharedDataScannerScreen> {
  String? _decodedData;

  @override
  Widget build(BuildContext context) {
    // ✅ This will now resolve properly with zero build errors!
    final stressAsync = ref.watch(stressStreamProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Friend\'s Matrix', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: MobileScanner(
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  final raw = barcode.rawValue;
                  if (raw != null) {
                    try {
                      final payload = SharedDataPayload.fromJson(raw);
                      setState(() {
                        _decodedData = 'State: ${payload.stateLabel}\nHRV: ${payload.hrv}\nNote: ${payload.recentNote}\nLocation: ${payload.latitude}, ${payload.longitude}';
                      });
                    } catch (e) {
                      setState(() {
                        _decodedData = 'Invalid QR data';
                      });
                    }
                    return;
                  }
                }
              },
            ),
          ),
          if (_decodedData != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.white.withOpacity(0.08) 
                    : Colors.black.withOpacity(0.05),
                border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
              ),
              child: Text(
                _decodedData!,
                style: const TextStyle(fontSize: 14, height: 1.4, fontFamily: 'Courier'),
              ),
            ),
        ],
      ),
    );
  }
}