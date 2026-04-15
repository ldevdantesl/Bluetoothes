//
//  ViewController.swift
//  Bluetoothes
//
//  Created by Buzurg Rakhimzoda on 14.04.2026.
//

import UIKit
import Combine
import CoreBluetooth

final class ViewController: UIViewController {

    private let bleManager: BLEManagerProtocol
    private var peripherals: [CBPeripheral] = []
    private var cancellables = Set<AnyCancellable>()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView()
        tv.dataSource = self
        tv.delegate = self
        tv.register(BLECell.self, forCellReuseIdentifier: BLECell.identifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    init(bleManager: BLEManagerProtocol) {
        self.bleManager = bleManager
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bind()
    }
    
    private func setupUI() {
        self.view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leftAnchor.constraint(equalTo: view.leftAnchor),
            tableView.rightAnchor.constraint(equalTo: view.rightAnchor)
        ])
        
        let refreshButton = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(refreshPeripherals)
        )
        navigationItem.rightBarButtonItem = refreshButton
        self.title = "Bluetoothes"
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.setNavigationBarHidden(false, animated: false)
    }
    
    private func bind() {
        bleManager.peripherals
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peripherals in
                self?.peripherals = peripherals
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
    
    @objc
    private func refreshPeripherals() {
        bleManager.refreshPeripherals()
    }
}

extension ViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return peripherals.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let peripheral = peripherals[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: BLECell.identifier, for: indexPath)
        (cell as? BLECell)?.configure(peripheral: peripheral)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let peripheral = peripherals[indexPath.row]
        bleManager.connectTo(peripheral: peripheral)
//        print("Tapped peripheral: \(peripheral.name ?? "")")
    }
}
