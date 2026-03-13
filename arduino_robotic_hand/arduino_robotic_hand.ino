#include <Servo.h>
#include <SoftwareSerial.h>

/**
 * Robotic Hand Control Firmware (Arduino Nano)
 * 5 Servo Motors, 1 EMG Sensor, 1 HC-05 Bluetooth Module
 * 
 * Servo Mapping:
 * - Thumb: Two servos (Pins 3, 5) - Synced
 * - Index: One servo (Pin 6)
 * - Middle: One servo (Pin 9)
 * - Ring/Pinky: One servo (Pin 10) - Shared
 * 
 * Sensors/Comm:
 * - EMG Sensor: Analog Input A0
 * - HC-05 Bluetooth: TX to D2, RX to D4
 */

// --- Configuration ---
const int SERVO_OPEN = 10;    // Adjust these values based on your mechanical setup
const int SERVO_CLOSE = 170;  // 0-180 range
const int EMG_THRESHOLD = 300; // Threshold for EMG activation (0-1023)

// --- Pins ---
const int PIN_THUMB_A = 3;
const int PIN_THUMB_B = 5;
const int PIN_INDEX   = 6;
const int PIN_MIDDLE  = 9;
const int PIN_RING_PINKY = 10;
const int PIN_EMG     = A0;
const int PIN_BT_RX   = 2; // Connect to HC-05 TX
const int PIN_BT_TX   = 4; // Connect to HC-05 RX (via voltage divider)

// --- Objects ---
Servo thumbA, thumbB, indexF, middleF, ringPinkyF;
SoftwareSerial bluetooth(PIN_BT_RX, PIN_BT_TX);

// --- State ---
bool emgActive = false;

void setup() {
  // Initialize Serial for debugging
  Serial.begin(9600);
  Serial.println("Robotic Hand Initializing...");

  // Initialize Bluetooth
  bluetooth.begin(9600);

  // Attach Servos
  thumbA.attach(PIN_THUMB_A);
  thumbB.attach(PIN_THUMB_B);
  indexF.attach(PIN_INDEX);
  middleF.attach(PIN_MIDDLE);
  ringPinkyF.attach(PIN_RING_PINKY);

  // Initial Position: Open
  openHand();
  Serial.println("Ready!");
}

void loop() {
  // 1. Read EMG Sensor
  int emgValue = analogRead(PIN_EMG);
  
  // Basic EMG logic: If sensor value exceeds threshold, close hand
  if (emgValue > EMG_THRESHOLD) {
    if (!emgActive) {
      Serial.print("EMG High: "); Serial.println(emgValue);
      closeHand();
      emgActive = true;
    }
  } else {
    if (emgActive) {
      Serial.println("EMG Low");
      openHand();
      emgActive = false;
    }
  }

  // 2. Read Bluetooth Commands (App overrides EMG if command received)
  if (bluetooth.available()) {
    char cmd = bluetooth.read();
    Serial.print("BT Command: "); Serial.println(cmd);
    processCommand(cmd);
  }

  delay(20); // Small delay for stability
}

// --- Servo Control Functions ---

void openHand() {
  thumbA.write(SERVO_OPEN);
  thumbB.write(SERVO_OPEN);
  indexF.write(SERVO_OPEN);
  middleF.write(SERVO_OPEN);
  ringPinkyF.write(SERVO_OPEN);
}

void closeHand() {
  thumbA.write(SERVO_CLOSE);
  thumbB.write(SERVO_CLOSE);
  indexF.write(SERVO_CLOSE);
  middleF.write(SERVO_CLOSE);
  ringPinkyF.write(SERVO_CLOSE);
}

void processCommand(char cmd) {
  switch (cmd) {
    case 'O': openHand(); break;
    case 'C': closeHand(); break;
    
    // Gestures
    case 'T': // Thumbs Up
      thumbA.write(SERVO_OPEN); thumbB.write(SERVO_OPEN);
      indexF.write(SERVO_CLOSE); middleF.write(SERVO_CLOSE); ringPinkyF.write(SERVO_CLOSE);
      break;
    case 'P': // Peace
      thumbA.write(SERVO_CLOSE); thumbB.write(SERVO_CLOSE);
      indexF.write(SERVO_OPEN); middleF.write(SERVO_OPEN); 
      ringPinkyF.write(SERVO_CLOSE);
      break;
    case 'K': // OK
      thumbA.write(SERVO_CLOSE); thumbB.write(SERVO_CLOSE);
      indexF.write(SERVO_CLOSE); 
      middleF.write(SERVO_OPEN); ringPinkyF.write(SERVO_OPEN);
      break;
    case 'X': // Rock
      thumbA.write(SERVO_OPEN); thumbB.write(SERVO_OPEN);
      indexF.write(SERVO_OPEN); middleF.write(SERVO_CLOSE); 
      ringPinkyF.write(SERVO_OPEN); // Pinky open, ring also opens (shared)
      break;

    // Individual Fingers (Open: 1-5, Close: a-e)
    case '1': thumbA.write(SERVO_OPEN); thumbB.write(SERVO_OPEN); break;
    case 'a': thumbA.write(SERVO_CLOSE); thumbB.write(SERVO_CLOSE); break;
    
    case '2': indexF.write(SERVO_OPEN); break;
    case 'b': indexF.write(SERVO_CLOSE); break;
    
    case '3': middleF.write(SERVO_OPEN); break;
    case 'c': middleF.write(SERVO_CLOSE); break;
    
    case '4': 
    case '5': ringPinkyF.write(SERVO_OPEN); break;
    
    case 'd': 
    case 'e': ringPinkyF.write(SERVO_CLOSE); break;

    default: break;
  }
}
