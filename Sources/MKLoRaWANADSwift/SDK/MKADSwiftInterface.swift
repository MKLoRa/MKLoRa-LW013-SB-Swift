//
//  MKADSwiftInterface.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// AD SDK 对外接口（对应 OC `MKADInterface`）
///
/// 读接口：`MKADSwiftInterface.ad_readXxx(sucBlock:failedBlock:)`
/// 写接口：`MKADSwiftInterface.ad_configXxx(...sucBlock:failedBlock:)`
///
/// 成功回调返回 `[String: Any]`，其中 `result` 为解析后的数据字典，
/// 具体字段见各方法注释（与 OC 头文件保持一致）。
public enum MKADSwiftInterface {}
