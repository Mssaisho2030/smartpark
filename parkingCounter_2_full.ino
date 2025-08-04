#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <SPI.h>
#include <MFRC522.h>
#include <ESP32Servo.h>

#define RST_PIN         4
#define SS_PIN          5
#define BUZZER_PIN      2
#define RED_LED_PIN     15
#define GREEN_LED_PIN   13

// IR Sensors
#define IR_ENTRY_1      16
#define IR_ENTRY_2      17
#define IR_EXIT_1       12
#define IR_EXIT_2       14

// Servo Pins
#define SERVO_ENTRY_PIN 32
#define SERVO_EXIT_PIN  27

const int maxCars = 5;
int carCount = 0;

MFRC522 rfid(SS_PIN, RST_PIN);
LiquidCrystal_I2C lcd(0x27, 16, 2);
Servo servoEntry;
Servo servoExit;

// Authorized cards
String authorizedCards[] = {
  "E3 50 67 39",
  "3C AC 66 39",
  "EF 35 66 39",
  "22 84 66 39",
  "F3 D8 19 14"
};

// Track each card's status: false = outside, true = inside
bool cardStatus[] = {false, false, false, false, false};

void setup() {
  Serial.begin(115200);
  SPI.begin();
  rfid.PCD_Init();
  lcd.init();
  lcd.backlight();

  pinMode(BUZZER_PIN, OUTPUT);
  pinMode(RED_LED_PIN, OUTPUT);
  pinMode(GREEN_LED_PIN, OUTPUT);

  pinMode(IR_ENTRY_1, INPUT);
  pinMode(IR_ENTRY_2, INPUT);
  pinMode(IR_EXIT_1, INPUT);
  pinMode(IR_EXIT_2, INPUT);

  servoEntry.attach(SERVO_ENTRY_PIN);
  servoExit.attach(SERVO_EXIT_PIN);

  servoEntry.write(0); // Closed
  servoExit.write(0);  // Closed

  lcd.setCursor(0, 0);
  lcd.print("Scan your card");
  updateParkingDisplay();
  digitalWrite(GREEN_LED_PIN, HIGH);
}

void loop() {
  updateParkingDisplay();

  if (!rfid.PICC_IsNewCardPresent() || !rfid.PICC_ReadCardSerial()) return;

  String uid = "";
  for (byte i = 0; i < rfid.uid.size; i++) {
    uid += String(rfid.uid.uidByte[i], HEX);
    if (i != rfid.uid.size - 1) uid += " ";
  }
  uid.toUpperCase();

  Serial.print("Card UID: ");
  Serial.println(uid);

  int cardIndex = -1;
  for (int i = 0; i < sizeof(authorizedCards) / sizeof(authorizedCards[0]); i++) {
    if (uid == authorizedCards[i]) {
      cardIndex = i;
      break;
    }
  }

  lcd.clear();

  if (cardIndex == -1) {
    lcd.setCursor(0, 0);
    lcd.print("Access Denied");
    beep(3);
  } else {
    if (digitalRead(IR_ENTRY_1) == LOW) {
      handleEntry(cardIndex);
    } else if (digitalRead(IR_EXIT_1) == LOW) {
      handleExit(cardIndex);
    } else {
      lcd.setCursor(0, 0);
      lcd.print("No IR Triggered");
      delay(1500);
    }
  }

  delay(1000);
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Scan your card");
  updateParkingDisplay();

  rfid.PICC_HaltA();
  rfid.PCD_StopCrypto1();
}

void handleEntry(int index) {
  if (cardStatus[index]) {
    lcd.setCursor(0, 0);
    lcd.print("Card Already IN");
    beep(2);
    return;
  }

  if (carCount >= maxCars) {
    lcd.setCursor(0, 0);
    lcd.print("Access Denied");
    lcd.setCursor(0, 1);
    lcd.print("Parking Full");
    beep(3);
    return;
  }

  lcd.setCursor(0, 0);
  lcd.print("Entry Granted");
  openGate(servoEntry);

  // Wait for car to pass IR_ENTRY_2
  while (digitalRead(IR_ENTRY_2) == LOW);
  while (digitalRead(IR_ENTRY_2) == HIGH);

  closeGate(servoEntry);
  carCount++;
  cardStatus[index] = true;
}

void handleExit(int index) {
  if (!cardStatus[index]) {
    lcd.setCursor(0, 0);
    lcd.print("Not Inside");
    beep(2);
    return;
  }

  if (carCount == 0) {
    lcd.setCursor(0, 0);
    lcd.print("No Cars Inside");
    beep(2);
    return;
  }

  lcd.setCursor(0, 0);
  lcd.print("Exit Granted");
  openGate(servoExit);

  // Wait for car to pass IR_EXIT_2
  while (digitalRead(IR_EXIT_2) == LOW);
  while (digitalRead(IR_EXIT_2) == HIGH);

  closeGate(servoExit);
  carCount--;
  cardStatus[index] = false;
}

void openGate(Servo &servo) {
  digitalWrite(RED_LED_PIN, HIGH);
  digitalWrite(BUZZER_PIN, HIGH);
  delay(200);
  digitalWrite(RED_LED_PIN, LOW);
  digitalWrite(BUZZER_PIN, LOW);

  lcd.setCursor(0, 1);
  lcd.print("Opening gate...");
  for (int pos = 0; pos <= 90; pos++) {
    servo.write(pos);
    delay(10);
  }
}

void closeGate(Servo &servo) {
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Closing gate...");
  for (int pos = 90; pos >= 0; pos--) {
    servo.write(pos);
    delay(10);
  }
}

void updateParkingDisplay() {
  lcd.setCursor(0, 1);
  if (carCount >= maxCars) {
    lcd.print("Cars: ");
    lcd.print(carCount);
    lcd.print(" Full");
  } else {
    lcd.print("Cars: ");
    lcd.print(carCount);
    lcd.print("     ");
  }
}

void beep(int times) {
  for (int i = 0; i < times; i++) {
    digitalWrite(BUZZER_PIN, HIGH);
    delay(150);
    digitalWrite(BUZZER_PIN, LOW);
    delay(150);
  }
}
