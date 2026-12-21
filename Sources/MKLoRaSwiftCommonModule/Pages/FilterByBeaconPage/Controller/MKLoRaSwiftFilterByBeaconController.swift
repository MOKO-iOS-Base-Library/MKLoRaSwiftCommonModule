//
//  MKLoRaSwiftFilterByBeaconController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFilterByBeaconController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFilterByBeaconPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []
    private var section1List: [MKSwiftFilterNormalTextFieldCellModel] = []
    private var section2List: [MKSwiftFilterBeaconCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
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

    private func configDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Setup succeed!")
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

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        if pageProtocol?.pageType == .beacon {
            cellModel.msg = "iBeacon"
        } else if pageProtocol?.pageType == .bxpBeacon {
            cellModel.msg = "BXP-iBeacon"
        } else if pageProtocol?.pageType == .bxpBeaconAcc {
            cellModel.msg = "BXP-iBeacon&ACC"
        }
        cellModel.isOn = pageProtocol?.isOn ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftFilterNormalTextFieldCellModel()
        cellModel.index = 0
        if pageProtocol?.pageType == .beacon {
            cellModel.msg = "iBeacon UUID"
        } else if pageProtocol?.pageType == .bxpBeacon {
            cellModel.msg = "BXP-iBeacon UUID"
        } else if pageProtocol?.pageType == .bxpBeaconAcc {
            cellModel.msg = "BXP-iBeacon&ACC UUID"
        }
        cellModel.textFieldType = .hexCharOnly
        cellModel.textPlaceholder = "0~16 Bytes"
        cellModel.textFieldValue = pageProtocol?.uuid ?? ""
        cellModel.maxLength = 32
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftFilterBeaconCellModel()
        cellModel1.index = 0
        cellModel1.minValue = pageProtocol?.minMajor ?? ""
        cellModel1.maxValue = pageProtocol?.maxMajor ?? ""
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftFilterBeaconCellModel()
        cellModel2.index = 1
        cellModel2.minValue = pageProtocol?.minMinor ?? ""
        cellModel2.maxValue = pageProtocol?.maxMinor ?? ""
        section2List.append(cellModel2)

        if pageProtocol?.pageType == .beacon {
            cellModel1.msg = "iBeacon Major"
            cellModel2.msg = "iBeacon Minor"
        } else if pageProtocol?.pageType == .bxpBeacon {
            cellModel1.msg = "BXP-iBeacon Major"
            cellModel2.msg = "BXP-iBeacon Minor"
        } else if pageProtocol?.pageType == .bxpBeaconAcc {
            cellModel1.msg = "BXP-iBeacon&ACC Major"
            cellModel2.msg = "BXP-iBeacon&ACC Minor"
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = pageProtocol?.pageTitle ?? ""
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
extension MKLoRaSwiftFilterByBeaconController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 44.0
        }
        return 70.0
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftFilterByBeaconController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        3
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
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
            let cell = MKSwiftFilterNormalTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftFilterBeaconCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前cell所在的index
extension MKLoRaSwiftFilterByBeaconController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.isOn = isOn
            section0List[0].isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftFilterNormalTextFieldCellDelegate
extension MKLoRaSwiftFilterByBeaconController: MKSwiftFilterNormalTextFieldCellDelegate {

    public func mk_filterNormalTextFieldValueChanged(_ text: String, index: Int) {
        if index == 0 {
            //iBeacon UUID
            pageProtocol?.uuid = text
            section1List[0].textFieldValue = text
            return
        }
    }
}

// MARK: - MKSwiftFilterBeaconCellDelegate
extension MKLoRaSwiftFilterByBeaconController: MKSwiftFilterBeaconCellDelegate {

    public func mk_beaconMinValueChanged(_ value: String, index: Int) {
        let cellModel = section2List[index]
        cellModel.minValue = value
        if index == 0 {
            //Major
            pageProtocol?.minMajor = value
            return
        }
        if index == 1 {
            //Minor
            pageProtocol?.minMinor = value
            return
        }
    }

    public func mk_beaconMaxValueChanged(_ value: String, index: Int) {
        let cellModel = section2List[index]
        cellModel.maxValue = value
        if index == 0 {
            //Major
            pageProtocol?.maxMajor = value
            return
        }
        if index == 1 {
            //Minor
            pageProtocol?.maxMinor = value
            return
        }
    }
}
