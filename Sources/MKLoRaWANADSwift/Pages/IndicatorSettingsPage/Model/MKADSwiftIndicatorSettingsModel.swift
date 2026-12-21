//
//  MKADSwiftIndicatorSettingsModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule

// MARK: - 页面协议

public protocol MKADSwiftIndicatorSettingsPageProtocol: AnyObject {

    /// Low-power
    var lowPower: Bool { get set }

    /// Network Check
    var networkCheck: Bool { get set }

    /// Bluetooth Broadcast
    var broadcast: Bool { get set }

    /// Alarm Type1 Triggered
    var alarm1Trigger: Bool { get set }

    /// Alarm Type1 Exit
    var alarm1Exit: Bool { get set }

    /// Alarm Type2 Triggered
    var alarm2Trigger: Bool { get set }

    /// Alarm Type2 Exit
    var alarm2Exit: Bool { get set }

    /// Alarm Type3 Triggered
    var alarm3Trigger: Bool { get set }

    /// Alarm Type3 Exit
    var alarm3Exit: Bool { get set }

    /// 读取设备数据
    func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)

    /// 保存数据到设备
    func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void)
}

// MARK: - Model

public class MKADSwiftIndicatorSettingsModel: NSObject, MKADSwiftIndicatorSettingsPageProtocol, MKADSwiftIndicatorSettingsProtocol {

    public var lowPower: Bool = false

    public var networkCheck: Bool = false

    public var broadcast: Bool = false

    public var alarm1Trigger: Bool = false

    public var alarm1Exit: Bool = false

    public var alarm2Trigger: Bool = false

    public var alarm2Exit: Bool = false

    public var alarm3Trigger: Bool = false

    public var alarm3Exit: Bool = false

    private let readQueue = DispatchQueue(label: "indicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let settings = result?["indicatorSettings"] as? [String: Any] ?? [:]
            self.lowPower = settings["lowPower"] as? Bool ?? false
            self.networkCheck = settings["networkCheck"] as? Bool ?? false
            self.broadcast = settings["broadcast"] as? Bool ?? false
            self.alarm1Trigger = settings["alarm1Trigger"] as? Bool ?? false
            self.alarm1Exit = settings["alarm1Exit"] as? Bool ?? false
            self.alarm2Trigger = settings["alarm2Trigger"] as? Bool ?? false
            self.alarm2Exit = settings["alarm2Exit"] as? Bool ?? false
            self.alarm3Trigger = settings["alarm3Trigger"] as? Bool ?? false
            self.alarm3Exit = settings["alarm3Exit"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configIndicatorSettings(self, sucBlock: {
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
            let error = NSError(domain: "indicatorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
