//
//  MKLoRaSwiftPeriodicScanController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftPeriodicScanController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftPeriodicScanPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftTextFieldCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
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
        dataList.removeAll()

        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Bluetooth Scan Duration"
        cellModel1.msgFont = MKFont.font(13)
        cellModel1.textFieldValue = pageProtocol?.scanDuration ?? ""
        cellModel1.textPlaceholder = "3 ~ 65535"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 5
        cellModel1.unit = "s"
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Bluetooth Scan Interval"
        cellModel2.msgFont = MKFont.font(13)
        cellModel2.textFieldValue = pageProtocol?.scanInterval ?? ""
        cellModel2.textPlaceholder = "3 ~ 65535"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 5
        cellModel2.unit = "s"
        cellModel2.noteMsg = "*The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration."
        cellModel2.noteMsgColor = MKColor.rgb(105, 105, 105)
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Report Interval"
        cellModel3.msgFont = MKFont.font(13)
        cellModel3.textFieldValue = pageProtocol?.reportInterval ?? ""
        cellModel3.textPlaceholder = "3 ~ 65535"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.maxLength = 5
        cellModel3.unit = "s"
        cellModel3.noteMsg = "*The Report Interval shouldn't be less than Bluetooth Scan Interval."
        cellModel3.noteMsgColor = MKColor.rgb(105, 105, 105)
        dataList.append(cellModel3)

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Periodic Scan & Periodic Report"
        setNavTitleFont(MKFont.font(12))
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
extension MKLoRaSwiftPeriodicScanController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        dataList[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftPeriodicScanController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField 内容发送改变时的回调事件
extension MKLoRaSwiftPeriodicScanController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        switch index {
        case 0:
            // Bluetooth Scan Duration
            pageProtocol?.scanDuration = textValue
            dataList[0].textFieldValue = textValue
        case 1:
            // Bluetooth Scan Interval
            pageProtocol?.scanInterval = textValue
            dataList[1].textFieldValue = textValue
        case 2:
            // Report Interval
            pageProtocol?.reportInterval = textValue
            dataList[2].textFieldValue = textValue
        default:
            break
        }
    }
}
