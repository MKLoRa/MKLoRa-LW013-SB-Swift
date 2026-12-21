//
//  MKADSwiftAlarmTypeSettingsV107Controller.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKADSwiftAlarmTypeSettingsV107Controller: MKSwiftBaseViewController {

    public var alartType: Int = 0

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextButtonCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var section3List: [MKADSwiftAlarmLongPressCellModel] = []

    private var section4List: [MKSwiftTextButtonCellModel] = []

    private var section5List: [MKSwiftNormalTextCellModel] = []

    private var section6List: [MKSwiftTextFieldCellModel] = []

    private var section7List: [MKSwiftNormalTextCellModel] = []

    private var section8List: [MKSwiftTextFieldCellModel] = []

    private var section9List: [MKSwiftNormalTextCellModel] = []

    private var section10List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel: MKADSwiftAlarmTypeSettingsV107Model = {
        MKADSwiftAlarmTypeSettingsV107Model(alarmType: MKADSwiftAlarmType(rawValue: alartType) ?? .type1)
    }()

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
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

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()
        loadSection8Datas()
        loadSection9Datas()
        loadSection10Datas()

        for _ in 0..<12 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Function Switch"
        cellModel.isOn = dataModel.isOn
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Buzzer When Alarm was triggered"
        cellModel.dataList = ["No", "Normal", "Alarm"]
        cellModel.dataListIndex = dataModel.triggerType
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Exit Alarm By Button"
        cellModel.isOn = dataModel.exitAlarmByButton
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKADSwiftAlarmLongPressCellModel()
        cellModel.time = dataModel.longPress
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Alarm Reporting Data Logic"
        cellModel.dataList = ["Continuous alarm", "Exit by report count", "Exit by alarm duration"]
        cellModel.buttonLabelFont = MKFont.font(11)
        cellModel.dataListIndex = dataModel.logic
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Continuous Alarm Settings"
        cellModel.showRightIcon = false
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Report Interval"
        cellModel.textPlaceholder = "1~1440"
        cellModel.textFieldType = .realNumberOnly
        cellModel.textFieldValue = dataModel.continuousInterval
        cellModel.maxLength = 4
        cellModel.unit = "s"
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Exit By Report Count Settings"
        cellModel.showRightIcon = false
        section7List.append(cellModel)
    }

    private func loadSection8Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Max. Report Count"
        cellModel1.textPlaceholder = "1~255"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textFieldValue = dataModel.exitByReportCount
        cellModel1.maxLength = 3
        cellModel1.unit = "Times"
        section8List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 2
        cellModel2.msg = "Report Interval"
        cellModel2.textPlaceholder = "10~600"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textFieldValue = dataModel.exitByReportInterval
        cellModel2.maxLength = 3
        cellModel2.unit = "s"
        section8List.append(cellModel2)
    }

    private func loadSection9Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Exit By Alarm Duration Settings"
        cellModel.showRightIcon = false
        section9List.append(cellModel)
    }

    private func loadSection10Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 3
        cellModel1.msg = "Max. Alarm Duration"
        cellModel1.textPlaceholder = "10~65535"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textFieldValue = dataModel.exitByAlarmDuration
        cellModel1.maxLength = 5
        cellModel1.unit = "s"
        section10List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 4
        cellModel2.msg = "Report Interval"
        cellModel2.textPlaceholder = "10~600"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textFieldValue = dataModel.exitByAlarmReportInterval
        cellModel2.maxLength = 3
        cellModel2.unit = "s"
        section10List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Alarm Type\(alartType + 1) Settings"
        rightButton.setImage(MKADSwiftResource.icon(name: "ad_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKADSwiftAlarmTypeSettingsV107Controller: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 {
            let cellModel = section1List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 1 || section == 2
            || section == 5 || section == 7 || section == 9 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKADSwiftAlarmTypeSettingsV107Controller: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        return headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
        }
        if section == 5 {
            return section5List.count
        }
        if section == 6 {
            return section6List.count
        }
        if section == 7 {
            return section7List.count
        }
        if section == 8 {
            return section8List.count
        }
        if section == 9 {
            return section9List.count
        }
        if section == 10 {
            return section10List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKADSwiftAlarmLongPressCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            return cell
        }
        if indexPath.section == 8 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section8List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 9 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section9List[indexPath.row]
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section10List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKADSwiftAlarmTypeSettingsV107Controller: MKSwiftTextFieldCellDelegate {

    /// textField内容发送改变时的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - textValue: 当前textField的值
    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Continuous Alarm Settings
            // Report Interval
            dataModel.continuousInterval = textValue
            let cellModel = section6List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 1 {
            // Exit By Report Count Settings
            // Max. Report Count
            dataModel.exitByReportCount = textValue
            let cellModel = section8List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 2 {
            // Exit By Report Count Settings
            // Report Interval
            dataModel.exitByReportInterval = textValue
            let cellModel = section8List[1]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 3 {
            // Exit By Alarm Duration Settings
            // Max. Alarm Duration
            dataModel.exitByAlarmDuration = textValue
            let cellModel = section10List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 4 {
            // Exit By Alarm Duration Settings
            // Report Interval
            dataModel.exitByAlarmReportInterval = textValue
            let cellModel = section10List[1]
            cellModel.textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKADSwiftAlarmTypeSettingsV107Controller: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - dataListIndex: 点击按钮选中的dataList里面的index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Buzzer When Alarm was triggered
            dataModel.triggerType = dataListIndex

            let cellModel = section1List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 1 {
            // Alarm Reporting Data Logic
            dataModel.logic = dataListIndex

            let cellModel = section4List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKADSwiftAlarmTypeSettingsV107Controller: MKSwiftTextSwitchCellDelegate {

    /// 开关状态发生改变了
    /// - Parameters:
    ///   - isOn: 当前开关状态
    ///   - index: 当前cell所在的index
    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Function Switch
            dataModel.isOn = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Exit Alarm By Button
            dataModel.exitAlarmByButton = isOn
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKADSwiftAlarmLongPressCellDelegate
extension MKADSwiftAlarmTypeSettingsV107Controller: MKADSwiftAlarmLongPressCellDelegate {

    public func ad_alarmLongPressCellTimeChanged(_ time: String) {
        // Exit Alarm Type
        dataModel.longPress = time
        let cellModel = section3List[0]
        cellModel.time = time
    }
}
