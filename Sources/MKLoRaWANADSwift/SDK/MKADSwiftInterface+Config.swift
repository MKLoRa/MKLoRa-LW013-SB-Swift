//
//  MKADSwiftInterface+Config.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - 设备配置接口（对应 OC `MKADInterface (MKADConfig)`）

public extension MKADSwiftInterface {

    // MARK: - System

    /// Device shutdown.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .powerOff,
                   data: "ed01000000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Restart the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed01000100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed01000200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sync device time.
    /// - Parameters:
    ///   - timestamp: UTC
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        let commandString = "ed01002004" + value
        configData(withTaskID: .configDeviceTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the time zone of the device.
    /// - Parameters:
    ///   - timeZone: -24~28  //(The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00.eg:timeZone = -23 ,--> UTC-11:30)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        let commandString = "ed01002101" + zoneString
        configData(withTaskID: .configTimeZone,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    /// - Parameters:
    ///   - interval: 1Min~14400Mins
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01002202" + value
        configData(withTaskID: .configHeartbeatInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Indicator Settings.
    /// - Parameters:
    ///   - settingsProtocol: protocol.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configIndicatorSettings(_ settingsProtocol: MKADSwiftIndicatorSettingsProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let lowPower = (settingsProtocol.lowPower ? "01" : "00")
        let broadcast = (settingsProtocol.broadcast ? "01" : "00")
        let networkCheck = (settingsProtocol.networkCheck ? "01" : "00")
        let alarm1Trigger = (settingsProtocol.alarm1Trigger ? "01" : "00")
        let alarm1Exit = (settingsProtocol.alarm1Exit ? "01" : "00")
        let alarm2Trigger = (settingsProtocol.alarm2Trigger ? "01" : "00")
        let alarm2Exit = (settingsProtocol.alarm2Exit ? "01" : "00")
        let alarm3Trigger = (settingsProtocol.alarm3Trigger ? "01" : "00")
        let alarm3Exit = (settingsProtocol.alarm3Exit ? "01" : "00")
        let commandString = "ed01002309" + lowPower + broadcast + networkCheck
            + alarm1Trigger + alarm1Exit + alarm2Trigger + alarm2Exit
            + alarm3Trigger + alarm3Exit
        configData(withTaskID: .configIndicatorSettings,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Choice of how to powe on using magnets.
    /// - Parameters:
    ///   - method: method.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configMagnetTurnOnMethod(_ method: MKADSwiftMagnetTurnOnMethod,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(method.rawValue), byteLen: 1)
        let commandString = "ed01002401" + value
        configData(withTaskID: .configMagnetTurnOnMethod,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Hall Power Off Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configHallPowerOffStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100250101" : "ed0100250100")
        configData(withTaskID: .configHallPowerOffStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Shutdown Payload Status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configShutdownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100260101" : "ed0100260100")
        configData(withTaskID: .configShutdownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Battery

    /// Battery Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset,
                   data: "ed01010000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// When the power of the device is lower than how much, it is judged as a low power state.
    /// - Parameters:
    ///   - prompt: 30%~99%
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerPrompt(_ prompt: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if prompt < 30 || prompt > 99 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt), byteLen: 1)
        let commandString = "ed01010501" + value
        configData(withTaskID: .configLowPowerPrompt,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Whether to trigger a heartbeat when the device is low on battery.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101060101" : "ed0101060100")
        configData(withTaskID: .configLowPowerPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    /// - Parameters:
    ///   - interval: 1×30mins ~ 255×30mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerPayloadInterval(_ interval: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 255 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01010701" + value
        configData(withTaskID: .configLowPowerPayloadInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power Non-alarm Voltage Threshold.
    /// - Parameters:
    ///   - threshold: 44~64,unit:0.05v. 44=2.2v, 64=3.2v.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerNonAlarmVoltageThreshold(_ threshold: Int,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        if threshold < 44 || threshold > 64 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01010a01" + value
        configData(withTaskID: .configLowPowerNonAlarmVoltageThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power Non-alarm Min. Sample Interval.
    /// - Parameters:
    ///   - interval: 1Min~1440Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerNonAlarmMinSampleInterval(_ interval: Int,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01010b02" + value
        configData(withTaskID: .configLowPowerNonAlarmMinSampleInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power Non-alarm Sample Times.
    /// - Parameters:
    ///   - times: 1~100.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerNonAlarmSampleTimes(_ times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 100 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01010c01" + value
        configData(withTaskID: .configLowPowerNonAlarmSampleTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power Alarm Voltage Threshold.
    /// - Parameters:
    ///   - threshold: 44~64,unit:0.05v. 44=2.2v, 64=3.2v.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerAlarmVoltageThreshold(_ threshold: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if threshold < 44 || threshold > 64 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01010d01" + value
        configData(withTaskID: .configLowPowerAlarmVoltageThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power Alarm Min. Sample Interval.
    /// - Parameters:
    ///   - interval: 1Min~1440Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerAlarmMinSampleInterval(_ interval: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01010e02" + value
        configData(withTaskID: .configLowPowerAlarmMinSampleInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power Alarm Sample Times.
    /// - Parameters:
    ///   - times: 1~100.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerAlarmSampleTimes(_ times: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 100 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01010f01" + value
        configData(withTaskID: .configLowPowerAlarmSampleTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// Do you need a password when configuring the device connection.
    /// - Parameters:
    ///   - need: need
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed0102000101" : "ed0102000100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the connection password of device.
    /// - Parameters:
    ///   - password: 8-character ascii code
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if password.isEmpty || password.utf16.count != 8 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for asciiCode in password.utf16 {
            commandData += String(format: "%1lx", UInt(asciiCode))
        }
        let commandString = "ed01020108" + commandData
        configData(withTaskID: .configPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast timeout time in Bluetooth configuration mode.
    /// - Parameters:
    ///   - timeout: 1Min~60Mins
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configBroadcastTimeout(_ timeout: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 60 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed01020201" + value
        configData(withTaskID: .configBroadcastTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Beacon status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configBeaconStatus(_ isOn: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0102030101" : "ed0102030100")
        configData(withTaskID: .configBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Adv interval of the device.
    /// - Parameters:
    ///   - interval: 1~100(Unit:100ms)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01020401" + value
        configData(withTaskID: .configAdvInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the txPower of device.
    /// - Parameters:
    ///   - txPower: txPower
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configTxPower(_ txPower: MKADSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01020501" + MKADSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast name of the device.
    /// - Parameters:
    ///   - deviceName: 0~16 ascii characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.utf16.count > 16 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for asciiCode in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(asciiCode))
        }
        var lenString = String(format: "%1lx", deviceName.utf16.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed010206" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 设备 lorawan 信息设置

    /// Configure the region information of LoRaWAN.
    /// - Parameters:
    ///   - region: region
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configRegion(_ region: MKADSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01050101" + MKADSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN network access type.
    /// - Parameters:
    ///   - modem: modem
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configModem(_ modem: MKADSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed0105020101" : "ed0105020102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - devEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if devEUI.isEmpty || devEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050308" + devEUI
        configData(withTaskID: .configDEVEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - appEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appEUI.isEmpty || appEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050408" + appEUI
        configData(withTaskID: .configAPPEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - appKey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appKey.isEmpty || appKey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050510" + appKey
        configData(withTaskID: .configAPPKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - devAddr: Hexadecimal characters, length must be 8.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if devAddr.isEmpty || devAddr.count != 8 || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050604" + devAddr
        configData(withTaskID: .configDEVADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - appSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if appSkey.isEmpty || appSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050710" + appSkey
        configData(withTaskID: .configAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - nwkSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if nwkSkey.isEmpty || nwkSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050810" + nwkSkey
        configData(withTaskID: .configNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLorawanADRACKLimit(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050a01" + valueString
        configData(withTaskID: .configLorawanADRACKLimit,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLorawanADRACKDelay(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050b01" + valueString
        configData(withTaskID: .configLorawanADRACKDelay,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the CH of LoRaWAN.It is only used for US915,AU915,CN470.
    /// - Parameters:
    ///   - chlValue: Minimum value of CH.0 ~ 95
    ///   - chhValue: Maximum value of CH. chlValue ~ 95
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configCHL(_ chlValue: Int,
                             chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        let commandString = "ed01052002" + lowValue + highValue
        configData(withTaskID: .configCHValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DR of LoRaWAN.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    /// - Parameters:
    ///   - drValue: 0~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        let commandString = "ed01052101" + value
        configData(withTaskID: .configDRValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN uplink data sending strategy.
    /// - Parameters:
    ///   - isOn: ADR is on.
    ///   - transmissions: 1/2
    ///   - DRL: When the ADR switch is off, the range is 0~6.
    ///   - DRH: When the ADR switch is off, the range is DRL~6
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6 || transmissions < 1 || transmissions > 2) {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed01052204" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// It is only used for EU868,CN779, EU433 and RU864. Off: The uplink report interval will not be limit by region freqency. On:The uplink report interval will be limit by region freqency.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0105230101" : "ed0105230100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Time Sync Interval.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054001" + value
        configData(withTaskID: .configTimeSyncInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Network Check Interval Of Lorawan.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054101" + value
        configData(withTaskID: .configNetworkCheckInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configHeartbeatPayloadWithMessageType(_ type: MKADSwiftLoRaWANMessageType,
                                                         retransmissionTimes times: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055102" + typeValue + timeValue
        configData(withTaskID: .configHeartbeatPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low-Power Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configLowPowerPayloadWithMessageType(_ type: MKADSwiftLoRaWANMessageType,
                                                        retransmissionTimes times: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055202" + typeValue + timeValue
        configData(withTaskID: .configLowPowerPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Event Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configEventPayloadWithMessageType(_ type: MKADSwiftLoRaWANMessageType,
                                                     retransmissionTimes times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055402" + typeValue + timeValue
        configData(withTaskID: .configEventPayloadWithMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Payload Type.
    /// - Parameters:
    ///   - type: type
    ///   - times: Max Retransmission Times.(1~4)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmPayloadWithMessageType(_ type: MKADSwiftLoRaWANMessageType,
                                                     retransmissionTimes times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055e02" + typeValue + timeValue
        configData(withTaskID: .configAlarmPayloadWithMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Alarm

    /// Alarm Function Switch.
    /// - Parameters:
    ///   - isOn: Alarm Function Switch is on.
    ///   - exitByButton: exit alarm by button is on.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmFunctionSwitch(_ isOn: Bool,
                                             exitByButton: Bool,
                                             alarmType: MKADSwiftAlarmType,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        var cmd = "0600"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1FunctionSwitch
        if alarmType == .type2 {
            cmd = "0610"
            taskID = .configAlarm2FunctionSwitch
        } else if alarmType == .type3 {
            cmd = "0620"
            taskID = .configAlarm3FunctionSwitch
        }
        let commandString = "ed01" + cmd + "02" + (isOn ? "01" : "00") + (exitByButton ? "01" : "00")
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Buzzer Type When Alarm was triggered.
    /// - Parameters:
    ///   - buzzerType: mk_ad_alarmBuzzerType.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configBuzzerTypeAlarmTrigger(_ buzzerType: MKADSwiftAlarmBuzzerType,
                                                alarmType: MKADSwiftAlarmType,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        var cmd = "0601"
        var taskID: MKADSwiftTaskOperationID = .configBuzzerTypeAlarm1Trigger
        if alarmType == .type2 {
            cmd = "0611"
            taskID = .configBuzzerTypeAlarm2Trigger
        } else if alarmType == .type3 {
            cmd = "0621"
            taskID = .configBuzzerTypeAlarm3Trigger
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(buzzerType.rawValue), byteLen: 1)
        let commandString = "ed01" + cmd + "01" + typeValue
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Exit alarm type needs the time of long press.
    /// - Parameters:
    ///   - time: 5s~15s.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmExitLongPressTime(_ time: Int,
                                                alarmType: MKADSwiftAlarmType,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if time < 5 || time > 15 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var cmd = "0602"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1ExitLongPressTime
        if alarmType == .type2 {
            cmd = "0612"
            taskID = .configAlarm2ExitLongPressTime
        } else if alarmType == .type3 {
            cmd = "0622"
            taskID = .configAlarm3ExitLongPressTime
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed01" + cmd + "01" + value
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Data Report Interval.
    /// - Parameters:
    ///   - interval: 1s~1440s.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmReportInterval(_ interval: Int,
                                             alarmType: MKADSwiftAlarmType,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var cmd = "0603"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1ReportInterval
        if alarmType == .type2 {
            cmd = "0613"
            taskID = .configAlarm2ReportInterval
        } else if alarmType == .type3 {
            cmd = "0623"
            taskID = .configAlarm3ReportInterval
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01" + cmd + "02" + value
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Exit By Report Count Settings.Max. Report Count.(V1.0.7)
    /// - Parameters:
    ///   - count: 1~255.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmExitByReportMaxCount(_ count: Int,
                                                   alarmType: MKADSwiftAlarmType,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if count < 1 || count > 255 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var cmd = "0604"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1ExitByReportMaxCount
        if alarmType == .type2 {
            cmd = "0614"
            taskID = .configAlarm2ExitByReportMaxCount
        } else if alarmType == .type3 {
            cmd = "0624"
            taskID = .configAlarm3ExitByReportMaxCount
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(count), byteLen: 1)
        let commandString = "ed01" + cmd + "01" + value
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Exit By Report Count Settings.Report Interval.(V1.0.7)
    /// - Parameters:
    ///   - interval: 10s~600s.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmExitByReportInterval(_ interval: Int,
                                                   alarmType: MKADSwiftAlarmType,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var cmd = "0605"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1ExitByReportInterval
        if alarmType == .type2 {
            cmd = "0615"
            taskID = .configAlarm2ExitByReportInterval
        } else if alarmType == .type3 {
            cmd = "0625"
            taskID = .configAlarm3ExitByReportInterval
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01" + cmd + "02" + value
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// EXit By Alarm Duration Settings.Max. Alarm Duration.(V1.0.7)
    /// - Parameters:
    ///   - duration: 10s~65535s.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmExitByAlarmMaxDuration(_ duration: Int,
                                                     alarmType: MKADSwiftAlarmType,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if duration < 10 || duration > 65535 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var cmd = "0606"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1ExitByAlarmMaxDuration
        if alarmType == .type2 {
            cmd = "0616"
            taskID = .configAlarm2ExitByAlarmMaxDuration
        } else if alarmType == .type3 {
            cmd = "0626"
            taskID = .configAlarm3ExitByAlarmMaxDuration
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 2)
        let commandString = "ed01" + cmd + "02" + value
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// EXit By Alarm Duration Settings.Report Interval.(V1.0.7)
    /// - Parameters:
    ///   - interval: 10s~600s.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmExitByAlarmReportInterval(_ interval: Int,
                                                        alarmType: MKADSwiftAlarmType,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 600 {
            failedBlock(MKADSwiftError.operation("Params error"))
            return
        }
        var cmd = "0607"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1ExitByAlarmReportInterval
        if alarmType == .type2 {
            cmd = "0617"
            taskID = .configAlarm2ExitByAlarmReportInterval
        } else if alarmType == .type3 {
            cmd = "0627"
            taskID = .configAlarm3ExitByAlarmReportInterval
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01" + cmd + "02" + value
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Reporting Data Logic.(V1.0.7)
    /// - Parameters:
    ///   - logic: logic.
    ///   - alarmType: mk_ad_alarmType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ad_configAlarmReportingDataLogic(_ logic: MKADSwiftAlarmReportingDataLogic,
                                                 alarmType: MKADSwiftAlarmType,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        var cmd = "0608"
        var taskID: MKADSwiftTaskOperationID = .configAlarm1ReportingDataLogic
        if alarmType == .type2 {
            cmd = "0618"
            taskID = .configAlarm2ReportingDataLogic
        } else if alarmType == .type3 {
            cmd = "0628"
            taskID = .configAlarm3ReportingDataLogic
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(logic.rawValue), byteLen: 1)
        let commandString = "ed01" + cmd + "01" + value
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }
}

// MARK: - Private method

private extension MKADSwiftInterface {

    /// 下发写指令并处理设备返回结果
    static func configData(withTaskID taskID: MKADSwiftTaskOperationID,
                           data: String,
                           sucBlock: (() -> Void)?,
                           failedBlock: @escaping (Error) -> Void) {
        let characteristic = MKADSwiftCentralManager.shared.peripheral()?.mk_ad_custom
        MKADSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: characteristic,
                                                         commandData: data,
                                                         successBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            let successValue = result?["success"]
            var success = false
            if let flag = successValue as? Bool {
                success = flag
            } else if let flag = successValue as? NSNumber {
                success = flag.boolValue
            } else if let flag = successValue as? String {
                success = (flag == "1" || flag == "01" || flag.lowercased() == "true")
            }
            if !success {
                failedBlock(MKADSwiftError.operation("Set params error"))
                return
            }
            sucBlock?()
        }, failureBlock: failedBlock)
    }
}
