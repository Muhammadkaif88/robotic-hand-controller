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
const int SERVO_OPEN  = 10;    // Mechanically opens fingers
const int SERVO_CLOSE = 170;   // Mechanically closes fingers

// EMG: adjust this threshold based on your muscle signal (0-1023)
// Open Serial Plotter to see your values, then set between resting and flex peak
const int EMG_THRESHOLD  = 350; // 🔥 Adjust: typical range 200–500
const int DEBOUNCE_COUNT = 5;   // consecutive readings to confirm flex/relax

// --- Pins ---
const int PIN_THUMB_A    = 3;
const int PIN_THUMB_B    = 5;
const int PIN_INDEX      = 6;
const int PIN_MIDDLE     = 9;
const int PIN_RING_PINKY = 10;
const int PIN_EMG        = A0;
const int PIN_BT_RX      = 2;
const int PIN_BT_TX      = 4;

// --- Objects ---
Servo thumbA, thumbB, indexF, middleF, ringPinkyF;
SoftwareSerial bluetooth(PIN_BT_RX, PIN_BT_TX);

// --- State ---
bool handClosed  = false;
int  emgHighCount = 0;
int  emgLowCount  = 0;

void setup() {
  Serial.begin(9600);
  Serial.println("Robotic Hand Initializing...");
  bluetooth.begin(9600);

  thumbA.attach(PIN_THUMB_A);
  thumbB.attach(PIN_THUMB_B);
  indexF.attach(PIN_INDEX);
  middleF.attach(PIN_MIDDLE);
  ringPinkyF.attach(PIN_RING_PINKY);

  // Initial Position: Closed (waiting for EMG flex or app command)
  closeHand();
  Serial.println("Ready!");
}

void loop() {
  // ============================
  // EMG: Averaged Reading
  // ============================
  int emgSum = 0;
  for (int i = 0; i < 10; i++) {
    emgSum += analogRead(PIN_EMG);
    delay(2);
  }
  int emgValue = emgSum / 10;

  // Debug — open Serial Plotter to tune EMG_THRESHOLD
  Serial.println(emgValue);

  // ============================
  // EMG DETECTION
  // ============================
  if (emgValue > EMG_THRESHOLD) {
    emgHighCount++;
    emgLowCount = 0;
  } else {
    emgLowCount++;
    emgHighCount = 0;
  }

  // CLOSE hand when muscle flexed long enough
  if (emgHighCount >= DEBOUNCE_COUNT && !handClosed) {
    Serial.println("FLEX -> CLOSE");
    closeHand();
    handClosed = true;
    emgHighCount = 0;
    emgLowCount  = 0;
    delay(1200);
  }

  // OPEN hand when muscle relaxed long enough
  if (emgLowCount >= DEBOUNCE_COUNT && handClosed) {
    Serial.println("RELAX -> OPEN");
    openHand();
    handClosed = false;
    emgHighCount = 0;
    emgLowCount  = 0;
    delay(1200);
  }

  // ============================
  // BLUETOOTH COMMANDS
  // ============================
  // Check if any command is received via HC-05
  if (bluetooth.available()) {
    char cmd = bluetooth.read();
    Serial.print("BT Command: "); 
    Serial.println(cmd);
    processCommand(cmd);
  }

  // Small stability delay to prevent serial buffer overflow
  delay(15);
}

// --- Servo Control Functions ---

void setThumbPosition(int angle) {
  thumbA.write(angle);
  thumbB.write(90 - angle);
}

void openHand() {
  setThumbPosition(SERVO_OPEN);
  indexF.write(SERVO_OPEN);
  middleF.write(SERVO_OPEN);
  ringPinkyF.write(SERVO_OPEN);
  Serial.println("Hand OPENED");
}

void closeHand() {
  setThumbPosition(SERVO_CLOSE);
  indexF.write(SERVO_CLOSE);
  middleF.write(SERVO_CLOSE);
  ringPinkyF.write(SERVO_CLOSE);
  Serial.println("Hand CLOSED");
}

void processCommand(char cmd) {
  switch (cmd) {
    case 'O': openHand();  break;  // App Open button  → fully opens hand
    case 'C': closeHand(); break;  // App Close button → fully closes hand

    // Gestures
    case 'T': // Thumbs Up
      setThumbPosition(SERVO_OPEN);
      indexF.write(SERVO_CLOSE); middleF.write(SERVO_CLOSE); ringPinkyF.write(SERVO_CLOSE);
      break;
    case 'P': // Peace
      setThumbPosition(SERVO_CLOSE);
      indexF.write(SERVO_OPEN); middleF.write(SERVO_OPEN);
      ringPinkyF.write(SERVO_CLOSE);
      break;
    case 'K': // OK
      setThumbPosition(SERVO_CLOSE);
      indexF.write(SERVO_CLOSE);
      middleF.write(SERVO_OPEN); ringPinkyF.write(SERVO_OPEN);
      break;
    case 'X': // Rock On
      setThumbPosition(SERVO_CLOSE);
      indexF.write(SERVO_OPEN); middleF.write(SERVO_CLOSE);
      ringPinkyF.write(SERVO_OPEN);
      break;

    // Individual Fingers
    case '1': setThumbPosition(SERVO_OPEN);  break; // Thumb open
    case 'a': setThumbPosition(SERVO_CLOSE); break; // Thumb close

    case '2': indexF.write(SERVO_OPEN);      break; // Index open
    case 'b': indexF.write(SERVO_CLOSE);     break; // Index close

    case '3': middleF.write(SERVO_OPEN);     break; // Middle open
    case 'c': middleF.write(SERVO_CLOSE);    break; // Middle close

    case '4': // Ring open
    case '5': ringPinkyF.write(SERVO_OPEN);  break; // Pinky open
    case 'd': // Ring close
    case 'e': ringPinkyF.write(SERVO_CLOSE); break; // Pinky close
  }
}
