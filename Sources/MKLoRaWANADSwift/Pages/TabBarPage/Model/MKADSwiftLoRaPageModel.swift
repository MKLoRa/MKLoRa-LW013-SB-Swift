//
//  MKADSwiftLoRaPageModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRa 页面数据模型（对应 OC `MKADLoRaPageModel`）
public class MKADSwiftLoRaPageModel: MKLoRaSwiftPageProtocol {

    public var modem = ""

    public var region = ""

    public var classType = ""

    /// 网络连接状态
    public var networkStatus = ""

    private let readQueue = DispatchQueue(label: "LoRaQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlockWithMsg("Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readClassType() {
                self.operationFailedBlockWithMsg("Read Class Type Error", block: failedBlock)
                return
            }
            if !self.readNetworkStatus() {
                self.operationFailedBlockWithMsg("Read Network Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func loraPagePushToLoRaSetting(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            // 与 OC 版一致：使用普通 LoRa 设置页（OC 为 MKLoRaSettingController），
            // 全功能设置页会多出 LoRaWAN Server Platform 等 OC 原页面没有的分组
            let vc = MKLoRaSwiftSettingController()
            vc.pageProtocol = MKADSwiftLoRaSettingModel()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPagePushToLoRaApplication(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftApplicationController()
            vc.pageProtocol = MKADSwiftLoRaAppSettingModel()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPageHandleLeftButtonTap(from controller: UIViewController) -> Bool {
        NotificationCenter.default.post(name: .mk_ad_popToRootViewControllerNotification, object: nil)
        return true
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.modem = (Int(MKValid.safeString(result?["modem"])) ?? 0) == 1 ? "ABP" : "OTAA"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLorawanRegion(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let regionDic = self.regionDic()
            self.region = regionDic[MKValid.safeString(result?["region"])] ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readClassType() -> Bool {
        classType = "ClassA"
        return true
    }

    private func readNetworkStatus() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readLorawanNetworkStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let type = Int(MKValid.safeString(result?["status"])) ?? 0
            if type == 0 {
                self.networkStatus = "Connecting"
            } else {
                self.networkStatus = "Connected"
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func regionDic() -> [String: String] {
        [
            "0": "AS923",
            "1": "AU915",
            "2": "CN470",
            "3": "CN779",
            "4": "EU433",
            "5": "EU868",
            "6": "KR920",
            "7": "IN865",
            "8": "US915",
            "9": "RU864",
            "10": "AS923-1",
            "11": "AS923-2",
            "12": "AS923-3",
            "13": "AS923-4"
        ]
    }
}
