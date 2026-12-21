//
//  MKADSwiftModuleNotification.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// AD 模块内部使用的通知名（SDK 层的通知名见 `MKADSwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_ad_popToRootViewControllerNotification =
        Notification.Name("mk_ad_popToRootViewControllerNotification")

    /// DFU 升级完成后中央管理器被销毁
    static let mk_ad_centralDeallocNotification =
        Notification.Name("mk_ad_centralDeallocNotification")

    /// 进入 Debugger 模式
    static let mk_ad_startDebuggerMode = Notification.Name("mk_ad_startDebuggerMode")

    /// 退出 Debugger 模式
    static let mk_ad_stopDebuggerMode = Notification.Name("mk_ad_stopDebuggerMode")

    /// 需要关闭当前弹窗
    static let mk_ad_needDismissAlert = Notification.Name("mk_ad_needDismissAlert")

    /// DFU 升级开始
    static let mk_ad_startDfuProcessNotification =
        Notification.Name("mk_ad_startDfuProcessNotification")
}
