//
//  MKADSwiftTabBarController.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

// MARK: - Delegate

/// 对应 OC `MKADTabBarControllerDelegate`
public protocol MKADSwiftTabBarControllerDelegate: UITabBarControllerDelegate {

    /// 返回到扫描页面，肯定需要开启扫描，当 dfu 升级之后返回扫描页面，则需要重新设置扫描代理
    /// - Parameter need: true:DFU 升级情况下返回，需要设置扫描代理；false: 不需要重设代理
    func mk_ad_needResetScanDelegate(_ need: Bool)
}

// MARK: - TabBarController

/// TabBar 页面（对应 OC `MKADTabBarController`）。
///
/// OC 用 `@dynamic delegate` 把 `delegate` 重声明为 `MKADTabBarControllerDelegate`，
/// Swift 不允许用不同的协议类型覆盖 `UITabBarController.delegate`，
/// 因此业务代理命名为 `adDelegate`，用法为 `tabBarController.adDelegate = self`。
public class MKADSwiftTabBarController: UITabBarController {

    /// 业务代理（替代 OC 中被重声明的 `delegate`）
    public weak var adDelegate: MKADSwiftTabBarControllerDelegate?

    /// 当触发
    /// 01:表示连接成功后，1分钟内没有通过密码验证（未输入密码，或者连续输入密码错误）认为超时，返回结果， 然后断开连接
    /// 02:修改密码成功后，返回结果，断开连接
    /// 03:连续三分钟设备没有数据通信断开，返回结果，断开连接
    /// 04:重启设备，就不需要显示断开连接的弹窗了，只需要显示对应的弹窗
    /// 05:设备恢复出厂设置
    private var disconnectType = false

    /// 产品要求，进入debugger模式之后，设备断开连接也要停留在当前页面，只有退出debugger模式才进行正常模式通信
    private var isDebugger = false

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        let contained = navigationController?.viewControllers.contains(self) ?? false
        if !contained {
            MKADSwiftCentralManager.shared.disconnect()
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubPages()
        addNotifications()
    }

    // MARK: - Notification

    private func addNotifications() {
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(gotoScanPage),
                                              name: .mk_ad_popToRootViewControllerNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(dfuUpdateComplete),
                                              name: .mk_ad_centralDeallocNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(centralManagerStateChanged),
                                              name: .mk_ad_centralManagerStateChangedNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(disconnectTypeNotification(_:)),
                                              name: .mk_ad_deviceDisconnectTypeNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(deviceConnectStateChanged),
                                              name: .mk_ad_peripheralConnectStateChangedNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(deviceEnterDebuggerMode),
                                              name: .mk_ad_startDebuggerMode,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(deviceStopDebuggerMode),
                                              name: .mk_ad_stopDebuggerMode,
                                              object: nil)
    }

    // MARK: - notes

    @objc private func gotoScanPage() {
        dismiss(animated: true) { [weak self] in
            self?.adDelegate?.mk_ad_needResetScanDelegate(false)
        }
    }

    @objc private func dfuUpdateComplete() {
        dismiss(animated: true) { [weak self] in
            self?.adDelegate?.mk_ad_needResetScanDelegate(true)
        }
    }

    @objc private func disconnectTypeNotification(_ note: Notification) {
        let type = note.userInfo?["type"] as? String ?? ""
        /// 02:连续三分钟设备没有数据通信断开，返回结果，断开连接
        /// 03:修改密码成功后，返回结果，断开连接
        /// 04:重启设备，就不需要显示断开连接的弹窗了，只需要显示对应的弹窗
        /// 05:设备恢复出厂设置
        disconnectType = true
        if type == "02" {
            showAlertWithMsg("Password changed successfully! Please reconnect the device.", title: "Change Password")
            return
        }
        if type == "03" {
            showAlertWithMsg("No data communication for 3 minutes, the device is disconnected.", title: "")
            return
        }
        if type == "04" {
            showAlertWithMsg("Reboot successfully!Please reconnect the device.", title: "Dismiss")
            return
        }
        if type == "05" {
            showAlertWithMsg("Factory reset successfully!Please reconnect the device.", title: "Factory Reset")
            return
        }
        // 异常断开
        let msg = "Device disconnected for unknown reason.(\(type))"
        showAlertWithMsg(msg, title: "Dismiss")
    }

    @objc private func centralManagerStateChanged() {
        if disconnectType {
            return
        }
        if MKADSwiftCentralManager.shared.centralStatus() != .enable {
            showAlertWithMsg("The current system of bluetooth is not available!", title: "Dismiss")
        }
    }

    @objc private func deviceConnectStateChanged() {
        if disconnectType {
            return
        }
        showAlertWithMsg("The device is disconnected.", title: "Dismiss")
    }

    @objc private func deviceEnterDebuggerMode() {
        isDebugger = true
    }

    @objc private func deviceStopDebuggerMode() {
        isDebugger = false
    }

    // MARK: - private method

    private func showAlertWithMsg(_ msg: String, title: String) {
        // 让setting页面推出的alert消失
        NotificationCenter.default.post(name: .mk_ad_needDismissAlert, object: nil)
        // 让所有MKPickView消失
        NotificationCenter.default.post(name: Notification.Name("mk_swift_dismissPickView"), object: nil)

        let confirmAction = MKSwiftAlertViewAction(title: "OK") { [weak self] in
            guard let self = self else { return }
            if !self.isDebugger {
                self.gotoScanPage()
            }
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(confirmAction)
        alertView.showAlert(title: title,
                            message: msg,
                            notificationName: "mk_ad_needDismissAlert")
    }

    private func loadSubPages() {
        // LORA 页面
        let loraPage = MKLoRaSwiftController()
        loraPage.pageProtocol = MKADSwiftLoRaPageModel()
        loraPage.tabBarItem.title = "LORA"
        loraPage.tabBarItem.image = MKADSwiftResource.icon(name: "ad_lora_tabBarUnselected")
        loraPage.tabBarItem.selectedImage = MKADSwiftResource.icon(name: "ad_lora_tabBarSelected")
        let advNav = MKSwiftBaseNavigationController(rootViewController: loraPage)

        // GENERAL 页面
        let settingPage = MKADSwiftGeneralController()
        settingPage.tabBarItem.title = "GENERAL"
        settingPage.tabBarItem.image = MKADSwiftResource.icon(name: "ad_setting_tabBarUnselected")
        settingPage.tabBarItem.selectedImage = MKADSwiftResource.icon(name: "ad_setting_tabBarSelected")
        let settingNav = MKSwiftBaseNavigationController(rootViewController: settingPage)

        // DEVICE 页面
        let deviceInfo = MKADSwiftDeviceSettingController()
        deviceInfo.tabBarItem.title = "DEVICE"
        deviceInfo.tabBarItem.image = MKADSwiftResource.icon(name: "ad_device_tabBarUnselected")
        deviceInfo.tabBarItem.selectedImage = MKADSwiftResource.icon(name: "ad_device_tabBarSelected")
        let deviceInfoPage = MKSwiftBaseNavigationController(rootViewController: deviceInfo)

        viewControllers = [advNav, settingNav, deviceInfoPage]
    }
}
