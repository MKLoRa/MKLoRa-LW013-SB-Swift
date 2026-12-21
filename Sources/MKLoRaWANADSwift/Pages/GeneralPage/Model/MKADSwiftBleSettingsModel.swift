//
//  MKADSwiftBleSettingsModel.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKADSwiftBleSettingsModel: NSObject, MKLoRaSwiftBleSettingsPageProtocol {

    /// ADV Name
    public var advName: String = ""

    /*
     0,   //RadioTxPower:-40dBm
     1,   //-20dBm
     2,   //-16dBm
     3,   //-12dBm
     4,    //-8dBm
     5,    //-4dBm
     6,       //0dBm
     7,       //3dBm
     8,       //4dBm

     */
    public var txPower: Int = 0

    /// ADV Interval
    public var interval: String = ""

    /// Beacon Mode
    public var beaconMode: Bool = false

    /// Broadcast Timeout
    public var timeout: String = ""

    /// Login Password
    public var needPassword: Bool = false

    /// Change Password 弹窗所需的控制器（weak 持有）
    public weak var settingsController: UIViewController?

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    private var passwordAsciiStr: String = ""

    private var confirmAsciiStr: String = ""

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAdvName() {
                self.operationFailedBlock(with: "Read Device Name Error", block: failedBlock)
                return
            }
            if !self.readBroadcastTimeout() {
                self.operationFailedBlock(with: "Read Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.readNeedPassword() {
                self.operationFailedBlock(with: "Read Need Password Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlock(with: "Read Tx Power Error", block: failedBlock)
                return
            }
            if !self.readAdvInterval() {
                self.operationFailedBlock(with: "Read Adv Interval Error", block: failedBlock)
                return
            }
            if !self.readBeaconMode() {
                self.operationFailedBlock(with: "Read Beacon Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAdvName() {
                self.operationFailedBlock(with: "Config Device Name Error", block: failedBlock)
                return
            }
            if !self.configBroadcastTimeout() {
                self.operationFailedBlock(with: "Config Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.configNeedPassword() {
                self.operationFailedBlock(with: "Config Need Password Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlock(with: "Config Tx Power Error", block: failedBlock)
                return
            }
            if !self.configAdvInterval() {
                self.operationFailedBlock(with: "Config Adv Interval Error", block: failedBlock)
                return
            }
            if !self.configBeaconMode() {
                self.operationFailedBlock(with: "Config Beacon Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol optional

    public var hasLoginPassword: Bool {
        MKADSwiftConnectModel.shared.hasPassword
    }

    public func bleSettingsPageTxPowerValues() -> [String] {
        ["-40dBm", "-20dBm", "-16dBm", "-12dBm", "-8dBm", "-4dBm", "0dBm", "3dBm", "4dBm"]
    }

    public func bleSettingsPageTxPowerRowHeight() -> CGFloat {
        85
    }

    public func bleSettingsPageTxPowerNoteText() -> String? {
        "(-40,-20,-16,-12,-8,-4,0,+3,+4)"
    }

    public var bleSettingsPageAlwaysShowBroadcastTimeout: Bool {
        true
    }

    public func bleSettingsPageSaveIcon() -> UIImage? {
        MKADSwiftResource.icon(name: "ad_slotSaveIcon")
    }

    public func bleSettingsPageDidSelectChangePassword() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            Task { @MainActor in
                self?.setPasswordToDevice()
            }
        })
        let passwordField = MKSwiftAlertViewTextField(textValue: "",
                                                      placeholder: "Enter new password",
                                                      textFieldType: .normal,
                                                      maxLength: 8,
                                                      handler: { [weak self] text in
                                                          guard let self = self else { return }
                                                          self.passwordAsciiStr = text
                                                      })

        let confirmField = MKSwiftAlertViewTextField(textValue: "",
                                                     placeholder: "Enter new password again",
                                                     textFieldType: .normal,
                                                     maxLength: 8,
                                                     handler: { [weak self] text in
                                                         guard let self = self else { return }
                                                         self.confirmAsciiStr = text
                                                     })

        let msg = "Note:The password should be 8 characters."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(title: "Change Password",
                            message: msg,
                            notificationName: Notification.Name.mk_ad_needDismissAlert.rawValue)
    }

    // MARK: - Interface

    private func readAdvName() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readDeviceName(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.advName = result?["deviceName"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvName() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBroadcastTimeout() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readBroadcastTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeout = result?["timeout"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBroadcastTimeout() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configBroadcastTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNeedPassword() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readConnectationNeedPassword(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.needPassword = result?["need"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNeedPassword() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configNeedPassword(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTxPower() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readTxPower(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.txPower = self.fetchTxPowerValue(result?["txPower"] as? String ?? "")
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTxPower() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configTxPower(MKADSwiftTxPower(rawValue: txPower) ?? .neg4dBm, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readAdvInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvInterval() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configAdvInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconMode() -> Bool {
        var success = false
        MKADSwiftInterface.ad_readBeaconStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.beaconMode = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconMode() -> Bool {
        var success = false
        MKADSwiftInterface.ad_configBeaconStatus(beaconMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    @MainActor
    private func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmpassword = confirmAsciiStr
        guard let settingView = settingsController?.view else { return }
        if !MKValid.isStringValid(password)
            || !MKValid.isStringValid(confirmpassword)
            || password.count != 8
            || confirmpassword.count != 8 {
            settingView.showCentralToast("The password should be 8 characters.Please try again.")
            return
        }
        if password != confirmpassword {
            settingView.showCentralToast("Password do not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: settingView, isPenetration: false)
        MKADSwiftInterface.ad_configPassword(password, sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if advName.count > 16 {
            return false
        }
        guard MKValid.isStringValid(timeout),
              let timeoutValue = Int(timeout),
              timeoutValue >= 1,
              timeoutValue <= 60 else {
            return false
        }
        guard MKValid.isStringValid(interval),
              let intervalValue = Int(interval),
              intervalValue >= 1,
              intervalValue <= 100 else {
            return false
        }
        return true
    }

    private func fetchTxPowerValue(_ txPower: String) -> Int {
        switch txPower {
        case "-40dBm": return 0
        case "-20dBm": return 1
        case "-16dBm": return 2
        case "-12dBm": return 3
        case "-8dBm": return 4
        case "-4dBm": return 5
        case "0dBm": return 6
        case "3dBm": return 7
        case "4dBm": return 8
        default: return 5
        }
    }
}
