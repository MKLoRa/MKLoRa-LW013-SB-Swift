//
//  MKADSwiftInterface+Read.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 读接口（对应 OC `MKADInterface.h` 中的全部 `+ ad_readXxxWithSucBlock:failedBlock:`）

public extension MKADSwiftInterface {

    // MARK: - Device Service Information

    /// Read product model
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKADSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKADSwiftCentralManager.shared.peripheral()?.mk_ad_deviceModel,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device firmware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readFirmware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKADSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKADSwiftCentralManager.shared.peripheral()?.mk_ad_firmware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device hardware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readHardware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKADSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKADSwiftCentralManager.shared.peripheral()?.mk_ad_hardware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device software information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readSoftware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKADSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKADSwiftCentralManager.shared.peripheral()?.mk_ad_software,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device manufacturer information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        MKADSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKADSwiftCentralManager.shared.peripheral()?.mk_ad_manufacturer,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    // MARK: - System

    /// Read the mac address of the device.
    ///
    /// ```
    /// [
    ///   "macAddress": "AA:BB:CC:DD:EE:FF"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMacAddress,
                 cmdFlag: "0015",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the low-power status of the device.
    ///
    /// ```
    /// [
    ///   "status": false
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerStatus(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerStatus,
                 cmdFlag: "0016",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the time zone of the device.
    ///
    /// ```
    /// [
    ///   "timeZone": -23       // UTC-11:30
    /// ]
    /// ```
    /// -24~28((The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00))
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readTimeZone(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeZone,
                 cmdFlag: "0021",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    ///
    /// ```
    /// [
    ///   "interval": "720"     //Unit:S.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readHeartbeatInterval(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatInterval,
                 cmdFlag: "0022",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Indicator Settings.
    ///
    /// ```
    /// [
    ///   "lowPower": true,
    ///   "broadcast": true,
    ///   "networkCheck": false,
    ///   "alarm1Trigger": true,
    ///   "alarm1Exit": false,
    ///   "alarm2Trigger": true,
    ///   "alarm2Exit": false,
    ///   "alarm3Trigger": true,
    ///   "alarm3Exit": false,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readIndicatorSettings(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIndicatorSettings,
                 cmdFlag: "0023",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Choice of how to powe on using magnets.
    ///
    /// ```
    /// [
    ///   "method": "0",     // "0":Multiple approaches "1":Continuous approach
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readMagnetTurnOnMethod(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMagnetTurnOnMethod,
                 cmdFlag: "0024",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Hall Power Off Status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readHallPowerOffStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHallPowerOffStatus,
                 cmdFlag: "0025",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Shutdown Payload Status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readShutdownPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShutdownPayloadStatus,
                 cmdFlag: "0026",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read battery voltage.
    ///
    /// ```
    /// [
    ///   "voltage": "3000",        // Unit:mV
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readBatteryVoltage(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryVoltage,
                 cmdFlag: "0040",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the PCBA Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readPCBAStatus(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPCBAStatus,
                 cmdFlag: "0041",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Selftest Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readSelftestStatus(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSelftestStatus,
                 cmdFlag: "0042",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Battery

    /// Current Cycle Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",              // Device working times.(Unit:s)
    ///   "advCount": "65535",               // The number of Bluetooth broadcasts by the device.
    ///   "axisWakeupTimes": "11111",        // Three-axis sensor wake-up times.(Unit:s)
    ///   "blePostionTimes": "11111",        // Bluetooth positioning times.(Unit:s)
    ///   "gpsPostionTimes": "11111",        // GPS positioning times.(Unit:s)
    ///   "loraPowerConsumption": "50000",   // Power consumption of LoRaWAN sending and receiving data.(Unit:mAS)
    ///   "loraSendCount": "10000",          // Number of LoRaWAN transmissions.
    ///   "batteryPower": "33500"            // Total battery power consumption.(Unit:0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryInformation,
                 cmdFlag: "0101",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Last Cycle Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",              // Device working times.(Unit:s)
    ///   "advCount": "65535",               // The number of Bluetooth broadcasts by the device.
    ///   "axisWakeupTimes": "11111",        // Three-axis sensor wake-up times.(Unit:s)
    ///   "blePostionTimes": "11111",        // Bluetooth positioning times.(Unit:s)
    ///   "gpsPostionTimes": "11111",        // GPS positioning times.(Unit:s)
    ///   "loraPowerConsumption": "50000",   // Power consumption of LoRaWAN sending and receiving data.(Unit:mAS)
    ///   "loraSendCount": "10000",          // Number of LoRaWAN transmissions.
    ///   "batteryPower": "33500"            // Total battery power consumption.(Unit:0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLastCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLastCycleBatteryInformation,
                 cmdFlag: "0102",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// All Cycles Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",              // Device working times.(Unit:s)
    ///   "advCount": "65535",               // The number of Bluetooth broadcasts by the device.
    ///   "axisWakeupTimes": "11111",        // Three-axis sensor wake-up times.(Unit:s)
    ///   "blePostionTimes": "11111",        // Bluetooth positioning times.(Unit:s)
    ///   "gpsPostionTimes": "11111",        // GPS positioning times.(Unit:s)
    ///   "loraPowerConsumption": "50000",   // Power consumption of LoRaWAN sending and receiving data.(Unit:mAS)
    ///   "loraSendCount": "10000",          // Number of LoRaWAN transmissions.
    ///   "batteryPower": "33500"            // Total battery power consumption.(Unit:0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAllCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAllCycleBatteryInformation,
                 cmdFlag: "0103",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the power of the device is lower than how much, it is judged as a low power state.
    ///
    /// ```
    /// [
    ///   "prompt": "80",         // Unit:%
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerPrompt(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPrompt,
                 cmdFlag: "0105",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Whether to trigger a heartbeat when the device is low on battery.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadStatus,
                 cmdFlag: "0106",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    ///
    /// ```
    /// [
    ///   "interval": "30",  // Unit:x30mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerPayloadInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadInterval,
                 cmdFlag: "0107",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power Non-alarm Voltage Threshold.
    ///
    /// ```
    /// [
    ///   "threshold": "58",  // Unit:0.05v   58=2.9v
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerNonAlarmVoltageThreshold(sucBlock: @escaping (Any) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerNonAlarmVoltageThreshold,
                 cmdFlag: "010a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power Non-alarm Min. Sample Interval.
    ///
    /// ```
    /// [
    ///   "interval": "60",  // Unit:mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerNonAlarmMinSampleInterval(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerNonAlarmMinSampleInterval,
                 cmdFlag: "010b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power Non-alarm Sample Times.
    ///
    /// ```
    /// [
    ///   "times": "10",  // Unit:times
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerNonAlarmSampleTimes(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowNonAlarmPowerSampleTimes,
                 cmdFlag: "010c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power Alarm Voltage Threshold.
    ///
    /// ```
    /// [
    ///   "threshold": "58",  // Unit:0.05v   58=2.9v
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerAlarmVoltageThreshold(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerAlarmVoltageThreshold,
                 cmdFlag: "010d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power Alarm Min. Sample Interval.
    ///
    /// ```
    /// [
    ///   "interval": "60",  // Unit:mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerAlarmMinSampleInterval(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerAlarmMinSampleInterval,
                 cmdFlag: "010e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power Alarm Sample Times.
    ///
    /// ```
    /// [
    ///   "times": "10",  // Unit:times
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerAlarmSampleTimes(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowAlarmPowerSampleTimes,
                 cmdFlag: "010f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// Is a password required when the device is connected.
    ///
    /// ```
    /// [
    ///   "need": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readConnectationNeedPassword(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readConnectationNeedPassword,
                 cmdFlag: "0200",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the connected device requires a password, read the current connection password.
    ///
    /// ```
    /// [
    ///   "password": "xxxxxxxxx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readPassword(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPassword,
                 cmdFlag: "0201",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast timeout time in Bluetooth configuration mode.
    ///
    /// ```
    /// [
    ///   "timeout": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readBroadcastTimeout(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBroadcastTimeout,
                 cmdFlag: "0202",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Beacon status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconStatus,
                 cmdFlag: "0203",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the adv interval of the device.
    ///
    /// ```
    /// [
    ///   "interval": "10", // Unit:100ms
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAdvInterval(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAdvInterval,
                 cmdFlag: "0204",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the txPower of device.
    ///
    /// ```
    /// [
    ///   "txPower": "0dBm"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readTxPower(sucBlock: @escaping (Any) -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTxPower,
                 cmdFlag: "0205",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast name of the device.
    ///
    /// ```
    /// [
    ///   "deviceName": "MOKO"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readDeviceName(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceName,
                 cmdFlag: "0206",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - LoRaWAN

    /// Read the current network status of LoRaWAN.
    ///
    /// ```
    /// 0: Connecting
    /// 1: OTAA network access or ABP mode.
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanNetworkStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkStatus,
                 cmdFlag: "0500",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the region information of LoRaWAN.
    ///
    /// ```
    /// 0: AS923
    /// 1: AU915
    /// 2: CN470
    /// 3: CN779
    /// 4: EU433
    /// 5: EU868
    /// 6: KR920
    /// 7: IN865
    /// 8: US915
    /// 9: RU864
    /// 10: AS923-1
    /// 11: AS923-2
    /// 12: AS923-3
    /// 13: AS923-4
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanRegion(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanRegion,
                 cmdFlag: "0501",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read LoRaWAN network access type.
    ///
    /// ```
    /// 1: ABP
    /// 2: OTAA
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanModem(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanModem,
                 cmdFlag: "0502",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanDEVEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVEUI,
                 cmdFlag: "0503",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanAPPEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPEUI,
                 cmdFlag: "0504",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanAPPKEY(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPKEY,
                 cmdFlag: "0505",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanDEVADDR(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVADDR,
                 cmdFlag: "0506",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanAPPSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPSKEY,
                 cmdFlag: "0507",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanNWKSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNWKSKEY,
                 cmdFlag: "0508",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanADRACKLimit(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKLimit,
                 cmdFlag: "050a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanADRACKDelay(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKDelay,
                 cmdFlag: "050b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan CH.It is only used for US915,AU915,CN470.
    ///
    /// ```
    /// [
    ///   "CHL": 0
    ///   "CHH": 2
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanCH(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanCH,
                 cmdFlag: "0520",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan DR.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    ///
    /// ```
    /// [
    ///   "DR": 1
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanDR(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDR,
                 cmdFlag: "0521",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Uplink Strategy  Of Lorawan.
    ///
    /// ```
    /// [
    ///   "isOn": isOn,
    ///   "transmissions": transmissions,
    ///   "DRL": DRL,            // DR For Payload Low.
    ///   "DRH": DRH,            // DR For Payload High.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanUplinkStrategy(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanUplinkStrategy,
                 cmdFlag: "0522",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan duty cycle status.It is only used for EU868,CN779, EU433 and RU864.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanDutyCycleStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDutyCycleStatus,
                 cmdFlag: "0523",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan devtime command synchronization interval.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanTimeSyncInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDevTimeSyncInterval,
                 cmdFlag: "0540",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Network Check Interval Of Lorawan.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLorawanNetworkCheckInterval(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkCheckInterval,
                 cmdFlag: "0541",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Heartbeat Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readHeartbeatPayloadData(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatPayloadData,
                 cmdFlag: "0551",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low-Power Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readLowPowerPayloadData(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadData,
                 cmdFlag: "0552",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Event Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readEventPayloadData(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readEventPayloadData,
                 cmdFlag: "0554",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Alarm Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   // "0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmPayloadData(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlarmPayloadData,
                 cmdFlag: "055e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Alarm

    /// Alarm Function Switch.
    ///
    /// ```
    /// [
    ///   "isOn": true,     // Alarm Fuction Switch Status
    ///   "exit": true,     // Exit Alarm By Button Status
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmFunctionSwitch(_ alarmType: MKADSwiftAlarmType,
                                           sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        var cmd = "0600"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1FunctionSwitch
        if alarmType == .type2 {
            cmd = "0610"
            taskID = .readAlarm2FunctionSwitch
        } else if alarmType == .type3 {
            cmd = "0620"
            taskID = .readAlarm3FunctionSwitch
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Buzzer Type When Alarm was triggered.
    ///
    /// ```
    /// [
    ///   "type": "0",     // "0":No "1":Normal "2":Alarm
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readBuzzerTypeAlarmTrigger(_ alarmType: MKADSwiftAlarmType,
                                              sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        var cmd = "0601"
        var taskID: MKADSwiftTaskOperationID = .readBuzzerTypeAlarm1Trigger
        if alarmType == .type2 {
            cmd = "0611"
            taskID = .readBuzzerTypeAlarm2Trigger
        } else if alarmType == .type3 {
            cmd = "0621"
            taskID = .readBuzzerTypeAlarm3Trigger
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Exit alarm type needs the time of long press.
    ///
    /// ```
    /// [
    ///   "time": "10",     // Unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmExitLongPressTime(_ alarmType: MKADSwiftAlarmType,
                                             sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        var cmd = "0602"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1ExitLongPressTime
        if alarmType == .type2 {
            cmd = "0612"
            taskID = .readAlarm2ExitLongPressTime
        } else if alarmType == .type3 {
            cmd = "0622"
            taskID = .readAlarm3ExitLongPressTime
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Alarm Data Report Interval.
    ///
    /// ```
    /// [
    ///   "interval": "10",     // Unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmReportInterval(_ alarmType: MKADSwiftAlarmType,
                                           sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        var cmd = "0603"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1ReportInterval
        if alarmType == .type2 {
            cmd = "0613"
            taskID = .readAlarm2ReportInterval
        } else if alarmType == .type3 {
            cmd = "0623"
            taskID = .readAlarm3ReportInterval
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Exit By Report Count Settings.Max. Report Count.(V1.0.7)
    ///
    /// ```
    /// [
    ///   "count": "10",     // Unit:Times
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmExitByReportMaxCount(_ alarmType: MKADSwiftAlarmType,
                                                 sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        var cmd = "0604"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1ExitByReportMaxCount
        if alarmType == .type2 {
            cmd = "0614"
            taskID = .readAlarm2ExitByReportMaxCount
        } else if alarmType == .type3 {
            cmd = "0624"
            taskID = .readAlarm3ExitByReportMaxCount
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Exit By Report Count Settings.Report Interval.(V1.0.7)
    ///
    /// ```
    /// [
    ///   "interval": "10",     // Unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmExitByReportInterval(_ alarmType: MKADSwiftAlarmType,
                                                 sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        var cmd = "0605"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1ExitByReportInterval
        if alarmType == .type2 {
            cmd = "0615"
            taskID = .readAlarm2ExitByReportInterval
        } else if alarmType == .type3 {
            cmd = "0625"
            taskID = .readAlarm3ExitByReportInterval
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// EXit By Alarm Duration Settings.Max. Alarm Duration.(V1.0.7)
    ///
    /// ```
    /// [
    ///   "duration": "10",     // Unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmExitByAlarmMaxDuration(_ alarmType: MKADSwiftAlarmType,
                                                   sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        var cmd = "0606"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1ExitByAlarmMaxDuration
        if alarmType == .type2 {
            cmd = "0616"
            taskID = .readAlarm2ExitByAlarmMaxDuration
        } else if alarmType == .type3 {
            cmd = "0626"
            taskID = .readAlarm3ExitByAlarmMaxDuration
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// EXit By Alarm Duration Settings.Report Interval.(V1.0.7)
    ///
    /// ```
    /// [
    ///   "interval": "10",     // Unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmExitByAlarmReportInterval(_ alarmType: MKADSwiftAlarmType,
                                                      sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        var cmd = "0607"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1ExitByAlarmReportInterval
        if alarmType == .type2 {
            cmd = "0617"
            taskID = .readAlarm2ExitByAlarmReportInterval
        } else if alarmType == .type3 {
            cmd = "0627"
            taskID = .readAlarm3ExitByAlarmReportInterval
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Alarm Reporting Data Logic.(V1.0.7)
    ///
    /// ```
    /// [
    ///   "logic": "0",     // 0:Continuous alarm 1:Exit by report count 2:Exit by alarm duration
    /// ]
    /// ```
    /// - Parameters:
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_readAlarmReportingDataLogic(_ alarmType: MKADSwiftAlarmType,
                                               sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        var cmd = "0608"
        var taskID: MKADSwiftTaskOperationID = .readAlarm1ReportingDataLogic
        if alarmType == .type2 {
            cmd = "0618"
            taskID = .readAlarm2ReportingDataLogic
        } else if alarmType == .type3 {
            cmd = "0628"
            taskID = .readAlarm3ReportingDataLogic
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }
}

// MARK: - Private method

extension MKADSwiftInterface {

    /// 通过自定义特征下发读命令：`ed00 + cmdFlag + 00`
    private static func readData(withTaskID taskID: MKADSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKADSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKADSwiftCentralManager.shared.peripheral()?.mk_ad_custom,
                                                         commandData: commandString,
                                                         successBlock: { sucBlock($0) },
                                                         failureBlock: failedBlock)
    }
}
