//
//  GrooBeanSegmentedControl.swift
//  Groobean
//
//  Created by 김가은 on 8/12/25.
//

import UIKit

class GrooBeanSegmentedControl: UISegmentedControl{
    let segmentedControl: UISegmentedControl = {
      let control = UISegmentedControl(items: ["firstView", "secondView"])
      control.translatesAutoresizingMaskIntoConstraints = false
      return control
    }()
    let firstView: UIView = {
      let view = UIView()
      view.backgroundColor = .green
      view.translatesAutoresizingMaskIntoConstraints = false
      return view
    }()
    let secondView: UIView = {
      let view = UIView()
      view.backgroundColor = .yellow
      view.translatesAutoresizingMaskIntoConstraints = false
      return view
    }()
}

#Preview{
    GrooBeanSegmentedControl()
}
