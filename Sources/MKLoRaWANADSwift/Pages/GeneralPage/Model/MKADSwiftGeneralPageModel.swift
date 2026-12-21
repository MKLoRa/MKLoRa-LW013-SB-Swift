//
//  MKADSwiftGeneralPageModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

public class MKADSwiftGeneralPageModel: NSObject {

    /// Heartbeat Interval
    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "GeneralSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readInterval() {
                self.operationFailedBlock(with: "Read Interval Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configInterval() {
                self.operationFailedBlock(with: "Config Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readHeartbeatInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configHeartbeatInterval(Int(interval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "GeneralSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(interval), let value = Int(interval) else {
            return false
        }
        return value >= 1 && value <= 14400
    }
}
