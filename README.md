# Final Project: Divelingo

### About

Divelingo is an iOS app for learning scuba diving hand signals before you get in the water. It covers 20 common signals, teaches how and when to use each one, and lets you practice signals in front of the camera. The app recognizes your hand in real time and tells you when you've got it right.

### Demo

https://github.com/user-attachments/assets/2388c631-2838-45ef-8f6c-21ed67d82db1

### Video Presentation

Watch presentation on <a href="https://youtu.be/o9If5XJjRh8" target="_blank">YouTube ↗</a>

### Key Features

- Library of 20 signals, each with an illustration, how to make it, and when to use it.
- Camera practice with live hand tracking and recognition.
- Practice tab saves mastered signals and shows learning progress.

Built with SwiftUI (MVVM), AVFoundation, the Vision framework, Create ML and Core ML.

### Current Limitations

Due to time constraints, the current version focuses on getting camera practice working well for one signal. It has a few limitations:

- Camera practice is available for the OK signal only. The other 19 signals are in the library without camera practice.
- Camera practice needs an iPhone with a front camera, so it doesn't run in the Simulator.
- The OK classifier was trained on my own hands, so accuracy may vary with other people's hands, lighting and camera angles.

### Credits

Camera and hand pose setup adapted from Apple's sample code [Detecting Hand Poses with Vision](https://developer.apple.com/documentation/vision/detecting-hand-poses-with-vision) (WWDC20).
