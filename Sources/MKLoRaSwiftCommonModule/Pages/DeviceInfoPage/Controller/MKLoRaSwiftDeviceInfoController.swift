//
//  MKLoRaSwiftDeviceInfoController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftDeviceInfoController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftDeviceInfoPageProtocol?

    /// 是否隐藏 Battery Consumption Information 入口，默认 false。
    /// 不支持电量消耗统计的产品在子类中置 true。
    public var hideBatteryConsumption: Bool = false

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []      // Software
    private var section1List: [MKSwiftDeviceInfoDfuCellModel] = []   // Firmware
    private var section2List: [MKSwiftNormalTextCellModel] = []      // Hardware
    private var section3List: [MKSwiftNormalTextCellModel] = []      // Battery Voltage
    private var section4List: [MKSwiftNormalTextCellModel] = []      // MAC / Product / Manufacture
    private var section5List: [MKSwiftNormalTextCellModel] = []      // Battery Consumption (optional)
    private var section6List: [MKSwiftNormalTextCellModel] = []      // Debugger Mode (optional)
    private var section7List: [MKSwiftNormalTextCellModel] = []      // Decoder Export (optional)

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    /// 进入 DFU 页面返回后不再读取数据
    private var isDfuModel: Bool = false

    deinit {
        if pageProtocol?.deviceInfoPageShouldObserveDFUNotification() == true {
            NotificationCenter.default.removeObserver(self)
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()

        // 三击手势 - Selftest 入口
        let gesture = UITapGestureRecognizer(target: self, action: #selector(handleTripleTap))
        gesture.numberOfTapsRequired = 3
        view.addGestureRecognizer(gesture)

        // 业务如果有 DFU 流程，监听通知
        guard let pageProtocol = pageProtocol,
              pageProtocol.deviceInfoPageShouldObserveDFUNotification() else {
            return
        }
        var notificationName = "mk_loraModule_deviceInfo_startDfuProcessNotification"
        if let customName = pageProtocol.deviceInfoPageStartDfuNotificationName(),
           MKValid.isStringValid(customName) {
            notificationName = customName
        }
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceStartDFUProcess),
                                               name: NSNotification.Name(notificationName),
                                               object: nil)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !isDfuModel {
            readDataFromDevice()
        }
        isDfuModel = false
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellDatas() {
        if let pageProtocol = pageProtocol {
            if MKValid.isStringValid(pageProtocol.software) {
                section0List[0].rightMsg = pageProtocol.software
            }
            if MKValid.isStringValid(pageProtocol.firmware) {
                section1List[0].rightMsg = pageProtocol.firmware
            }
            if MKValid.isStringValid(pageProtocol.hardware) {
                section2List[0].rightMsg = pageProtocol.hardware
            }
            if MKValid.isStringValid(pageProtocol.voltage) {
                var displayText: String?
                if let text = pageProtocol.deviceInfoPageVoltageDisplayText(),
                   MKValid.isStringValid(text) {
                    displayText = text
                }
                if !MKValid.isStringValid(displayText) {
                    displayText = pageProtocol.voltage + "mV"
                }
                section3List[0].rightMsg = displayText ?? ""
            }
            if MKValid.isStringValid(pageProtocol.macAddress) {
                section4List[0].rightMsg = pageProtocol.macAddress
            }
            if MKValid.isStringValid(pageProtocol.productMode) {
                section4List[1].rightMsg = pageProtocol.productMode
            }
            if MKValid.isStringValid(pageProtocol.manu) {
                section4List[2].rightMsg = pageProtocol.manu
            }

            // Cellular 专属字段（如果有）
            if let iccid = pageProtocol.iccid, MKValid.isStringValid(iccid) {
                let iccidModel = MKSwiftNormalTextCellModel()
                iccidModel.leftMsg = "ICCID"
                iccidModel.rightMsg = iccid
                section4List.append(iccidModel)
            }
            if let imei = pageProtocol.imei, MKValid.isStringValid(imei) {
                let imeiModel = MKSwiftNormalTextCellModel()
                imeiModel.leftMsg = "IMEI"
                imeiModel.rightMsg = imei
                section4List.append(imeiModel)
            }
        }

        tableView.reloadData()

        NotificationCenter.default.post(name: NSNotification.Name("mk_customUIModule_dismissPickView"),
                                        object: nil,
                                        userInfo: nil)
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()

        // section 对应 header（部分 section header height = 0）
        let sectionCount = 7 + (supportDecoderExport ? 1 : 0)
        for _ in 0..<sectionCount {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Software Version"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftDeviceInfoDfuCellModel()
        cellModel.index = 0
        cellModel.leftMsg = "Firmware Version"
        cellModel.rightButtonTitle = "DFU"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Hardware Version"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Battery Voltage"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "MAC Address"
        section4List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.leftMsg = "Product Model"
        section4List.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.leftMsg = "Manufacture"
        section4List.append(cellModel3)
    }

    private func loadSection5Datas() {
        guard !hideBatteryConsumption else { return }
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Battery Consumption Information"
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Debugger Mode"
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        guard supportDecoderExport else { return }
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Decoder Export"
        section7List.append(cellModel)
    }

    private var supportDecoderExport: Bool {
        pageProtocol?.supportDecoderExport ?? false
    }

    // MARK: - event

    /// Firmware 版本行（含 DFU 按钮）点击，交由业务 push DFU 页面
    private func handleFirmwareTap() {
        pageProtocol?.deviceInfoPageShouldHandleFirmwareTap()
    }

    @objc private func handleTripleTap() {
        pageProtocol?.deviceInfoPageDidTripleTap()
    }

    @objc private func deviceStartDFUProcess() {
        isDfuModel = true
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Information"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftDeviceInfoController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        // section0 / section3 / section4 / section5 / section6 有 header
        if section == 5 && hideBatteryConsumption {
            return 0
        }
        if section == 0 || section == 3 || section == 4 || section == 5 || section == 6 || section == 7 {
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
        guard let pageProtocol = pageProtocol else { return }

        // Firmware 行点击
        if indexPath.section == 1 && indexPath.row == 0 {
            handleFirmwareTap()
            return
        }

        // Battery Consumption Information
        if indexPath.section == 5 && indexPath.row == 0 {
            pageProtocol.deviceInfoPageDidSelectBatteryConsumption()
            return
        }

        // Debugger Mode
        if indexPath.section == 6 && indexPath.row == 0 {
            pageProtocol.deviceInfoPageDidSelectDebugger(withMacAddress: pageProtocol.macAddress)
            return
        }

        // Decoder Export
        if indexPath.section == 7 && indexPath.row == 0 {
            pageProtocol.deviceInfoPageDidSelectDecoderExport()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftDeviceInfoController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        7 + (supportDecoderExport ? 1 : 0)
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        if section == 2 { return section2List.count }
        if section == 3 { return section3List.count }
        if section == 4 { return section4List.count }
        if section == 5 { return section5List.count }
        if section == 6 { return section6List.count }
        if section == 7 { return section7List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        if indexPath.section == 0 {
            cell.dataModel = section0List[indexPath.row]
        } else if indexPath.section == 1 {
            // Firmware Version，右侧带DFU按钮
            let dfuCell = MKSwiftDeviceInfoDfuCell.initCellWithTableView(tableView)
            dfuCell.dataModel = section1List[indexPath.row]
            dfuCell.delegate = self
            return dfuCell
        } else if indexPath.section == 2 {
            cell.dataModel = section2List[indexPath.row]
        } else if indexPath.section == 3 {
            cell.dataModel = section3List[indexPath.row]
        } else if indexPath.section == 4 {
            cell.dataModel = section4List[indexPath.row]
        } else if indexPath.section == 5 {
            cell.dataModel = section5List[indexPath.row]
        } else if indexPath.section == 6 {
            cell.dataModel = section6List[indexPath.row]
        } else if indexPath.section == 7 {
            cell.dataModel = section7List[indexPath.row]
        }
        return cell
    }
}

// MARK: - MKSwiftDeviceInfoDfuCellDelegate
/// 用户点击了右侧DFU按钮
extension MKLoRaSwiftDeviceInfoController: MKSwiftDeviceInfoDfuCellDelegate {

    /// - Parameter index: cell所在序列号
    public func mk_textButtonCell_buttonAction(_ index: Int) {
        if index == 0 {
            // DFU，交给业务的didSelectRowAtIndexPath处理
            handleFirmwareTap()
        }
    }
}
