//
//  MKADSwiftSelftestController.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKADSwiftSelftestController: MKSwiftBaseViewController {

    public var dataModel = MKADSwiftSelftestModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKADSwiftSelftestCellModel] = []

    private var section1List: [MKADSwiftPCBAStatusCellModel] = []

    private var section2List: [MKADSwiftSelftestVoltageThresholdCellModel] = []

    private var section3List: [MKSwiftTextFieldCellModel] = []

    private var section4List: [MKADSwiftSelftestVoltageThresholdCellModel] = []

    private var section5List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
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

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()

        for _ in 0 ..< 6 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKADSwiftSelftestCellModel()
        cellModel.value0 = "0"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKADSwiftPCBAStatusCellModel()
        let pcbaStatus = Int(dataModel.pcbaStatus) ?? 0
        cellModel.value0 = (pcbaStatus == 0) ? "0" : ""
        cellModel.value1 = (pcbaStatus == 1) ? "1" : ""
        cellModel.value2 = (pcbaStatus == 2) ? "2" : ""
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKADSwiftSelftestVoltageThresholdCellModel()
        cellModel.index = 0
        cellModel.msg = "Non-alarm Voltage Threshold"
        cellModel.threshold = dataModel.nonAlarmVoltageThreshold
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Min. Sample Interval"
        cellModel1.textPlaceholder = "1~1440"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "Mins"
        cellModel1.textFieldValue = dataModel.nonAlarmSampleInterval
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Sample Times"
        cellModel2.textPlaceholder = "1~100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "Times"
        cellModel2.textFieldValue = dataModel.nonAlarmSampleTimes
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKADSwiftSelftestVoltageThresholdCellModel()
        cellModel.index = 1
        cellModel.msg = "Alarm Voltage Threshold"
        cellModel.threshold = dataModel.alarmVoltageThreshold
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 2
        cellModel1.msg = "Min. Sample Interval"
        cellModel1.textPlaceholder = "1~1440"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "Mins"
        cellModel1.textFieldValue = dataModel.alarmSampleInterval
        section5List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 3
        cellModel2.msg = "Sample Times"
        cellModel2.textPlaceholder = "1~100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "Times"
        cellModel2.textFieldValue = dataModel.alarmSampleTimes
        section5List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Selftest Interface"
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
extension MKADSwiftSelftestController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 60
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKADSwiftSelftestController: UITableViewDataSource {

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
        default:
            return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = MKADSwiftSelftestCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        case 1:
            let cell = MKADSwiftPCBAStatusCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        case 2:
            let cell = MKADSwiftSelftestVoltageThresholdCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        case 3:
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        case 4:
            let cell = MKADSwiftSelftestVoltageThresholdCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        default:
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
extension MKADSwiftSelftestController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        switch index {
        case 0:
            // Non-alarm Min. Sample Interval
            dataModel.nonAlarmSampleInterval = textValue
            section3List[0].textFieldValue = textValue
        case 1:
            // Non-alarm Sample Times
            dataModel.nonAlarmSampleTimes = textValue
            section3List[1].textFieldValue = textValue
        case 2:
            // Alarm Min. Sample Interval
            dataModel.alarmSampleInterval = textValue
            section5List[0].textFieldValue = textValue
        case 3:
            // Alarm Sample Times
            dataModel.alarmSampleTimes = textValue
            section5List[1].textFieldValue = textValue
        default:
            break
        }
    }
}

// MARK: - MKADSwiftSelftestVoltageThresholdCellDelegate
extension MKADSwiftSelftestController: MKADSwiftSelftestVoltageThresholdCellDelegate {

    public func ad_selftestVoltageThresholdCellThresholdChanged(_ index: Int, threshold: Int) {
        switch index {
        case 0:
            // Non-alarm Voltage Threshold
            dataModel.nonAlarmVoltageThreshold = threshold
            section2List[0].threshold = threshold
        case 1:
            // Alarm Voltage Threshold
            dataModel.alarmVoltageThreshold = threshold
            section4List[0].threshold = threshold
        default:
            break
        }
    }
}
