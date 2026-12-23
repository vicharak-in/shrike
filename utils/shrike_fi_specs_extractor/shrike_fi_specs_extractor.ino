#include <Arduino.h>
#include <esp_mac.h>
#include <esp_partition.h>

static void printMac(const char *label, esp_mac_type_t type) {
  uint8_t mac[6];
  esp_err_t err = esp_read_mac(mac, type);

  if (err == ESP_OK) {
    Serial.printf("%-18s %02X:%02X:%02X:%02X:%02X:%02X\n",
                  label, mac[0], mac[1], mac[2],
                  mac[3], mac[4], mac[5]);
  } else {
    Serial.printf("%-18s unavailable (error %d)\n",
                  label, (int)err);
  }
}

static const char *flashModeName(FlashMode_t mode) {
  switch (mode) {
    case FM_QIO:       return "QIO";
    case FM_QOUT:      return "QOUT";
    case FM_DIO:       return "DIO";
    case FM_DOUT:      return "DOUT";
    case FM_FAST_READ: return "FAST_READ";
    case FM_SLOW_READ: return "SLOW_READ";
    default:           return "unknown";
  }
}

static void printPartitions() {
  Serial.println("\n--- Flash partition table ---");

  uint64_t totalAssigned = 0;
  esp_partition_iterator_t it = esp_partition_find(
      ESP_PARTITION_TYPE_ANY,
      ESP_PARTITION_SUBTYPE_ANY,
      nullptr);

  if (it == nullptr) {
    Serial.println("No partitions found.");
    return;
  }

  while (it != nullptr) {
    const esp_partition_t *p = esp_partition_get(it);
    totalAssigned += p->size;

    Serial.printf(
        "%-16s type=0x%02X subtype=0x%02X "
        "start=0x%06X size=%8u bytes (%7.2f KiB) end=0x%06X\n",
        p->label,
        p->type,
        p->subtype,
        (unsigned)p->address,
        (unsigned)p->size,
        p->size / 1024.0,
        (unsigned)(p->address + p->size));

    it = esp_partition_next(it);
  }

  const uint64_t flashBytes = ESP.getFlashChipSize();
  Serial.printf("Assigned partition sizes: %llu bytes (%.2f MiB)\n",
                (unsigned long long)totalAssigned,
                totalAssigned / 1048576.0);

  if (flashBytes >= totalAssigned) {
    Serial.printf("Not assigned to listed partitions: %llu bytes (%.2f MiB)\n",
                  (unsigned long long)(flashBytes - totalAssigned),
                  (flashBytes - totalAssigned) / 1048576.0);
  }
}

void setup() {
  Serial.begin(115200);
  delay(1500);

  Serial.println("\n--- ESP32-S3 device inventory ---");
  Serial.printf("Chip model:             %s\n", ESP.getChipModel());
  Serial.printf("Chip revision:          %u\n", ESP.getChipRevision());
  Serial.printf("CPU cores:              %u\n", ESP.getChipCores());
  Serial.printf("CPU frequency:          %u MHz\n", ESP.getCpuFreqMHz());

  Serial.printf("Flash detected:         %u bytes (%.2f MiB)\n",
                ESP.getFlashChipSize(),
                ESP.getFlashChipSize() / 1048576.0);
  Serial.printf("Flash speed:            %u MHz\n",
                ESP.getFlashChipSpeed() / 1000000);
  Serial.printf("Flash read mode:        %s\n",
                flashModeName(ESP.getFlashChipMode()));

  if (psramFound()) {
    Serial.printf("PSRAM detected:         %u bytes (%.2f MiB)\n",
                  ESP.getPsramSize(),
                  ESP.getPsramSize() / 1048576.0);
    Serial.printf("PSRAM free:             %u bytes\n", ESP.getFreePsram());
  } else {
    Serial.println("PSRAM detected:         no");
  }

  Serial.printf("Heap total:             %u bytes\n", ESP.getHeapSize());
  Serial.printf("Heap free now:          %u bytes\n", ESP.getFreeHeap());
  Serial.printf("Heap minimum since boot:%u bytes\n", ESP.getMinFreeHeap());
  Serial.printf("Largest free heap block:%u bytes\n", ESP.getMaxAllocHeap());

  Serial.printf("Running sketch size:    %u bytes\n", ESP.getSketchSize());
  Serial.printf("Next OTA app partition: %u bytes\n", ESP.getFreeSketchSpace());

  Serial.printf("Arduino-ESP32 core:     %s\n", ESP.getCoreVersion());
  Serial.printf("ESP-IDF version:        %s\n", ESP.getSdkVersion());

  Serial.println("\n--- Factory MAC addresses ---");
  printMac("Wi-Fi station MAC", ESP_MAC_WIFI_STA);
  printMac("Wi-Fi access-point MAC", ESP_MAC_WIFI_SOFTAP);
  printMac("Bluetooth MAC", ESP_MAC_BT);

  Serial.println("\n--- ESP32-S3 radio capabilities ---");
  Serial.println("Wi-Fi:                  2.4 GHz, 802.11 b/g/n");
  Serial.println("Bluetooth:              Bluetooth LE; no Bluetooth Classic");

  printPartitions();
}

void loop() {
}
