import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart' as bts;
import 'services/bluetooth_service.dart';
import 'services/voice_service.dart';
import 'dart:ui';

void main() {
  runApp(const RoboControlApp());
}

class RoboControlApp extends StatelessWidget {
  const RoboControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Robo Control',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with TickerProviderStateMixin {
  final BluetoothService _bluetooth = BluetoothService();
  final VoiceService _voice = VoiceService();

  String _status = "Disconnected";
  String _lastVoiceResult = "Wait for command...";

  late AnimationController _voiceAnimController;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _voice.init();
    _voiceAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  void _sendCommand(String cmd) {
    if (!_bluetooth.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('⚠️  Not connected! Tap the Bluetooth icon to connect.'),
          backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    _bluetooth.sendMessage(cmd);
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
      Permission.microphone,
    ].request();
  }

  @override
  void dispose() {
    _voiceAnimController.dispose();
    super.dispose();
  }

  void _showDeviceList() async {
    List<bts.BluetoothDevice> devices = [];
    try {
      devices = await _bluetooth.getBondedDevices();
    } catch (e) {
      debugPrint("Error fetching bonded devices: $e");
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                "Paired Devices",
                style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            if (devices.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "No paired devices found.\nPlease pair your HC-05/HC-06 module in your phone's Bluetooth settings first.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    final deviceName = device.name ?? "Unknown Device";
                    return ListTile(
                      leading: const Icon(Icons.bluetooth, color: Colors.blueAccent),
                      title: Text(deviceName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(device.address),
                      onTap: () async {
                        Navigator.pop(context);
                        setState(() {
                          _status = "Connecting to $deviceName...";
                        });
                        bool success = await _bluetooth.connect(device);
                        setState(() {
                          _status = success
                              ? "Connected to $deviceName"
                              : "Failed to connect";
                        });
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0F0F1A), Color(0xFF1A1A2E)],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Robo Hand",
                            style: GoogleFonts.outfit(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            _status,
                            style: TextStyle(
                              color: _bluetooth.isConnected
                                  ? Colors.greenAccent
                                  : Colors.white54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      _GlassButton(
                        onPressed: _bluetooth.isConnected
                            ? () {
                                _bluetooth.disconnect();
                                setState(() => _status = "Disconnected");
                              }
                            : _showDeviceList,
                        icon: _bluetooth.isConnected
                            ? Icons.bluetooth_connected
                            : Icons.bluetooth_disabled,
                        color: _bluetooth.isConnected
                            ? Colors.blueAccent
                            : Colors.grey,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Hand Control Panel
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _GlassCard(
                          title: "Fingers Control",
                          child: Column(
                            children: [
                              _FingerControlRow(
                                name: "Thumb",
                                onOpen: () => _sendCommand("1"),
                                onClose: () => _sendCommand("a"),
                              ),
                              _FingerControlRow(
                                name: "Index",
                                onOpen: () => _sendCommand("2"),
                                onClose: () => _sendCommand("b"),
                              ),
                              _FingerControlRow(
                                name: "Middle",
                                onOpen: () => _sendCommand("3"),
                                onClose: () => _sendCommand("c"),
                              ),
                              _FingerControlRow(
                                name: "Ring",
                                onOpen: () => _sendCommand("4"),
                                onClose: () => _sendCommand("d"),
                              ),
                              _FingerControlRow(
                                name: "Pinky",
                                onOpen: () => _sendCommand("5"),
                                onClose: () => _sendCommand("e"),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        _GlassCard(
                          title: "Quick Actions",
                          child: Row(
                            children: [
                              Expanded(
                                child: _ActionButton(
                                  label: "FULL OPEN",
                                  icon: Icons.pan_tool,
                                  color: Colors.greenAccent,
                                  onPressed: () => _sendCommand("O"),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: _ActionButton(
                                  label: "FULL CLOSE",
                                  icon: Icons.front_hand,
                                  color: Colors.redAccent,
                                  onPressed: () => _sendCommand("C"),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        _GlassCard(
                          title: "Gestures",
                          child: GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 2.5,
                            children: [
                              _GestureButton(
                                label: "Thumbs Up",
                                icon: Icons.thumb_up,
                                onPressed: () => _sendCommand("T"),
                              ),
                              _GestureButton(
                                label: "Peace",
                                icon: Icons.back_hand,
                                onPressed: () => _sendCommand("P"),
                              ),
                              _GestureButton(
                                label: "OK Sign",
                                icon: Icons.check_circle_outline,
                                onPressed: () => _sendCommand("K"),
                              ),
                              _GestureButton(
                                label: "Rock On",
                                icon: Icons.music_note,
                                onPressed: () => _sendCommand("X"),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        _GlassCard(
                          title: "Voice Status",
                          child: Text(
                            "\"$_lastVoiceResult\"",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              color: Colors.blueAccent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Voice Button
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 30),
              child: GestureDetector(
                onTapDown: (_) {
                  if (!_bluetooth.isConnected) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('⚠️  Not connected! Tap the Bluetooth icon to connect.'),
                        backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
                  _voice.startListening((text) {
                    setState(() => _lastVoiceResult = text);
                    String? cmd = _voice.parseCommand(text);
                    if (cmd != null) {
                      _bluetooth.sendMessage(cmd);
                    }
                  });
                },
                onTapUp: (_) => _voice.stopListening(),
                child: AnimatedBuilder(
                  animation: _voiceAnimController,
                  builder: (context, child) {
                    return Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blueAccent.withValues(
                              alpha: _voice.isListening ? 0.6 : 0.3,
                            ),
                            blurRadius: _voice.isListening
                                ? 20 * _voiceAnimController.value
                                : 10,
                            spreadRadius: _voice.isListening
                                ? 10 * _voiceAnimController.value
                                : 2,
                          ),
                        ],
                        gradient: const LinearGradient(
                          colors: [Colors.blueAccent, Colors.cyanAccent],
                        ),
                      ),
                      child: const Icon(
                        Icons.mic,
                        size: 40,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _GlassCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 15),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _FingerControlRow extends StatelessWidget {
  final String name;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  const _FingerControlRow({
    required this.name,
    required this.onOpen,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 16)),
          Row(
            children: [
              ElevatedButton(
                onPressed: onOpen,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent.withValues(alpha: 0.2),
                  foregroundColor: Colors.blueAccent,
                ),
                child: const Text("OPEN"),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onClose,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withValues(alpha: 0.2),
                  foregroundColor: Colors.redAccent,
                ),
                child: const Text("CLOSE"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        side: BorderSide(color: color.withValues(alpha: 0.3)),
      ),
    );
  }
}

class _GestureButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _GestureButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Colors.blueAccent),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;
  const _GlassButton({
    required this.onPressed,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: InkWell(
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: color),
          ),
        ),
      ),
    );
  }
}
