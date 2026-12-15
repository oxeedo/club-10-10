import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:toastification/toastification.dart';
import '../../providers/event_provider.dart';
import '../../theme/app_theme.dart';
import '../../models/event_model.dart';

class TicketScannerScreen extends StatefulWidget {
  const TicketScannerScreen({super.key});

  @override
  State<TicketScannerScreen> createState() => _TicketScannerScreenState();
}

class _TicketScannerScreenState extends State<TicketScannerScreen> {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _isScanning = false;
  bool _hasPermission = false;
  bool _isPermissionChecked = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final status = await Permission.camera.request();
    if (mounted) {
      setState(() {
        _hasPermission = status.isGranted;
        _isPermissionChecked = true;
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _verifyTicket(String code) async {
    setState(() => _isScanning = true);
    
    try {
      String reference = '';
      try {
        final Map<String, dynamic> data = jsonDecode(code);
        reference = data['reference'] ?? '';
      } catch (e) {
        if (code.contains('verify/')) {
          reference = code.split('verify/').last;
        } else {
          reference = code;
        }
      }

      if (reference.isEmpty) throw 'Invalid QR code format';

      final EventBookingModel? bookingData = await context.read<EventProvider>().verifyTicket(reference);
      
      if (mounted && bookingData != null) {
        _showTicketDetails(bookingData);
      }
    } catch (e) {
      if (mounted) {
        toastification.show(
          context: context,
          title: Text(e.toString()),
          type: ToastificationType.error,
        );
      }
    } finally {
      if (mounted) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _isScanning = false);
        });
      }
    }
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt, size: 64, color: Colors.white),
          const SizedBox(height: 16),
          const Text('Camera permission required', style: TextStyle(color: Colors.white)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: openAppSettings,
            child: const Text('Open Settings'),
          )
        ],
      ),
    );
  }

  Widget _buildScannerError(MobileScannerException error) {
    return Center(
      child: Text('Error: ${error.errorCode}', style: const TextStyle(color: Colors.red)),
    );
  }

  void _showTicketDetails(EventBookingModel booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppTheme.getTextColor(context).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 24),
            const Row(
              children: [
                HugeIcon(icon: HugeIcons.strokeRoundedTick01, color: Colors.green, size: 32),
                SizedBox(width: 12),
                Text('Ticket Verified', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
            const SizedBox(height: 24),
            _detailRow('Attendee', booking.attendee ?? 'N/A'),
            _detailRow('Reference', booking.reference ?? 'N/A'),
            _detailRow('Event', booking.event?.title ?? 'N/A'),
            _detailRow('Date', booking.event?.startDate ?? 'N/A'),
            _detailRow('Seats', '${booking.seats}'),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: booking.status == 'confirmed' ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    booking.status == 'confirmed' ? Icons.check_circle : Icons.info,
                    color: booking.status == 'confirmed' ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Status: ${booking.status.toUpperCase()}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: booking.status == 'confirmed' ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (booking.status != 'confirmed') {
                    final provider = context.read<EventProvider>();
                    await provider.updateBookingStatus(booking.id, 'confirmed');
                  }
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  booking.status == 'confirmed' ? 'Done' : 'Confirm & Check-in',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 14)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.getTextColor(context))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Scan Ticket QR', style: TextStyle(color: Colors.white)),
      ),
      body: !_isPermissionChecked
          ? const Center(child: CircularProgressIndicator())
          : !_hasPermission
              ? _buildPermissionDenied()
              : Stack(
                  children: [
                    MobileScanner(
                      controller: controller,
                      onDetect: (capture) {
                        if (_isScanning) return;
                        final List<Barcode> barcodes = capture.barcodes;
                        if (barcodes.isNotEmpty) {
                          final String? code = barcodes.first.rawValue;
                          if (code != null) {
                            debugPrint('Barcode found! $code');
                            _verifyTicket(code);
                          }
                        }
                      },
                      errorBuilder: (context, error) {
                        return _buildScannerError(error);
                      },
                    ),
                    // Standard Scanner Overlay
                    _buildOverlay(context),
                    
                    Positioned(
                      bottom: 50,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          if (_isScanning)
                            const CircularProgressIndicator(color: Colors.white)
                          else
                            const Text(
                              'Align QR code within the frame',
                              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildActionButton(
                                icon: Icons.flash_on,
                                onTap: () => controller.toggleTorch(),
                              ),
                              const SizedBox(width: 40),
                              _buildActionButton(
                                icon: Icons.flip_camera_ios,
                                onTap: () => controller.switchCamera(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    return Stack(
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.5),
            BlendMode.srcOut,
          ),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  backgroundBlendMode: BlendMode.dstOut,
                ),
              ),
              Center(
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.primary, width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
