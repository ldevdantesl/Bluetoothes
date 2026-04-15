//
//  SceneDelegate.swift
//  Bluetoothes
//
//  Created by Buzurg Rakhimzoda on 14.04.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        
        let bleManager = BLEManager()
        let vc = UINavigationController(rootViewController: ViewController(bleManager: bleManager))
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = vc
        window.makeKeyAndVisible()
        self.window = window
    }
}
