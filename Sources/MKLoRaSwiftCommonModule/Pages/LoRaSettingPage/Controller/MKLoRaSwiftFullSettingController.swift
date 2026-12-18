//
//  MKLoRaSwiftFullSettingController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFullSettingController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFullSettingPageProtocol?

    public init(pageProtocol: MKLoRaSwiftFullSettingPageProtocol) {
        self.pageProtocol = pageProtocol
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        if !isStandaloneSetting {
            tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        }
        return tableView
    }()

    /// LoRaWAN Mode
    private var section0List: [MKSwiftTextButtonCellModel] = []
    private var otaaDataList: [MKSwiftTextFieldCellModel] = []
    private var abpDataList: [MKSwiftTextFieldCellModel] = []
    /// mokoDevEUI
    private var section1List: [MKLoRaSwiftDevEUICellModel] = []
    /// Region
    private var section2List: [MKSwiftTextButtonCellModel] = []
    /// Device Type
    private var section3List: [MKSwiftTextButtonCellModel] = []
    /// Message Type
    private var section4List: [MKSwiftTextButtonCellModel] = []
    /// LoRaWAN Server Platform
    private var section5List: [MKSwiftTextButtonCellModel] = []
    /// Account
    private var section6List: [MKLoRaSwiftSettingAccountCellModel] = []
    /// Gateway EUI(Gateway ID)
    private var section7List: [MKSwiftTextFieldCellModel] = []
    /// Advanced Setting(Optional)
    private var optionsList0: [MKLoRaSwiftAdvancedSettingCellModel] = []
    /// CH
    private var optionsList1: [MKLoRaSwiftSettingCHCellModel] = []
    /// Duty-cycle
    private var optionsList2: [MKSwiftTextSwitchCellModel] = []
    /// DR For Join
    private var optionsList3: [MKSwiftTextButtonCellModel] = []
    /// Uplink Strategy
    private var optionsList4: [MKSwiftNormalTextCellModel] = []
    /// ADR
    private var optionsList5: [MKSwiftTextSwitchCellModel] = []
    /// Transmissions
    private var optionsList6: [MKSwiftTextButtonCellModel] = []
    /// DR For Payload
    private var optionsList7: [MKLoRaSwiftSettingCHCellModel] = []
    /// Max retransmission times
    private var optionsList8: [MKSwiftTextButtonCellModel] = []
    /// ADR_ACK_LIMIT/ADR_ACK_DELAY
    private var optionsList9: [MKSwiftTextFieldCellModel] = []
    /// EU868 Single Channel Function
    private var optionsList10: [MKSwiftTextSwitchCellModel] = []
    /// Single Channel Selection
    private var optionsList11: [MKSwiftTextButtonCellModel] = []
    /// 独立型设置页 ADR
    private var standaloneADROptions: [MKSwiftTextSwitchCellModel] = []
    /// 独立型设置页 DR
    private var standaloneDRList: [MKSwiftTextButtonCellModel] = []
    /// 独立型设置页 UplinkDellTime
    private var standaloneDellTimeList: [MKSwiftTextButtonCellModel] = []
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        if isStandaloneSetting || !supportServerPlatform || platform == 0 {
            //不需要跟服务器交互
            saveDataToDevice()
            return
        }
        if !(pageProtocol?.isLoggedIn ?? false) {
            //当前未登录，弹登录弹窗（带环境切换）
            pageProtocol?.showLogin(from: self, completion: { [weak self] in
                guard let self = self else { return }
                // 登录成功，直接添加设备
                self.addDeviceToCloud()
            })
            return
        }
        //已登录，直接添加设备
        addDeviceToCloud()
    }

    // MARK: - interface

    private func addDeviceToCloud() {
        MKSwiftHudManager.shared.showHUD(with: "Loading...", in: view, isPenetration: false)
        pageProtocol?.addDeviceToCloud(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.saveDataToDevice()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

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
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - private method

    private var isStandaloneSetting: Bool {
        pageProtocol?.supportStandaloneSetting ?? false
    }

    private var supportServerPlatform: Bool {
        pageProtocol?.supportServerPlatform ?? false
    }

    private var platform: Int {
        pageProtocol?.platform ?? 0
    }

    private var currentRegion: Int {
        pageProtocol?.currentRegion() ?? 0
    }

    private func regionValueChanged() {
        if isStandaloneSetting {
            standaloneRegionValueChanged()
            return
        }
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
        //Max retransmission times
        if let trModel = optionsList8.first {
            trModel.dataListIndex = pageProtocol?.retransmission ?? 0
        }
        if pageProtocol?.supportEU868SingleChannel ?? false {
            //EU868 Single Channel Function
            if let eu868ChannelStatusModel = optionsList10.first {
                eu868ChannelStatusModel.isOn = pageProtocol?.eu868SignleChannelStatus ?? false
            }
            //Single Channel Selection
            if let eu868ChannelModel = optionsList11.first {
                eu868ChannelModel.dataListIndex = pageProtocol?.eu868SignleChannel ?? 0
            }
        }

        tableView.reloadData()
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        if isStandaloneSetting {
            loadStandaloneSectionDatas()
            return
        }
        loadLoRaDataList()
        loadOptionsDataList()
        //底部需要高级设置
        let advancedSections = (pageProtocol?.supportEU868SingleChannel ?? false) ? 21 : 19
        let sections = (pageProtocol?.advancedStatus ?? false) ? advancedSections : 10
        for _ in 0..<sections {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    // MARK: - 加载上面那个列表

    private func loadLoRaDataList() {
        loadSection0Datas()
        loadABPDatas()
        loadOTAADatas()
        //支持 ServerPlatform 时预加载 MOKO IoT DM 数据，平台切换后会直接显示这些区域
        if supportServerPlatform {
            loadSection1Datas()
            loadSection6Datas()
            loadSection7Datas()
        }
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
    }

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

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftDevEUICellModel()
        cellModel.devEUI = pageProtocol?.mokoDevEUI ?? ""
        section1List.append(cellModel)
    }

    /// RegionList 显示下标，默认沿用 currentRegion
    private func regionListIndex() -> Int {
        pageProtocol?.regionListIndex() ?? 0
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Region/Subnet"
        cellModel.dataList = pageProtocol?.regionList() ?? []
        cellModel.buttonLabelFont = MKFont.font(13)
        cellModel.dataListIndex = regionListIndex()
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "Device Type"
        cellModel.dataList = ["Class A", "Class C"]
        cellModel.buttonLabelFont = MKFont.font(13)
        cellModel.dataListIndex = pageProtocol?.classType ?? 0
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 3
        cellModel.msg = "Message Type"
        cellModel.dataList = ["Unconfirmed", "Confirmed"]
        cellModel.buttonLabelFont = MKFont.font(13)
        cellModel.dataListIndex = pageProtocol?.messageType ?? 0
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 4
        cellModel.msg = "LoRaWAN Server Platform"
        cellModel.msgFont = MKFont.font(12)
        cellModel.dataList = ["Third Party NS", "MOKO IoT DM"]
        cellModel.buttonLabelFont = MKFont.font(12)
        //不支持 ServerPlatform 的业务侧无需实现 platform，默认 Third Party NS
        cellModel.dataListIndex = (supportServerPlatform ? platform : 0)
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKLoRaSwiftSettingAccountCellModel()
        cellModel.account = pageProtocol?.account ?? ""
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 6
        cellModel1.msg = "Gateway EUI(Gateway ID)"
        cellModel1.textFieldType = .hexCharOnly
        cellModel1.textPlaceholder = "8 Bytes"
        cellModel1.maxLength = 16
        cellModel1.textFieldValue = pageProtocol?.gatewayEUI ?? ""
        cellModel1.noteMsg = "*The server address, up port and down port vaule can be found in \"MOKO IoT DM Guide\" document    \n\n*Only UDP Packet forwarder protocol is available for gateway quick registration."
        section7List.append(cellModel1)
    }

    // MARK: - 加载底部列表

    private func loadOptionsDataList() {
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
        if pageProtocol?.supportEU868SingleChannel ?? false {
            loadOptionsList10()
            loadOptionsList11()
        }
    }

    private func loadOptionsList0() {
        let cellModel = MKLoRaSwiftAdvancedSettingCellModel()
        cellModel.isOn = pageProtocol?.advancedStatus ?? false
        optionsList0.append(cellModel)
    }

    private func loadOptionsList1() {
        let cellModel = MKLoRaSwiftSettingCHCellModel()
        cellModel.index = 0
        cellModel.msg = "CH"
        cellModel.noteMsg = pageProtocol?.CHNoteMsg() ?? "*It is only used for US915,AU915,CN470"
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
        dutyModel.noteMsg = pageProtocol?.dutyCycleNoteMsg() ?? ""
        dutyModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        dutyModel.isOn = pageProtocol?.dutyIsOn ?? false
        optionsList2.append(dutyModel)
    }

    private func loadOptionsList3() {
        let joinModel = MKSwiftTextButtonCellModel()
        joinModel.index = 5
        joinModel.msg = "DR For Join"
        joinModel.dataList = pageProtocol?.DRValueList() ?? []
        joinModel.buttonLabelFont = MKFont.font(13)
        joinModel.dataListIndex = pageProtocol?.join ?? 0
        joinModel.noteMsg = pageProtocol?.DRForJoinNoteMsg() ?? ""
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
        transmissionModel.index = 6
        transmissionModel.msg = "Transmissions"
        transmissionModel.dataList = ["1", "2"]
        transmissionModel.buttonLabelFont = MKFont.font(13)
        transmissionModel.dataListIndex = pageProtocol?.transmissions ?? 0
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
        retransmissionModel.index = 7
        retransmissionModel.msg = "Max retransmission times"
        retransmissionModel.dataList = pageProtocol?.retransmissionValueList() ?? ["0", "1", "2", "3"]
        retransmissionModel.buttonLabelFont = MKFont.font(13)
        retransmissionModel.dataListIndex = pageProtocol?.retransmission ?? 0
        optionsList8.append(retransmissionModel)
    }

    private func loadOptionsList9() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 7
        cellModel1.msg = "ADR_ACK_LIMIT"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textPlaceholder = pageProtocol?.ACKLimitPlaceholder() ?? "1-255"
        cellModel1.maxLength = 3
        cellModel1.textFieldValue = pageProtocol?.ackLimit ?? ""
        optionsList9.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 8
        cellModel2.msg = "ADR_ACK_DELAY"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textPlaceholder = pageProtocol?.ACKDelayPlaceholder() ?? "1-255"
        cellModel2.maxLength = 3
        cellModel2.textFieldValue = pageProtocol?.ackDelay ?? ""
        optionsList9.append(cellModel2)
    }

    private func loadOptionsList10() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 2
        cellModel.msg = "EU868 Single Channel Function"
        cellModel.isOn = pageProtocol?.eu868SignleChannelStatus ?? false
        optionsList10.append(cellModel)
    }

    private func loadOptionsList11() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 8
        cellModel.msg = "Single Channel Selection"
        cellModel.dataList = ["868.1MHz", "868.3MHz", "868.5MHz"]
        cellModel.buttonLabelFont = MKFont.font(13)
        cellModel.dataListIndex = pageProtocol?.eu868SignleChannel ?? 0
        optionsList11.append(cellModel)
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

    // MARK: - standalone setting

    private func standaloneSectionCount() -> Int {
        guard pageProtocol?.needAdvanceSetting ?? false else {
            return 3
        }
        return (pageProtocol?.advancedStatus ?? false) ? 9 : 4
    }

    private func standaloneHeightForRowAt(_ indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 || indexPath.section == 1 || indexPath.section == 2 {
            return 44
        }
        if indexPath.section == 3 || indexPath.section == 4 {
            return 80
        }
        if indexPath.section == 5 {
            return optionsList2[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 7 {
            return standaloneDRList[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 8 {
            return standaloneDellTimeList[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    private func standaloneNumberOfRowsInSection(_ section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            if pageProtocol?.modem == 1 {
                return abpDataList.count
            }
            if pageProtocol?.modem == 2 {
                return otaaDataList.count
            }
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return optionsList0.count
        }
        if !(pageProtocol?.advancedStatus ?? false) {
            return 0
        }
        let region = pageProtocol?.region ?? 0
        if section == 4 {
            if region == 1 || region == 2 || region == 8 {
                return optionsList1.count
            }
            return 0
        }
        if section == 5 {
            if region == 3 || region == 4 || region == 5 || region == 9 {
                return optionsList2.count
            }
            return 0
        }
        if section == 6 {
            return standaloneADROptions.count
        }
        if section == 7 {
            return standaloneDRList.count
        }
        if section == 8 && (region == 0 || region == 1) {
            return standaloneDellTimeList.count
        }
        return 0
    }

    private func standaloneCellForRowAt(_ indexPath: IndexPath, tableView: UITableView) -> UITableViewCell {
        if indexPath.section == 1 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = (pageProtocol?.modem == 1) ? abpDataList[indexPath.row] : otaaDataList[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKLoRaSwiftAdvancedSettingCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList0[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKLoRaSwiftSettingCHCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList1[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 || indexPath.section == 6 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = (indexPath.section == 5) ? optionsList2[indexPath.row] : standaloneADROptions[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
        if indexPath.section == 0 {
            cell.dataModel = section0List[indexPath.row]
        } else if indexPath.section == 2 {
            cell.dataModel = section2List[indexPath.row]
        } else if indexPath.section == 7 {
            cell.dataModel = standaloneDRList[indexPath.row]
        } else {
            cell.dataModel = standaloneDellTimeList[indexPath.row]
        }
        cell.delegate = self
        return cell
    }

    private func standaloneTextButtonCellSelected(index: Int, dataListIndex: Int) {
        if index == 0 {
            pageProtocol?.modem = (dataListIndex + 1)
            section0List[0].dataListIndex = dataListIndex
            tableView.mk_reloadSection(1, with: .none)
            return
        }
        if index == 1 {
            pageProtocol?.region = dataListIndex
            section2List[0].dataListIndex = dataListIndex
            if pageProtocol?.needAdvanceSetting ?? false {
                standaloneRegionValueChanged()
            }
            return
        }
        if index == 2 {
            pageProtocol?.messageType = dataListIndex
            if section2List.count > 1 {
                section2List[1].dataListIndex = dataListIndex
            }
            return
        }
        if index == 3 {
            pageProtocol?.classType = dataListIndex
            if section2List.count > 2 {
                section2List[2].dataListIndex = dataListIndex
            }
            return
        }
        if index == 4 {
            pageProtocol?.DR = dataListIndex
            if let drModel = standaloneDRList.first {
                drModel.dataListIndex = dataListIndex
            }
            return
        }
        if index == 5 {
            pageProtocol?.dellTime = dataListIndex
            if let dellTimeModel = standaloneDellTimeList.first {
                dellTimeModel.dataListIndex = dataListIndex
            }
        }
    }

    private func standaloneSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.dutyIsOn = isOn
            if let dutyModel = optionsList2.first {
                dutyModel.isOn = isOn
            }
            return
        }
        if index == 1 {
            pageProtocol?.adrIsOn = isOn
            if let adrModel = standaloneADROptions.first {
                adrModel.isOn = isOn
            }
            if let drModel = standaloneDRList.first {
                drModel.buttonEnable = !isOn
            }
            tableView.mk_reloadRow(0, inSection: 7, with: .none)
        }
    }

    private func standaloneRegionValueChanged() {
        pageProtocol?.configAdvanceSettingDefaultParams()
        if let cellModel = optionsList1.first {
            cellModel.chLowValueList = pageProtocol?.CHLValueList() ?? []
            cellModel.chLowIndex = currentStandaloneCHLIndex()
            cellModel.chHighValueList = pageProtocol?.CHHValueList() ?? []
            cellModel.chHighIndex = currentStandaloneCHHIndex()
        }
        if let dutyModel = optionsList2.first {
            dutyModel.isOn = pageProtocol?.dutyIsOn ?? false
        }
        if let adrModel = standaloneADROptions.first {
            adrModel.isOn = pageProtocol?.adrIsOn ?? false
        }
        if let drModel = standaloneDRList.first {
            drModel.dataList = pageProtocol?.DRValueList() ?? []
            drModel.buttonEnable = !(pageProtocol?.adrIsOn ?? false)
            drModel.dataListIndex = pageProtocol?.DR ?? 0
        }
        if let dellTimeModel = standaloneDellTimeList.first {
            dellTimeModel.dataListIndex = pageProtocol?.dellTime ?? 0
        }
        tableView.reloadData()
    }

    private func currentStandaloneCHLIndex() -> Int {
        pageProtocol?.standaloneCHLIndex() ?? getCurrentCHLIndex()
    }

    private func currentStandaloneCHHIndex() -> Int {
        pageProtocol?.standaloneCHHIndex() ?? getCurrentCHHIndex()
    }

    private func loadStandaloneSectionDatas() {
        loadSection0Datas()
        loadABPDatas()
        loadOTAADatas()
        loadStandaloneSection2Datas()
        if pageProtocol?.needAdvanceSetting ?? false {
            loadOptionsList0()
            loadStandaloneOptionsList1()
            loadOptionsList2()
            loadStandaloneOptionsList3()
            loadStandaloneOptionsList4()
            loadStandaloneOptionsList5()
        }
        let sections = standaloneSectionCount()
        for _ in 0..<sections {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }
        tableView.reloadData()
    }

    private func loadStandaloneSection2Datas() {
        let regionModel = MKSwiftTextButtonCellModel()
        regionModel.index = 1
        regionModel.msg = "Region/Subnet"
        regionModel.dataList = pageProtocol?.regionList() ?? []
        regionModel.buttonLabelFont = MKFont.font(13)
        regionModel.dataListIndex = pageProtocol?.region ?? 0
        section2List.append(regionModel)

        if pageProtocol?.supportMessageType ?? false {
            let messageModel = MKSwiftTextButtonCellModel()
            messageModel.index = 2
            messageModel.msg = "Message Type"
            messageModel.dataList = ["Unconfirmed", "Confirmed"]
            messageModel.buttonLabelFont = MKFont.font(13)
            messageModel.dataListIndex = pageProtocol?.messageType ?? 0
            section2List.append(messageModel)
        }

        if pageProtocol?.supportClassType ?? false {
            let classModel = MKSwiftTextButtonCellModel()
            classModel.index = 3
            classModel.msg = "Device Type"
            classModel.dataList = ["ClassA", "ClassC"]
            classModel.buttonLabelFont = MKFont.font(13)
            classModel.dataListIndex = pageProtocol?.classType ?? 0
            section2List.append(classModel)
        }
    }

    private func loadStandaloneOptionsList1() {
        let cellModel = MKLoRaSwiftSettingCHCellModel()
        cellModel.index = 0
        cellModel.msg = "CH"
        cellModel.noteMsg = pageProtocol?.CHNoteMsg() ?? "*It is only used for US915,AU915,CN470"
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.chLowValueList = pageProtocol?.CHLValueList() ?? []
        cellModel.chLowIndex = currentStandaloneCHLIndex()
        cellModel.chHighValueList = pageProtocol?.CHHValueList() ?? []
        cellModel.chHighIndex = currentStandaloneCHHIndex()
        optionsList1.append(cellModel)
    }

    private func loadStandaloneOptionsList3() {
        let adrModel = MKSwiftTextSwitchCellModel()
        adrModel.index = 1
        adrModel.msg = "ADR"
        adrModel.isOn = pageProtocol?.adrIsOn ?? false
        standaloneADROptions.append(adrModel)
    }

    private func loadStandaloneOptionsList4() {
        let drModel = MKSwiftTextButtonCellModel()
        drModel.msg = "DR"
        drModel.dataList = pageProtocol?.DRValueList() ?? []
        drModel.dataListIndex = pageProtocol?.DR ?? 0
        drModel.buttonEnable = !(pageProtocol?.adrIsOn ?? false)
        drModel.index = 4
        drModel.noteMsg = "*DR only can be changed after the ADR off."
        drModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        standaloneDRList.append(drModel)
    }

    private func loadStandaloneOptionsList5() {
        let dellTimeModel = MKSwiftTextButtonCellModel()
        dellTimeModel.msg = "UplinkDellTime"
        dellTimeModel.dataList = ["0", "1"]
        dellTimeModel.dataListIndex = pageProtocol?.dellTime ?? 0
        dellTimeModel.index = 5
        dellTimeModel.noteMsg = "*It is only used for AS923 and AU915.0: Dell Time no limit,1:Dell Time 400ms."
        dellTimeModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        standaloneDellTimeList.append(dellTimeModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = (isStandaloneSetting ? "LoRa Setting" : "Connection Settings")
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
extension MKLoRaSwiftFullSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if isStandaloneSetting {
            return standaloneHeightForRowAt(indexPath)
        }
        if indexPath.section == 8 {
            //LoRaWAN Server Platform
            return section7List[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        //底部需要高级设置
        if indexPath.section == 9 {
            //Advanced Setting
            return 80
        }
        if indexPath.section == 10 {
            //CH
            return optionsList1[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 11 {
            //Duty-cycle
            return optionsList2[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 12 {
            //DR For Join
            return optionsList3[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 19 {
            //EU868 Single Channel Function
            return optionsList10[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if isStandaloneSetting {
            return 0
        }
        if section == 0 && (supportServerPlatform && platform == 0) {
            //LoRaWAN Mode
            return 10
        }
        if section == 2 && (supportServerPlatform && platform == 1) {
            //mokoDevEUI
            return 10
        }
        if section == 3 {
            //Region
            return 10
        }
        if section == 4 && (pageProtocol?.supportClassType ?? false) {
            //Device Type
            return 10
        }
        if section == 5 && (pageProtocol?.supportMessageType ?? false) {
            //Message Type
            return 10
        }
        if section == 6 && supportServerPlatform {
            //LoRaWAN Server Platform
            return 10
        }
        if section == 7 && (supportServerPlatform && platform == 1) {
            //Account
            return 10
        }
        if section == 8 && (supportServerPlatform && platform == 1) {
            //Gateway EUI(Gateway ID)
            return 10
        }
        if section == 13 || section == 18 || section == 19 {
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
extension MKLoRaSwiftFullSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isStandaloneSetting {
            return standaloneNumberOfRowsInSection(section)
        }
        if section == 0 {
            return (supportServerPlatform && platform == 0) ? section0List.count : 0
        }
        if section == 1 {
            if supportServerPlatform && platform == 1 {
                return 0
            }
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
            //mokoDevEUI，只有当platform=MOKO IoT DM的时候才有
            return ((supportServerPlatform && platform == 1) ? section1List.count : 0)
        }
        if section == 3 {
            //Region
            return section2List.count
        }
        if section == 4 {
            //Device Type
            return ((pageProtocol?.supportClassType ?? false) ? section3List.count : 0)
        }
        if section == 5 {
            //Message Type
            return ((pageProtocol?.supportMessageType ?? false) ? section4List.count : 0)
        }
        if section == 6 {
            //LoRaWAN Server Platform
            return (supportServerPlatform ? section5List.count : 0)
        }
        if section == 7 {
            //Account
            return ((supportServerPlatform && platform == 1 && (pageProtocol?.isLoggedIn ?? false)) ? section6List.count : 0)
        }
        if section == 8 {
            //Gateway EUI(Gateway ID)
            return ((supportServerPlatform && platform == 1) ? section7List.count : 0)
        }
        //存在高级设置选项
        if section == 9 {
            return optionsList0.count
        }
        if !(pageProtocol?.advancedStatus ?? false) {
            //高级选项开关关闭状态
            return 0
        }
        let region = currentRegion
        if section == 10 {
            //CH
            if region == 1 || region == 2 || region == 8 {
                //US915、AU915、CN470
                return optionsList1.count
            }
            return 0
        }
        if section == 11 {
            //Duty-cycle
            if region == 3 || region == 4 || region == 5 || region == 9 {
                //EU868,CN779, EU433,RU864
                return optionsList2.count
            }
            return 0
        }
        if section == 12 {
            //DR For Join
            if region == 2 || region == 3 || region == 4
                || region == 5 || region == 6 || region == 7
                || region == 9 {
                //CN470, CN779, EU433, EU868,KR920, IN865, RU864
                return optionsList3.count
            }
            return 0
        }
        if section == 13 {
            //Uplink  Strategy
            return optionsList4.count
        }
        if section == 14 {
            //ADR
            return optionsList5.count
        }
        if section == 15 {
            //Transmissions
            let supportTransmissions = pageProtocol?.supportTransmissions ?? true
            return ((!supportTransmissions || (pageProtocol?.adrIsOn ?? false)) ? 0 : optionsList6.count)
        }
        if section == 16 {
            //DR For Payload
            return ((pageProtocol?.adrIsOn ?? false) ? 0 : optionsList7.count)
        }
        if section == 17 {
            //Max retransmission times
            return (((pageProtocol?.supportMessageType ?? false) && (pageProtocol?.supportMaxRetransmissionTimes ?? false)
                     && (pageProtocol?.messageType ?? 0) == 1) ? optionsList8.count : 0)
        }
        if section == 18 {
            //ADR_ACK_LIMIT、ADR_ACK_DELAY
            return ((pageProtocol?.supportADRACK ?? false) ? optionsList9.count : 0)
        }
        if (pageProtocol?.supportEU868SingleChannel ?? false) && currentRegion == 5 {
            if section == 19 {
                return optionsList10.count
            }
            if section == 20 {
                return optionsList11.count
            }
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if isStandaloneSetting {
            return standaloneCellForRowAt(indexPath, tableView: tableView)
        }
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
            //mokoDevEUI
            let cell = MKLoRaSwiftDevEUICell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 3 {
            //Region/Subnet
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            //Device Type
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            //Message Type
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            //LoRaWAN Server Platform
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 7 {
            //Account
            let cell = MKLoRaSwiftSettingAccountCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 8 {
            //Gateway EUI(Gateway ID)
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 9 {
            //Advanced Setting(Optional)
            let cell = MKLoRaSwiftAdvancedSettingCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList0[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 10 {
            //CH
            let cell = MKLoRaSwiftSettingCHCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList1[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 11 {
            //Duty-cycle
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList2[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 12 {
            //DR For Join
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList3[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 13 {
            //Uplink  Strategy
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList4[indexPath.row]
            return cell
        }
        if indexPath.section == 14 {
            //ADR
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList5[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 15 {
            //Transmissions
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList6[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 16 {
            //DR For Payload
            let cell = MKLoRaSwiftSettingCHCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList7[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 17 {
            //Max retransmission times
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList8[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 18 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList9[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 19 {
            //EU868 Single Channel Function
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = optionsList10[indexPath.row]
            cell.delegate = self
            return cell
        }
        //Single Channel Selection
        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
        cell.dataModel = optionsList11[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftFullSettingController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - dataListIndex: 点击按钮选中的dataList里面的index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if isStandaloneSetting {
            standaloneTextButtonCellSelected(index: index, dataListIndex: dataListIndex)
            return
        }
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
        if index == 2 {
            //Device type
            pageProtocol?.classType = dataListIndex
            section3List[0].dataListIndex = dataListIndex
            return
        }
        if index == 3 {
            //Message type
            pageProtocol?.messageType = dataListIndex
            section4List[0].dataListIndex = dataListIndex
            if pageProtocol?.advancedStatus ?? false {
                //高级设置关闭时没有该section，不能reload
                tableView.mk_reloadSection(17, with: .none)
            }
            return
        }
        if index == 4 {
            //LoRaWAN Server Platform
            pageProtocol?.platform = dataListIndex
            section5List[0].dataListIndex = dataListIndex

            if let regionModel = section2List.first {
                regionModel.dataList = pageProtocol?.regionList() ?? []
                regionModel.dataListIndex = 1
            }
            pageProtocol?.region = 1

            //切换平台后 region 列表和取值范围都变了，高级设置需要同步刷新
            if pageProtocol?.needAdvanceSetting ?? false {
                regionValueChanged()
            } else {
                tableView.reloadData()
            }
            return
        }
        if index == 5 {
            //DR For Join
            pageProtocol?.join = dataListIndex
            optionsList3[0].dataListIndex = dataListIndex
            return
        }
        if index == 6 {
            //Transmissions
            pageProtocol?.transmissions = dataListIndex
            optionsList6[0].dataListIndex = dataListIndex
            return
        }
        if index == 7 {
            //Max retransmission times
            pageProtocol?.retransmission = dataListIndex
            optionsList8[0].dataListIndex = dataListIndex
            return
        }
        if index == 8 {
            //Single Channel Selection
            pageProtocol?.eu868SignleChannel = dataListIndex
            optionsList11[0].dataListIndex = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftFullSettingController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 5 {
            //AppKey
            pageProtocol?.appKey = textValue
            if otaaDataList.count > 2 {
                otaaDataList[2].textFieldValue = textValue
            }
            return
        }
        if index == 6 {
            //Gateway EUI(Gateway ID)
            pageProtocol?.gatewayEUI = textValue
            if let cellModel = section7List.first {
                cellModel.textFieldValue = textValue
            }
            return
        }
        if index == 7 {
            //ADR_ACK_LIMIT
            pageProtocol?.ackLimit = textValue
            if let cellModel = optionsList9.first {
                cellModel.textFieldValue = textValue
            }
            return
        }
        if index == 8 {
            //ADR_ACK_DELAY
            pageProtocol?.ackDelay = textValue
            if optionsList9.count > 1 {
                optionsList9[1].textFieldValue = textValue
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
                devEUIModel2.textFieldValue = textValue
            }
            return
        }
        if index == 1 {
            //AppEUI
            pageProtocol?.appEUI = textValue
            if otaaDataList.count > 1 {
                otaaDataList[1].textFieldValue = textValue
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
extension MKLoRaSwiftFullSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if isStandaloneSetting {
            standaloneSwitchCellStatusChanged(isOn: isOn, index: index)
            return
        }
        if index == 0 {
            //Duty-cycle
            pageProtocol?.dutyIsOn = isOn
            if let dutyModel = optionsList2.first {
                dutyModel.isOn = isOn
            }
            return
        }
        if index == 1 {
            //ADR
            pageProtocol?.adrIsOn = isOn
            if let adrModel = optionsList5.first {
                adrModel.isOn = isOn
            }
            //ADR关闭状态才能显示DR For Payload
            tableView.reloadData()
            return
        }
        if index == 2 {
            //EU868 Single Channel Function
            pageProtocol?.eu868SignleChannelStatus = isOn
            if let channelStatusModel = optionsList10.first {
                channelStatusModel.isOn = isOn
            }
            return
        }
    }
}

// MARK: - MKLoRaSwiftSettingCHCellDelegate
extension MKLoRaSwiftFullSettingController: MKLoRaSwiftSettingCHCellDelegate {

    /// 选择了右侧高位的列表
    /// - Parameters:
    ///   - value: 当前选中的值
    ///   - chHighIndex: 当前值在高位列表里面的index
    ///   - cellIndex: 当前cell所在的index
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

            tableView.mk_reloadSection(16, with: .none)
            return
        }
    }

    /// 选择了左侧低位的列表
    /// - Parameters:
    ///   - value: 当前选中的值
    ///   - chLowIndex: 当前值在低位列表里面的index
    ///   - cellIndex: 当前cell所在的index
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

            tableView.mk_reloadSection(16, with: .none)
            return
        }
    }
}

// MARK: - MKLoRaSwiftAdvancedSettingCellDelegate
extension MKLoRaSwiftFullSettingController: MKLoRaSwiftAdvancedSettingCellDelegate {

    public func mk_loraSettingAdvanceCellSwitchStatusChanged(_ isOn: Bool) {
        pageProtocol?.advancedStatus = isOn
        if let cellModel = optionsList0.first {
            cellModel.isOn = isOn
        }

        headerList.removeAll()

        let advancedSections = (pageProtocol?.supportEU868SingleChannel ?? false) ? 21 : 19
        var sections = (pageProtocol?.advancedStatus ?? false) ? advancedSections : 10
        if isStandaloneSetting {
            sections = standaloneSectionCount()
        }
        for _ in 0..<sections {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }
}

// MARK: - MKLoRaSwiftSettingAccountCellDelegate
extension MKLoRaSwiftFullSettingController: MKLoRaSwiftSettingAccountCellDelegate {

    public func mk_loraSettingAccountCellLogoutBtnPressed() {
        pageProtocol?.showLogout(from: self, completion: { [weak self] in
            guard let self = self else { return }
            // 退出完成，刷新 Account section
            self.tableView.mk_reloadSection(7, with: .none)
        })
    }
}
