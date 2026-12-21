//
//  MKADSwiftTaskAdopterKey.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// 任务解析字典的 key（对应 OC `mk_ad_totalNumKey` / `mk_ad_totalIndexKey` / `mk_ad_contentKey`）
public enum MKADSwiftTaskAdopterKey {
    /// 分帧数据总条数
    public static let totalNum = "mk_ad_totalNumKey"
    /// 分帧数据当前序号
    public static let totalIndex = "mk_ad_totalIndexKey"
    /// 分帧数据内容
    public static let content = "mk_ad_contentKey"
}
