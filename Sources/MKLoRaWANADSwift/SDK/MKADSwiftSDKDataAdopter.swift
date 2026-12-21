//
//  MKADSwiftSDKDataAdopter.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// 数据转换工具（对应 OC `MKADSDKDataAdopter`）
public enum MKADSwiftSDKDataAdopter {

    /// LoRaWAN 频段对应的指令值
    public static func lorawanRegionString(_ region: MKADSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923:
            return "00"
        case .au915:
            return "01"
        case .eu868:
            return "05"
        case .kr920:
            return "06"
        case .in865:
            return "07"
        case .us915:
            return "08"
        case .ru864:
            return "09"
        case .as923_1:
            return "0a"
        case .as923_2:
            return "0b"
        case .as923_3:
            return "0c"
        case .as923_4:
            return "0d"
        }
    }

    /// 蓝牙发射功率对应的指令值
    public static func fetchTxPower(_ txPower: MKADSwiftTxPower) -> String {
        switch txPower {
        case .four4dBm:
            return "04"
        case .three3dBm:
            return "03"
        case .zero0dBm:
            return "00"
        case .neg4dBm:
            return "fc"
        case .neg8dBm:
            return "f8"
        case .neg12dBm:
            return "f4"
        case .neg16dBm:
            return "f0"
        case .neg20dBm:
            return "ec"
        case .neg40dBm:
            return "d8"
        }
    }

    /// 蓝牙发射功率指令值对应的文案
    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "04":
            return "4dBm"
        case "03":
            return "3dBm"
        case "00":
            return "0dBm"
        case "fc":
            return "-4dBm"
        case "f8":
            return "-8dBm"
        case "f4":
            return "-12dBm"
        case "f0":
            return "-16dBm"
        case "ec":
            return "-20dBm"
        case "d8":
            return "-40dBm"
        default:
            return "0dBm"
        }
    }

    /// 解析指示灯开关状态
    public static func fetchIndicatorSettings(_ content: String) -> [String: Any] {
        let hex = content as NSString
        func flag(_ location: Int) -> Bool {
            guard hex.length >= location + 2 else { return false }
            return hex.substring(with: NSRange(location: location, length: 2)) == "01"
        }
        return [
            "lowPower": flag(0),
            "broadcast": flag(2),
            "networkCheck": flag(4),
            "alarm1Trigger": flag(6),
            "alarm1Exit": flag(8),
            "alarm2Trigger": flag(10),
            "alarm2Exit": flag(12),
            "alarm3Trigger": flag(14),
            "alarm3Exit": flag(16),
        ]
    }
}
