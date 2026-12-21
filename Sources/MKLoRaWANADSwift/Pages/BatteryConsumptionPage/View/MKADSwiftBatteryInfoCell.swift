//
//  MKADSwiftBatteryInfoCell.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public class MKADSwiftBatteryInfoCellModel {

    public var msg: String = ""

    public var workTimes: String = ""

    public var advCount: String = ""

    public var redLightTime: String = ""

    public var greenLightTime: String = ""

    public var blueLightTime: String = ""

    public var buzzerNormalTime: String = ""

    public var buzzerAlarmTime: String = ""

    public var alarm1TriggerCount: String = ""

    public var alarm1PayloadCount: String = ""

    public var alarm2TriggerCount: String = ""

    public var alarm2PayloadCount: String = ""

    public var alarm3TriggerCount: String = ""

    public var alarm3PayloadCount: String = ""

    public var loraSendCount: String = ""

    public var loraPowerConsumption: String = ""

    public var batteryPower: String = ""

    public init() {}

    /// 对齐 OC `mk_modelSetWithJSON:`
    public func setValuesWithJSON(_ json: [String: Any]) {
        workTimes = MKValid.safeString(json["workTimes"])
        advCount = MKValid.safeString(json["advCount"])
        redLightTime = MKValid.safeString(json["redLightTime"])
        greenLightTime = MKValid.safeString(json["greenLightTime"])
        blueLightTime = MKValid.safeString(json["blueLightTime"])
        buzzerNormalTime = MKValid.safeString(json["buzzerNormalTime"])
        buzzerAlarmTime = MKValid.safeString(json["buzzerAlarmTime"])
        alarm1TriggerCount = MKValid.safeString(json["alarm1TriggerCount"])
        alarm1PayloadCount = MKValid.safeString(json["alarm1PayloadCount"])
        alarm2TriggerCount = MKValid.safeString(json["alarm2TriggerCount"])
        alarm2PayloadCount = MKValid.safeString(json["alarm2PayloadCount"])
        alarm3TriggerCount = MKValid.safeString(json["alarm3TriggerCount"])
        alarm3PayloadCount = MKValid.safeString(json["alarm3PayloadCount"])
        loraSendCount = MKValid.safeString(json["loraSendCount"])
        loraPowerConsumption = MKValid.safeString(json["loraPowerConsumption"])
        batteryPower = MKValid.safeString(json["batteryPower"])
    }
}

// MARK: - Cell

public class MKADSwiftBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKADSwiftBatteryInfoCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKADSwiftBatteryInfoCell {
        let identifier = "MKADSwiftBatteryInfoCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKADSwiftBatteryInfoCell {

            return cell

        }

        return MKADSwiftBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(redLightTimeLabel)
        contentView.addSubview(greenLightTimeLabel)
        contentView.addSubview(blueLightTimeLabel)
        contentView.addSubview(buzzerNormalLabel)
        contentView.addSubview(buzzerAlarmLabel)
        contentView.addSubview(alarm1TriggerLabel)
        contentView.addSubview(alarm1PayloadCountLabel)
        contentView.addSubview(alarm2TriggerLabel)
        contentView.addSubview(alarm2PayloadCountLabel)
        contentView.addSubview(alarm3TriggerLabel)
        contentView.addSubview(alarm3PayloadCountLabel)
        contentView.addSubview(loraSendCountLabel)
        contentView.addSubview(loraPowerLabel)
        contentView.addSubview(batteryPowerLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }

        workTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.msgLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        advCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.workTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        redLightTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        greenLightTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.redLightTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        blueLightTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.greenLightTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        buzzerNormalLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.blueLightTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        buzzerAlarmLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.buzzerNormalLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        alarm1TriggerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.buzzerAlarmLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        alarm1PayloadCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.alarm1TriggerLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        alarm2TriggerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.alarm1PayloadCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        alarm2PayloadCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.alarm2TriggerLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        alarm3TriggerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.alarm2PayloadCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        alarm3PayloadCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.alarm3TriggerLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        loraSendCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.alarm3PayloadCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        loraPowerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.loraSendCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        batteryPowerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.loraPowerLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }

        msgLabel.text = MKValid.safeString(dataModel.msg)
        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        redLightTimeLabel.text = MKValid.safeString(dataModel.redLightTime) + "s"
        greenLightTimeLabel.text = MKValid.safeString(dataModel.greenLightTime) + "s"
        blueLightTimeLabel.text = MKValid.safeString(dataModel.blueLightTime) + "s"
        buzzerNormalLabel.text = MKValid.safeString(dataModel.buzzerNormalTime) + "s"
        buzzerAlarmLabel.text = MKValid.safeString(dataModel.buzzerAlarmTime) + "s"
        alarm1TriggerLabel.text = MKValid.safeString(dataModel.alarm1TriggerCount) + " times"
        alarm1PayloadCountLabel.text = MKValid.safeString(dataModel.alarm1PayloadCount) + " times"
        alarm2TriggerLabel.text = MKValid.safeString(dataModel.alarm2TriggerCount) + " times"
        alarm2PayloadCountLabel.text = MKValid.safeString(dataModel.alarm2PayloadCount) + " times"
        alarm3TriggerLabel.text = MKValid.safeString(dataModel.alarm3TriggerCount) + " times"
        alarm3PayloadCountLabel.text = MKValid.safeString(dataModel.alarm3PayloadCount) + " times"
        loraPowerLabel.text = MKValid.safeString(dataModel.loraPowerConsumption) + " mAS"
        loraSendCountLabel.text = MKValid.safeString(dataModel.loraSendCount) + " times"
        batteryPowerLabel.text = String(format: "%.3f %@",
                                        Double(Int(dataModel.batteryPower) ?? 0) * 0.001,
                                        "mAH")

        setNeedsLayout()
    }

    // MARK: - UI Components

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        return label
    }()

    private lazy var workTimeLabel = fetchValueLabel()

    private lazy var advCountLabel = fetchValueLabel()

    private lazy var redLightTimeLabel = fetchValueLabel()

    private lazy var greenLightTimeLabel = fetchValueLabel()

    private lazy var blueLightTimeLabel = fetchValueLabel()

    private lazy var buzzerNormalLabel = fetchValueLabel()

    private lazy var buzzerAlarmLabel = fetchValueLabel()

    private lazy var alarm1TriggerLabel = fetchValueLabel()

    private lazy var alarm1PayloadCountLabel = fetchValueLabel()

    private lazy var alarm2TriggerLabel = fetchValueLabel()

    private lazy var alarm2PayloadCountLabel = fetchValueLabel()

    private lazy var alarm3TriggerLabel = fetchValueLabel()

    private lazy var alarm3PayloadCountLabel = fetchValueLabel()

    private lazy var loraSendCountLabel = fetchValueLabel()

    private lazy var loraPowerLabel = fetchValueLabel()

    private lazy var batteryPowerLabel = fetchValueLabel()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }
}
