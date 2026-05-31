# Chess Analytics & Strategy App

A premium, high-performance Chess application built with Flutter, focused on real-time analysis and strategic improvement. Powered by the Stockfish Online API, this app provides deep insights into any board position.

## 🌟 Features

- **Advanced Engine Analysis**: Real-time evaluation of any position using the Stockfish Online API.
- **Play vs Computer**: Challenge yourself against the engine with automated responses.
- **Dynamic Evaluation Bar**: Visual representation of the material and positional advantage.
- **Detailed Strategic Recommendations**: Human-readable explanations of the engine's best moves, including piece identification and capture detection.
- **CPU Difficulty Control**: Adjust the engine's depth (1-18) to match your skill level.
- **Modern Premium Design**: Elegant dark emerald and gold theme with glassmorphism effects and smooth animations.
- **Interactive UI**: High-contrast rank/file labels, intuitive undo/reset functionality, and immersive sound effects.
- **Responsive Layout**: Optimized experience for both mobile and desktop screens.

## 🏗️ Architecture

The project follows **Strict Clean Architecture** principles:

- **Domain Layer**: Contains business logic, entities (`ChessEvaluation`), and use cases (`GetEvaluationUseCase`).
- **Data Layer**: Handles external communications via `Dio`, including remote data sources, repositories, and models.
- **Presentation Layer**: Managed by `flutter_bloc` (Cubit), providing a reactive and predictable UI state.

## 🛠️ Tech Stack

- **Flutter SDK**: Multi-platform UI development.
- **flutter_bloc**: State management.
- **Dio**: Robust networking for API integration.
- **flutter_chess_board**: Core chessboard logic and interaction.
- **audioplayers**: Immersive audio feedback.
- **get_it**: Dependency injection.

## 🚀 Getting Started

1. **Prerequisites**: Ensure you have Flutter installed and configured.
2. **Clone & Install**:
   ```bash
   flutter pub get
   ```
3. **Run the App**:
   ```bash
   flutter run
   ```

## 📸 Design System

- **Background**: `#0A241A` (Deep Emerald)
- **Primary Accent**: `#B7924F` (Strategy Gold)
- **Highlights**: `#FBD928` (Interactive Yellow)
- **Typography**: Heavy weights and letter-spacing for a premium feel.

---
Built By Saif ❤️ s.
