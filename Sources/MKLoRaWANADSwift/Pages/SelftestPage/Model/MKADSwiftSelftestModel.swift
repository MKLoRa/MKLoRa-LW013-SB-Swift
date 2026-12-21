//
//  MKADSwiftSelftestModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

public class MKADSwiftSelftestModel {

    public var pcbaStatus: String = ""

    /// 0-2.2v  20-3.2v
    public var nonAlarmVoltageThreshold: Int = 0

    public var nonAlarmSampleInterval: String = ""

    public var nonAlarmSampleTimes: String = ""

    /// 0-2.2v  20-3.2v
    public var alarmVoltageThreshold: Int = 0

    public var alarmSampleInterval: String = ""

    public var alarmSampleTimes: String = ""

    private let readQueue = DispatchQueue(label: "selftestQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - Interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.readPCBAStatus() else {
                self.operationFailedBlock(with: "Read PCBA Status Error", block: failedBlock)
                return
            }
            guard self.readSelftestStatus() else {
                self.operationFailedBlock(with: "Read Self Test Status Error", block: failedBlock)
                return
            }
            guard self.readNonAlarmVoltageThreshold() else {
                self.operationFailedBlock(with: "Read Non-Alarm Voltage Threshold Error", block: failedBlock)
                return
            }
            guard self.readNonAlarmSampleInterval() else {
                self.operationFailedBlock(with: "Read Non-Alarm Sample Interval Error", block: failedBlock)
                return
            }
            guard self.readNonAlarmSampleTimes() else {
                self.operationFailedBlock(with: "Read Non-Alarm Sample Times Error", block: failedBlock)
                return
            }
            guard self.readAlarmVoltageThreshold() else {
                self.operationFailedBlock(with: "Read Alarm Voltage Threshold Error", block: failedBlock)
                return
            }
            guard self.readAlarmSampleInterval() else {
                self.operationFailedBlock(with: "Read Alarm Sample Interval Error", block: failedBlock)
                return
            }
            guard self.readAlarmSampleTimes() else {
                self.operationFailedBlock(with: "Read Alarm Sample Times Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.validParams() else {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            guard self.configNonAlarmVoltageThreshold() else {
                self.operationFailedBlock(with: "Config Non-Alarm Voltage Threshold Error", block: failedBlock)
                return
            }
            guard self.configNonAlarmSampleInterval() else {
                self.operationFailedBlock(with: "Config Non-Alarm Sample Interval Error", block: failedBlock)
                return
            }
            guard self.configNonAlarmSampleTimes() else {
                self.operationFailedBlock(with: "Config Non-Alarm Sample Times Error", block: failedBlock)
                return
            }
            guard self.configAlarmVoltageThreshold() else {
                self.operationFailedBlock(with: "Config Alarm Voltage Threshold Error", block: failedBlock)
                return
            }
            guard self.configAlarmSampleInterval() else {
                self.operationFailedBlock(with: "Config Alarm Sample Interval Error", block: failedBlock)
                return
            }
            guard self.configAlarmSampleTimes() else {
                self.operationFailedBlock(with: "Config Alarm Sample Times Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readPCBAStatus() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readPCBAStatus(sucBlock: { returnData in
            success = true
            self.pcbaStatus = MKValid.safeString(self.resultDic(returnData)["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readSelftestStatus() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readSelftestStatus(sucBlock: { _ in
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readNonAlarmVoltageThreshold() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLowPowerNonAlarmVoltageThreshold(sucBlock: { returnData in
            success = true
            self.nonAlarmVoltageThreshold = self.integerValue(self.resultDic(returnData)["threshold"]) - 44
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configNonAlarmVoltageThreshold() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configLowPowerNonAlarmVoltageThreshold(nonAlarmVoltageThreshold + 44, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readNonAlarmSampleInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLowPowerNonAlarmMinSampleInterval(sucBlock: { returnData in
            success = true
            self.nonAlarmSampleInterval = MKValid.safeString(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configNonAlarmSampleInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configLowPowerNonAlarmMinSampleInterval(Int(nonAlarmSampleInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readNonAlarmSampleTimes() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLowPowerNonAlarmSampleTimes(sucBlock: { returnData in
            success = true
            self.nonAlarmSampleTimes = MKValid.safeString(self.resultDic(returnData)["times"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configNonAlarmSampleTimes() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configLowPowerNonAlarmSampleTimes(Int(nonAlarmSampleTimes) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readAlarmVoltageThreshold() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLowPowerAlarmVoltageThreshold(sucBlock: { returnData in
            success = true
            self.alarmVoltageThreshold = self.integerValue(self.resultDic(returnData)["threshold"]) - 44
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configAlarmVoltageThreshold() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configLowPowerAlarmVoltageThreshold(alarmVoltageThreshold + 44, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readAlarmSampleInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLowPowerAlarmMinSampleInterval(sucBlock: { returnData in
            success = true
            self.alarmSampleInterval = MKValid.safeString(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configAlarmSampleInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configLowPowerAlarmMinSampleInterval(Int(alarmSampleInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readAlarmSampleTimes() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLowPowerAlarmSampleTimes(sucBlock: { returnData in
            success = true
            self.alarmSampleTimes = MKValid.safeString(self.resultDic(returnData)["times"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configAlarmSampleTimes() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configLowPowerAlarmSampleTimes(Int(alarmSampleTimes) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func validParams() -> Bool {
        if nonAlarmVoltageThreshold < 0 || nonAlarmVoltageThreshold > 20 {
            return false
        }
        if !MKValid.isStringValid(nonAlarmSampleInterval)
            || (Int(nonAlarmSampleInterval) ?? 0) < 1
            || (Int(nonAlarmSampleInterval) ?? 0) > 1440 {
            return false
        }
        if !MKValid.isStringValid(nonAlarmSampleTimes)
            || (Int(nonAlarmSampleTimes) ?? 0) < 1
            || (Int(nonAlarmSampleTimes) ?? 0) > 100 {
            return false
        }
        if alarmVoltageThreshold < 0 || alarmVoltageThreshold > 20 {
            return false
        }
        if !MKValid.isStringValid(alarmSampleInterval)
            || (Int(alarmSampleInterval) ?? 0) < 1
            || (Int(alarmSampleInterval) ?? 0) > 1440 {
            return false
        }
        if !MKValid.isStringValid(alarmSampleTimes)
            || (Int(alarmSampleTimes) ?? 0) < 1
            || (Int(alarmSampleTimes) ?? 0) > 100 {
            return false
        }
        return true
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func integerValue(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        return Int(MKValid.safeString(value)) ?? 0
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "selftest",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
