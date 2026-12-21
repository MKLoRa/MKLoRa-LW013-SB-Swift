//
//  MKADSwiftConnectModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation
import CoreBluetooth

import MKBaseSwiftModule
import MKSwiftBleModule

/// 设备连接模型（对应 OC `MKADConnectModel`）
public final class MKADSwiftConnectModel {

    public static let shared = MKADSwiftConnectModel()

    /// 设备连接的时候是否需要密码
    public private(set) var hasPassword = false

    /// 设备类型, @"00":LR1110  @"10":L76
    public private(set) var deviceType = ""

    public private(set) var macAddress = ""

    /// V1.0.7 之后支持 Alarm Type Settings 新协议
    public private(set) var isV107 = false

    private var firmware = ""

    private let connectQueue = DispatchQueue(label: "com.moko.connectQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    private init() {}

    // MARK: - Public method

    /// 连接设备
    /// - Parameters:
    ///   - peripheral: 设备
    ///   - password: 密码
    ///   - deviceType: 00:LR1110    10:L76
    ///   - macAddress: macAddress
    ///   - sucBlock: 成功回调
    ///   - failedBlock: 失败回调
    public func connectDevice(_ peripheral: CBPeripheral,
                              password: String,
                              deviceType: String,
                              macAddress: String,
                              sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        connectQueue.async {
            var result: [String: Any]
            if MKValid.isStringValid(password) && password.count == 8 {
                // 有密码登录
                result = self.connectDevice(peripheral, password: password)
                self.hasPassword = true
            } else {
                // 免密登录
                result = self.connectDevice(peripheral)
                self.hasPassword = false
            }

            guard let success = result["success"] as? Bool, success else {
                self.operationFailedMsg(result["msg"] as? String, completeBlock: failedBlock)
                return
            }
            guard self.configDate() else {
                self.operationFailedMsg("Config Date Error", completeBlock: failedBlock)
                return
            }
            guard self.readFirmware() else {
                self.operationFailedMsg("Read Firmware Error", completeBlock: failedBlock)
                return
            }
            self.deviceType = deviceType
            self.macAddress = macAddress
            var tempFirmware = self.firmware.replacingOccurrences(of: "V", with: "")
            tempFirmware = tempFirmware.replacingOccurrences(of: ".", with: "")
            self.isV107 = ((Int(tempFirmware) ?? 0) >= 107)
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Interface

    private func connectDevice(_ peripheral: CBPeripheral, password: String) -> [String: Any] {
        var connectResult: [String: Any] = [:]
        MKADSwiftCentralManager.shared.connectPeripheral(peripheral, password: password, sucBlock: { _ in
            connectResult = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult = [
                "success": false,
                "msg": MKValid.safeString((error as NSError).userInfo["errorInfo"])
            ]
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return connectResult
    }

    private func connectDevice(_ peripheral: CBPeripheral) -> [String: Any] {
        var connectResult: [String: Any] = [:]
        MKADSwiftCentralManager.shared.connectPeripheral(peripheral, sucBlock: { _ in
            connectResult = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult = [
                "success": false,
                "msg": MKValid.safeString((error as NSError).userInfo["errorInfo"])
            ]
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return connectResult
    }

    private func configDate() -> Bool {
        var success = false
        let recordTime = UInt(Date().timeIntervalSince1970)
        MKADSwiftInterface.ad_configDeviceTime(recordTime, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFirmware() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readFirmware(sucBlock: { returnData in
            success = true
            if let data = returnData as? [String: Any],
               let result = data["result"] as? [String: Any] {
                self.firmware = result["firmware"] as? String ?? ""
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedMsg(_ msg: String?, completeBlock: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            MKADSwiftCentralManager.shared.disconnect()
            let error = NSError(domain: "connectDevice",
                                code: -999,
                                userInfo: ["errorInfo": MKValid.safeString(msg)])
            completeBlock(error)
        }
    }
}
