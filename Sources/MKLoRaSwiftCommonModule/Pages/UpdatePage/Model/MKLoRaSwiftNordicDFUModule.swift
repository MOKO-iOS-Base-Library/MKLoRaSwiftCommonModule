//
//  MKLoRaSwiftNordicDFUModule.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation
import CoreBluetooth

import NordicDFU

import MKBaseSwiftModule

/// 基于 NordicDFU 的固件升级
public class MKLoRaSwiftNordicDFUModule: NSObject {

    private let dfuUpdateDomain = "com.moko.dfuUpdateDomain"

    private var progressBlock: ((CGFloat) -> Void)?

    private var updateSucBlock: (() -> Void)?

    private var updateFailedBlock: ((NSError) -> Void)?

    private var centralDeallocBlock: (() -> Void)?

    private var dfuController: DFUServiceController?

    public override init() {
        super.init()
    }

    public func update(peripheral: CBPeripheral?,
                       filePath: String,
                       progressBlock: @escaping (CGFloat) -> Void,
                       sucBlock: @escaping () -> Void,
                       failedBlock: @escaping (NSError) -> Void,
                       centralDeallocBlock: @escaping () -> Void) {
        guard MKValid.isStringValid(filePath) else {
            operationFailedBlock(failedBlock, msg: "The url is invalid!")
            return
        }
        guard let zipData = FileManager.default.contents(atPath: filePath), !zipData.isEmpty else {
            operationFailedBlock(failedBlock, msg: "Dfu upgrade failure!")
            return
        }
        guard let selectedFirmware = try? DFUFirmware(zipFile: zipData), let peripheral = peripheral else {
            operationFailedBlock(failedBlock, msg: "Dfu upgrade failure!")
            return
        }
        let queue = DispatchQueue.global(qos: .default)
        let initiator = DFUServiceInitiator(queue: queue,
                                            delegateQueue: queue,
                                            progressQueue: queue,
                                            loggerQueue: queue,
                                            centralManagerOptions: [:])
        initiator.with(firmware: selectedFirmware)
        initiator.logger = self
        initiator.delegate = self
        initiator.progressDelegate = self

        self.progressBlock = progressBlock
        self.updateSucBlock = sucBlock
        self.updateFailedBlock = failedBlock
        self.centralDeallocBlock = centralDeallocBlock

        self.dfuController = initiator.start(target: peripheral)
    }

    // MARK: - Private method

    private func operationFailedBlock(_ failedBlock: @escaping (NSError) -> Void, msg: String) {
        MKLoRaSwiftDispatchMainSafe {
            let error = NSError(domain: self.dfuUpdateDomain,
                                code: -999,
                                userInfo: ["errorInfo": MKValid.safeString(msg)])
            failedBlock(error)
        }
    }
}

// MARK: - DFUServiceDelegate
extension MKLoRaSwiftNordicDFUModule: DFUServiceDelegate {

    public func dfuStateDidChange(to state: DFUState) {
        if state == .completed {
            MKLoRaSwiftDispatchMainSafe { [weak self] in
                self?.updateSucBlock?()
            }
        }
        if state == .uploading {
            MKLoRaSwiftDispatchMainSafe { [weak self] in
                self?.centralDeallocBlock?()
            }
        }
    }

    public func dfuError(_ error: DFUError, didOccurWithMessage message: String) {
        guard let updateFailedBlock = updateFailedBlock else { return }
        operationFailedBlock(updateFailedBlock, msg: message)
    }
}

// MARK: - DFUProgressDelegate
extension MKLoRaSwiftNordicDFUModule: DFUProgressDelegate {

    public func dfuProgressDidChange(for part: Int,
                                     outOf totalParts: Int,
                                     to progress: Int,
                                     currentSpeedBytesPerSecond: Double,
                                     avgSpeedBytesPerSecond: Double) {
        let currentProgress = CGFloat(progress) / CGFloat(totalParts)
        MKLoRaSwiftDispatchMainSafe { [weak self] in
            self?.progressBlock?(currentProgress)
        }
    }
}

// MARK: - LoggerDelegate
extension MKLoRaSwiftNordicDFUModule: LoggerDelegate {

    public func logWith(_ level: LogLevel, message: String) {
        print("NordicDFU logWith level: \(level.rawValue) message: \(message)")
    }
}
