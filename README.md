# 🚀 Space Shooter

A classic top-down arcade space shooter game built with the Godot Engine. This project is a simple yet exciting game where you pilot a spaceship, dodge obstacles, and shoot down enemies.

## ✨ Features


*   Endless, score-based gameplay
*   Player ship movement and firing mechanics
*   Spawning enemies and obstacles
*   Power-ups and collectibles
*   High score tracking

## 🛠️ Built With

*   [Godot Engine](https://godotengine.org/) - The game engine used for development.

## 🎮 How to Play


*   **Move:** Use the on-screen joystick or drag your finger to move the spaceship.
*   **Shoot:** The ship shoots automatically.
*   **Objective:** Survive the waves of enemies for as long as possible and achieve the highest score!

## ⚙️ Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

You need to have the Godot Engine installed on your system.
*   You can download it from the [official website](https://godotengine.org/download/).

### Installation & Running

1.  Clone the repository or download the source code.
2.  Open the Godot Engine project manager.
3.  Click the **Import** button.
4.  Browse to the project's root folder and select the `project.godot` file.
5.  Once imported, select the project and click **Run** (or press `F5`) to start the game.

## 📦 Building for Android

This project includes an export preset for Android.

1.  In the Godot editor, go to **Project > Export...**.
2.  Select the **Android** preset.
3.  Before building a release, make sure to change the **Package > Unique Name** from the default `com.example.$genname` to your own unique identifier (e.g., `com.yourcompany.spaceshooter`).
4.  Follow the official Godot documentation for Exporting for Android to set up your keystore and other required settings.
5.  Click **Export Project** to build the APK or AAB file.

The current configuration targets the `arm64-v8a` architecture, which is standard for modern Android devices.

## 📄 License

This project is not currently licensed. You can add a license file (e.g., `LICENSE.md`) to the repository to let others know how they can use your code. A common choice for open-source projects is the MIT License.