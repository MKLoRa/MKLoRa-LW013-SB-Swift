//
//  MKADSwiftScanPageModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

public class MKADSwiftScanPageModel: NSObject {

    /// 当前 model 所在的 row
    public var index: Int = 0

    public var rssi: Int = 0

    public var peripheral: CBPeripheral?

    public var deviceName: String = ""

    /// 设备类型
    public var deviceType: String = ""

    public var macAddress: String = ""

    /// 电压，v
    public var voltage: String = ""

    /// 低电模式
    public var lowPower: Bool = false

    /// 是否需要密码连接
    public var needPassword: Bool = false

    /// 是否可连接
    public var connectable: Bool = false

    public var txPower: Int = 0

    /// cell 上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    /// 扫描到的设备字典转 model（对应 OC `mk_modelWithJSON:`）
    public class func mk_modelWithJSON(_ dictionary: [String: Any]) -> MKADSwiftScanPageModel {
        let dataModel = MKADSwiftScanPageModel()
        dataModel.rssi = dictionary.mk_integerValue(forKey: "rssi", default: 0)
        dataModel.peripheral = dictionary["peripheral"] as? CBPeripheral
        dataModel.deviceName = dictionary.mk_stringValue(forKey: "deviceName", default: "") ?? ""
        dataModel.deviceType = dictionary.mk_stringValue(forKey: "deviceType", default: "") ?? ""
        dataModel.macAddress = dictionary.mk_stringValue(forKey: "macAddress", default: "") ?? ""
        dataModel.voltage = dictionary.mk_stringValue(forKey: "voltage", default: "") ?? ""
        dataModel.lowPower = dictionary.mk_boolValue(forKey: "lowPower", default: false)
        dataModel.needPassword = dictionary.mk_boolValue(forKey: "needPassword", default: false)
        dataModel.connectable = dictionary.mk_boolValue(forKey: "connectable", default: false)
        dataModel.txPower = dictionary.mk_integerValue(forKey: "txPower", default: 0)
        return dataModel
    }
}
