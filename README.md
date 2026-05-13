# 🦾 Voice-Controlled Robotic Hand Controller

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Arduino](https://img.shields.io/badge/-Arduino-00979D?style=flat&logo=Arduino&logoColor=white)](https://www.arduino.cc/)

A state-of-the-art robotic hand control system that bridges the gap between biological signals and mechanical movement. This project features a cross-platform Flutter application for voice and Bluetooth control, paired with Arduino-based firmware supporting EMG (muscle) sensor integration.

## 🌟 Key Features

- 🎙️ **Voice Command Integration**: Control individual fingers or execute complex gestures (Peace, OK, Rock-on) using natural language.
- ⚡ **EMG Muscle Control**: Real-time signal processing to close/open the hand based on muscle flexion.
- 📱 **Mobile Dashboard**: Interactive Flutter UI for manual finger positioning and gesture triggering.
- 📡 **Wireless Connectivity**: Seamless Bluetooth communication via HC-05/HC-06 modules.
- 🤖 **Optimized Firmware**: Low-latency servo control with debounced sensor readings.

## 🛠️ Hardware Requirements

| Component | Description |
| :--- | :--- |
| **Microcontroller** | Arduino Nano (or Uno) |
| **Actuators** | 5x SG90 or MG90S Micro Servos |
| **Sensor** | Myoware or similar EMG Sensor |
| **Wireless** | HC-05 Bluetooth Module |
| **Power** | 5V 2A External Power Supply (for servos) |

## 📂 Project Structure

- `voice_control_app/`: Flutter source code for the Android/iOS application.
- `arduino_robotic_hand/`: C++ firmware for the Arduino microcontroller.
- `releases/`: Compiled APKs for quick installation.

## 🚀 Quick Start

### 1. Arduino Setup
1. Connect servos to pins 3, 5, 6, 9, 10.
2. Connect HC-05 (TX->D2, RX->D4) and EMG sensor (A0).
3. Upload `arduino_robotic_hand.ino` using the Arduino IDE.

### 2. Mobile App Setup
1. Install Flutter on your machine.
2. Navigate to `voice_control_app/`.
3. Run `flutter pub get`.
4. Build and install on your device: `flutter run`.

## 🎮 Voice Commands
- "Open hand" / "Close hand"
- "Thumbs up" / "Peace" / "OK" / "Rock on"
- "Index open" / "Index close" (Works for all fingers)

## ⚖️ License
Distributed under the MIT License. See `LICENSE` for more information.

---
Developed by [Muhammad Kaif](https://github.com/Muhammadkaif88)
