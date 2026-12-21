//
//  MKADSwiftOnOffSettingsController.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKADSwiftOnOffSettingsController: MKSwiftBaseViewController {

    public var pageProtocol: MKADSwiftOnOffSettingsPageProtocol = MKADSwiftOnOffSettingsModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configOnOffMethod(_ method: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        let onOffMethod = MKADSwiftMagnetTurnOnMethod(rawValue: method) ?? .multipleApproaches
        MKADSwiftInterface.ad_configMagnetTurnOnMethod(onOffMethod, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section0List[0]
            cellModel.dataListIndex = method
            self.pageProtocol.onOffMethod = method
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
        })
    }

    private func configShutDownPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKADSwiftInterface.ad_configShutdownPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section1List[0]
            cellModel.isOn = isOn
            self.pageProtocol.shutDownPayload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 0, section: 1)], with: .none)
        })
    }

    private func configOffByButton(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKADSwiftInterface.ad_configHallPowerOffStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section1List[1]
            cellModel.isOn = isOn
            self.pageProtocol.offByButton = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 1, section: 1)], with: .none)
        })
    }

    // MARK: - 开关机

    private func powerOff() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.tableView.reloadRows(at: [IndexPath(row: 2, section: 1)], with: .none)
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.commandPowerOff()
        })

        let msg = "Are you sure to turn off the device? Please make sure the device has a button to turn on!"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!", message: msg, notificationName: "mk_bv_needDismissAlert")
    }

    private func commandPowerOff() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKADSwiftInterface.ad_powerOff(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 2, section: 1)], with: .none)
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "ON/Off Method"
        cellModel.dataList = ["Continuous approach", "Multiple approaches"]
        cellModel.dataListIndex = pageProtocol.onOffMethod
        cellModel.buttonLabelFont = MKFont.font(12)
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Shut-Down Payload"
        cellModel1.isOn = pageProtocol.shutDownPayload
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "OFF by Magnetic"
        cellModel2.isOn = pageProtocol.offByButton
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Power Off"
        section1List.append(cellModel3)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "ON/OFF Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKADSwiftOnOffSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 44
        }
        if indexPath.section == 1 {
            let cellModel = section1List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 0
    }
}

// MARK: - UITableViewDataSource
extension MKADSwiftOnOffSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }

        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKADSwiftOnOffSettingsController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前 cell 所在的 index
    ///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //ON/Off Method
            configOnOffMethod(dataListIndex)
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKADSwiftOnOffSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Shut-Down Payload
            configShutDownPayload(isOn)
            return
        }
        if index == 1 {
            //OFF by Button
            configOffByButton(isOn)
            return
        }
        if index == 2 {
            //Power Off
            powerOff()
            return
        }
    }
}
