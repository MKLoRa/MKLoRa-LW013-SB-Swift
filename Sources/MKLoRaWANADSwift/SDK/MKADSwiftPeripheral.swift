//
//  MKADSwiftPeripheral.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// AD 外设封装，实现 `MKSwiftBlePeripheralProtocol`
public final class MKADSwiftPeripheral: NSObject, MKSwiftBlePeripheralProtocol, @unchecked Sendable {

    private let _peripheral: CBPeripheral

    public var peripheral: CBPeripheral { _peripheral }

    public init(peripheral: CBPeripheral) {
        self._peripheral = peripheral
        super.init()
    }

    public func discoverServices() {
        let services = [CBUUID(string: "180A"),   // 厂商信息
                        CBUUID(string: "AA00")]   // 自定义
        _peripheral.discoverServices(services)
    }

    public func discoverCharacteristics() {
        guard let services = _peripheral.services else { return }
        for service in services {
            if service.uuid == CBUUID(string: "180A") {
                let characteristics = [CBUUID(string: "2A24"), CBUUID(string: "2A25"),
                                       CBUUID(string: "2A26"), CBUUID(string: "2A27"),
                                       CBUUID(string: "2A28"), CBUUID(string: "2A29")]
                _peripheral.discoverCharacteristics(characteristics, for: service)
            } else if service.uuid == CBUUID(string: "AA00") {
                let characteristics = [CBUUID(string: "AA00"), CBUUID(string: "AA01"),
                                       CBUUID(string: "AA02"), CBUUID(string: "AA04")]
                _peripheral.discoverCharacteristics(characteristics, for: service)
            }
        }
    }

    public func updateCharacter(with service: CBService) {
        _peripheral.mk_ad_updateCharacter(with: service)
    }

    public func updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        _peripheral.mk_ad_updateCurrentNotifySuccess(characteristic)
    }

    public var connectSuccess: Bool {
        _peripheral.mk_ad_connectSuccess()
    }

    public func setNil() {
        _peripheral.mk_ad_setNil()
    }
}
