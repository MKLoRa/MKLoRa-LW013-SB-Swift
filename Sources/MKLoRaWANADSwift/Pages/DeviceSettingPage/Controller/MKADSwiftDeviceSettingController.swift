//
//  MKADSwiftDeviceSettingController.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKADSwiftDeviceSettingController: MKSwiftBaseViewController {

    public var dataModel = MKADSwiftDeviceSettingModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftTextButtonCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var section3List: [MKSwiftTextFieldCellModel] = []

    private var section4List: [MKSwiftNormalTextCellModel] = []

    private var section5List: [MKSwiftNormalTextCellModel] = []

    private var section6List: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var timeZoneList: [String] = {
        ["UTC-12:00", "UTC-11:30", "UTC-11:00", "UTC-10:30", "UTC-10:00", "UTC-09:30",
         "UTC-09:00", "UTC-08:30", "UTC-08:00", "UTC-07:30", "UTC-07:00", "UTC-06:30",
         "UTC-06:00", "UTC-05:30", "UTC-05:00", "UTC-04:30", "UTC-04:00", "UTC-03:30",
         "UTC-03:00", "UTC-02:30", "UTC-02:00", "UTC-01:30", "UTC-01:00", "UTC-00:30",
         "UTC+00:00", "UTC+00:30", "UTC+01:00", "UTC+01:30", "UTC+02:00", "UTC+02:30",
         "UTC+03:00", "UTC+03:30", "UTC+04:00", "UTC+04:30", "UTC+05:00", "UTC+05:30",
         "UTC+06:00", "UTC+06:30", "UTC+07:00", "UTC+07:30", "UTC+08:00", "UTC+08:30",
         "UTC+09:00", "UTC+09:30", "UTC+10:00", "UTC+10:30", "UTC+11:00", "UTC+11:30",
         "UTC+12:00", "UTC+12:30", "UTC+13:00", "UTC+13:30", "UTC+14:00"]
    }()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_ad_popToRootViewControllerNotification, object: nil)
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellStates()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellStates() {
        let timeZoneModel = section1List[0]
        timeZoneModel.dataListIndex = dataModel.timeZone

        let lowPowerPayloadModel = section2List[0]
        lowPowerPayloadModel.isOn = dataModel.lowPowerPayload

        let intervalModel = section3List[0]
        intervalModel.textFieldValue = dataModel.interval

        tableView.reloadData()
    }

    // MARK: - 恢复出厂设置

    private func factoryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendResetCommandToDevice()
        })
        let msg = "After factory reset,all the data will be reseted to the factory values."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Factory Reset",
                            message: msg,
                            notificationName: Notification.Name.mk_ad_needDismissAlert.rawValue)
    }

    private func sendResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKADSwiftInterface.ad_factoryReset(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.view.showCentralToast("Factory reset successfully!Please reconnect the device.")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()

        for _ in 0 ..< 7 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Indicator Settings"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Current Time Zone"
        cellModel.dataList = timeZoneList
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power Payload"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 1
        cellModel.msg = "Low-power Report Interval"
        cellModel.textPlaceholder = "1~255"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 3
        cellModel.unit = "x30mins"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "ON/OFF Settings"
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Device Information"
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Factory Reset"
        section6List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Settings"
        rightButton.setImage(MKADSwiftResource.icon(name: "ad_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKADSwiftDeviceSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 3 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // Indicator Settings
            let vc = MKADSwiftIndicatorSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 4 && indexPath.row == 0 {
            // ON/OFF Settings
            let vc = MKADSwiftOnOffSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 5 && indexPath.row == 0 {
            // Device Info
            let vc = MKLoRaSwiftDeviceInfoController()
            let model = MKADSwiftDeviceInfoModel()
            model.deviceInfoController = vc
            vc.pageProtocol = model
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 6 && indexPath.row == 0 {
            // 恢复出厂设置
            factoryReset()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKADSwiftDeviceSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0:
            return section0List.count
        case 1:
            return section1List.count
        case 2:
            return section2List.count
        case 3:
            return section3List.count
        case 4:
            return section4List.count
        case 5:
            return section5List.count
        case 6:
            return section6List.count
        default:
            return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        case 1:
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        case 2:
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        case 3:
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        case 4:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            return cell
        case 5:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            return cell
        default:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            return cell
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
extension MKADSwiftDeviceSettingController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Current Time Zone
            let cellModel = section1List[0]
            cellModel.dataListIndex = dataListIndex
            dataModel.timeZone = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
extension MKADSwiftDeviceSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Low-power Payload
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            dataModel.lowPowerPayload = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
extension MKADSwiftDeviceSettingController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Low-power Prompt
            return
        }
        if index == 1 {
            // Low-power Report Interval
            dataModel.interval = textValue
            let cellModel = section3List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}
