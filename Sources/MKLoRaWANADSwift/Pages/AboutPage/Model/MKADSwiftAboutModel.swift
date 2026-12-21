//
//  MKADSwiftAboutModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKADAboutModel`）
public class MKADSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW013-SB"
        // 模型由路由/UI 在主线程创建
        appVersionLabel = "APP Version:" + MainActor.assumeIsolated { MKApp.version }
        firmwareLabel = "FW Version:V1.0"
    }

    public var aboutIcon: UIImage? {
        MKADSwiftResource.icon(name: "ad_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKADSwiftResource.icon(name: "ad_aboutBottomIcon")
    }
}
