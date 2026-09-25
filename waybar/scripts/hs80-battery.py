#!/usr/bin/env python3
"""Read Corsair HS80 / HS80 MAX wireless receiver battery for Waybar."""

from __future__ import annotations

import json
import sys

VENDOR_ID = 0x1B1C
PRODUCT_IDS = (0x0A97, 0x0A73, 0x0A96)  # MAX receiver, HS80 RGB receiver, direct USB
WIRELESS_INTERFACE = 4

BATTERY_EVENT = 0x0F
CHARGING_EVENT = 0x10
MSG_SIZE = 65

RECEIVER_ENDPOINT = 0x08
HEADSET_ENDPOINT = 0x09


def _write(device, payload: list[int]) -> None:
    report = bytes([0x00, *payload] + [0] * (MSG_SIZE - len(payload) - 1))
    device.write(report)


def _read(device, timeout_ms: int = 300) -> bytes | None:
    data = device.read(MSG_SIZE, timeout_ms=timeout_ms)
    return bytes(data) if data else None


def _flush(device) -> None:
    while True:
        data = _read(device, 5)
        if data is None:
            return


def _open_device(vendor_id: int, product_id: int):
    import hid

    if product_id in (0x0A97, 0x0A73):
        for entry in hid.enumerate(vendor_id, product_id):
            if entry.get("interface_number") == WIRELESS_INTERFACE:
                device = hid.device()
                device.open_path(entry["path"])
                return device

        raise OSError(f"HS80 interface {WIRELESS_INTERFACE} not found")

    device = hid.device()
    device.open(vendor_id, product_id)
    return device


def _headset_connected(heartbeat: bytes | None) -> bool:
    if not heartbeat or len(heartbeat) < 6:
        return False

    # Connected headsets answer with their USB product id (e.g. 0x0a96 -> 96 0a).
    product = heartbeat[4] | (heartbeat[5] << 8)
    return product not in (0, 0x2A08, 0x2A02)


def _init_void_v2(device) -> bool:
    """HeadsetControl Corsair Wireless V2 init sequence."""
    _write(device, [0x02, RECEIVER_ENDPOINT, 0x02, 0x13])
    _read(device, 300)

    _write(device, [0x02, RECEIVER_ENDPOINT, 0x01, 0x03, 0x00, 0x02])
    _read(device, 300)

    _write(device, [0x02, RECEIVER_ENDPOINT, 0x02, 0x12])
    _read(device, 300)

    _write(device, [0x02, HEADSET_ENDPOINT, 0x01, 0x03, 0x00, 0x02])
    _read(device, 300)
    _flush(device)

    _write(device, [0x02, HEADSET_ENDPOINT, 0x02, 0x12])
    response = _read(device, 500)
    return _headset_connected(response)


def _query_battery_void_v2(device) -> tuple[int | None, bool | None]:
    _write(device, [0x02, HEADSET_ENDPOINT, 0x02, 0x0F])
    response = _read(device, 500)
    if not response or len(response) < 6:
        return None, None

    low = response[4]
    high = response[5]
    if high == 0x2A:
        _write(device, [0x02, HEADSET_ENDPOINT, 0x02, 0x0F])
        response = _read(device, 500)
        if not response or len(response) < 6:
            return None, None
        low = response[4]
        high = response[5]

    level = int((high << 8 | low) / 10)
    if 0 <= level <= 100:
        return level, None
    return None, None


def _listen_hs80_events(device) -> tuple[int | None, bool | None]:
    """Passive protocol used by hs80tray."""
    request = bytes([0x02, 0x08, 0x09] + [0] * 62)
    device.write(request)

    level: int | None = None
    charging: bool | None = None

    for _ in range(25):
        data = _read(device, 200)
        if not data or len(data) < 7:
            continue

        event = data[3]
        if event == BATTERY_EVENT:
            level = int((data[5] | (data[6] << 8)) / 10)
        elif event == CHARGING_EVENT:
            charging = data[5] == 1

        if level is not None:
            return level, charging

    return level, charging


def read_headset_battery() -> tuple[int | None, bool | None, str | None]:
    last_error: str | None = None

    for product_id in PRODUCT_IDS:
        device = None
        try:
            device = _open_device(VENDOR_ID, product_id)
            device.set_nonblocking(0)

            if _init_void_v2(device):
                level, charging = _query_battery_void_v2(device)
                if level is not None:
                    return level, charging, None

            level, charging = _listen_hs80_events(device)
            if level is not None:
                return level, charging, None
        except OSError as exc:
            last_error = str(exc)
        finally:
            if device is not None:
                try:
                    device.close()
                except Exception:
                    pass

    return None, None, last_error


def waybar_output() -> None:
    level, charging, error = read_headset_battery()

    if level is None:
        tooltip = "Corsair HS80 MAX – nicht verbunden oder kein HID-Zugriff"
        if error and "open failed" in error.lower():
            tooltip += "\nEinmalig ausführen: ~/.config/waybar/scripts/install-hs80-battery.sh"
        elif error:
            tooltip += f"\n{error}"
        print(
            json.dumps(
                {
                    "text": "",
                    "tooltip": tooltip,
                    "class": "disconnected",
                    "percentage": -1,
                }
            )
        )
        return

    charging_text = ""
    css_class = "connected"
    if charging is True:
        charging_text = " (lädt)"
        css_class = "charging"
    elif charging is False:
        charging_text = " (entlädt)"

    print(
        json.dumps(
            {
                "text": f"{level}%",
                "tooltip": f"Corsair HS80 MAX\nAkkustand: {level}%{charging_text}",
                "class": css_class,
                "percentage": level,
            }
        )
    )


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] in ("-h", "--help"):
        print("HS80 battery reader for Waybar. Outputs JSON.")
        sys.exit(0)

    waybar_output()