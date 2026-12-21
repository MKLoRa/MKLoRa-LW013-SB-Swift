//
//  MKADSwiftMessageTypeModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

public class MKADSwiftMessageTypeModel {

    public var heartbeatType: Int = 0

    public var heartbeatMaxTimes: Int = 0

    public var lowPowerType: Int = 0

    public var lowPowerMaxTimes: Int = 0

    public var eventType: Int = 0

    public var eventMaxTimes: Int = 0

    public var alarmType: Int = 0

    public var alarmLimitMaxTimes: Int = 0

    private let readQueue = DispatchQueue(label: "MessageTypeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - Interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.readHeartbeatPayload() else {
                self.operationFailedBlock(with: "Read Heartbeat Payload Error", block: failedBlock)
                return
            }

            guard self.readLowPowerPayload() else {
                self.operationFailedBlock(with: "Read Low-Power Payload Error", block: failedBlock)
                return
            }

            guard self.readEventPayload() else {
                self.operationFailedBlock(with: "Read Event Payload Error", block: failedBlock)
                return
            }

            guard self.readAlarmPayload() else {
                self.operationFailedBlock(with: "Read Alarm Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            guard self.configHeartbeatPayload() else {
                self.operationFailedBlock(with: "Config Heartbeat Payload Error", block: failedBlock)
                return
            }

            guard self.configLowPowerPayload() else {
                self.operationFailedBlock(with: "Config Low-Power Payload Error", block: failedBlock)
                return
            }

            guard self.configEventPayload() else {
                self.operationFailedBlock(with: "Config Event Payload Error", block: failedBlock)
                return
            }

            guard self.configAlarmPayload() else {
                self.operationFailedBlock(with: "Config Alarm Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readHeartbeatPayload() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readHeartbeatPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.heartbeatType = self.integerValue(result["type"])
            self.heartbeatMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configHeartbeatPayload() -> Bool {
        var success = false
        let messageType = MKADSwiftLoRaWANMessageType(rawValue: heartbeatType) ?? .unconfirmMessage
        MKADSwiftInterface.ad_configHeartbeatPayloadWithMessageType(messageType,
                                                                   retransmissionTimes: heartbeatMaxTimes + 1,
                                                                   sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLowPowerPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.lowPowerType = self.integerValue(result["type"])
            self.lowPowerMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configLowPowerPayload() -> Bool {
        var success = false
        let messageType = MKADSwiftLoRaWANMessageType(rawValue: lowPowerType) ?? .unconfirmMessage
        MKADSwiftInterface.ad_configLowPowerPayloadWithMessageType(messageType,
                                                                   retransmissionTimes: lowPowerMaxTimes + 1,
                                                                   sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readEventPayload() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readEventPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.eventType = self.integerValue(result["type"])
            self.eventMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configEventPayload() -> Bool {
        var success = false
        let messageType = MKADSwiftLoRaWANMessageType(rawValue: eventType) ?? .unconfirmMessage
        MKADSwiftInterface.ad_configEventPayloadWithMessageType(messageType,
                                                                retransmissionTimes: eventMaxTimes + 1,
                                                                sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readAlarmPayload() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAlarmPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.alarmType = self.integerValue(result["type"])
            self.alarmLimitMaxTimes = self.integerValue(result["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configAlarmPayload() -> Bool {
        var success = false
        let messageType = MKADSwiftLoRaWANMessageType(rawValue: alarmType) ?? .unconfirmMessage
        MKADSwiftInterface.ad_configAlarmPayloadWithMessageType(messageType,
                                                                retransmissionTimes: alarmLimitMaxTimes + 1,
                                                                sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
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
            let error = NSError(domain: "MessageTypeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
