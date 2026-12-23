//
//  MKLoRaSwiftSettingController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftSettingController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftSettingPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []      // LoRaWAN Mode
    private var otaaDataList: [MKSwiftTextFieldCellModel] = []
    private var abpDataList: [MKSwiftTextFieldCellModel] = []
    private var section2List: [MKSwiftTextButtonCellModel] = []      // Region/Subnet
    private var optionsList0: [MKLoRaSwiftAdvancedSettingCellModel] = []
    private var optionsList1: [MKLoRaSwiftSettingCHCellModel] = []   // CH
    private var optionsList2: [MKSwiftTextSwitchCellModel] = []      // Duty-cycle
    private var optionsList3: [MKSwiftTextButtonCellModel] = []      // DR For Join
    private var optionsList4: [MKSwiftNormalTextCellModel] = []      // Uplink Strategy
    private var optionsList5: [MKSwiftTextSwitchCellModel] = []      // ADR
    private var optionsList6: [MKSwiftTextButtonCellModel] = []      // Transmissions
    private var optionsList7: [MKLoRaSwiftSettingCHCellModel] = []   // DR For Payload
    private var optionsList8: [MKSwiftTextButtonCellModel] = []      // Max retransmission times
    private var optionsList9: [MKSwiftTextFieldCellModel] = []       // ADR_ACK_LIMIT / ADR_ACK_DELAY
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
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

    // MARK: - private method

    /// 设置项显隐统一按标准 region 值判断，避免简化 region 值命中原通用值
    private var canonicalRegion: Int {
        pageProtocol?.canonicalRegion() ?? 0
    }

    private func regionValueChanged() {
        pageProtocol?.configAdvanceSettingDefaultParams()
        //CH
        if let cellModel = optionsList1.first {
            cellModel.chLowValueList = pageProtocol?.CHLValueList() ?? []
            cellModel.chLowIndex = getCurrentCHLIndex()
            cellModel.chHighValueList = pageProtocol?.CHHValueList() ?? []
            cellModel.chHighIndex = getCurrentCHHIndex()
        }
        //Duty-cycle
        if let dutyModel = optionsList2.first {
            dutyModel.isOn = pageProtocol?.dutyIsOn ?? false
        }
        //DR For Join
        if let joinModel = optionsList3.first {
            joinModel.dataListIndex = pageProtocol?.join ?? 0
            joinModel.dataList = pageProtocol?.DRValueList() ?? []
        }
        //ADR
        if let adrModel = optionsList5.first {
            adrModel.isOn = pageProtocol?.adrIsOn ?? false
        }
        //DR For Payload
        if let drModel = optionsList7.first {
            drModel.chLowValueList = pageProtocol?.DRLValueList() ?? []
            drModel.chLowIndex = getCurrentDRLIndex()
            drModel.chHighValueList = pageProtocol?.DRHValueList() ?? []
            drModel.chHighIndex = getCurrentDRHIndex()
        }

        tableView.reloadData()
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadABPDatas()
        loadOTAADatas()
        loadSection2Datas()

        guard pageProtocol?.needAdvanceSetting ?? false else {
            for _ in 0..<3 {
                headerList.append(MKSwiftTableSectionLineHeaderModel())
            }
            tableView.reloadData()
            return
        }

        loadOptionsList0()
        loadOptionsList1()
        loadOptionsList2()
        loadOptionsList3()
        loadOptionsList4()
        loadOptionsList5()
        loadOptionsList6()
        loadOptionsList7()
        loadOptionsList8()
        loadOptionsList9()

        //底部需要高级设置
        let sections = (pageProtocol?.advancedStatus ?? false) ? 13 : 4
        for _ in 0..<sections {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    // MARK: - 加载上面那个列表

    private func loadSection0Datas() {
        let modeModel = MKSwiftTextButtonCellModel()
        modeModel.index = 0
        modeModel.msg = "LoRaWAN Mode"
        modeModel.dataList = ["ABP", "OTAA"]
        modeModel.dataListIndex = (pageProtocol?.modem ?? 1) - 1
        modeModel.buttonLabelFont = MKFont.font(13)
        section0List.append(modeModel)
    }

    private func loadABPDatas() {
        let devEUIModel = MKSwiftTextFieldCellModel()
        devEUIModel.index = 0
        devEUIModel.msg = "DevEUI"
        devEUIModel.textFieldTextFont = MKFont.font(13)
        devEUIModel.textFieldType = .hexCharOnly
        devEUIModel.clearButtonMode = .always
        devEUIModel.maxLength = 16
        devEUIModel.textFieldValue = pageProtocol?.devEUI ?? ""
        abpDataList.append(devEUIModel)

        let appEUIModel = MKSwiftTextFieldCellModel()
        appEUIModel.index = 1
        appEUIModel.msg = "AppEUI"
        appEUIModel.textFieldTextFont = MKFont.font(13)
        appEUIModel.textFieldType = .hexCharOnly
        appEUIModel.clearButtonMode = .always
        appEUIModel.maxLength = 16
        appEUIModel.textFieldValue = pageProtocol?.appEUI ?? ""
        abpDataList.append(appEUIModel)

        let devAddrModel = MKSwiftTextFieldCellModel()
        devAddrModel.index = 2
        devAddrModel.msg = "DevAddr"
        devAddrModel.textFieldTextFont = MKFont.font(13)
        devAddrModel.textFieldType = .hexCharOnly
        devAddrModel.clearButtonMode = .always
        devAddrModel.maxLength = 8
        devAddrModel.textFieldValue = pageProtocol?.devAddr ?? ""
        abpDataList.append(devAddrModel)

        let appSkeyModel = MKSwiftTextFieldCellModel()
        appSkeyModel.index = 3
        appSkeyModel.msg = "AppSkey"
        appSkeyModel.textFieldTextFont = MKFont.font(13)
        appSkeyModel.textFieldType = .hexCharOnly
        appSkeyModel.clearButtonMode = .always
        appSkeyModel.maxLength = 32
        appSkeyModel.textFieldValue = pageProtocol?.appSKey ?? ""
        abpDataList.append(appSkeyModel)

        let nwkSkeyModel = MKSwiftTextFieldCellModel()
        nwkSkeyModel.index = 4
        nwkSkeyModel.msg = "NwkSkey"
        nwkSkeyModel.textFieldTextFont = MKFont.font(13)
        nwkSkeyModel.textFieldType = .hexCharOnly
        nwkSkeyModel.clearButtonMode = .always
        nwkSkeyModel.maxLength = 32
        nwkSkeyModel.textFieldValue = pageProtocol?.nwkSKey ?? ""
        abpDataList.append(nwkSkeyModel)
    }

    private func loadOTAADatas() {
        let devEUIModel = MKSwiftTextFieldCellModel()
        devEUIModel.index = 0
        devEUIModel.msg = "DevEUI"
        devEUIModel.textFieldTextFont = MKFont.font(13)
        devEUIModel.textFieldType = .hexCharOnly
        devEUIModel.clearButtonMode = .always
        devEUIModel.maxLength = 16
        devEUIModel.textFieldValue = pageProtocol?.devEUI ?? ""
        otaaDataList.append(devEUIModel)

        let appEUIModel = MKSwiftTextFieldCellModel()
        appEUIModel.index = 1
        appEUIModel.msg = "AppEUI"
        appEUIModel.textFieldTextFont = MKFont.font(13)
        appEUIModel.textFieldType = .hexCharOnly
        appEUIModel.clearButtonMode = .always
        appEUIModel.maxLength = 16
        appEUIModel.textFieldValue = pageProtocol?.appEUI ?? ""
        otaaDataList.append(appEUIModel)

        let appKeyModel = MKSwiftTextFieldCellModel()
        appKeyModel.index = 5
        appKeyModel.msg = "AppKey"
        appKeyModel.textFieldTextFont = MKFont.font(13)
        appKeyModel.textFieldType = .hexCharOnly
        appKeyModel.clearButtonMode = .always
        appKeyModel.maxLength = 32
        appKeyModel.textFieldValue = pageProtocol?.appKey ?? ""
        otaaDataList.append(appKeyModel)
    }

    private func loadSection2Datas() {
        let regionModel = MKSwiftTextButtonCellModel()
        regionModel.index = 1
        regionModel.msg = "Region/Subnet"
        regionModel.dataList = pageProtocol?.regionList() ?? []
        regionModel.buttonLabelFont = MKFont.font(13)
        regionModel.dataListIndex = pageProtocol?.regionListIndex() ?? 0
        section2List.append(regionModel)
    }

    // MARK: - 加载底部列表

    private func loadOptionsList0() {
        let cellModel = MKLoRaSwiftAdvancedSettingCellModel()
        cellModel.isOn = pageProtocol?.advancedStatus ?? false
        optionsList0.append(cellModel)
    }

    private func loadOptionsList1() {
        let cellModel = MKLoRaSwiftSettingCHCellModel()
        cellModel.index = 0
        cellModel.msg = "CH"
        cellModel.noteMsg = pageProtocol?.CHNoteMsg() ?? "*It is only used for US915,AU915"
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.chLowValueList = pageProtocol?.CHLValueList() ?? []
        cellModel.chLowIndex = getCurrentCHLIndex()
        cellModel.chHighValueList = pageProtocol?.CHHValueList() ?? []
        cellModel.chHighIndex = getCurrentCHHIndex()
        optionsList1.append(cellModel)
    }

    private func loadOptionsList2() {
        let dutyModel = MKSwiftTextSwitchCellModel()
        dutyModel.index = 0
        dutyModel.msg = "Duty-cycle"
        dutyModel.noteMsg = pageProtocol?.dutyCycleNoteMsg() ?? "*It is only used for EU868 and RU864. Off: The uplink report interval will not be limit by region freqency. On:The uplink report interval will be limit by region freqency."
        dutyModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        dutyModel.isOn = pageProtocol?.dutyIsOn ?? false
        optionsList2.append(dutyModel)
    }

    private func loadOptionsList3() {
        let joinModel = MKSwiftTextButtonCellModel()
        joinModel.index = 4
        joinModel.msg = "DR For Join"
        joinModel.dataList = pageProtocol?.DRValueList() ?? []
        joinModel.buttonLabelFont = MKFont.font(13)
        joinModel.dataListIndex = pageProtocol?.join ?? 0
        joinModel.noteMsg = pageProtocol?.DRForJoinNoteMsg() ?? "*It is only used for EU868,KR920, IN865, RU864."
        joinModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        optionsList3.append(joinModel)
    }

    private func loadOptionsList4() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Uplink Strategy"
        optionsList4.append(cellModel)
    }

    private func loadOptionsList5() {
        let adrModel = MKSwiftTextSwitchCellModel()
        adrModel.index = 1
        adrModel.msg = "ADR"
        adrModel.isOn = pageProtocol?.adrIsOn ?? false
        optionsList5.append(adrModel)
    }

    private func loadOptionsList6() {
        let transmissionModel = MKSwiftTextButtonCellModel()
        transmissionModel.index = 5
        transmissionModel.msg = "Transmissions"
        transmissionModel.dataList = ["1", "2"]
        transmissionModel.buttonLabelFont = MKFont.font(13)
        optionsList6.append(transmissionModel)
    }

    private func loadOptionsList7() {
        let cellModel = MKLoRaSwiftSettingCHCellModel()
        cellModel.index = 1
        cellModel.msg = "DR For Payload"
        cellModel.chLowValueList = pageProtocol?.DRLValueList() ?? []
        cellModel.chLowIndex = getCurrentDRLIndex()
        cellModel.chHighValueList = pageProtocol?.DRHValueList() ?? []
        cellModel.chHighIndex = getCurrentDRHIndex()
        optionsList7.append(cellModel)
    }

    private func loadOptionsList8() {
        let retransmissionModel = MKSwiftTextButtonCellModel()
        retransmissionModel.index = 6
        retransmissionModel.msg = "Max retransmission times"
        retransmissionModel.dataList = ["0", "1", "2", "3"]
        retransmissionModel.buttonLabelFont = MKFont.font(13)
        optionsList8.append(retransmissionModel)
    }

    private func loadOptionsList9() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 6
        cellModel1.msg = "ADR_ACK_LIMIT"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textPlaceholder = "1-255"
        cellModel1.maxLength = 3
        cellModel1.textFieldValue = pageProtocol?.ackLimit ?? ""
        optionsList9.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 7
        cellModel2.msg = "ADR_ACK_DELAY"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textPlaceholder = "1-255"
        cellModel2.maxLength = 3
        cellModel2.textFieldValue = pageProtocol?.ackDelay ?? ""
        optionsList9.append(cellModel2)
    }

    private func getCurrentCHLIndex() -> Int {
        let valueList = pageProtocol?.CHLValueList() ?? []
        var index = 0
        for (i, value) in valueList.enumerated() where Int(value) == pageProtocol?.CHL {
            index = i
            break
        }
        return index
    }

    private func getCurrentCHHIndex() -> Int {
        let valueList = pageProtocol?.CHHValueList() ?? []
        var index = 0
        for (i, value) in valueList.enumerated() where Int(value) == pageProtocol?.CHH {
            index = i
            break
        }
        return index
    }

    private func getCurrentDRLIndex() -> Int {
        let valueList = pageProtocol?.DRLValueList() ?? []
        var index = 0
        for (i, value) in valueList.enumerated() where Int(value) == pageProtocol?.DRL {
            index = i
            break
        }
        return index
    }

    private func getCurrentDRHIndex() -> Int {
        let valueList = pageProtocol?.DRHValueList() ?? []
        var index = 0
        for (i, value) in valueList.enumerated() where Int(value) == pageProtocol?.DRH {
            index = i
            break
        }
        return index
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Connection Settings"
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
extension MKLoRaSwiftSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        //底部需要高级设置
        if indexPath.section == 3 {
            //Advanced Setting
            return 80
        }
        if indexPath.section == 4 {
            //CH
            return optionsList1[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 5 {
            //Duty-cycle
            return optionsList2[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 6 {
            //DR For Join
            return optionsList3[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 2 || section == 7 || section == 12 {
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
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            if pageProtocol?.modem == 1 {
                //ABP
                return abpDataList.count
            }
            if pageProtocol?.modem == 2 {
                //OTAA
                return otaaDataList.count
            }
        }
        if section == 2 {
            return section2List.count
        }
        //存在高级设置选项
        if section == 3 {
            return optionsList0.count
        }
        if !(pageProtocol?.advancedStatus ?? false) {
            //高级选项开关关闭状态
            return 0
        }
        let region = canonicalRegion
        if section == 4 {
            //CH: AU915、CN470、US915
            if region == 1 || region == 2 || region == 8 {
                return optionsList1.count
            }
            return 0
        }
        if section == 5 {
            //Duty-cycle: CN779、EU433、EU868、RU864
            if region == 3 || region == 4 || region == 5 || region == 9 {
                return optionsList2.count
            }
            return 0
        }
        if section == 6 {
            //DR For Join: CN470、CN779、EU433、EU868、KR920、IN865、RU864
            if region == 2 || region == 3 || region == 4 || region == 5
                || region == 6 || region == 7 || region == 9 {
                return optionsList3.count
            }
            return 0
        }
        if section == 7 {
            //Uplink  Strategy
            return optionsList4.count
        }
        if section == 8 {
            //ADR
            return optionsList5.count
        }
        if section == 9 {
            //Transmissions
            return 0
        }
        if section == 10 {
            //DR For Payload
            return ((pageProtocol?.adrIsOn ?? false) ? 0 : optionsList7.count)
        }
        if section == 11 {
            //Max retransmission times
            return 0
        }
        if section == 12 {
            //ADR_ACK_LIMIT、ADR_ACK_DELAY
            return optionsList9.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            //LoRaWAN Mode
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            //Dev
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = (pageProtocol?.modem == 1) ? abpDataList[indexPath.row] : otaaDataList[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            //Region/Subnet
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            //Advanced Setting(Optional)
            let cell = MKLoRaSwiftAdvancedSettingCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList0[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            //CH
            let cell = MKLoRaSwiftSettingCHCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList1[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            //Duty-cycle
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList2[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            //DR For Join
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList3[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 7 {
            //Uplink  Strategy
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList4[indexPath.row]
            return cell
        }
        if indexPath.section == 8 {
            //ADR
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList5[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 9 {
            //Transmissions
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList6[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 10 {
            //DR For Payload
            let cell = MKLoRaSwiftSettingCHCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList7[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 11 {
            //Max retransmission times
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList8[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = optionsList9[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftSettingController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //modem
            pageProtocol?.modem = (dataListIndex + 1)
            section0List[0].dataListIndex = dataListIndex
            tableView.mk_reloadSection(1, with: .none)
            return
        }
        if index == 1 {
            //region
            pageProtocol?.region = dataListIndex
            section2List[0].dataListIndex = dataListIndex
            //刷新了region，如果当前是存在高级设置的，需要同步更新所有的高级设置
            if pageProtocol?.needAdvanceSetting ?? false {
                regionValueChanged()
            }
            return
        }
        if index == 3 {
            //message type
            guard section2List.count > 1 else { return }
            section2List[1].dataListIndex = dataListIndex
            if !(pageProtocol?.advancedStatus ?? false) {
                //高级设置开关状态关闭
                return
            }
            //高级设置开关状态打开,Max retransmission times: 数据重传次数，当message type设置为 confirmed 时，此项才显示，否则隐藏
            tableView.mk_reloadSection(11, with: .none)
            return
        }
        if index == 4 {
            //DR For Join
            pageProtocol?.join = dataListIndex
            optionsList3[0].dataListIndex = dataListIndex
            return
        }
        if index == 5 {
            //Transmissions
            optionsList6[0].dataListIndex = dataListIndex
            return
        }
        if index == 6 {
            //Max retransmission times
            optionsList8[0].dataListIndex = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftSettingController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 5 {
            //AppKey
            pageProtocol?.appKey = textValue
            if otaaDataList.count > 2 {
                otaaDataList[2].textFieldValue = pageProtocol?.appKey ?? ""
            }
            return
        }
        if index == 6 {
            //ADR_ACK_LIMIT
            pageProtocol?.ackLimit = textValue
            if let cellModel = optionsList9.first {
                cellModel.textFieldValue = pageProtocol?.ackLimit ?? ""
            }
            return
        }
        if index == 7 {
            //ADR_ACK_DELAY
            pageProtocol?.ackDelay = textValue
            if optionsList9.count > 1 {
                optionsList9[1].textFieldValue = pageProtocol?.ackDelay ?? ""
            }
            return
        }
        if index < abpDataList.count {
            abpDataList[index].textFieldValue = textValue
        }
        if index == 0 {
            //DevEUI
            pageProtocol?.devEUI = textValue
            if let devEUIModel2 = otaaDataList.first {
                devEUIModel2.textFieldValue = pageProtocol?.devEUI ?? ""
            }
            return
        }
        if index == 1 {
            //AppEUI
            pageProtocol?.appEUI = textValue
            if otaaDataList.count > 1 {
                otaaDataList[1].textFieldValue = pageProtocol?.appEUI ?? ""
            }
            return
        }
        if index == 2 {
            //DevAddr
            pageProtocol?.devAddr = textValue
            return
        }
        if index == 3 {
            //AppSkey
            pageProtocol?.appSKey = textValue
            return
        }
        if index == 4 {
            //NwkSkey
            pageProtocol?.nwkSKey = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Duty-cycle
            pageProtocol?.dutyIsOn = isOn
            if let dutyModel = optionsList2.first {
                dutyModel.isOn = pageProtocol?.dutyIsOn ?? false
            }
            return
        }
        if index == 1 {
            //ADR
            pageProtocol?.adrIsOn = isOn
            if let adrModel = optionsList5.first {
                adrModel.isOn = pageProtocol?.adrIsOn ?? false
            }
            //ADR关闭状态才能显示DR For Payload
            tableView.reloadData()
            return
        }
    }
}

// MARK: - MKLoRaSwiftSettingCHCellDelegate
extension MKLoRaSwiftSettingController: MKLoRaSwiftSettingCHCellDelegate {

    public func mk_loraSettingCHHighValueChanged(_ value: String, chHighIndex: Int, cellIndex: Int) {
        if cellIndex == 0 {
            //CH
            pageProtocol?.CHH = Int(value) ?? 0
            if let cellModel = optionsList1.first {
                cellModel.chHighIndex = chHighIndex
                cellModel.chLowValueList = pageProtocol?.CHLValueList() ?? []
            }
            return
        }
        if cellIndex == 1 {
            //DR For Payload
            pageProtocol?.DRH = Int(value) ?? 0
            guard let cellModel = optionsList7.first else { return }
            cellModel.chHighIndex = chHighIndex
            cellModel.chLowValueList = pageProtocol?.DRLValueList() ?? []

            if (pageProtocol?.DRH ?? 0) < (pageProtocol?.DRL ?? 0) {
                cellModel.chLowIndex = cellModel.chLowValueList.count - 1
                pageProtocol?.DRL = pageProtocol?.DRH
            }
            cellModel.chLowIndex = getCurrentDRLIndex()

            tableView.mk_reloadSection(10, with: .none)
            return
        }
    }

    public func mk_loraSettingCHLowValueChanged(_ value: String, chLowIndex: Int, cellIndex: Int) {
        if cellIndex == 0 {
            //CH
            pageProtocol?.CHL = Int(value) ?? 0
            if let cellModel = optionsList1.first {
                cellModel.chLowIndex = chLowIndex
                cellModel.chHighValueList = pageProtocol?.CHHValueList() ?? []
            }
            return
        }
        if cellIndex == 1 {
            //DR For Payload
            pageProtocol?.DRL = Int(value) ?? 0
            guard let cellModel = optionsList7.first else { return }
            cellModel.chLowIndex = chLowIndex
            cellModel.chHighValueList = pageProtocol?.DRHValueList() ?? []

            if (pageProtocol?.DRH ?? 0) < (pageProtocol?.DRL ?? 0) {
                cellModel.chHighIndex = 0
                pageProtocol?.DRH = pageProtocol?.DRL
            }
            cellModel.chHighIndex = getCurrentDRHIndex()

            tableView.mk_reloadSection(10, with: .none)
            return
        }
    }
}

// MARK: - MKLoRaSwiftAdvancedSettingCellDelegate
extension MKLoRaSwiftSettingController: MKLoRaSwiftAdvancedSettingCellDelegate {

    public func mk_loraSettingAdvanceCellSwitchStatusChanged(_ isOn: Bool) {
        pageProtocol?.advancedStatus = isOn
        if let cellModel = optionsList0.first {
            cellModel.isOn = isOn
        }

        headerList.removeAll()

        let sections = (pageProtocol?.advancedStatus ?? false) ? 13 : 4
        for _ in 0..<sections {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }
}
