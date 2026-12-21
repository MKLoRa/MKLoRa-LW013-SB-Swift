//
//  MKADSwiftAlarmTypeSettingsV107Model.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule

// MARK: - 页面协议

public protocol MKADSwiftAlarmTypeSettingsV107PageProtocol: AnyObject {

    /// Alarm Fuction Switch Status
    var isOn: Bool { get set }

    /// 0:No    1:Normal    2:Alarm
    var triggerType: Int { get set }

    /// Exit Alarm By Button Status
    var exitAlarmByButton: Bool { get set }

    /// Exit alarm type needs the time of long press
    var longPress: String { get set }

    /// 0:Continuous alarm 1:Exit by report count 2:Exit by alarm duration
    var logic: Int { get set }

    /// Continuous Alarm Settings.Report Interval
    var continuousInterval: String { get set }

    /// Exit By Report Count Settings.Max. Report Count
    var exitByReportCount: String { get set }

    /// Exit By Report Count Settings.Report Interval
    var exitByReportInterval: String { get set }

    /// EXit By Alarm Duration Settings.Max. Alarm Duration
    var exitByAlarmDuration: String { get set }

    /// EXit By Alarm Duration Settings.Report Interval
    var exitByAlarmReportInterval: String { get set }

    /// 读取设备数据
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 保存数据到设备
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

// MARK: - Model

public class MKADSwiftAlarmTypeSettingsV107Model: NSObject, MKADSwiftAlarmTypeSettingsV107PageProtocol {

    public var isOn: Bool = false

    public var triggerType: Int = 0

    public var exitAlarmByButton: Bool = false

    public var longPress: String = ""

    public var logic: Int = 0

    public var continuousInterval: String = ""

    public var exitByReportCount: String = ""

    public var exitByReportInterval: String = ""

    public var exitByAlarmDuration: String = ""

    public var exitByAlarmReportInterval: String = ""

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
            if !self.readLongPressTime() {
                self.operationFailedBlock(with: "Read Long Press Time Error", block: failedBlock)
                return
            }
            if !self.readReportDataLogic() {
                self.operationFailedBlock(with: "Read Report Data Logic Error", block: failedBlock)
                return
            }
            if !self.readContinuousReportInterval() {
                self.operationFailedBlock(with: "Read Continuous Report Interval Error", block: failedBlock)
                return
            }
            if !self.readEXitByReportMaxCount() {
                self.operationFailedBlock(with: "Read EXit By Report Max Count Error", block: failedBlock)
                return
            }
            if !self.readExitByReportMaxInterval() {
                self.operationFailedBlock(with: "Read Exit By Report Max Interval Error", block: failedBlock)
                return
            }
            if !self.readExitByAlarmDuration() {
                self.operationFailedBlock(with: "Read Exit By Alarm Duration Error", block: failedBlock)
                return
            }
            if !self.readExitByAlarmReportInterval() {
                self.operationFailedBlock(with: "Read Exit By Alarm Report Interval Error", block: failedBlock)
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
            if !self.configLongPressTime() {
                self.operationFailedBlock(with: "Config Long Press Time Error", block: failedBlock)
                return
            }
            if !self.configReportDataLogic() {
                self.operationFailedBlock(with: "Config Report Data Logic Error", block: failedBlock)
                return
            }
            if !self.configContinuousReportInterval() {
                self.operationFailedBlock(with: "Config Continuous Report Interval Error", block: failedBlock)
                return
            }
            if !self.configEXitByReportMaxCount() {
                self.operationFailedBlock(with: "Config EXit By Report Max Count Error", block: failedBlock)
                return
            }
            if !self.configExitByReportMaxInterval() {
                self.operationFailedBlock(with: "Config EXit By Report Max Interval Error", block: failedBlock)
                return
            }
            if !self.configExitByAlarmDuration() {
                self.operationFailedBlock(with: "Config Exit By Alarm Duration Error", block: failedBlock)
                return
            }
            if !self.configExitByAlarmReportInterval() {
                self.operationFailedBlock(with: "Config Exit By Alarm Report Interval Error", block: failedBlock)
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
            self.exitAlarmByButton = result?["exit"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFunctionSwitch() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmFunctionSwitch(isOn, exitByButton: exitAlarmByButton, alarmType: alarmType, sucBlock: {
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

    private func readLongPressTime() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmExitLongPressTime(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.longPress = MKValid.safeString(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLongPressTime() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmExitLongPressTime(Int(longPress) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportDataLogic() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmReportingDataLogic(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.logic = Int(MKValid.safeString(result?["logic"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportDataLogic() -> Bool {
        var success = false
        let reportLogic = MKADSwiftAlarmReportingDataLogic(rawValue: logic) ?? .continuousAlarm
        MKADSwiftInterface.ad_configAlarmReportingDataLogic(reportLogic, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readContinuousReportInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmReportInterval(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.continuousInterval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configContinuousReportInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmReportInterval(Int(continuousInterval) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEXitByReportMaxCount() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmExitByReportMaxCount(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.exitByReportCount = MKValid.safeString(result?["count"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEXitByReportMaxCount() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmExitByReportMaxCount(Int(exitByReportCount) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitByReportMaxInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmExitByReportInterval(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.exitByReportInterval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitByReportMaxInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmExitByReportInterval(Int(exitByReportInterval) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitByAlarmDuration() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmExitByAlarmMaxDuration(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.exitByAlarmDuration = MKValid.safeString(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitByAlarmDuration() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmExitByAlarmMaxDuration(Int(exitByAlarmDuration) ?? 0, alarmType: alarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExitByAlarmReportInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmExitByAlarmReportInterval(alarmType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.exitByAlarmReportInterval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExitByAlarmReportInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAlarmExitByAlarmReportInterval(Int(exitByAlarmReportInterval) ?? 0, alarmType: alarmType, sucBlock: {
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
        let longPressValue = Int(longPress) ?? 0
        if !MKValid.isStringValid(longPress) || longPressValue < 5 || longPressValue > 15 {
            return false
        }
        let continuousIntervalValue = Int(continuousInterval) ?? 0
        if !MKValid.isStringValid(continuousInterval) || continuousIntervalValue < 1 || continuousIntervalValue > 1440 {
            return false
        }
        let exitByReportCountValue = Int(exitByReportCount) ?? 0
        if !MKValid.isStringValid(exitByReportCount) || exitByReportCountValue < 1 || exitByReportCountValue > 255 {
            return false
        }
        let exitByReportIntervalValue = Int(exitByReportInterval) ?? 0
        if !MKValid.isStringValid(exitByReportInterval) || exitByReportIntervalValue < 10 || exitByReportIntervalValue > 600 {
            return false
        }
        let exitByAlarmDurationValue = Int(exitByAlarmDuration) ?? 0
        if !MKValid.isStringValid(exitByAlarmDuration) || exitByAlarmDurationValue < 10 || exitByAlarmDurationValue > 65535 {
            return false
        }
        let exitByAlarmReportIntervalValue = Int(exitByAlarmReportInterval) ?? 0
        if !MKValid.isStringValid(exitByAlarmReportInterval) || exitByAlarmReportIntervalValue < 10 || exitByAlarmReportIntervalValue > 600 {
            return false
        }

        return true
    }
}
