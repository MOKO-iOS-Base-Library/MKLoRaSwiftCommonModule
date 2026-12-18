//
//  MKLoRaSwiftTHSettingsController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftTHSettingsController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftTHSettingsPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    private var section2List: [MKSwiftNormalTextCellModel] = []

    private var section3List: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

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

    private var showTemperature: Bool {
        pageProtocol?.hasTemperature ?? false
    }

    private var showHumidity: Bool {
        pageProtocol?.hasHumidity ?? false
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()

        for _ in 0..<4 {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerList.append(headerModel)
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Function Switch"
        cellModel.isOn = pageProtocol?.functionSwitch ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        var placeholder = "1~10"
        if let tmpPlaceholder = pageProtocol?.thSettingsPageSampleRatePlaceholder(),
           MKValid.isStringValid(tmpPlaceholder) {
            placeholder = tmpPlaceholder
        }
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Sample Rate"
        cellModel.textPlaceholder = placeholder
        cellModel.textFieldType = .realNumberOnly
        cellModel.textFieldValue = pageProtocol?.sampleRate ?? ""
        cellModel.maxLength = 2
        cellModel.unit = "Mins"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Temperature"
        var temperature = ""
        if let tmpTemperature = pageProtocol?.temperature, MKValid.isStringValid(tmpTemperature) {
            temperature = tmpTemperature
        }
        cellModel.rightMsg = temperature + "℃"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Humidity"
        var humidity = ""
        if let tmpHumidity = pageProtocol?.humidity, MKValid.isStringValid(tmpHumidity) {
            humidity = tmpHumidity
        }
        cellModel.rightMsg = humidity + "%"
        section3List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        var title = "T&H Settings"
        if let tmpTitle = pageProtocol?.thSettingsPageTitle(), MKValid.isStringValid(tmpTitle) {
            title = tmpTitle
        }
        defaultTitle = title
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
extension MKLoRaSwiftTHSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 10
        }
        if showTemperature && section == 2 {
            return 10
        }
        if !showTemperature && showHumidity && section == 3 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftTHSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return showTemperature ? section2List.count : 0
        }
        if section == 3 {
            return showHumidity ? section3List.count : 0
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
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section3List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前cell所在的index
extension MKLoRaSwiftTHSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Function Switch
            pageProtocol?.functionSwitch = isOn
            let cellModel = section0List[0]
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
extension MKLoRaSwiftTHSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Sample Rate
            pageProtocol?.sampleRate = textValue
            let cellModel = section1List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}
