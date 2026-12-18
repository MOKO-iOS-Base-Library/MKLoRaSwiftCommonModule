//
//  MKLoRaSwiftAxisSettingController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftAxisSettingController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftAxisSettingPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// 业务实现了 isOn（AJ/AK/ST），则 section0 是开关，section1 是 4 个 TextField
    /// 业务没实现 isOn（Cellular/WB/AF/AI/DL），则只有一个 section 包含 4 个 TextField
    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    /// 业务是否有 isOn 开关
    private var hasSwitch = false

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        checkHasSwitch()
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
        pageProtocol?.read(sucBlock: { [weak self] in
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
        pageProtocol?.config(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - private

    private func checkHasSwitch() {
        // 业务如果实现了 isOn 属性，就有一个 TextSwitch 行
        hasSwitch = pageProtocol?.isOn != nil
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        if hasSwitch {
            loadSection0Datas()
        }
        loadSection1Datas()
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "3-Axis Sensor Switch"
        cellModel.isOn = pageProtocol?.isOn ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Wakeup Threshold"
        cellModel1.textPlaceholder = "1~20"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 2
        cellModel1.unit = "x16mg"
        cellModel1.textFieldValue = pageProtocol?.wakeupThreshold ?? ""
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Wakeup Duration"
        cellModel2.textPlaceholder = "1~10"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 2
        cellModel2.unit = "x10ms"
        cellModel2.textFieldValue = pageProtocol?.wakeupDuration ?? ""
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Motion Threshold"
        cellModel3.textPlaceholder = "10~250"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.maxLength = 3
        cellModel3.unit = "x2mg"
        cellModel3.textFieldValue = pageProtocol?.motionThreshold ?? ""
        section1List.append(cellModel3)

        let cellModel4 = MKSwiftTextFieldCellModel()
        cellModel4.index = 3
        cellModel4.msg = "Motion  Duration"
        cellModel4.textPlaceholder = "1~50"
        cellModel4.textFieldType = .realNumberOnly
        cellModel4.maxLength = 2
        cellModel4.unit = "x5ms"
        cellModel4.textFieldValue = pageProtocol?.motionDuration ?? ""
        section1List.append(cellModel4)
    }

    // MARK: - UI

    private func loadSubViews() {
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        defaultTitle = "3-Axis Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftAxisSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftAxisSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        hasSwitch ? 2 : 1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if hasSwitch {
            if section == 0 { return section0List.count }
            return section1List.count
        }
        return section1List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if hasSwitch && indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftAxisSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.isOn = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftAxisSettingController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        let cellModel = section1List[index]
        cellModel.textFieldValue = textValue
        if index == 0 {
            pageProtocol?.wakeupThreshold = textValue
        } else if index == 1 {
            pageProtocol?.wakeupDuration = textValue
        } else if index == 2 {
            pageProtocol?.motionThreshold = textValue
        } else if index == 3 {
            pageProtocol?.motionDuration = textValue
        }
    }
}
