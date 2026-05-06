# 🌿 CashewAI — Cashew Disease Detection System

This module is a complete, end-to-end AI solution for detecting cashew diseases, providing expert explanations in multiple languages (English & Marathi), and reading them aloud.

## 📁 Project Structure

- **`cashew_dataset/`**: The image dataset containing folders for each disease (healthy, powdery_mildew, leaf_miner, trunk_borer).
- **`ai_scripts/`**: Python scripts for Google Vertex AI AutoML training and model deployment.
- **`backend/`**: FastAPI Python server that connects the mobile app to the AI models.
- **`flutter_app/`**: Cross-platform mobile application with Camera/Gallery integration and Text-to-Speech.

## 🚀 Setup & Execution

### 1. Dataset & AI Training
- The dataset is located in `cashew_dataset/`.
- To train your own model on Google Cloud:
  1. Upload the `cashew_dataset` folder to a Google Cloud Storage bucket.
  2. Configure `PROJECT_ID` and `BUCKET_URI` in `ai_scripts/train_model.py`.
  3. Run: `python ai_scripts/train_model.py`

### 2. Backend (FastAPI)
- Install requirements:
  ```bash
  pip install fastapi uvicorn google-cloud-aiplatform google-generativeai python-dotenv
  ```
- Configure your `.env` file with `GEMINI_API_KEY`.
- Start the server:
  ```bash
  python backend/main.py
  ```
- *Note: The backend starts in **MOCK_MODE** by default so you can test the UI without a live Vertex AI endpoint.*

### 3. Flutter Mobile App
- Navigate to `flutter_app/`.
- Install dependencies:
  ```bash
  flutter pub get
  ```
- Run the app:
  ```bash
  flutter run
  ```

## 🛠 Features
- ✅ **Image Prediction**: Detects cashew diseases from photos.
- ✅ **Expert Advice**: Uses Google Gemini to provide treatment steps.
- ✅ **Bilingual**: Supports English and Marathi (Regional language).
- ✅ **Voice Output**: Uses TTS to read results to the user (Perfect for farmers).
- ✅ **Offline Friendly**: Includes a testing mode for hackathons.

## 🧪 Testing
Run the automated test script to verify the API:
```bash
python backend/test_api.py
```
