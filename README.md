# LW013-SB iOS SDK & UI Guide (Swift)

* This package only supports devices based on LW013-SB.
* It is the Swift version of the Objective-C module `MKLoRaWAN-AD`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANADSwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANADSwift/Common` | Shared objects: bundle resource, connect model, cloud service injection point, notification names |
| `Sources/MKLoRaWANADSwift/Pages` | UI layer: scan page, tab bar page, general/device/LoRa settings pages |
| `Sources/MKLoRaWANADSwift/Assets` | Image resources (`ad_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKADSwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKADSwiftInterface`: when the device is successfully connected, the device data can be read through the interfaces in `MKADSwiftInterface+Read.swift`;

`MKADSwiftInterface` (Config): when the device is successfully connected, you can configure the device through the interfaces in `MKADSwiftInterface+Config.swift`;

## Scanning Stage

In this stage, `MKADSwiftCentralManager` will scan and analyze the advertisement data of LW013-SB devices.

Each scanned device is reported as a dictionary:

```swift
[
    "rssi": -55,                        // Int, RSSI
    "peripheral": CBPeripheral,         // the peripheral, use it to connect
    "deviceName": "LW013-SB",           // String, local name
    "deviceType": "00",                 // String, "00": LR1110, "10": L76
    "txPower": -55,                     // Int (dBm), may be "" if not advertised
    "voltage": "3.333",                 // String, V
    "triggerMode": "1",                 // String
    "lowPower": false,                  // Bool, low power status
    "needPassword": true,               // Bool, whether a password is required to connect
    "macAddress": "AA:BB:CC:DD:EE:FF",  // String
    "connectable": true                 // Bool
]
```

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment:

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANADSwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKLoRaWANSwift-AD.git", branch: "main")
```

Or add it via Xcode: File → Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANADSwift
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `MKSwiftBleModule` | BLE base central manager |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa, LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `SnapKit` | Auto layout |
| `IQKeyboardManagerSwift` | Keyboard avoiding (replaces `MLInputDodger`) |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKADSwiftCentralManager.shared
```

#### 1. Start scanning task to find devices around you

Set the scan delegate and implement the related delegate methods:

```swift
manager.delegate = self
```

```swift
extension ViewController: MKADSwiftCentralManagerScanDelegate {

    func mk_ad_receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel is described in "Scanning Stage"
    }

    func mk_ad_startScan() {}

    func mk_ad_stopScan() {}
}
```

Start / stop scanning:

```swift
manager.startScan()
manager.stopScan()
```

#### 2. Connect to device

```swift
/// Connect device function
/// - Parameters:
///   - peripheral: peripheral
///   - password: Device connection password, 8 characters long ascii code
public func connectPeripheral(_ peripheral: CBPeripheral?,
                              password: String,
                              sucBlock: @escaping (CBPeripheral) -> Void,
                              failedBlock: @escaping (Error) -> Void)

/// Connect device function (no password)
public func connectPeripheral(_ peripheral: CBPeripheral?,
                              sucBlock: @escaping (CBPeripheral) -> Void,
                              failedBlock: @escaping (Error) -> Void)
```

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKADSwiftCentralManager.shared.connectPeripheral(peripheral,
                                                 password: "12345678",
                                                 sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // (error as NSError).userInfo["errorInfo"]
})
```

Disconnect the device:

```swift
MKADSwiftCentralManager.shared.disconnect()
```

#### 3. Get state

```swift
// .enable / .unable
let status = MKADSwiftCentralManager.shared.centralStatus()

// .unknow / .connecting / .connected / .connectedFailed / .disconnect
let connectStatus = MKADSwiftCentralManager.shared.connectStatus
```

Notifications:

* `mk_ad_centralManagerStateChangedNotification` — the bluetooth status of the phone changes.
* `mk_ad_peripheralConnectStateChangedNotification` — the device connection status changes.
* `mk_ad_deviceDisconnectTypeNotification` — the disconnect reason, read `userInfo["type"]`:

```swift
@objc private func disconnectTypeNotification(_ note: Notification) {
    let type = note.userInfo?["type"] as? String
    /*
     After connecting the device, if no password is entered within one minute, it returns 0x01.
     The device has no data communication for three consecutive minutes, it returns 0x02,
     and the shutdown protocol is sent to make the device shut down and return 0x03.
     Reset the device, return 0x04. After successful password change, it returns 0x05.
     */
}
```

#### 4. Monitor the log of device operation

```swift
let success = MKADSwiftCentralManager.shared.notifyLogData(true)
MKADSwiftCentralManager.shared.logDelegate = self
```

```swift
extension ViewController: MKADSwiftCentralManagerLogDelegate {

    func mk_ad_receiveLog(_ deviceLog: String) {
        // deviceLog is an ASCII string.
    }
}
```

#### 5. Read data from the device

All read interfaces are declared in `MKADSwiftInterface+Read.swift`. Every interface uses the same callback style:

```swift
MKADSwiftInterface.ad_readDeviceModel(sucBlock: { returnData in
    if let result = returnData as? [String: Any],
       let data = result["result"] as? [String: Any] {
        print(data)
    }
}, failedBlock: { error in
    // handle error
})
```

```swift
// Read the mac address: {"macAddress": "AA:BB:CC:DD:EE:FF"}
MKADSwiftInterface.ad_readMacAddress(sucBlock: { returnData in
}, failedBlock: { error in
})

// Read the alarm reporting data logic by alarm type
MKADSwiftInterface.ad_readAlarmReportingDataLogic(.type1, sucBlock: { returnData in
}, failedBlock: { error in
})
```

Read interfaces are grouped as follows (the full list and the returned dictionary of each interface are documented in the source file):

| Group | Count | Examples |
| --- | --- | --- |
| Device Service Information | 5 | `ad_readDeviceModel`, `ad_readFirmware`, `ad_readHardware`, `ad_readSoftware`, `ad_readManufacturer` |
| System | 11 | `ad_readMacAddress`, `ad_readTimeZone`, `ad_readHeartbeatInterval`, `ad_readIndicatorSettings`, `ad_readMagnetTurnOnMethod` |
| Battery | 12 | `ad_readBatteryVoltage`, `ad_readLowPowerPayloadStatus`, `ad_readLowPowerAlarmVoltageThreshold` |
| Bluetooth | 7 | `ad_readAdvInterval`, `ad_readTxPower`, `ad_readDeviceName`, `ad_readConnectationNeedPassword` |
| LoRaWAN | 21 | `ad_readLorawanRegion`, `ad_readLorawanModem`, `ad_readLorawanDEVEUI`, `ad_readLorawanAPPEUI`, `ad_readLorawanAPPKEY`, `ad_readLorawanCH`, `ad_readLorawanDR` |
| Alarm | 9 | `ad_readAlarmFunctionSwitch`, `ad_readAlarmReportInterval`, `ad_readAlarmReportingDataLogic`, `ad_readAlarmExitLongPressTime` |

#### 6. Configure the device

All configuration interfaces are declared in `MKADSwiftInterface+Config.swift`:

```swift
MKADSwiftInterface.ad_configDeviceName("LW013-SB", sucBlock: {
    // success
}, failedBlock: { error in
    // failure
})

MKADSwiftInterface.ad_configLorawanRegion(.eu868, sucBlock: {
}, failedBlock: { error in
})
```

## Start Developing (UI)

### Entry point

`MKADSwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
// Scan page (the root page of the module)
let scanController = MKADSwiftModuleRouter.scanController()

// About page
let aboutController = MKADSwiftModuleRouter.aboutController()
```

Or create it directly:

```swift
let controller = MKADSwiftScanController()
let navController = MKSwiftBaseNavigationController(rootViewController: controller)
window?.rootViewController = navController
```

### Page flow

```
MKADSwiftScanController
        │  (password verification + connect)
        ▼
MKADSwiftTabBarController
        ├── LORA    : MKLoRaSwiftController      + MKADSwiftLoRaPageModel
        ├── GENERAL : MKADSwiftGeneralController  → Alarm Report Settings / Bluetooth Settings
        └── DEVICE  : MKADSwiftDeviceSettingController
                       ├── Battery Consumption Information
                       ├── Indicator Settings
                       ├── On/Off Settings
                       ├── Debugger Mode
                       ├── Firmware Update (DFU)
                       └── Selftest (triple tap on the device information area)
```

Pages implemented in this package:

| Page | Controller |
| --- | --- |
| Scan | `MKADSwiftScanController` |
| Tab bar | `MKADSwiftTabBarController` |
| General settings | `MKADSwiftGeneralController` |
| Device settings | `MKADSwiftDeviceSettingController` |
| Alarm report settings | `MKADSwiftAlarmReportSettingsController` |
| Alarm type settings (V1.0.7+) | `MKADSwiftAlarmTypeSettingsV107Controller` |
| Alarm type settings | `MKADSwiftAlarmTypeSettingsController` |
| Battery consumption | `MKADSwiftBatteryConsumptionController` |
| Indicator settings | `MKADSwiftIndicatorSettingsController` |
| On/Off settings | `MKADSwiftOnOffSettingsController` |
| Message type | `MKADSwiftMessageTypeController` |
| Selftest | `MKADSwiftSelftestController` |

Pages shared with other LoRa products come from `MKLoRaSwiftCommonModule`, for example
`MKLoRaSwiftController`, `MKLoRaSwiftFullSettingController`, `MKLoRaSwiftApplicationController`,
`MKLoRaSwiftBleSettingsController`, `MKLoRaSwiftDeviceInfoController`, `MKLoRaSwiftDebuggerController`
and `MKLoRaSwiftUpdateController`. Each of them accepts a `pageProtocol` object that is implemented by
this package (`MKADSwiftLoRaPageModel`, `MKADSwiftLoRaSettingModel`, `MKADSwiftLoRaAppSettingModel`,
`MKADSwiftBleSettingsModel`, `MKADSwiftDeviceInfoModel`, `MKADSwiftDebuggerModel`, `MKADSwiftUpdateModel`).

### Cloud service (MOKO IoT DM)

The Objective-C module depends on `MKIoTDM_iOS` for login and for creating devices on the cloud.
The Swift package does not bundle that module; instead the capability is injected:

```swift
MKADSwiftCloudService.shared.service = MyCloudService()
```

`MKADSwiftCloudServiceProtocol` requires `account`, `isLoggedIn`, `showLogin(from:completion:)`,
`showLogout(from:completion:)` and `addLoRaDevice(params:sucBlock:failedBlock:)`.
When no implementation is injected, the LoRa settings page works in "not logged in" mode and
`Server Platform` related operations report an error.

### Keyboard handling

`MLInputDodger` is replaced by `IQKeyboardManagerSwift`. Pages that contain text fields call
`MKLoRaSwiftKeyboardManager.registerDodgeView(view)` in `viewDidLoad`, the same way as
`MKLoRaSwiftCommonModule`.

## Migration notes (Objective-C → Swift)

| Objective-C | Swift |
| --- | --- |
| `MKADCentralManager` | `MKADSwiftCentralManager` |
| `MKADInterface` / `MKADInterface+MKADConfig` | `MKADSwiftInterface` / `MKADSwiftInterface+Config` |
| `MKADXxxController` / `Model` / `Cell` | `MKADSwiftXxxController` / `Model` / `Cell` |
| `protocol` property of a controller | `pageProtocol` |
| `LOADICON(@"MKLoRaWAN-AD", ..., @"ad_xxxIcon.png")` | `MKADSwiftResource.icon(name: "ad_xxxIcon")` |
| `CTMediator` target `Target_LoRaWANAD_Module` | `MKADSwiftModuleRouter` |
| `MKADTabBarController.delegate` | `MKADSwiftTabBarController.adDelegate` |
| `MKIoTDM_iOS` | `MKADSwiftCloudService` injection point |
| `MLInputDodger` | `IQKeyboardManagerSwift` |
| Masonry | SnapKit |

## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-AD`.
* SDK layer: 121 interfaces, 78 read operations and 74 configuration branches.
* UI layer: scan page, tab bar page and all AD specific settings pages.
