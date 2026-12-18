//
//  MKLoRaSwiftWapperDFUModule.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation
import CoreBluetooth

import MKDFUWapper

import MKBaseSwiftModule

/// 基于 MKDFUWapper 的固件升级
public class MKLoRaSwiftWapperDFUModule: NSObject {

    /// DFU 状态变化通知名，userInfo 中的 isUpdating 标识当前是否正在升级
    public var stateChangedNotificationName: String?

    private var progressBlock: ((CGFloat) -> Void)?

    private var updateSucBlock: (() -> Void)?

    private var updateFailedBlock: ((NSError) -> Void)?

    private var dfuWrapper: MKDFUWrapper = MKDFUWrapper()

    private var isUpdating = false

    private let dfuUpdateDomain = "com.moko.dfuUpdateDomain"

    public override init() {
        super.init()
        dfuWrapper.delegate = self
    }

    // MARK: - Public Methods

    public func update(peripheral: CBPeripheral?,
                       disconnectBlock: @escaping () -> Void,
                       filePath: String,
                       progressBlock: @escaping (CGFloat) -> Void,
                       sucBlock: @escaping () -> Void,
                       failedBlock: @escaping (NSError) -> Void) {
        if isUpdating {
            operationFailedBlock(failedBlock, msg: "DFU is already in progress")
            return
        }
        if !MKValid.isStringValid(filePath) {
            operationFailedBlock(failedBlock, msg: "The url is invalid!")
            return
        }
        if !FileManager.default.fileExists(atPath: filePath) {
            operationFailedBlock(failedBlock, msg: "Firmware file not found!")
            return
        }
        guard let firmwareData = FileManager.default.contents(atPath: filePath), !firmwareData.isEmpty else {
            operationFailedBlock(failedBlock, msg: "Failed to read firmware file!")
            return
        }

        self.progressBlock = progressBlock
        self.updateSucBlock = sucBlock
        self.updateFailedBlock = failedBlock
        self.isUpdating = true
        postStateChangedNotification(true)

        guard let peripheral = peripheral else {
            postStateChangedNotification(false)
            operationFailedBlock(failedBlock, msg: "Device not connected!")
            isUpdating = false
            return
        }

        // 先断开App的BLE连接，让DFU Transport通过自己的CBCentralManager管理连接。
        // 这样设备在DFU过程中断开后，Transport能收到断开回调并自动重连。
        disconnectBlock()

        // 等待2秒确保App的BLE连接完全断开，再启动DFU
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            guard let self = self, self.isUpdating else { return }
            self.dfuWrapper.startDFU(with: peripheral,
                                     firmwareData: firmwareData,
                                     upgradeMode: .testAndConfirm)
        }
    }

    public func cancelUpdate() {
        dfuWrapper.cancelDFU()
        isUpdating = false
    }

    deinit {
        cancelUpdate()
    }

    // MARK: - Private Methods

    private func postStateChangedNotification(_ isUpdating: Bool) {
        guard let stateChangedNotificationName = stateChangedNotificationName,
              MKValid.isStringValid(stateChangedNotificationName) else {
            return
        }
        NotificationCenter.default.post(name: Notification.Name(stateChangedNotificationName),
                                        object: nil,
                                        userInfo: ["isUpdating": isUpdating])
    }

    private func operationFailedBlock(_ failedBlock: @escaping (NSError) -> Void, msg: String) {
        isUpdating = false
        MKLoRaSwiftDispatchMainSafe {
            let error = NSError(domain: self.dfuUpdateDomain,
                                code: -999,
                                userInfo: ["errorInfo": MKValid.safeString(msg)])
            failedBlock(error)
        }
    }
}

// MARK: - MKDFUWrapperDelegate
extension MKLoRaSwiftWapperDFUModule: MKDFUWrapperDelegate {

    public func dfuProgressDidChange(_ progress: Float) {
        MKLoRaSwiftDispatchMainSafe { [weak self] in
            self?.progressBlock?(CGFloat(progress))
        }
    }

    public func dfuStateDidChange(_ state: String) {
        print("DFU State: \(state)")
    }

    public func dfuDidComplete() {
        isUpdating = false
        postStateChangedNotification(false)
        MKLoRaSwiftDispatchMainSafe { [weak self] in
            self?.updateSucBlock?()
        }
    }

    public func dfuDidFail(withError error: String) {
        isUpdating = false
        postStateChangedNotification(false)
        guard let updateFailedBlock = updateFailedBlock else { return }
        operationFailedBlock(updateFailedBlock, msg: error)
    }

    public func dfuDidCancel() {
        isUpdating = false
        postStateChangedNotification(false)
        MKLoRaSwiftDispatchMainSafe { [weak self] in
            guard let self = self, let updateFailedBlock = self.updateFailedBlock else { return }
            let error = NSError(domain: self.dfuUpdateDomain,
                                code: -999,
                                userInfo: ["errorInfo": "DFU cancelled"])
            updateFailedBlock(error)
        }
    }
}
