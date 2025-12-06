# Implementation Plan: MightyFitness German Enhancement

This plan outlines the steps to add the requested features to the MightyFitness app, focusing on the German market requirements.

## 1. Barcode Scanner for Nutrition (OpenFoodFacts)
**Status:** Done
- **Goal**: Allow users to scan food barcodes to get nutritional info (specifically for German products).
- **Tech**: `mobile_scanner` (or `qr_code_scanner`), `openfoodfacts`.
- **Tasks**:
    - [x] Add `mobile_scanner` and `openfoodfacts` dependencies.
    - [x] Create `FoodScannerScreen` to handle camera input.
    - [x] Implement API call to OpenFoodFacts to fetch product data.
    - [x] Display product details (Calories, Fat, Carbs, Protein).
    - [x] Integrate "Scan Food" button into the Diet/Nutrition section.

## 2. GPS Running Tracker
**Status:** Done
- **Goal**: Track jogging routes with map visualization.
- **Tech**: `flutter_map` (OpenStreetMap), `geolocator`.
- **Tasks**:
    - [x] Add `flutter_map`, `latlong2`, and `geolocator` dependencies.
    - [x] Configure AndroidManifest and Info.plist for Location permissions.
    - [x] Create `RunningTrackerScreen` with OpenStreetMap widget.
    - [x] Implement logic to track path points and draw polyline.
    - [x] Calculate distance and average speed.

## 3. AI Photo Nutritionist
**Status:** Done
- **Goal**: Estimate calories from food photos using AI (GPT-4 Vision).
- **Tech**: Existing OpenAI integration.
- **Tasks**:
    - [x] Create `FoodAnalysisScreen`.
    - [x] Implement image picker (Camera/Gallery).
    - [x] Send image to GPT-4 Vision with specific prompt.
    - [x] Parse and display the result.

## 4. Health Sync (Apple Health / Google Fit)
**Status:** Done
- **Goal**: Sync workouts and calories with native health apps.
- **Tech**: `health` package (already in pubspec).
- **Tasks**:
    - [x] Create `HealthSyncService`.
    - [x] Request permissions for Steps, Workouts, Energy Burned.
    - [x] Implement read/write logic to sync data.

## 5. Offline Mode
**Status:** Pending
- **Goal**: Allow downloading workout videos and plans for offline use.
- **Tech**: `dio`, `sqflite` or `hive`.
- **Tasks**:
    - [ ] Add `dio`, `sqflite` dependencies.
    - [ ] Create `DownloadManager` service.
    - [ ] Implement download logic for videos.
    - [ ] Modify video player to check for local file first.

## 6. Progress Photos
**Status:** In Progress
- **Goal**: Allow users to save before/after photos to track progress.
- **Tech**: `image_picker`, `path_provider`, `shared_preferences`, `http` (multipart).
- **Tasks**:
    - [x] Create `ProgressPhotoScreen`.
    - [x] Implement photo capture and storage logic.
    - [x] Display photos in a gallery sorted by date.
    - [x] Add entry point from Progress Screen.
    - [x] Implement `uploadPhoto` function to send image to Laravel backend.
    - [ ] Sync photos on app start (download missing photos from server).
