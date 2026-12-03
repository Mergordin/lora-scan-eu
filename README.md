# LoRa Scanner for CardputerZero

A **receive-only** LoRa scanner and packet decoder for the M5Stack CardputerZero with the **Cap LoRa-1262**. It shows what's on the air in the EU 863–870 MHz band, decodes Meshtastic, MeshCore (Netherlands preset) and LoRaWAN packets, and, using the Cap's GPS, maps where you heard them.

![Spectrum](screenshots/page1.png) ![Waterfall](screenshots/page2.png)
![Finder](screenshots/page3.png) ![MeshCore](screenshots/page4.png)
![LoRaWAN](screenshots/page5.png) ![Packets](screenshots/page6.png)
![Map](screenshots/page7.png)

**It never transmits.** The radio driver has no transmit command, so it's safe to leave running anywhere.

## Pages

| # | Page | What it does |
|---|---|---|
| 1 | Spectrum | Signal level across 863–870 MHz, max-hold, Meshtastic (purple) and MeshCore (orange) markers |
| 2 | Waterfall | The last couple of minutes of sweeps, newest at the top |
| 3 | Finder | Listens on each Meshtastic EU_868 preset in turn and decodes the **public default channel**: text messages, node names and hardware, battery and weather telemetry, shared positions (rounded), traceroutes |
| 4 | MeshCore | Listens on the **Netherlands** preset (869.618 MHz, BW 62.5, SF7) and decodes **adverts** (name, type, position) and **Public / #hashtag group text** |
| 5 | LoRaWAN | Hops the EU868 channels (TTN / Helium) at SF7–SF12 (or RX1 / RX2 gateway downlinks) and decodes **LoRaWAN headers**: device address, network, frame counter, port and flags, and **join requests** with the device's EUI and maker |
| 6 | Packets | Everything heard, newest first. **Enter** shows every decoded field plus a hex dump. **T** filters Meshtastic / MeshCore / LoRaWAN |
| 7 | Map | **Coverage map:** each packet is a dot where you were when you heard it, colored by signal strength, with your path in grey. **K** saves a Google Earth (KML) file |

## Keys

The arrows printed on the Cardputer's keys work as arrows: **F** ▲, **X** ▼, **Z** ◀, **C** ▶. (The ; . , / keys and real arrow keys also work.)

| Key | Action |
|---|---|
| ◀ ▶ (the Z / C keys), Tab, or 1–7 | Change page |
| ▲ ▼ (the F / X keys) | Select (preset, channel, packet) or scroll |
| Enter | Finder / LoRaWAN: lock onto the selected preset or channel. Packets: open details |
| + / − | Time spent on each preset / channel |
| S | LoRaWAN: listen on one spreading factor (or all) |
| B | LoRaWAN: toggle core channels (868.1 / 868.3 / 868.5) vs all 8 TTN / Helium channels |
| D | LoRaWAN: switch between device uplinks and gateway downlinks (RX1 + RX2) |
| T | Packets: show all / Meshtastic / MeshCore / LoRaWAN |
| K | Map: save a KML file to `~/LoRaScan/` |
| ESC or Q | Quit (or close the packet details) |

The Packets and Map pages keep listening with whichever you used last (Finder, MeshCore or LoRaWAN).

## What you can and can't see

- **Meshtastic:** packets on a preset's default public channel use a key everyone knows, so they're decoded just as any Meshtastic node would show them. **Private channels and direct messages stay encrypted.** The app shows only who sent them and to whom.
- **MeshCore:** node **adverts** are signed but not encrypted (name, type, optional position). **Public** and known **#hashtag** group messages are decrypted with the well-known / name-derived keys. **Private DMs and private channels stay encrypted** (end-to-end / shared secret).
- **LoRaWAN:** the headers are readable: device address, network, frame counter, port and the device EUI in join requests. **The data inside is encrypted** with keys only the device's owner has.
- **Coverage:** your own position is only stored on the device, in `~/LoRaScan/packets.csv` and the KML files you save. Positions other Meshtastic/MeshCore users share are shown rounded.

## Tips

- **LoRaWAN is usually the busiest.** Smart meters, parking and farm sensors and Helium/TTN trackers report every few minutes in most towns. Start on the LoRaWAN page (all 8 channels, or **B** for the core three).
- **MeshCore in NL** is lively around towns with repeaters. Open page 4 and leave it on the Netherlands preset; adverts show who’s nearby.
- **Gateway downlinks** (D) use RX1 on the same frequencies as uplinks, plus RX2 at 869.525 MHz (SF9). They are often stronger than uplinks.
- **Channels 867.1–867.9** sit slightly below the Cap's rated 868 MHz, so expect weaker reception there; 868.1 / 868.3 / 868.5 are fully in-spec.
- **Meshtastic nodes are quiet.** Give the Finder 30+ minutes, or lock onto LongFast (869.525 MHz) and leave it running.
- **Coverage mapping:** start on the page you want (Finder, MeshCore or LoRaWAN), then switch to Map and go for a drive or walk. A KML file is also saved automatically when you quit.

## Files

- `~/LoRaScan/packets.csv`: every packet: time, frequency, SF, RSSI, SNR, protocol, decoded summary, your position (when there's a GPS fix) and the raw bytes in hex.
- `~/LoRaScan/coverage-YYYY-MM-DD_HHMM.kml`: coverage maps for Google Earth.

Copy them to a PC with `scp "YOURUSER@DEVICE-IP:~/LoRaScan/*" .`

## Only one LoRa app at a time

The radio can only be used by one program at a time. If a Meshtastic app (such as `meshtasticd` or PocketMesh) is running, LoRa Scanner says so when it starts. Close that app first, then open the scanner.

## Install

```
scp pocket-lorascan_1.1.1-rev1_arm64.deb YOURUSER@DEVICE-IP:~/
ssh YOURUSER@DEVICE-IP
sudo apt install ~/pocket-lorascan_1.1.1-rev1_arm64.deb
sudo reboot
```

The reboot applies the permissions it needs: group membership for SPI, GPIO, I²C and the GPS serial port, plus a boot-time entry (`/usr/lib/tmpfiles.d/pocket-lorascan.conf`) that lets the `gpio` group switch on the Cap's power.

## Technical notes

- SX1262 on `/dev/spidev0.1`, BUSY GPIO 22, RESET GPIO 26 (gpiochip0), 3.0 V TCXO on DIO3, DIO2 as RF switch. The antenna switch is PI4IOE5V6408 P0 at I²C bus 1, address 0x43, and the Cap's 5 V rail is `ext_5v_out`. GPS NMEA comes in on `/dev/ttyS0` at 115200 baud.
- **Meshtastic:** sync word 0x2B, 16-symbol preamble, EU_868 region (869.40–869.65 MHz). Preset frequencies from Meshtastic's slot formula (djb2 hash of the preset name); 250 kHz presets share 869.525 MHz. Turbo (500 kHz) presets are omitted (not permitted in EU_868). Decryption is AES-128-CTR with the default key.
- **MeshCore:** sync word 0x12, 16-symbol preamble, Netherlands preset 869.618 MHz / BW 62.5 / SF7 / CR5. Packet format per MeshCore docs. Group channels use AES-128-ECB + HMAC-SHA256 (2-byte MAC); Public PSK `8b3387e9…` and `#tag` = SHA-256("#tag")[:16]. Direct messages need ECDH and stay encrypted here.
- **LoRaWAN:** sync word 0x34, 8-symbol preamble. EU868 uplinks: 868.1 / 868.3 / 868.5 plus 867.1–867.9 (125 kHz, SF7–12). Downlinks: RX1 on the same frequencies (inverted IQ, no CRC) and RX2 at 869.525 MHz SF9. The network comes from the NetID encoded in the device address.
- Pure Python, with no packages beyond Pillow and NumPy.

License: MIT.
