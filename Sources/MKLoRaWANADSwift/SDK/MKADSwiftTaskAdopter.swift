//
//  MKADSwiftTaskAdopter.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信数据解析（对应 OC `MKADTaskAdopter`）
public enum MKADSwiftTaskAdopter {

    // MARK: - Public method

    /// 解析读特征返回的数据
    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else {
            return [:]
        }
        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            // 产品型号
            return dataParserGetDataSuccess(["modeID": utf8String(readData)], .readDeviceModel)
        case "2A26":
            // firmware
            return dataParserGetDataSuccess(["firmware": utf8String(readData)], .readFirmware)
        case "2A27":
            // hardware
            return dataParserGetDataSuccess(["hardware": utf8String(readData)], .readHardware)
        case "2A28":
            // soft ware
            return dataParserGetDataSuccess(["software": utf8String(readData)], .readSoftware)
        case "2A29":
            // manufacturer
            return dataParserGetDataSuccess(["manufacturer": utf8String(readData)], .readManufacturer)
        case "AA00":
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            let state = content.count == 12 ? hexSubstring(content, 10, 2) : ""
            return dataParserGetDataSuccess(["state": state], .connectPassword)
        case "AA02":
            return parseCustomData(readData)
        default:
            return [:]
        }
    }

    /// 解析写特征返回的数据
    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    /// 解析自定义特征（AA02）返回的数据
    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let headerString = hexSubstring(readString, 0, 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        if headerString != "ed" {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 8, length: 2))
        if readData.count != dataLen + 5 {
            return [:]
        }
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 4)
        let content = hexSubstring(readString, 10, dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    /// 解析分包数据
    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let flag = hexSubstring(readString, 2, 2)
        if flag == "00" {
            // 读取
            let totalNum = decimalString(readString, 8, 2)
            let index = decimalString(readString, 10, 2)
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 12, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            var subData = Data()
            if 7 + len <= readData.count {
                subData = readData.subdata(in: 7..<(7 + len))
            }
            let resultDic: [String: Any] = [
                MKADSwiftTaskAdopterKey.totalNum: totalNum,
                MKADSwiftTaskAdopterKey.totalIndex: index,
                MKADSwiftTaskAdopterKey.content: subData,
            ]
            return dataParserGetDataSuccess(resultDic, .default)
        }
        if flag == "01" {
            // 配置
            let content = hexSubstring(readString, 10, 2)
            let success = (content == "01")
            return dataParserGetDataSuccess(["success": success], .default)
        }
        return [:]
    }

    /// 解析不分包的读取数据
    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        switch cmd {
        case "0015":
            // 读取MAC地址
            let macAddress = [
                hexSubstring(content, 0, 2),
                hexSubstring(content, 2, 2),
                hexSubstring(content, 4, 2),
                hexSubstring(content, 6, 2),
                hexSubstring(content, 8, 2),
                hexSubstring(content, 10, 2),
            ].joined(separator: ":")
            return dataParserGetDataSuccess(["macAddress": macAddress.uppercased()], .readMacAddress)
        case "0016":
            // 读取低电状态
            return dataParserGetDataSuccess(["lowPower": content == "01"], .readLowPowerStatus)
        case "0021":
            // 读取时区
            return dataParserGetDataSuccess(["timeZone": MKSwiftBleSDKAdopter.signedHexTurnToInt(content)], .readTimeZone)
        case "0022":
            // 读取设备心跳间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readHeartbeatInterval)
        case "0023":
            // 读取指示灯功能
            let indicatorSettings = MKADSwiftSDKDataAdopter.fetchIndicatorSettings(content)
            return dataParserGetDataSuccess(["indicatorSettings": indicatorSettings], .readIndicatorSettings)
        case "0024":
            // 读取磁铁开机方式选择
            return dataParserGetDataSuccess(["method": decimalString(content)], .readMagnetTurnOnMethod)
        case "0025":
            // 读取霍尔关机功能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readHallPowerOffStatus)
        case "0026":
            // 读取关机信息上报
            return dataParserGetDataSuccess(["isOn": content == "01"], .readShutdownPayloadStatus)
        case "0040":
            // 读取电池电压
            return dataParserGetDataSuccess(["voltage": decimalString(content)], .readBatteryVoltage)
        case "0041":
            // 读取产测状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readPCBAStatus)
        case "0042":
            // 读取自检故障原因
            return dataParserGetDataSuccess(["status": content], .readSelftestStatus)
        case "0101":
            // 读取电池信息
            return dataParserGetDataSuccess(batteryInformation(content), .readBatteryInformation)
        case "0102":
            // 读取上一周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readLastCycleBatteryInformation)
        case "0103":
            // 读取所有周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readAllCycleBatteryInformation)
        case "0105":
            // 读取电池消耗低电百分比
            return dataParserGetDataSuccess(["prompt": decimalString(content)], .readLowPowerPrompt)
        case "0106":
            // 读取低电触发心跳开关状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readLowPowerPayloadStatus)
        case "0107":
            // 读取低电状态下低电信息包上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLowPowerPayloadInterval)
        case "010a":
            // 读取非报警状态低电判断条件:低电电压值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readLowPowerNonAlarmVoltageThreshold)
        case "010b":
            // 读取非报警状态低电判断条件:最小采样间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLowPowerNonAlarmMinSampleInterval)
        case "010c":
            // 读取非报警状态低电判断条件:连续采样次数
            return dataParserGetDataSuccess(["times": decimalString(content)], .readLowNonAlarmPowerSampleTimes)
        case "010d":
            // 读取报警状态低电判断条件:低电电压值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readLowPowerAlarmVoltageThreshold)
        case "010e":
            // 读取报警状态低电判断条件:最小采样间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLowPowerAlarmMinSampleInterval)
        case "010f":
            // 读取报警状态低电判断条件:连续采样次数
            return dataParserGetDataSuccess(["times": decimalString(content)], .readLowAlarmPowerSampleTimes)
        case "0200":
            // 读取密码开关
            return dataParserGetDataSuccess(["need": content == "01"], .readConnectationNeedPassword)
        case "0201":
            // 读取密码
            return dataParserGetDataSuccess(["password": utf8String(data, offset: 5)], .readPassword)
        case "0202":
            // 读取广播超时时长
            return dataParserGetDataSuccess(["timeout": decimalString(content)], .readBroadcastTimeout)
        case "0203":
            // 读取Beacon模式开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBeaconStatus)
        case "0204":
            // 读取广播间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAdvInterval)
        case "0205":
            // 读取设备Tx Power
            let txPower = MKADSwiftSDKDataAdopter.fetchTxPowerValueString(content)
            return dataParserGetDataSuccess(["txPower": txPower], .readTxPower)
        case "0206":
            // 读取设备广播名称
            return dataParserGetDataSuccess(["deviceName": utf8String(data, offset: 5)], .readDeviceName)
        case "0500":
            // 读取LoRaWAN网络状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readLorawanNetworkStatus)
        case "0501":
            // 读取LoRaWAN频段
            return dataParserGetDataSuccess(["region": decimalString(content)], .readLorawanRegion)
        case "0502":
            // 读取LoRaWAN入网类型
            return dataParserGetDataSuccess(["modem": decimalString(content)], .readLorawanModem)
        case "0503":
            // 读取LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["devEUI": content], .readLorawanDEVEUI)
        case "0504":
            // 读取LoRaWAN APPEUI
            return dataParserGetDataSuccess(["appEUI": content], .readLorawanAPPEUI)
        case "0505":
            // 读取LoRaWAN APPKEY
            return dataParserGetDataSuccess(["appKey": content], .readLorawanAPPKEY)
        case "0506":
            // 读取LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["devAddr": content], .readLorawanDEVADDR)
        case "0507":
            // 读取LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["appSkey": content], .readLorawanAPPSKEY)
        case "0508":
            // 读取LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["nwkSkey": content], .readLorawanNWKSKEY)
        case "050a":
            // 读取ADR_ACK_LIMIT
            return dataParserGetDataSuccess(["value": decimalString(content)], .readLorawanADRACKLimit)
        case "050b":
            // 读取ADR_ACK_DELAY
            return dataParserGetDataSuccess(["value": decimalString(content)], .readLorawanADRACKDelay)
        case "0520":
            // 读取LoRaWAN CH
            let resultDic: [String: Any] = [
                "CHL": decimalString(content, 0, 2),
                "CHH": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanCH)
        case "0521":
            // 读取LoRaWAN DR
            return dataParserGetDataSuccess(["DR": decimalString(content)], .readLorawanDR)
        case "0522":
            // 读取LoRaWAN 数据发送策略
            let isOn = (hexSubstring(content, 0, 2) == "01")
            let resultDic: [String: Any] = [
                "isOn": isOn,
                "transmissions": decimalString(content, 2, 2),
                "DRL": decimalString(content, 4, 2),
                "DRH": decimalString(content, 6, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanUplinkStrategy)
        case "0523":
            // 读取LoRaWAN duty cycle
            return dataParserGetDataSuccess(["isOn": content == "01"], .readLorawanDutyCycleStatus)
        case "0540":
            // 读取LoRaWAN devtime指令同步间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanDevTimeSyncInterval)
        case "0541":
            // 读取LoRaWAN LinkCheckReq指令间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanNetworkCheckInterval)
        case "0551":
            // 读取心跳数据包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readHeartbeatPayloadData)
        case "0552":
            // 读取低电包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readLowPowerPayloadData)
        case "0554":
            // 读取事件信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readEventPayloadData)
        case "055e":
            // 读取报警信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readAlarmPayloadData)
        case "0600":
            // 读取事件类型1开关状态
            return dataParserGetDataSuccess(switchStatus(content), .readAlarm1FunctionSwitch)
        case "0601":
            // 读取事件类型1蜂鸣器类型
            return dataParserGetDataSuccess(["type": decimalString(content)], .readBuzzerTypeAlarm1Trigger)
        case "0602":
            // 读取时间类型1解除报警按键时长
            return dataParserGetDataSuccess(["time": decimalString(content)], .readAlarm1ExitLongPressTime)
        case "0603":
            // 读取时间类型1上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm1ReportInterval)
        case "0604":
            // 读取事件类型1按次数退出状态下定位次数
            return dataParserGetDataSuccess(["count": decimalString(content)], .readAlarm1ExitByReportMaxCount)
        case "0605":
            // 读取事件类型1按次数退出状态下上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm1ExitByReportInterval)
        case "0606":
            // 读取事件类型1按超时时间退出状态下时长
            return dataParserGetDataSuccess(["duration": decimalString(content)], .readAlarm1ExitByAlarmMaxDuration)
        case "0607":
            // 读取事件类型1按超时时间退出状态下上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm1ExitByAlarmReportInterval)
        case "0608":
            // 读取事件类型1退出逻辑
            return dataParserGetDataSuccess(["logic": decimalString(content)], .readAlarm1ReportingDataLogic)
        case "0610":
            // 读取事件类型2开关状态
            return dataParserGetDataSuccess(switchStatus(content), .readAlarm2FunctionSwitch)
        case "0611":
            // 读取事件类型2蜂鸣器类型
            return dataParserGetDataSuccess(["type": decimalString(content)], .readBuzzerTypeAlarm2Trigger)
        case "0612":
            // 读取时间类型2解除报警按键时长
            return dataParserGetDataSuccess(["time": decimalString(content)], .readAlarm2ExitLongPressTime)
        case "0613":
            // 读取时间类型2上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm2ReportInterval)
        case "0614":
            // 读取事件类型2按次数退出状态下定位次数
            return dataParserGetDataSuccess(["count": decimalString(content)], .readAlarm2ExitByReportMaxCount)
        case "0615":
            // 读取事件类型2按次数退出状态下上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm2ExitByReportInterval)
        case "0616":
            // 读取事件类型2按超时时间退出状态下时长
            return dataParserGetDataSuccess(["duration": decimalString(content)], .readAlarm2ExitByAlarmMaxDuration)
        case "0617":
            // 读取事件类型2按超时时间退出状态下上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm2ExitByAlarmReportInterval)
        case "0618":
            // 读取事件类型2退出逻辑
            return dataParserGetDataSuccess(["logic": decimalString(content)], .readAlarm2ReportingDataLogic)
        case "0620":
            // 读取事件类型3开关状态
            return dataParserGetDataSuccess(switchStatus(content), .readAlarm3FunctionSwitch)
        case "0621":
            // 读取事件类型3蜂鸣器类型
            return dataParserGetDataSuccess(["type": decimalString(content)], .readBuzzerTypeAlarm3Trigger)
        case "0622":
            // 读取时间类型3解除报警按键时长
            return dataParserGetDataSuccess(["time": decimalString(content)], .readAlarm3ExitLongPressTime)
        case "0623":
            // 读取时间类型3上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm3ReportInterval)
        case "0624":
            // 读取事件类型3按次数退出状态下定位次数
            return dataParserGetDataSuccess(["count": decimalString(content)], .readAlarm3ExitByReportMaxCount)
        case "0625":
            // 读取事件类型3按次数退出状态下上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm3ExitByReportInterval)
        case "0626":
            // 读取事件类型3按超时时间退出状态下时长
            return dataParserGetDataSuccess(["duration": decimalString(content)], .readAlarm3ExitByAlarmMaxDuration)
        case "0627":
            // 读取事件类型3按超时时间退出状态下上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readAlarm3ExitByAlarmReportInterval)
        case "0628":
            // 读取事件类型3退出逻辑
            return dataParserGetDataSuccess(["logic": decimalString(content)], .readAlarm3ReportingDataLogic)
        default:
            return [:]
        }
    }

    /// 解析不分包的配置数据
    ///
    /// 注：OC 中 `cmd == "01"` 分支为空、operationID 保持 default，
    /// 与 default 分支一样不会产生有效数据，此处统一返回 `[:]`。
    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        let success = (content == "01")
        switch cmd {
        case "0000":
            // 关机
            return dataParserGetDataSuccess(["success": success], .powerOff)
        case "0001":
            // 配置LoRaWAN 入网
            return dataParserGetDataSuccess(["success": success], .restartDevice)
        case "0002":
            // 恢复出厂设置
            return dataParserGetDataSuccess(["success": success], .factoryReset)
        case "0020":
            // 配置时间戳
            return dataParserGetDataSuccess(["success": success], .configDeviceTime)
        case "0021":
            // 配置时区
            return dataParserGetDataSuccess(["success": success], .configTimeZone)
        case "0022":
            // 配置设备心跳间隔
            return dataParserGetDataSuccess(["success": success], .configHeartbeatInterval)
        case "0023":
            // 配置指示灯开关状态
            return dataParserGetDataSuccess(["success": success], .configIndicatorSettings)
        case "0024":
            // 配置磁铁开机方式选择
            return dataParserGetDataSuccess(["success": success], .configMagnetTurnOnMethod)
        case "0025":
            // 配置霍尔关机功能
            return dataParserGetDataSuccess(["success": success], .configHallPowerOffStatus)
        case "0026":
            // 配置关机信息上报状态
            return dataParserGetDataSuccess(["success": success], .configShutdownPayloadStatus)
        case "0100":
            // 清除电池电量数据
            return dataParserGetDataSuccess(["success": success], .batteryReset)
        case "0105":
            // 配置低电百分比
            return dataParserGetDataSuccess(["success": success], .configLowPowerPrompt)
        case "0106":
            // 配置低电触发心跳开关状态
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayloadStatus)
        case "0107":
            // 配置低电状态下低电信息包上报间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayloadInterval)
        case "010a":
            // 配置非报警状态低电判断条件:低电电压值
            return dataParserGetDataSuccess(["success": success], .configLowPowerNonAlarmVoltageThreshold)
        case "010b":
            // 配置非报警状态低电判断条件:最小采样间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerNonAlarmMinSampleInterval)
        case "010c":
            // 配置非报警状态低电判断条件:连续采样次数
            return dataParserGetDataSuccess(["success": success], .configLowPowerNonAlarmSampleTimes)
        case "010d":
            // 配置报警状态低电判断条件:低电电压值
            return dataParserGetDataSuccess(["success": success], .configLowPowerAlarmVoltageThreshold)
        case "010e":
            // 配置报警状态低电判断条件:最小采样间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerAlarmMinSampleInterval)
        case "010f":
            // 配置报警状态低电判断条件:连续采样次数
            return dataParserGetDataSuccess(["success": success], .configLowPowerAlarmSampleTimes)
        case "0200":
            // 配置是否需要连接密码
            return dataParserGetDataSuccess(["success": success], .configNeedPassword)
        case "0201":
            // 配置连接密码
            return dataParserGetDataSuccess(["success": success], .configPassword)
        case "0202":
            // 配置蓝牙广播超时时间
            return dataParserGetDataSuccess(["success": success], .configBroadcastTimeout)
        case "0203":
            // 配置Beacon模式开关
            return dataParserGetDataSuccess(["success": success], .configBeaconStatus)
        case "0204":
            // 配置广播间隔
            return dataParserGetDataSuccess(["success": success], .configAdvInterval)
        case "0205":
            // 配置蓝牙TX Power
            return dataParserGetDataSuccess(["success": success], .configTxPower)
        case "0206":
            // 配置蓝牙广播名称
            return dataParserGetDataSuccess(["success": success], .configDeviceName)
        case "0501":
            // 配置LoRaWAN频段
            return dataParserGetDataSuccess(["success": success], .configRegion)
        case "0502":
            // 配置LoRaWAN入网类型
            return dataParserGetDataSuccess(["success": success], .configModem)
        case "0503":
            // 配置LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["success": success], .configDEVEUI)
        case "0504":
            // 配置LoRaWAN APPEUI
            return dataParserGetDataSuccess(["success": success], .configAPPEUI)
        case "0505":
            // 配置LoRaWAN APPKEY
            return dataParserGetDataSuccess(["success": success], .configAPPKEY)
        case "0506":
            // 配置LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["success": success], .configDEVADDR)
        case "0507":
            // 配置LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["success": success], .configAPPSKEY)
        case "0508":
            // 配置LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["success": success], .configNWKSKEY)
        case "050a":
            // 配置ADR_ACK_LIMIT
            return dataParserGetDataSuccess(["success": success], .configLorawanADRACKLimit)
        case "050b":
            // 配置ADR_ACK_DELAY
            return dataParserGetDataSuccess(["success": success], .configLorawanADRACKDelay)
        case "0520":
            // 配置LoRaWAN CH
            return dataParserGetDataSuccess(["success": success], .configCHValue)
        case "0521":
            // 配置LoRaWAN DR
            return dataParserGetDataSuccess(["success": success], .configDRValue)
        case "0522":
            // 配置LoRaWAN 数据发送策略
            return dataParserGetDataSuccess(["success": success], .configUplinkStrategy)
        case "0523":
            // 配置LoRaWAN duty cycle
            return dataParserGetDataSuccess(["success": success], .configDutyCycleStatus)
        case "0540":
            // 配置LoRaWAN devtime指令同步间隔
            return dataParserGetDataSuccess(["success": success], .configTimeSyncInterval)
        case "0541":
            // 配置LoRaWAN LinkCheckReq指令间隔
            return dataParserGetDataSuccess(["success": success], .configNetworkCheckInterval)
        case "0551":
            // 配置心跳包上行配置
            return dataParserGetDataSuccess(["success": success], .configHeartbeatPayload)
        case "0552":
            // 配置低电包上行配置
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayload)
        case "0554":
            // 配置事件信息包上行配置
            return dataParserGetDataSuccess(["success": success], .configEventPayloadWithMessageType)
        case "055e":
            // 配置报警信息包上行配置
            return dataParserGetDataSuccess(["success": success], .configAlarmPayloadWithMessageType)
        case "0600":
            // 配置事件类型1开关状态
            return dataParserGetDataSuccess(["success": success], .configAlarm1FunctionSwitch)
        case "0601":
            // 配置事件类型1蜂鸣器类型
            return dataParserGetDataSuccess(["success": success], .configBuzzerTypeAlarm1Trigger)
        case "0602":
            // 配置事件类型1解除报警按键时长
            return dataParserGetDataSuccess(["success": success], .configAlarm1ExitLongPressTime)
        case "0603":
            // 配置事件类型1上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm1ReportInterval)
        case "0604":
            // 配置事件类型1按次数退出状态下定位次数
            return dataParserGetDataSuccess(["success": success], .configAlarm1ExitByReportMaxCount)
        case "0605":
            // 配置事件类型1按次数退出状态下上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm1ExitByReportInterval)
        case "0606":
            // 配置事件类型1按超时时间退出状态下时长
            return dataParserGetDataSuccess(["success": success], .configAlarm1ExitByAlarmMaxDuration)
        case "0607":
            // 配置事件类型1按超时时间退出状态下上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm1ExitByAlarmReportInterval)
        case "0608":
            // 配置事件类型1退出逻辑
            return dataParserGetDataSuccess(["success": success], .configAlarm1ReportingDataLogic)
        case "0610":
            // 配置事件类型2开关状态
            return dataParserGetDataSuccess(["success": success], .configAlarm2FunctionSwitch)
        case "0611":
            // 配置事件类型2蜂鸣器类型
            return dataParserGetDataSuccess(["success": success], .configBuzzerTypeAlarm2Trigger)
        case "0612":
            // 配置事件类型2解除报警按键时长
            return dataParserGetDataSuccess(["success": success], .configAlarm2ExitLongPressTime)
        case "0613":
            // 配置事件类型2上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm2ReportInterval)
        case "0614":
            // 配置事件类型2按次数退出状态下定位次数
            return dataParserGetDataSuccess(["success": success], .configAlarm2ExitByReportMaxCount)
        case "0615":
            // 配置事件类型2按次数退出状态下上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm2ExitByReportInterval)
        case "0616":
            // 配置事件类型2按超时时间退出状态下时长
            return dataParserGetDataSuccess(["success": success], .configAlarm2ExitByAlarmMaxDuration)
        case "0617":
            // 配置事件类型2按超时时间退出状态下上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm2ExitByAlarmReportInterval)
        case "0618":
            // 配置事件类型2退出逻辑
            return dataParserGetDataSuccess(["success": success], .configAlarm2ReportingDataLogic)
        case "0620":
            // 配置事件类型3开关状态
            return dataParserGetDataSuccess(["success": success], .configAlarm3FunctionSwitch)
        case "0621":
            // 配置事件类型3蜂鸣器类型
            return dataParserGetDataSuccess(["success": success], .configBuzzerTypeAlarm3Trigger)
        case "0622":
            // 配置事件类型3解除报警按键时长
            return dataParserGetDataSuccess(["success": success], .configAlarm3ExitLongPressTime)
        case "0623":
            // 配置事件类型3上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm3ReportInterval)
        case "0624":
            // 配置事件类型3按次数退出状态下定位次数
            return dataParserGetDataSuccess(["success": success], .configAlarm3ExitByReportMaxCount)
        case "0625":
            // 配置事件类型3按次数退出状态下上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm3ExitByReportInterval)
        case "0626":
            // 配置事件类型3按超时时间退出状态下时长
            return dataParserGetDataSuccess(["success": success], .configAlarm3ExitByAlarmMaxDuration)
        case "0627":
            // 配置事件类型3按超时时间退出状态下上报间隔
            return dataParserGetDataSuccess(["success": success], .configAlarm3ExitByAlarmReportInterval)
        case "0628":
            // 配置事件类型3退出逻辑
            return dataParserGetDataSuccess(["success": success], .configAlarm3ReportingDataLogic)
        default:
            return [:]
        }
    }

    // MARK: - 公共解析片段

    /// 电池信息（对应 OC `0101` / `0102` / `0103` 的解析字段）
    private static func batteryInformation(_ content: String) -> [String: Any] {
        [
            "workTimes": decimalString(content, 0, 8),
            "advCount": decimalString(content, 8, 8),
            "redLightTime": decimalString(content, 16, 8),
            "greenLightTime": decimalString(content, 24, 8),
            "blueLightTime": decimalString(content, 32, 8),
            "buzzerNormalTime": decimalString(content, 40, 8),
            "buzzerAlarmTime": decimalString(content, 48, 8),
            "alarm1TriggerCount": decimalString(content, 56, 8),
            "alarm1PayloadCount": decimalString(content, 64, 8),
            "alarm2TriggerCount": decimalString(content, 72, 8),
            "alarm2PayloadCount": decimalString(content, 80, 8),
            "alarm3TriggerCount": decimalString(content, 88, 8),
            "alarm3PayloadCount": decimalString(content, 96, 8),
            "loraSendCount": decimalString(content, 104, 8),
            "loraPowerConsumption": decimalString(content, 112, 8),
            "batteryPower": decimalString(content, 120, 8),
        ]
    }

    /// 心跳 / 低电 / 事件 / 报警信息包上行配置（类型 + 重传次数）
    private static func payloadData(_ content: String) -> [String: Any] {
        [
            "type": decimalString(content, 0, 2),
            "retransmissionTimes": decimalString(content, 2, 2),
        ]
    }

    /// 事件类型 1/2/3 开关状态（开关 + 是否退出）
    private static func switchStatus(_ content: String) -> [String: Any] {
        [
            "isOn": hexSubstring(content, 0, 2) == "01",
            "exit": hexSubstring(content, 2, 2) == "01",
        ]
    }

    // MARK: - Private method

    /// 取十六进制字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// 整个十六进制字符串转十进制字符串（对应 OC `getDecimalStringWithHex:range:`）
    private static func decimalString(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                    range: NSRange(location: 0, length: content.count))
    }

    /// 指定范围的十六进制字符串转十进制字符串
    private static func decimalString(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                    range: NSRange(location: location, length: length))
    }

    /// Data 转 UTF8 字符串（对应 OC `initWithData:encoding:`）
    private static func utf8String(_ data: Data, offset: Int = 0) -> String {
        guard offset >= 0, offset <= data.count else {
            return ""
        }
        let subData = data.subdata(in: offset..<data.count)
        guard let string = String(data: subData, encoding: .utf8), !string.isEmpty else {
            return ""
        }
        return string
    }

    /// 组装最终返回结果（对应 OC `dataParserGetDataSuccess:operationID:`）
    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 _ operationID: MKADSwiftTaskOperationID) -> [String: Any] {
        if returnData.isEmpty {
            return [:]
        }
        return [
            "returnData": returnData,
            "operationID": operationID.rawValue,
        ]
    }
}
