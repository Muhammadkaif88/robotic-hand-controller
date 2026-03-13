import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

class BluetoothService {
  BluetoothConnection? _connection;
  bool _isConnected = false;
  BluetoothDevice? _connectedDevice;

  bool get isConnected => _isConnected && _connection != null && _connection!.isConnected;
  BluetoothDevice? get connectedDevice => _connectedDevice;

  // Get list of paired (bonded) devices
  Future<List<BluetoothDevice>> getBondedDevices() async {
    return await FlutterBluetoothSerial.instance.getBondedDevices();
  }

  Future<bool> connect(BluetoothDevice device) async {
    try {
      if (_connection != null) {
        await disconnect();
      }

      _connection = await BluetoothConnection.toAddress(device.address);
      _connectedDevice = device;
      _isConnected = true;

      _connection!.input?.listen((Uint8List data) {
        debugPrint('Data incoming: ${ascii.decode(data)}');
      }).onDone(() {
        _isConnected = false;
        _connection = null;
        debugPrint('Disconnected by remote');
      });

      debugPrint('Connected to ${device.name}');
      return true;
    } catch (e) {
      debugPrint('Connection failed: $e');
      _isConnected = false;
      return false;
    }
  }

  Future<void> disconnect() async {
    if (_connection != null) {
      await _connection!.close();
      _connection = null;
      _connectedDevice = null;
    }
    _isConnected = false;
  }

  Future<void> sendMessage(String message) async {
    if (isConnected) {
      try {
        _connection!.output.add(Uint8List.fromList(utf8.encode(message)));
        await _connection!.output.allSent;
      } catch (e) {
        debugPrint('Error sending message: $e');
      }
    }
  }

  Future<void> sendByte(int byte) async {
    if (isConnected) {
      try {
        _connection!.output.add(Uint8List.fromList([byte]));
        await _connection!.output.allSent;
      } catch (e) {
        debugPrint('Error sending byte: $e');
      }
    }
  }
}
