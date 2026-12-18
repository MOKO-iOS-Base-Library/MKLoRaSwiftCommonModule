//
//  MKLoRaSwiftApplicationController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftApplicationController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftApplicationPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var multicaseList: [MKSwiftSettingTextCellModel] = []
    private var section0List: [MKSwiftSettingTextCellModel] = []
    private var section1List: [MKSwiftTextFieldCellModel] = []
    private var section2List: [MKSwiftTextFieldCellModel] = []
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

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadMulticaseDatas()
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        let sectionCount = 3 + (hasMulticaseSection ? 1 : 0)
        for _ in 0..<sectionCount {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }
        tableView.reloadData()
    }

    private func loadMulticaseDatas() {
        guard hasMulticaseSection else { return }
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = multicaseGroupTitle
        multicaseList.append(cellModel)
    }

    private func loadSection0Datas() {
        guard !hideMessageType else { return }
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "Message Type Settings"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Time Sync Interval"
        cellModel.textPlaceholder = "0~255"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 3
        cellModel.unit = "H"
        cellModel.textFieldValue = pageProtocol?.timeSyncInterval ?? ""
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 1
        cellModel.msg = checkIntervalTitle
        cellModel.textPlaceholder = checkIntervalPlaceholder
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 3
        cellModel.unit = checkIntervalUnit
        cellModel.textFieldValue = pageProtocol?.checkInterval ?? ""
        section2List.append(cellModel)
    }

    // MARK: - optional protocol

    private var hasMulticaseSection: Bool {
        pageProtocol?.showMulticaseGroup ?? false
    }

    private var multicaseGroupTitle: String {
        let value = pageProtocol?.multicaseGroupTitle ?? ""
        return MKValid.isStringValid(value) ? value : "Multicase Group"
    }

    private var hideMessageType: Bool {
        pageProtocol?.hideMessageType ?? false
    }

    private var checkIntervalTitle: String {
        let value = pageProtocol?.checkIntervalTitle ?? ""
        return MKValid.isStringValid(value) ? value : "Network Interval"
    }

    private var checkIntervalPlaceholder: String {
        let value = pageProtocol?.checkIntervalPlaceholder ?? ""
        return MKValid.isStringValid(value) ? value : "0~255"
    }

    private var checkIntervalUnit: String {
        let value = pageProtocol?.checkIntervalUnit ?? ""
        return MKValid.isStringValid(value) ? value : "H"
    }

    private func sectionListWithIndex(_ section: Int) -> [Any] {
        var index = section
        if hasMulticaseSection {
            if index == 0 {
                return multicaseList
            }
            index -= 1
        }
        if index == 0 {
            return section0List
        }
        if index == 1 {
            return section1List
        }
        if index == 2 {
            return section2List
        }
        return []
    }

    // MARK: - Subclass Override

    /// Message Type Settings 行点击后的跳转
    /// 默认交给 pageProtocol 处理，子类可以 override 实现自己的跳转
    open func pushToMessageTypePage() {
        pageProtocol?.pushToMessageTypePage(from: self)
    }

    /// Multicase Group 行点击后的跳转
    /// 默认交给 pageProtocol 处理，子类可以 override 实现自己的跳转
    open func pushToMulticaseGroupPage() {
        pageProtocol?.pushToMulticaseGroupPage(from: self)
    }

    // MARK: - UI

    private func loadSubViews() {
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        defaultTitle = "Application Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftApplicationController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if sectionListWithIndex(section).isEmpty {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        if section < headerList.count {
            header.headerModel = headerList[section]
        }
        return header
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if hasMulticaseSection && indexPath.section == 0 && indexPath.row == 0 {
            pushToMulticaseGroupPage()
            return
        }
        let messageTypeSection = (hasMulticaseSection ? 1 : 0)
        if indexPath.section == messageTypeSection && indexPath.row == 0 {
            pushToMessageTypePage()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftApplicationController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sectionListWithIndex(section).count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellModel = sectionListWithIndex(indexPath.section)[indexPath.row]
        if let cellModel = cellModel as? MKSwiftSettingTextCellModel {
            let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
            cell.dataModel = cellModel
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = cellModel as? MKSwiftTextFieldCellModel
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftApplicationController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            if let cellModel = section1List.first {
                cellModel.textFieldValue = textValue
            }
            pageProtocol?.timeSyncInterval = textValue
            return
        }
        if index == 1 {
            if let cellModel = section2List.first {
                cellModel.textFieldValue = textValue
            }
            pageProtocol?.checkInterval = textValue
            return
        }
    }
}
