# Network and audio services

## Wi-Fi
The current kernel configuration and H700 patch series enable the RTL8821CS
SDIO driver. The root filesystem includes matching Realtek firmware,
wpa_supplicant, wpa_cli and a small NEXUS service.

The service starts wpa_supplicant when a wlan interface appears. Use:

    nexus-wifi status
    nexus-wifi scan
    nexus-wifi connect "SSID"
    nexus-wifi disconnect

The connect command prompts for the password without echoing it. Saved
credentials are stored by wpa_supplicant in /etc/wpa_supplicant.conf, which
is installed with restrictive permissions. Do not include this file in logs
or public bug reports.

The exact wireless chipset and driver must still be confirmed on the user's
board revision.

## Bluetooth
BlueZ and Realtek Bluetooth firmware are included. Pairing and reconnect
behavior still needs testing on the physical RG40XX H. Bluetooth audio is not
claimed to work until the audio profile, codec and mixer path are verified.

## Audio
ALSA library and command-line tools are included. For diagnostics:

    aplay -l
    amixer
    speaker-test -t wav -c 2

The actual codec, mixer controls, speaker output and headphone jack must be
validated on the handheld before defining default volume and audio routing.


## Bluetooth audio RTL8821CS

NEXUS włącza kernelowy serdev/H5 dla RTL8821CS na UART5, firmware
`rtl8821cs_fw.bin`, BlueZ, PipeWire oraz WirePlumber. Kontrola:

```sh
nexus-bluetooth status
nexus-bluetooth pair
nexus-bluetooth audio
```

W `bluetoothctl` użyj `agent on`, `default-agent`, `scan on`,
`pair MAC`, `trust MAC`, `connect MAC`. Wynik audio sprawdź przez
`wpctl status`. Działanie A2DP i ponowne łączenie po deep suspend wymagają
testu na fizycznej konsoli.
