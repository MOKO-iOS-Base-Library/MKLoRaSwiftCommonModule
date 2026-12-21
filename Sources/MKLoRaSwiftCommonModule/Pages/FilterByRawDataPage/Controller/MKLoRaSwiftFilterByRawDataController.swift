//
//  MKLoRaSwiftFilterByRawDataController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFilterByRawDataController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFilterByRawDataPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// NormalTextCell, iBeacon/UID/URL/TLM/BXP-iBeacon
    private var section0List: [MKSwiftNormalTextCellModel] = []
    /// TextSwitchCell, BXP-DeviceInfo/ACC/T&H
    private var section1List: [MKSwiftTextSwitchCellModel] = []
    /// NormalTextCell, 原始数据类型（由 Protocol 决定）
    private var section2List: [MKSwiftNormalTextCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        loadSectionDatas()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDatasFromDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellStatus()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - cell status update (ON/OFF)

    private func updateCellStatus() {
        // section0: 5 个（iBeacon / UID / URL / TLM / BXP-iBeacon）
        section0List[0].rightMsg = (pageProtocol?.iBeacon ?? false) ? "ON" : "OFF"
        section0List[1].rightMsg = (pageProtocol?.uid ?? false) ? "ON" : "OFF"
        section0List[2].rightMsg = (pageProtocol?.url ?? false) ? "ON" : "OFF"
        section0List[3].rightMsg = (pageProtocol?.tlm ?? false) ? "ON" : "OFF"
        section0List[4].rightMsg = (pageProtocol?.bxpBeacon ?? false) ? "ON" : "OFF"

        // section1: 3 个开关
        section1List[0].isOn = pageProtocol?.bxpDeviceInfo ?? false
        section1List[1].isOn = pageProtocol?.bxpAcc ?? false
        section1List[2].isOn = pageProtocol?.bxpTH ?? false

        // section2: 由 Protocol 返回的 supportedTypes 决定
        let supportedTypes = pageProtocol?.supportedRawDataTypesForSection2() ?? []
        for i in 0..<min(section2List.count, supportedTypes.count) {
            let rawType = supportedTypes[i]
            section2List[i].rightMsg = isOn(for: rawType) ? "ON" : "OFF"
        }

        tableView.reloadData()
    }

    private func isOn(for rawType: MKLoRaSwiftFilterByRawDataType) -> Bool {
        switch rawType {
        case .bxpButton:
            return pageProtocol?.bxpButton ?? false
        case .bxpTag:
            return pageProtocol?.bxpTag ?? false
        case .pir:
            return pageProtocol?.pir ?? false
        case .tof:
            return pageProtocol?.tof ?? false
        case .nanoBeacon:
            return pageProtocol?.nanoBeacon ?? false
        case .other:
            return pageProtocol?.other ?? false
        default:
            return false
        }
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let titles = ["iBeacon", "Eddystone-UID", "Eddystone-URL", "Eddystone-TLM", "BXP-iBeacon"]
        for title in titles {
            let cellModel = MKSwiftNormalTextCellModel()
            cellModel.showRightIcon = true
            cellModel.leftMsg = title
            section0List.append(cellModel)
        }
    }

    private func loadSection1Datas() {
        let titles = ["BXP - Device Info", "BXP - ACC", "BXP - T&H"]
        for (i, title) in titles.enumerated() {
            let cellModel = MKSwiftTextSwitchCellModel()
            cellModel.index = i
            cellModel.msg = title
            section1List.append(cellModel)
        }
    }

    private func loadSection2Datas() {
        let supportedTypes = pageProtocol?.supportedRawDataTypesForSection2() ?? []
        for rawType in supportedTypes {
            let cellModel = MKSwiftNormalTextCellModel()
            cellModel.showRightIcon = true
            cellModel.leftMsg = typeTitle(for: rawType)
            section2List.append(cellModel)
        }
    }

    private func typeTitle(for rawType: MKLoRaSwiftFilterByRawDataType) -> String {
        switch rawType {
        case .bxpButton:
            return "BXP - Button"
        case .bxpTag:
            return "BXP - T&S"
        case .pir:
            return "MK - PIR"
        case .tof:
            return "BXP-TOF"
        case .nanoBeacon:
            return "NanoBeacon Info"
        case .other:
            return "Other"
        default:
            return "Unknown"
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = pageProtocol?.pageTitle ?? "Filter by Raw Data"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftFilterByRawDataController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            // section0: iBeacon / UID / URL / TLM / BXP-iBeacon
            let rawType: MKLoRaSwiftFilterByRawDataType
            switch indexPath.row {
            case 0:
                rawType = .iBeacon
            case 1:
                rawType = .eddystoneUID
            case 2:
                rawType = .eddystoneURL
            case 3:
                rawType = .eddystoneTLM
            case 4:
                rawType = .bxpBeacon
            default:
                return
            }
            pageProtocol?.pushFilterController(forRawType: rawType, navController: navigationController)
            return
        }
        if indexPath.section == 2 {
            // section2: 原始数据类型列表，由 Protocol 提供
            let supportedTypes = pageProtocol?.supportedRawDataTypesForSection2() ?? []
            if indexPath.row < supportedTypes.count {
                let rawType = supportedTypes[indexPath.row]
                pageProtocol?.pushFilterController(forRawType: rawType, navController: navigationController)
            }
            return
        }
        // section1 是开关，不响应 didSelect（由 delegate 处理）
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftFilterByRawDataController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        if section == 2 { return section2List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftFilterByRawDataController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.configBXPDeviceInfoStatus(isOn, sucBlock: { [weak self] in
                guard let self = self else { return }
                self.section1List[0].isOn = isOn
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(0, inSection: 1, with: .none)
            })
            return
        }
        if index == 1 {
            pageProtocol?.configBXPAccStatus(isOn, sucBlock: { [weak self] in
                guard let self = self else { return }
                self.section1List[1].isOn = isOn
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(1, inSection: 1, with: .none)
            })
            return
        }
        if index == 2 {
            pageProtocol?.configBXPTHStatus(isOn, sucBlock: { [weak self] in
                guard let self = self else { return }
                self.section1List[2].isOn = isOn
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(2, inSection: 1, with: .none)
            })
            return
        }
    }
}
