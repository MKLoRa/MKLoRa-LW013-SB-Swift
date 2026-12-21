//
//  MKADSwiftIndicatorSettingsController.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKADSwiftIndicatorSettingsController: MKSwiftBaseViewController {

    public var pageProtocol: MKADSwiftIndicatorSettingsPageProtocol = MKADSwiftIndicatorSettingsModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        configDataToDevice()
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
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol.configData(sucBlock: { [weak self] in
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

        for _ in 0..<5 {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerList.append(headerModel)
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power"
        cellModel.isOn = pageProtocol.lowPower
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Bluetooth Broadcast"
        cellModel1.isOn = pageProtocol.broadcast
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 2
        cellModel2.msg = "Network Check"
        cellModel2.isOn = pageProtocol.networkCheck
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 3
        cellModel1.msg = "Alalrm Type1 Triggered"
        cellModel1.isOn = pageProtocol.alarm1Trigger
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 4
        cellModel2.msg = "Alalrm Type1 Exit"
        cellModel2.isOn = pageProtocol.alarm1Exit
        section2List.append(cellModel2)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 5
        cellModel1.msg = "Alalrm Type2 Triggered"
        cellModel1.isOn = pageProtocol.alarm2Trigger
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 6
        cellModel2.msg = "Alalrm Type2 Exit"
        cellModel2.isOn = pageProtocol.alarm2Exit
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 7
        cellModel1.msg = "Alalrm Type3 Triggered"
        cellModel1.isOn = pageProtocol.alarm3Trigger
        section4List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 8
        cellModel2.msg = "Alalrm Type3 Exit"
        cellModel2.isOn = pageProtocol.alarm3Exit
        section4List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Indicator Settings"
        rightButton.setImage(MKADSwiftResource.icon(name: "ad_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    // MARK: - Private method

    private func listForSection(_ section: Int) -> [MKSwiftTextSwitchCellModel] {
        if section == 0 {
            return section0List
        }
        if section == 1 {
            return section1List
        }
        if section == 2 {
            return section2List
        }
        if section == 3 {
            return section3List
        }
        if section == 4 {
            return section4List
        }

        return []
    }
}

// MARK: - UITableViewDelegate
extension MKADSwiftIndicatorSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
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
extension MKADSwiftIndicatorSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        listForSection(section).count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellModel = listForSection(indexPath.section)[indexPath.row]
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = cellModel
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKADSwiftIndicatorSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Low-power
            pageProtocol.lowPower = isOn
            section0List[0].isOn = isOn
            return
        }
        if index == 1 {
            //Bluetooth Broadcast
            pageProtocol.broadcast = isOn
            section1List[0].isOn = isOn
            return
        }
        if index == 2 {
            //Network Check
            pageProtocol.networkCheck = isOn
            section1List[1].isOn = isOn
            return
        }
        if index == 3 {
            //Alalrm Type1 Triggered
            pageProtocol.alarm1Trigger = isOn
            section2List[0].isOn = isOn
            return
        }
        if index == 4 {
            //Alalrm Type1 Exit
            pageProtocol.alarm1Exit = isOn
            section2List[1].isOn = isOn
            return
        }
        if index == 5 {
            //Alalrm Type2 Triggered
            pageProtocol.alarm2Trigger = isOn
            section3List[0].isOn = isOn
            return
        }
        if index == 6 {
            //Alalrm Type2 Exit
            pageProtocol.alarm2Exit = isOn
            section3List[1].isOn = isOn
            return
        }
        if index == 7 {
            //Alalrm Type3 Triggered
            pageProtocol.alarm3Trigger = isOn
            section4List[0].isOn = isOn
            return
        }
        if index == 8 {
            //Alalrm Type3 Exit
            pageProtocol.alarm3Exit = isOn
            section4List[1].isOn = isOn
            return
        }
    }
}
