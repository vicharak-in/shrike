#include <SPI.h>

  #include <Shrike.h>


ShrikeFlash fpga;

void flashAndStartUART() {
  Serial.println("\n================================================");
  Serial.println("  Vicharak Shrike Lite - FPGA Voting Machine");
  Serial.println("================================================");

  // Stop UART0 before using SPI0 to flash the FPGA
  Serial1.end();

  if (!fpga.begin()) {
    Serial.println("[ERROR] Failed to initialize ShrikeFlash!");
    return;
  }

  Serial.println("[INFO] Flashing /FPGA_bitstream_MCU.bin to FPGA...");
  fpga.flash("/evm.bin");
  delay(50);

  // CRITICAL FIX: Release SPI0 and RP2040 GPIO1 (SS) so FPGA GPIO4 can drive UART0 RX!
  SPI.end();
  pinMode(1, INPUT_PULLUP); // RP2040 GPIO1 = UART0 RX (wired to FPGA GPIO4 / F4)
  pinMode(14, INPUT);       // RP2040 GPIO14 (shared with F18)
  pinMode(15, INPUT);       // RP2040 GPIO15 (shared with F17)

  // Start Hardware UART0 on RP2040 (RX = GPIO1, TX = GPIO0)
  Serial1.setRX(1);
  Serial1.setTX(0);
  Serial1.begin(115200);

  Serial.println("[READY] FPGA is running!");
  Serial.println("  * Onboard FPGA LED BLINKING = Voting Mode (Press F1, F0, F18, F17)");
  Serial.println("  * Onboard FPGA LED SOLID ON = Result Mode (Press F2 to toggle)");
  Serial.println("  * Press F7 to Reset counts to 000");
  Serial.println("------------------------------------------------");
}

void setup() {
  Serial.begin(115200);
  while (!Serial) {
    delay(10); // Waits here until you open the Serial Monitor window
  }
  delay(500);
  flashAndStartUART();
}

void loop() {
  // Forward UART results from FPGA (GPIO4 -> RP2040 GPIO1) to PC Serial Monitor
  while (Serial1.available()) {
    char c = (char)Serial1.read();
    Serial.write(c);
  }

  // Type 'r' and press Enter in Serial Monitor at any time to re-flash and print status
  if (Serial.available()) {
    while (Serial.available()) Serial.read();
    flashAndStartUART();
  }
}