//
//  MKLoRaSwiftBleSettingsController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftBleSettingsController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftBleSettingsPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []      // ADV Name + ADV Interval
    private var section1List: [MKLoRaSwiftTxPowerCellModel] = []     // Tx Power
    private var section2List: [MKSwiftTextSwitchCellModel] = []      // Beacon Mode switch
    private var section3List: [MKSwiftTextFieldCellModel] = []       // Broadcast Timeout
    private var section4List: [MKSwiftTextSwitchCellModel] = []      // Login Password switch
    private var section5List: [MKSwiftNormalTextCellModel] = []      // Change Password
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 本页面禁止右划退出手势
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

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
        pageProtocol?.readData(sucBlock: { [weak self] in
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
        pageProtocol?.configData(sucBlock: { [weak self] in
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

        for _ in 0..<6 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        var advNameMaxLength = 16
        var advNamePlaceholder = "0 ~ 16Characters"
        if let maxLength = pageProtocol?.bleSettingsPageAdvNameMaxLength {
            advNameMaxLength = maxLength
            advNamePlaceholder = "0 ~ \(maxLength) Characters"
        }
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "ADV Name"
        cellModel1.maxLength = advNameMaxLength
        cellModel1.textPlaceholder = advNamePlaceholder
        cellModel1.textFieldType = .normal
        cellModel1.textFieldValue = pageProtocol?.advName ?? ""
        section0List.append(cellModel1)

        var intervalMaxLength = 3
        var intervalPlaceholder = "1 ~ 100"
        if let maxLength = pageProtocol?.bleSettingsPageAdvIntervalMaxLength {
            intervalMaxLength = maxLength
        }
        if let placeholder = pageProtocol?.bleSettingsPageAdvIntervalPlaceholder(),
           MKValid.isStringValid(placeholder) {
            intervalPlaceholder = placeholder
        }

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "ADV Interval"
        cellModel2.maxLength = intervalMaxLength
        cellModel2.unit = "×100ms"
        cellModel2.textPlaceholder = intervalPlaceholder
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textFieldValue = pageProtocol?.interval ?? ""
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftTxPowerCellModel()
        cellModel.txPower = pageProtocol?.txPower ?? 0
        if let txPowerList = pageProtocol?.bleSettingsPageTxPowerValues(), !txPowerList.isEmpty {
            cellModel.txPowerList = txPowerList
        } else {
            cellModel.txPowerList = ["0dBm"]
        }
        if let customNote = pageProtocol?.bleSettingsPageTxPowerNoteText(),
           MKValid.isStringValid(customNote) {
            cellModel.customNoteText = customNote
        }
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Beacon  Mode"
        cellModel.isOn = pageProtocol?.beaconMode ?? false
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 2
        cellModel.msg = "Broadcast Timeout"
        cellModel.maxLength = 2
        cellModel.unit = "Mins"
        cellModel.textPlaceholder = "1 ~ 60"
        cellModel.textFieldType = .realNumberOnly
        cellModel.textFieldValue = pageProtocol?.timeout ?? ""
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Login Password"
        cellModel.isOn = pageProtocol?.needPassword ?? false
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Change Password"
        cellModel.showRightIcon = true
        section5List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        var title = "Bluetooth Settings"
        if let tmpTitle = pageProtocol?.bleSettingsPageTitle(), MKValid.isStringValid(tmpTitle) {
            title = tmpTitle
        }
        defaultTitle = title
        if let saveIcon = pageProtocol?.bleSettingsPageSaveIcon() {
            rightButton.setImage(saveIcon, for: .normal)
        }
        if let titleFont = pageProtocol?.bleSettingsPageNavTitleFont() {
            setNavTitleFont(titleFont)
        }
        view.addSubview(tableView)
        let bottomInset = pageProtocol?.bleSettingsPageBottomInset() ?? 0
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + bottomInset))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftBleSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 {
            // Tx Power
            let height = pageProtocol?.bleSettingsPageTxPowerRowHeight() ?? 0
            if height > 0 {
                return height
            }
            return 95
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 4 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        if section < headerList.count {
            headerView.headerModel = headerList[section]
        }
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Change Password
        if indexPath.section == 5 && indexPath.row == 0 {
            let canChangePassword = pageProtocol?.hasLoginPassword ?? true
            if canChangePassword {
                NotificationCenter.default.post(name: NSNotification.Name("MKTextFieldNeedHiddenKeyboard"), object: nil)
                pageProtocol?.bleSettingsPageDidSelectChangePassword()
            }
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftBleSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        if section == 2 {
            if pageProtocol?.bleSettingsPageHideBeaconMode == true {
                return 0
            }
            return section2List.count
        }
        if section == 3 {
            let alwaysShowTimeout = pageProtocol?.bleSettingsPageAlwaysShowBroadcastTimeout ?? false
            let beaconMode = pageProtocol?.beaconMode ?? false
            return (beaconMode && !alwaysShowTimeout) ? 0 : section3List.count
        }
        if section == 4 { return section4List.count }
        if section == 5 { return (pageProtocol?.needPassword ?? false) ? section5List.count : 0 }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            // Tx Power
            let cell = MKLoRaSwiftTxPowerCell.initCellWithTableView(tableView)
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
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        // section 5
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section5List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftBleSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            pageProtocol?.advName = textValue
            let cellModel = section0List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 1 {
            pageProtocol?.interval = textValue
            let cellModel = section0List[1]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 2 {
            pageProtocol?.timeout = textValue
            let cellModel = section3List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftBleSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Beacon Mode
            pageProtocol?.beaconMode = isOn
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            tableView.mk_reloadSection(3, with: .none)
            return
        }
        if index == 1 {
            // Login Password
            pageProtocol?.needPassword = isOn
            let cellModel = section4List[0]
            cellModel.isOn = isOn
            tableView.mk_reloadSection(5, with: .none)
            return
        }
    }
}

// MARK: - MKLoRaSwiftTxPowerCellDelegate
extension MKLoRaSwiftBleSettingsController: MKLoRaSwiftTxPowerCellDelegate {

    public func mk_loraTxPowerCellValueChanged(_ txPower: Int) {
        pageProtocol?.txPower = txPower
        let cellModel = section1List[0]
        cellModel.txPower = txPower
    }
}
