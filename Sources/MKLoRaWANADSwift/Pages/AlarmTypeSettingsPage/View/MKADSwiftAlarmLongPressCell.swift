//
//  MKADSwiftAlarmLongPressCell.swift
//  MKLoRaWANADSwift
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - CellModel

public class MKADSwiftAlarmLongPressCellModel {

    /// Exit alarm type needs the time of long press
    public var time: String = ""

    public init() {}
}

// MARK: - CellDelegate

public protocol MKADSwiftAlarmLongPressCellDelegate: AnyObject {

    /// 长按时间输入框内容发生改变
    func ad_alarmLongPressCellTimeChanged(_ time: String)
}

// MARK: - Cell

public class MKADSwiftAlarmLongPressCell: MKSwiftBaseCell {

    public var dataModel: MKADSwiftAlarmLongPressCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKADSwiftAlarmLongPressCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKADSwiftAlarmLongPressCell {
        let identifier = "MKADSwiftAlarmLongPressCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKADSwiftAlarmLongPressCell {

            return cell

        }

        return MKADSwiftAlarmLongPressCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(longPressLabel)
        contentView.addSubview(textField)
        contentView.addSubview(unitLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        unitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(20)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-2)
            make.width.equalTo(40)
            make.centerY.equalToSuperview()
            make.height.equalTo(25)
        }
        longPressLabel.snp.remakeConstraints { make in
            make.right.equalTo(textField.snp.left).offset(-2)
            make.width.equalTo(85)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    // MARK: - Private Methods

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        textField.text = MKValid.safeString(dataModel.time)
    }

    private func textFieldValueChanged(_ text: String) {
        delegate?.ad_alarmLongPressCellTimeChanged(text)
    }

    // MARK: - UI Components

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(13)
        label.text = "Exit Alarm Type"
        return label
    }()

    private lazy var longPressLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .right
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(12)
        label.text = "Long press"
        return label
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(text: "",
                                                         placeholder: "5~15",
                                                         textType: .realNumberOnly)
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.textFieldValueChanged(text)
        }
        textField.font = MKFont.font(13)
        textField.maxLength = 2
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(13)
        label.text = "s"
        return label
    }()
}
