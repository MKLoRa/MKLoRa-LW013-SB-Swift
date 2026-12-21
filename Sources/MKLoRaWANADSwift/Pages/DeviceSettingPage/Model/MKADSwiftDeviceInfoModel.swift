//
//  MKADSwiftDeviceInfoModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKADSwiftDeviceInfoModel: NSObject, MKLoRaSwiftDeviceInfoPageProtocol {

    /// 当前展示设备信息的控制器（weak 持有），用于跳转子页面
    public weak var deviceInfoController: UIViewController?

    /// 软件版本
    public var software: String = ""

    /// 固件版本
    public var firmware: String = ""

    /// 硬件版本
    public var hardware: String = ""

    /// 电池电压，单位mV
    public var voltage: String = ""

    /// mac地址
    public var macAddress: String = ""

    /// 产品型号
    public var productMode: String = ""

    /// 厂商信息
    public var manu: String = ""

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftDeviceInfoPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMacAddress() {
                self.operationFailedBlock(with: "Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlock(with: "Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlock(with: "Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlock(with: "Read hardware error", block: failedBlock)
                return
            }
            if !self.readVoltage() {
                self.operationFailedBlock(with: "Read Voltage error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlock(with: "Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlock(with: "Read manu error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func deviceInfoPageShouldHandleFirmwareTap() -> Bool {
        let vc = MKLoRaSwiftUpdateController()
        vc.pageProtocol = MKADSwiftUpdateModel()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
        return true
    }

    public func deviceInfoPageDidSelectBatteryConsumption() {
        let vc = MKADSwiftBatteryConsumptionController()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageDidSelectDebugger(withMacAddress macAddress: String) {
        let vc = MKLoRaSwiftDebuggerController()
        let debuggerModel = MKADSwiftDebuggerModel()
        debuggerModel.macAddress = macAddress
        vc.pageProtocol = debuggerModel
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageDidTripleTap() {
        let vc = MKADSwiftSelftestController()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageShouldObserveDFUNotification() -> Bool {
        true
    }

    public func deviceInfoPageStartDfuNotificationName() -> String? {
        "mk_ad_startDfuProcessNotification"
    }

    // MARK: - Interface

    private func readMacAddress() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readMacAddress(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = result?["macAddress"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceModel() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readDeviceModel(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.productMode = result?["modeID"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSoftware() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readSoftware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.software = result?["software"] as? String ?? ""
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
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.firmware = result?["firmware"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardware() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readHardware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.hardware = result?["hardware"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVoltage() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readBatteryVoltage(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.voltage = result?["voltage"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readManu() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readManufacturer(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.manu = result?["manufacturer"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "deviceInformation",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
