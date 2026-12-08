# Linux Bluetooth Command Reference

## Service Management

| Command | Description |
|---|---|
| `systemctl start bluetooth` | Start Bluetooth service |
| `systemctl stop bluetooth` | Stop Bluetooth service |
| `systemctl restart bluetooth` | Restart Bluetooth service |
| `systemctl enable --now bluetooth` | Enable and start Bluetooth service |
| `systemctl status bluetooth` | Display Bluetooth service status |

## Adapter Management

| Command | Description |
|---|---|
| `bluetoothctl list` | List Bluetooth adapters |
| `bluetoothctl show` | Display adapter properties |
| `bluetoothctl select MAC` | Select Bluetooth adapter |
| `bluetoothctl power on` | Enable Bluetooth adapter |
| `bluetoothctl power off` | Disable Bluetooth adapter |
| `btmgmt info` | Display adapter capabilities and current settings |
| `rfkill list bluetooth` | Display Bluetooth radio block status |
| `rfkill unblock bluetooth` | Unblock Bluetooth radio |
| `rfkill block bluetooth` | Block Bluetooth radio |
| `lsusb` | List USB devices and identify Bluetooth chipset |

## Device Discovery

| Command | Description |
|---|---|
| `bluetoothctl scan on` | Start device discovery |
| `bluetoothctl scan off` | Stop device discovery |
| `bluetoothctl scan le` | Scan Bluetooth Low Energy devices |
| `bluetoothctl scan bredr` | Scan Classic Bluetooth devices |
| `bluetoothctl devices` | List known devices |
| `bluetoothctl devices Paired` | List paired devices |
| `bluetoothctl devices Bonded` | List bonded devices |
| `bluetoothctl devices Connected` | List connected devices |
| `bluetoothctl devices Trusted` | List trusted devices |
| `bluetoothctl discoverable on` | Make local adapter discoverable |
| `bluetoothctl discoverable off` | Disable discoverability |
| `bluetoothctl pairable on` | Enable incoming pairing |
| `bluetoothctl pairable off` | Disable incoming pairing |

## Device Management

| Command | Description |
|---|---|
| `bluetoothctl info MAC` | Display device information |
| `bluetoothctl pair MAC` | Pair with device |
| `bluetoothctl trust MAC` | Trust device |
| `bluetoothctl untrust MAC` | Revoke device trust |
| `bluetoothctl connect MAC` | Connect to device |
| `bluetoothctl disconnect MAC` | Disconnect from device |
| `bluetoothctl remove MAC` | Remove device and stored pairing information |
| `bluetoothctl block MAC` | Block device |
| `bluetoothctl unblock MAC` | Unblock device |

## Interactive Shell

| Command | Description |
|---|---|
| `bluetoothctl` | Enter interactive Bluetooth shell |
| `help` | Display available commands |
| `agent on` | Enable authentication agent |
| `agent off` | Disable authentication agent |
| `default-agent` | Set current agent as default |
| `menu scan` | Enter discovery configuration submenu |
| `menu gatt` | Enter Generic Attribute Profile submenu |
| `menu advertise` | Enter advertising submenu |
| `back` | Return to previous menu |
| `quit` | Exit interactive shell |

## Discovery Filters

Run these commands within the `menu scan` submenu.

| Command | Description |
|---|---|
| `help` | Display available discovery filters |
| `clear` | Clear discovery filters |
| `rssi -70` | Filter devices by minimum received signal strength |
| `transport le` | Restrict discovery to Bluetooth Low Energy |
| `transport bredr` | Restrict discovery to Classic Bluetooth |
| `transport auto` | Automatically select Bluetooth transport |

## Signal Strength

| Command | Description |
|---|---|
| `bluetoothctl scan on` | Monitor advertised RSSI values |
| `bluetoothctl info MAC` | Display available signal and device information |
| `btmgmt conn-info -t 1 MAC` | Display LE public-address connection information, if supported |

RSSI (Received Signal Strength Indicator) is measured in dBm
(decibels relative to one milliwatt).

| RSSI | Approximate Signal Quality |
|---|---|
| -30 dBm | Excellent |
| -50 dBm | Very good |
| -60 dBm | Good |
| -70 dBm | Fair |
| -80 dBm | Weak |
| -90 dBm | Very weak |

## Troubleshooting

| Command | Description |
|---|---|
| `btmon` | Monitor raw Bluetooth protocol traffic |
| `btmgmt info` | Inspect Bluetooth adapter capabilities |
| `journalctl -fu bluetooth` | Monitor Bluetooth service logs |
| `journalctl -bu bluetooth` | Display Bluetooth logs from current boot |
| `dmesg -w` | Monitor kernel messages |
| `lsmod \| grep bluetooth` | Check Bluetooth kernel module |
| `lsmod \| grep btusb` | Check USB Bluetooth kernel driver |
| `lsmod \| grep uhid` | Check UHID kernel module |
| `modprobe uhid` | Load UHID kernel module |
| `modprobe hid_microsoft` | Load Microsoft HID kernel driver |
| `ls -l /dev/uhid` | Verify UHID device node exists |
| `fuser -v /dev/uhid` | Identify processes accessing UHID |
| `ls /sys/class/bluetooth/` | List kernel Bluetooth adapters |
| `ls /sys/bus/hid/devices/` | List registered HID devices |
| `ls /dev/input/` | List kernel input device nodes |
| `cat /proc/bus/input/devices` | Display registered input devices |
| `evtest` | Monitor input device events |
| `rpm -q bluez linux-firmware` | Display installed package versions |
| `bluetoothctl --version` | Display BlueZ client version |
| `uname -r` | Display running kernel version |
| `ausearch -m AVC -ts recent` | Inspect recent SELinux access denials |

## Configuration Files and Directories

| Path | Description |
|---|---|
| `/etc/bluetooth/main.conf` | Main BlueZ configuration |
| `/etc/bluetooth/input.conf` | Bluetooth input configuration |
| `/etc/bluetooth/network.conf` | Bluetooth networking configuration |
| `/var/lib/bluetooth/` | Persistent adapter and pairing information |
| `/dev/uhid` | Userspace HID kernel interface |
| `/dev/input/event*` | Kernel input event interfaces |
| `/sys/class/bluetooth/` | Bluetooth adapter interfaces |
| `/sys/bus/hid/devices/` | Registered HID devices |

## Xbox Controller Pairing

Enter the interactive Bluetooth shell:

```bash
bluetoothctl
```

Prepare discovery:

```text
power on
agent on
default-agent
scan le
```

Place the controller into pairing mode by holding its pairing
button until the Xbox logo flashes rapidly.

```text
pair MAC
trust MAC
connect MAC
scan off
info MAC
```

Verify the following properties:

```text
Paired: yes
Bonded: yes
Trusted: yes
Connected: yes
```

Test controller input:

```bash
sudo evtest
```

## Xbox Controller Bluetooth Compatibility

The following configuration is a troubleshooting workaround,
not a universal Bluetooth requirement.

File: `/etc/bluetooth/main.conf`

```ini
[General]
Privacy = device
JustWorksRepairing = confirm

[LE]
MinConnectionInterval = 7
MaxConnectionInterval = 9
ConnectionLatency = 0
ConnectionSupervisionTimeout = 200
```

| Parameter | Description |
|---|---|
| `Privacy` | Configure Bluetooth identity privacy |
| `JustWorksRepairing` | Configure authorization when renewing pairing |
| `MinConnectionInterval` | Minimum connection interval in units of 1.25 ms |
| `MaxConnectionInterval` | Maximum connection interval in units of 1.25 ms |
| `ConnectionLatency` | Number of connection events a peripheral may skip |
| `ConnectionSupervisionTimeout` | Connection timeout in units of 10 ms |

Apply configuration changes:

```bash
sudo systemctl restart bluetooth
sudo btmgmt info
```

Verify that `privacy` appears under `current settings`.

## Bluetooth Terminology

| Term | Definition |
|---|---|
| BlueZ | Linux Bluetooth protocol stack |
| HCI | Host Controller Interface |
| HID | Human Interface Device |
| UHID | Userspace Human Interface Device |
| HoG | HID over GATT |
| GATT | Generic Attribute Profile |
| GAP | Generic Access Profile |
| ATT | Attribute Protocol |
| BLE | Bluetooth Low Energy |
| BR/EDR | Basic Rate / Enhanced Data Rate |
| RSSI | Received Signal Strength Indicator |
| MAC | Media Access Control |
| UUID | Universally Unique Identifier |
| IRK | Identity Resolving Key |
| LTK | Long Term Key |
| SMP | Security Manager Protocol |

## Device States

| State | Description |
|---|---|
| Discovered | Device has been detected |
| Paired | Authentication has been established |
| Bonded | Security keys have been stored |
| Trusted | Future connections are authorized |
| Connected | Active Bluetooth connection exists |
| ServicesResolved | Remote device services have been discovered |
| Blocked | Device connections are prohibited |

## Command-Line Options

| Command | Short | Long | Description |
|---|---|---|---|
| journalctl | `-u` | `--unit` | Filter by systemd unit |
| journalctl | `-f` | `--follow` | Continuously monitor logs |
| journalctl | `-b` | `--boot` | Filter by system boot |
| journalctl | `-n` | `--lines` | Specify number of log entries |
| journalctl | | `--no-pager` | Disable pagination |
| dmesg | `-w` | `--follow` | Continuously monitor kernel messages |
| fuser | `-v` | `--verbose` | Enable verbose output |
| btmgmt conn-info | `-t` | | Specify Bluetooth address type |
| rpm | `-q` | `--query` | Query installed packages |
| uname | `-r` | `--kernel-release` | Display kernel release |
| grep | `-i` | `--ignore-case` | Ignore character case |
| grep | `-E` | `--extended-regexp` | Enable extended regular expressions |

## Manual Pages

| Command | Description |
|---|---|
| `man bluetoothctl` | Bluetooth device management |
| `man btmgmt` | Bluetooth adapter management |
| `man btmon` | Bluetooth protocol monitoring |
| `man bluetoothd` | Bluetooth daemon |
| `man rfkill` | Wireless radio management |
| `man evtest` | Input event testing |

## Primary Utilities

| Utility | Purpose |
|---|---|
| bluetoothctl | High-level Bluetooth device management |
| btmgmt | Low-level Bluetooth adapter management |
| btmon | Bluetooth protocol-level debugging |
| rfkill | Wireless radio control |
| evtest | Linux input functionality testing |
| bluetoothd | BlueZ background service |

## Bluetooth Architecture

```text
Application (Steam)
        |
Linux Input Subsystem
        |
/dev/input/event*
        |
HID Kernel Driver
        |
UHID
        |
BlueZ / bluetoothd
        |
Linux Bluetooth Subsystem
        |
HCI
        |
Bluetooth Adapter
        |
Wireless Peripheral
```
