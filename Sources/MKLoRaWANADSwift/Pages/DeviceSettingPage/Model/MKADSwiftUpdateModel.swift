//
//  MKADSwiftUpdateModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation
import CoreBluetooth

import MKLoRaSwiftCommonModule

public class MKADSwiftUpdateModel: NSObject, MKLoRaSwiftUpdatePageProtocol {

    // MARK: - MKLoRaSwiftUpdatePageProtocol

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKADSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        "mk_ad_startDfuProcessNotification"
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKADSwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKADSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_ad_centralDeallocNotification, object: nil)
    }
}
