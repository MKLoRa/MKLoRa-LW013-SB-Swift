//
//  MKADSwiftAlarmTypeSettingsModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule

// MARK: - 页面协议

public protocol MKADSwiftAlarmTypeSettingsPageProtocol: AnyObject {

    /// Alarm Fuction Switch Status
    var isOn: Bool { get set }

    /// 0:No    1:Normal    2:Alarm
    var triggerType: Int { get set }

    /// Alarm Data Report Interval
    var interval: String { get set }

    /// Exit Alarm By Button Status
    var exit: Bool { get set }

    /// Exit alarm type needs the time of long press
    var time: String { get set }

    /// 读取设备数据
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 保存数据到设备
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

// MARK: - Model

public class MKADSwiftAlarmTypeSettingsModel: NSObject, MKADSwiftAlarmTypeSettingsPageProtocol {

    public var isOn: Bool = false

    public var triggerType: Int = 0

    public var interval: String = ""

    public var exit: Bool = false

    public var time: String = ""

    private let alarmType: MKADSwiftAlarmType

    private let readQueue = DispatchQueue(label: "AlarmTypeSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init(alarmType: MKADSwiftAlarmType) {
        self.alarmType = alarmType
        super.init()
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFunctionSwitch() {
                self.operationFailedBlock(with: "Read Fuction Switch Error", block: failedBlock)
                return
            }
            if !self.readBuzzerTriggerType() {
                self.operationFailedBlock(with: "Read Buzzer Trigger Type Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readLongPressTime() {
                self.operationFailedBlock(with: "Read Long Press Time Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configFunctionSwitch() {
                self.operationFailedBlock(with: "Config Fuction Switch Error", block: failedBlock)
                return
            }
            if !self.configBuzzerTriggerType() {
                self.operationFailedBlock(with: "Config Buzzer Trigger Type Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configLongPressTime() {
                self.operationFailedBlock(with: "Config Long Press Time Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFunctionSwitch() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmFunctionSwitch(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = result?["isOn"] as? Bool ?? false
            self.exit = result?["exit"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFunctionSwitch() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmFunctionSwitch(isOn, exitByButton: exit, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBuzzerTriggerType() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readBuzzerTypeAlarmTrigger(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.triggerType = Int(MKValid.safeString(result?["type"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBuzzerTriggerType() -> Bool {
        var success = false
        let buzzerType = MKADSwiftAlarmBuzzerType(rawValue: triggerType) ?? .no
        MKADSwiftInterface.ad_configBuzzerTypeAlarmTrigger(buzzerType, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmReportInterval(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmReportInterval(Int(interval) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLongPressTime() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmExitLongPressTime(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.time = MKValid.safeString(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLongPressTime() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmExitLongPressTime(Int(time) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "AlarmTypeSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let timeValue = Int(time) ?? 0
        if !MKValid.isStringValid(time) || timeValue < 5 || timeValue > 15 {
            return false
        }
        let intervalValue = Int(interval) ?? 0
        if !MKValid.isStringValid(interval) || intervalValue < 1 || intervalValue > 1440 {
            return false
        }

        return true
    }
}
