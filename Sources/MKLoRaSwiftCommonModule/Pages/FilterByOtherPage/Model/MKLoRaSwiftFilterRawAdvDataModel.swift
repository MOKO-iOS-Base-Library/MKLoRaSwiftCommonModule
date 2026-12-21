//
//  MKLoRaSwiftFilterRawAdvDataModel.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule

public class MKLoRaSwiftFilterRawAdvDataModel: NSObject {

    public var dataType: String = ""

    /// Data location to start filtering.
    public var minIndex: Int = 0

    /// Data location to end filtering.
    public var maxIndex: Int = 0

    /// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be maxIndex-minIndex, if maxIndex=0&&minIndex==0, the item length is not checked whether it meets the requirements.MAX length:29 Bytes
    public var rawData: String = ""

    public override init() {
        super.init()
    }

    public func validParams() -> Bool {
        if !MKValid.isStringValid(dataType) {
            //新需求，DataType为空等同于00，
            dataType = "00"
        }
        if dataType == "00" {
            minIndex = 0
            maxIndex = 0
        }
        if !MKValid.isStringValid(dataType) || dataType.count != 2 || !dataType.matchesRegex(String.isHexadecimal) {
            return false
        }
        if minIndex == 0 && maxIndex == 0 {
            if !MKValid.isStringValid(rawData) || rawData.count > 58 || !rawData.matchesRegex(String.isHexadecimal)
                || (rawData.count % 2 != 0) {
                return false
            }
            return true
        }
        if minIndex < 0 || minIndex > 29 || maxIndex < 0 || maxIndex > 29 {
            return false
        }
        if minIndex == 0 && maxIndex != 0 {
            return false
        }
        if maxIndex < minIndex {
            return false
        }
        if !MKValid.isStringValid(rawData) || rawData.count > 58 || !rawData.matchesRegex(String.isHexadecimal) {
            return false
        }
        let totalLen = (maxIndex - minIndex + 1) * 2
        if totalLen > 58 || rawData.count != totalLen {
            return false
        }
        return true
    }
}
