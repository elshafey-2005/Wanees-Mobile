# Implementation Plan - Wanees AI & 3D Navigation Upgrade

Upgrade Wanees with real camera scanning, interactive 3D mapping, Gemini AI vision/text integration, Text-to-Speech voice guidance, and the end-to-end "Capture the Place, Then Guide Me" flow.

## User Review Required

> [!IMPORTANT]
> - **API Key**: Gemini API key will be read from environment variables (`GEMINI_API_KEY`) or configured securely.
> - **Permissions**: Camera and Microphone permissions will be requested at runtime for scanning and voice input/TTS.

## Open Questions

- None. All requirements are addressed below.

## Proposed Changes

### Dependencies & Setup
#### [MODIFY] [pubspec.yaml](file:///C:/wanees_app/pubspec.yaml)
- Add dependencies: `camera`, `permission_handler`, `google_generative_ai`, `flutter_tts`, `vector_math`.

### Services
#### [NEW] [ai_service.dart](file:///C:/wanees_app/lib/services/ai_service.dart)
- Gemini AI client integration for vision (analyzing captured images/boarding passes) and text reasoning (generating step-by-step navigation instructions).
#### [NEW] [tts_service.dart](file:///C:/wanees_app/lib/services/tts_service.dart)
- Text-to-Speech wrapper supporting Arabic (`ar-EG`) and English (`en-US`) voice instructions.

### UI & Features
#### [NEW] [map_view.dart](file:///C:/wanees_app/lib/widgets/map_view.dart) (Upgraded)
- Fully interactive 3D map supporting rotate, zoom, pan gestures, user position, destination marker, route path rendering, and real-time updates.
#### [NEW] [scan_screen.dart](file:///C:/wanees_app/lib/screens/scan_screen.dart) (Upgraded)
- Real camera preview with permission handling, capture trigger, and AI processing of boarding passes / surroundings.
#### [NEW] [capture_guidance_screen.dart](file:///C:/wanees_app/lib/screens/capture_guidance_screen.dart)
- Implements the "Capture the Place, Then Guide Me" flow:
  1. Capture place photos/surroundings.
  2. AI analysis and 3D map generation.
  3. Destination selection.
  4. Turn-by-turn guidance with 3D map + TTS voice instructions.

## Verification Plan

### Automated Tests
- Run `flutter test` to verify app build and widget tests.

### Manual Verification
- Deploy to emulator / physical device.
- Test Camera scan & permission handling.
- Test 3D map rotation, zoom, and pan gestures.
- Test AI analysis of captured environment.
- Test TTS voice guidance and step-by-step navigation.
