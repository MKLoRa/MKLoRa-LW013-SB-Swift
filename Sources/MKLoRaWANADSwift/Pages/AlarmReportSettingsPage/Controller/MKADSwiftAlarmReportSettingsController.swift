//
//  MKADSwiftAlarmReportSettingsController.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKADSwiftAlarmReportSettingsController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "Alarm Type1 Settings"
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "Alarm Type2 Settings"
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.showRightIcon = true
        cellModel3.leftMsg = "Alarm Type3 Settings"
        dataList.append(cellModel3)

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Alarm Report Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKADSwiftAlarmReportSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if MKADSwiftConnectModel.shared.isV107 {
            let vc = MKADSwiftAlarmTypeSettingsV107Controller()
            vc.alartType = indexPath.row
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        let vc = MKADSwiftAlarmTypeSettingsController()
        vc.alartType = indexPath.row
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension MKADSwiftAlarmReportSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }
}
