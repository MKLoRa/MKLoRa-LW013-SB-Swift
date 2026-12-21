//
//  SceneDelegate.swift
//  MKLoRaWANADSwiftApp
//
//  Created by aa on 2026/12/18.
//

import UIKit

import MKLoRaWANADSwift
import MKSwiftCustomUI

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = .white

        // 入口为扫描页，与 OC 版 Example 的 SceneDelegate 保持一致
        let vc = MKADSwiftModuleRouter.scanController()
        let nav = MKSwiftBaseNavigationController(rootViewController: vc)
        window.rootViewController = nav
        self.window = window
        window.makeKeyAndVisible()
    }
}
