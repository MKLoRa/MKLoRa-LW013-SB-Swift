//
//  MKADSwiftDefines.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_ad_peripheralConnectStateChangedNotification =
        Notification.Name("mk_ad_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_ad_centralManagerStateChangedNotification =
        Notification.Name("mk_ad_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    ///
    /// After connecting the device, if no password is entered within one minute, it returns 0x01.
    /// After successful password change, it returns 0x02, the device has no data communication
    /// for three consecutive minutes, it returns 0x03, and the shutdown protocol is sent to make
    /// the device shut down and return 0x04. Reset the device, return 0x05.
    static let mk_ad_deviceDisconnectTypeNotification =
        Notification.Name("mk_ad_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备连接状态（对应 OC `mk_ad_centralConnectStatus`）
public enum MKADSwiftCentralConnectStatus: Int, Sendable {
    case unknow = 0
    case connecting
    case connected
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_ad_centralManagerStatus`）
public enum MKADSwiftCentralManagerStatus: Int, Sendable {
    case unable = 0
    case enable
}

/// 磁铁开机方式（对应 OC `mk_ad_magnetTurnOnMethod`）
public enum MKADSwiftMagnetTurnOnMethod: Int, Sendable {
    /// Multiple approaches
    case multipleApproaches = 0
    /// Continuous approach
    case continuousApproach
}

/// LoRaWAN 频段（对应 OC `mk_ad_loraWanRegion`）
public enum MKADSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case eu868
    case kr920
    case in865
    case us915
    case ru864
    case as923_1
    case as923_2
    case as923_3
    case as923_4
}

/// LoRaWAN 入网方式（对应 OC `mk_ad_loraWanModem`）
public enum MKADSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_ad_loraWanMessageType`）
public enum MKADSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// 蓝牙发射功率（对应 OC `mk_ad_txPower`）
public enum MKADSwiftTxPower: Int, Sendable {
    /// -40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
}

/// 运动检测状态（对应 OC `mk_ad_detectionStatus`）
public enum MKADSwiftDetectionStatus: Int, Sendable {
    case noMotionDetected = 0
    case motionDetected
    case all
}

/// 传感器灵敏度（对应 OC `mk_ad_sensorSensitivity`）
public enum MKADSwiftSensorSensitivity: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

/// 报警类型（对应 OC `mk_ad_alarmType`）
public enum MKADSwiftAlarmType: Int, Sendable {
    case type1 = 0
    case type2
    case type3
}

/// 报警蜂鸣器类型（对应 OC `mk_ad_alarmBuzzerType`）
public enum MKADSwiftAlarmBuzzerType: Int, Sendable {
    case no = 0
    case normal
    case alarm
}

/// 报警数据上报退出逻辑（对应 OC `mk_ad_alarmReportingDataLogic`）
public enum MKADSwiftAlarmReportingDataLogic: Int, Sendable {
    case continuousAlarm = 0
    case exitByReportCount
    case exitByAlarmDuration
}

// MARK: - 协议

/// 指示灯开关状态（对应 OC `mk_ad_indicatorSettingsProtocol`）
public protocol MKADSwiftIndicatorSettingsProtocol: AnyObject {
    var lowPower: Bool { get set }
    var networkCheck: Bool { get set }
    var broadcast: Bool { get set }
    var alarm1Trigger: Bool { get set }
    var alarm1Exit: Bool { get set }
    var alarm2Trigger: Bool { get set }
    var alarm2Exit: Bool { get set }
    var alarm3Trigger: Bool { get set }
    var alarm3Exit: Bool { get set }
}

/// 扫描代理（对应 OC `mk_ad_centralManagerScanDelegate`）
public protocol MKADSwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -55,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "LW013-SB",
    ///   "deviceType": "00",        // "00": LR1110  "10": L76
    ///   "txPower": -55,            // dBm
    ///   "voltage": "3.333",        // V
    ///   "triggerMode": "1",
    ///   "lowPower": false,         // 是否处于低电状态
    ///   "needPassword": true,
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "connectable": true
    /// ]
    /// ```
    func mk_ad_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKADSwiftCentralManagerScanDelegate {

    /// 开始扫描
    func mk_ad_startScan() {}

    /// 停止扫描
    func mk_ad_stopScan() {}
}

/// 日志代理（对应 OC `mk_ad_centralManagerLogDelegate`）
public protocol MKADSwiftCentralManagerLogDelegate: AnyObject {
    func mk_ad_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKADSwiftError {

    /// 中心管理器错误（domain: com.moko.MPCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.MPCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}
