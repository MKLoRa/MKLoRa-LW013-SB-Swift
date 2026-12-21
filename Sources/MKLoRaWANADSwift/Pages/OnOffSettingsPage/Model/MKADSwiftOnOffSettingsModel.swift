//
//  MKADSwiftOnOffSettingsModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule

// MARK: - 页面协议

public protocol MKADSwiftOnOffSettingsPageProtocol: AnyObject {

    /// 0:Continuous approach  1:Multiple approaches
    var onOffMethod: Int { get set }

    /// Shut-Down Payload
    var shutDownPayload: Bool { get set }

    /// OFF by Magnetic
    var offByButton: Bool { get set }

    /// 读取设备数据
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

// MARK: - Model

public class MKADSwiftOnOffSettingsModel: NSObject, MKADSwiftOnOffSettingsPageProtocol {

    public var onOffMethod: Int = 0

    public var shutDownPayload: Bool = false

    public var offByButton: Bool = false

    private let readQueue = DispatchQueue(label: "OnOffSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readOnOffMethod() {
                self.operationFailedBlock(with: "Read ON/Off Method Error", block: failedBlock)
                return
            }

            if !self.readShutDownPayload() {
                self.operationFailedBlock(with: "Read Shut-Down Payload Error", block: failedBlock)
                return
            }

            if !self.readOffByButton() {
                self.operationFailedBlock(with: "Read Off By Button Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readOnOffMethod() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readMagnetTurnOnMethod(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.onOffMethod = Int(MKValid.safeString(result?["method"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readShutDownPayload() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readShutdownPayloadStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.shutDownPayload = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOffByButton() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readHallPowerOffStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.offByButton = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "OnOffSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
