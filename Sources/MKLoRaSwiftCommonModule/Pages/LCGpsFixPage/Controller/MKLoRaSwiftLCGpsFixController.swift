//
//  MKLoRaSwiftLCGpsFixController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftLCGpsFixController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftLCGpsFixPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftTextFieldCellModel] = []

    private var switchList: [MKSwiftTextSwitchCellModel] = []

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

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        if supportsExtrmeMode {
            loadSection1Datas()
        }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Positioning Timeout"
        cellModel1.textFieldValue = pageProtocol?.timeout ?? ""
        if let rangeText = pageProtocol?.timeoutRangeText, MKValid.isStringValid(rangeText) {
            cellModel1.textPlaceholder = rangeText
        } else {
            cellModel1.textPlaceholder = "30 ~ 600"
        }
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.unit = "s"
        cellModel1.maxLength = 3
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "PDOP"
        cellModel2.textFieldValue = pageProtocol?.pdop ?? ""
        if let rangeText = pageProtocol?.pdopRangeText, MKValid.isStringValid(rangeText) {
            cellModel2.textPlaceholder = rangeText
        } else {
            cellModel2.textPlaceholder = "5 ~ 100"
        }
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = "x0.1"
        cellModel2.maxLength = 3
        dataList.append(cellModel2)

        guard let duration = pageProtocol?.duration else {
            return
        }
        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Extra Positioning Duration"
        cellModel3.textFieldValue = duration
        if let rangeText = pageProtocol?.durationRangeText, MKValid.isStringValid(rangeText) {
            cellModel3.textPlaceholder = rangeText
        } else {
            cellModel3.textPlaceholder = "30 ~ 600"
        }
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.unit = "s"
        cellModel3.maxLength = 3
        dataList.append(cellModel3)
    }

    private func loadSection1Datas() {
        var title = "Extrme Mode"
        if let extrmeModeTitle = pageProtocol?.extrmeModeTitle, MKValid.isStringValid(extrmeModeTitle) {
            title = extrmeModeTitle
        }
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = title
        cellModel.isOn = pageProtocol?.extrmeMode ?? false
        switchList.append(cellModel)
    }

    // MARK: - getter

    private var supportsExtrmeMode: Bool {
        pageProtocol?.extrmeMode != nil
    }

    // MARK: - Subclass Override

    /// 子类 override 提供右侧保存图标
    open func rightButtonImage() -> UIImage? {
        nil
    }

    // MARK: - UI

    private func loadSubViews() {
        let saveIcon = pageProtocol?.lcGpsFixPageSaveIcon()
            ?? rightButtonImage()
            ?? MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon")
        rightButton.setImage(saveIcon, for: .normal)
        defaultTitle = "GPS Fix"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftLCGpsFixController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftLCGpsFixController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        supportsExtrmeMode ? 2 : 1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return dataList.count
        }
        return switchList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 1 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = switchList[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftLCGpsFixController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            pageProtocol?.timeout = textValue
            dataList[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            pageProtocol?.pdop = textValue
            dataList[1].textFieldValue = textValue
            return
        }
        if index == 2 {
            pageProtocol?.duration = textValue
            dataList[2].textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftLCGpsFixController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.extrmeMode = isOn
            switchList[0].isOn = isOn
            return
        }
    }
}
