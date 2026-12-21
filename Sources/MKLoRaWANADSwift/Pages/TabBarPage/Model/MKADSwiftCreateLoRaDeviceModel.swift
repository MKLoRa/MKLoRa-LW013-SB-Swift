//
//  MKADSwiftCreateLoRaDeviceModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

/// 云端创建设备参数模型（对应 OC `MKADCreateLoRaDeviceModel`）
public class MKADSwiftCreateLoRaDeviceModel {

    public var macAddress = ""

    /// 是否是正式环境
    public var isHome = false

    /// 网关ID，空或者八个字节
    public var gwId = ""

    /// 0:AS923
    /// 1:EU868
    /// 2:US915-0
    /// 3:US915-1
    /// 4:AU915-0
    /// 5:AU915-1
    public var region = 0

    /// 登录用户名
    public var username = ""

    public init() {}

    public func params() -> [String: Any] {
        let valid = valid()
        if MKValid.isStringValid(valid) {
            return ["error": valid]
        }
        let devEui = String(macAddress.prefix(6)) + "ffff" + String(macAddress.dropFirst(6))
        let model = "117"
        let applicationIdFull = "LW013_SB"
        let profilesType = "013_SB"
        let devName = applicationIdFull + "_" + String(devEui.suffix(4)).uppercased()
        let gwId = MKValid.safeString(self.gwId.lowercased())
        var gwName = ""
        if MKValid.isStringValid(self.gwId) {
            gwName = username + "_" + String(gwId.suffix(4)).uppercased()
        }
        let joinEui = "70b3d57ed0026b87"
        let nwkKey = "2b7e151628aed2a6abf7" + macAddress
        var regionString = "AS923"
        if region == 1 {
            regionString = "EU868"
        } else if region == 2 {
            regionString = "US915_0"
        } else if region == 3 {
            regionString = "US915_1"
        } else if region == 4 {
            regionString = "AU915_0"
        } else if region == 5 {
            regionString = "AU915_1"
        }
        let devProfilesSearch = regionString + "_" + profilesType

        return [
            "devEui": devEui,
            "model": model,
            "applicationIdFull": applicationIdFull,
            "devName": devName,
            "devDesc": username,
            "gwId": gwId,
            "gwName": gwName,
            "gwSearch": gwName,
            "gwDesc": gwName,
            "joinEui": joinEui,
            "nwkKey": nwkKey,
            "devProfilesSearch": devProfilesSearch
        ]
    }

    // MARK: - private method

    private func valid() -> String {
        macAddress = macAddress.replacingOccurrences(of: ":", with: "")
        if !isHexadecimal(macAddress) || macAddress.count != 12 {
            return "Mac error"
        }
        macAddress = macAddress.lowercased()
        if MKValid.isStringValid(gwId) && !isHexadecimal(gwId) && gwId.count != 16 {
            return "gwId error"
        }
        if region < 0 || region > 5 {
            return "Region error"
        }
        if !MKValid.isStringValid(username) {
            return "Username cannot be empty"
        }
        return ""
    }

    /// 替代 OC `NSString+MKAdd` 的 `regularExpressions:isHexadecimal`
    private func isHexadecimal(_ string: String) -> Bool {
        guard !string.isEmpty else { return false }
        let regex = "^[a-fA-F0-9]+$"
        guard let expression = try? NSRegularExpression(pattern: regex) else { return false }
        let range = NSRange(location: 0, length: string.utf16.count)
        return expression.firstMatch(in: string, options: [], range: range) != nil
    }
}
