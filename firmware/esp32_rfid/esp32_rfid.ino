/*
 VOKSEL ONE - ESP32 + MFRC522 RFID attendance proof-of-concept
 Hardware: ESP32 DevKit, MFRC522, optional buzzer/LED.
 IMPORTANT: Use only approved test cards and an authorized test network.
 Do not use this prototype as a safety/access-control interlock.
*/
#include <WiFi.h>
#include <HTTPClient.h>
#include <SPI.h>
#include <MFRC522.h>
#include <ArduinoJson.h>

#define SS_PIN 5
#define RST_PIN 22
#define BUZZER_PIN 26
#define LED_PIN 2
const char* WIFI_SSID = "YOUR_TEST_WIFI";
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";
const char* API_URL = "https://YOUR-BACKEND-DOMAIN/api/iot/attendance";
const char* DEVICE_ID = "VKS-DEMO-01";
const char* DEVICE_API_KEY = "SET_A_DEVICE_SECRET_ON_BACKEND"; // placeholder only; implement server-side auth before deployment
MFRC522 rfid(SS_PIN, RST_PIN);
String lastUid = "";
unsigned long lastTap = 0;

void setup() {
  Serial.begin(115200);
  pinMode(BUZZER_PIN, OUTPUT); pinMode(LED_PIN, OUTPUT);
  SPI.begin(); rfid.PCD_Init();
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting WiFi");
  while (WiFi.status() != WL_CONNECTED) { delay(500); Serial.print("."); }
  Serial.println("\nWiFi connected. Present test RFID card.");
}
String readUid() {
  String uid="";
  for (byte i=0;i<rfid.uid.size;i++) { if(rfid.uid.uidByte[i]<0x10) uid+="0"; uid+=String(rfid.uid.uidByte[i],HEX); }
  uid.toUpperCase(); return uid;
}
void loop() {
  if (!rfid.PICC_IsNewCardPresent() || !rfid.PICC_ReadCardSerial()) return;
  String uid=readUid();
  if(uid==lastUid && millis()-lastTap<2500) { rfid.PICC_HaltA(); rfid.PCD_StopCrypto1(); return; }
  lastUid=uid; lastTap=millis();
  Serial.println("Card UID: "+uid);
  // Demo toggles IN/OUT locally. Production implementation must derive event state on server.
  static bool nextIn=true;
  sendAttendance(uid,nextIn?"IN":"OUT"); nextIn=!nextIn;
  rfid.PICC_HaltA(); rfid.PCD_StopCrypto1();
}
void sendAttendance(String uid, String eventType) {
  if(WiFi.status()!=WL_CONNECTED) { Serial.println("WiFi disconnected"); return; }
  HTTPClient http; http.begin(API_URL); http.addHeader("Content-Type","application/json");
  // Add Authorization header after server-side device authentication has been implemented.
  StaticJsonDocument<256> doc;
  doc["device_id"]=DEVICE_ID; doc["card_uid"]=uid; doc["event_type"]=eventType;
  String body; serializeJson(doc,body);
  int code=http.POST(body); String response=http.getString();
  Serial.printf("HTTP %d: %s\n",code,response.c_str());
  if(code>=200 && code<300) { digitalWrite(LED_PIN,HIGH); tone(BUZZER_PIN,1800,100); }
  else { digitalWrite(LED_PIN,LOW); tone(BUZZER_PIN,500,350); }
  http.end();
}