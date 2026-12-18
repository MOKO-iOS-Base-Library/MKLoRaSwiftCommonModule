//
//  MKLoRaSwiftLightMonitorSettingsController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftLightMonitorSettingsController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftLightMonitorSettingsPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    private var section2List: [MKSwiftNormalTextCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        setNavTitleFont(MKFont.font(15))
        loadSubViews()
        loadSectionDatas()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellValues()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.readDatasFromDevice()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellValues() {
        guard let pageProtocol = pageProtocol else { return }

        let switchCellModel = section0List[0]
        switchCellModel.isOn = pageProtocol.isOn

        let sampleCellModel = section1List[0]
        sampleCellModel.textFieldValue = pageProtocol.sampleRate

        let illuminationCellModel = section2List[0]
        if pageProtocol.isOn {
            illuminationCellModel.rightMsg = pageProtocol.intensity + " lux"
        } else {
            illuminationCellModel.rightMsg = ""
        }

        let lightThresholdSwitchCellModel = section3List[0]
        lightThresholdSwitchCellModel.isOn = pageProtocol.alarmSwitch

        let lightThresholdCellModel = section4List[0]
        lightThresholdCellModel.textFieldValue = pageProtocol.lightThreshold

        tableView.reloadData()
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
        cellModel.msg = "Function Switch"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Sample Rate"
        cellModel.textPlaceholder = "1~3600"
        if let sampleRateRangeText = pageProtocol?.sampleRateRangeText,
           MKValid.isStringValid(sampleRateRangeText) {
            cellModel.textPlaceholder = sampleRateRangeText
        }
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 4
        cellModel.unit = "S"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "illumination intensity:"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Light Threshold Alarm Swicth"
        cellModel.isOn = pageProtocol?.alarmSwitch ?? false
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 1
        cellModel.msg = "Light Threshold"
        cellModel.textPlaceholder = "10~200"
        if let lightThresholdRangeText = pageProtocol?.lightThresholdRangeText,
           MKValid.isStringValid(lightThresholdRangeText) {
            cellModel.textPlaceholder = lightThresholdRangeText
        }
        cellModel.textFieldType = .realNumberOnly
        cellModel.textFieldValue = pageProtocol?.lightThreshold ?? ""
        cellModel.maxLength = 3
        cellModel.unit = "lux"
        section4List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Lighting Monitor Settings"
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftLightMonitorSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 3 {
            return section3List[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 2 || section == 3 {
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
extension MKLoRaSwiftLightMonitorSettingsController: UITableViewDataSource {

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
        default:
            return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section4List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前cell所在的index
extension MKLoRaSwiftLightMonitorSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Function Switch
            pageProtocol?.isOn = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Light Threshold Alarm Swicth
            pageProtocol?.alarmSwitch = isOn
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前cell所在的index
///   - textValue: 当前textField的值
extension MKLoRaSwiftLightMonitorSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Sample Rate
            pageProtocol?.sampleRate = textValue
            let cellModel = section1List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 1 {
            // Light Threshold
            pageProtocol?.lightThreshold = textValue
            let cellModel = section4List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}
