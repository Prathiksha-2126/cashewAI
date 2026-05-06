import os
import base64
import json
from fastapi import FastAPI, UploadFile, File, HTTPException
from google.cloud import aiplatform
from google.cloud.aiplatform.gapic.schema import predict
import google.generativeai as genai
from dotenv import load_dotenv

# ============================================================
#  CashewAI Backend — FastAPI + Vertex AI + Gemini
# ============================================================

load_dotenv()

app = FastAPI(title="CashewAI - Cashew Disease Predictor")

# ── Google Cloud Config ───────────────────────────────
PROJECT_ID = os.getenv("GOOGLE_PROJECT_ID", "your-google-project-id")
ENDPOINT_ID = os.getenv("VERTEX_ENDPOINT_ID", "your-vertex-endpoint-id")
LOCATION = os.getenv("GOOGLE_REGION", "us-central1")
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")

# ── Initialize AI Platforms ───────────────────────────────
MOCK_MODE = os.getenv("USE_MOCK", "true").lower() == "true"

if not MOCK_MODE:
    try:
        aiplatform.init(project=PROJECT_ID, location=LOCATION)
        endpoint = aiplatform.Endpoint(ENDPOINT_ID)
    except Exception as e:
        print(f"⚠️ Vertex AI initialization failed: {e}. Falling back to MOCK_MODE.")
        MOCK_MODE = True
else:
    print("🧪 Running in MOCK_MODE for testing.")

# Configure Gemini for explanation
if GEMINI_API_KEY:
    genai.configure(api_key=GEMINI_API_KEY)
    gemini_model = genai.GenerativeModel('gemini-1.5-flash')
else:
    print("⚠️ WARNING: GEMINI_API_KEY not found in .env")

def get_severity(confidence):
    """Calculate severity based on confidence score."""
    if confidence < 0.6:
        return "low"
    elif 0.6 <= confidence <= 0.8:
        return "medium"
    else:
        return "high"

async def get_gemini_explanation(disease_name):
    """Get explanation in English and Marathi from Gemini."""
    if MOCK_MODE and not GEMINI_API_KEY:
        return {
            "en": f"Diagnosis: {disease_name}. (MOCK) Keep leaves dry and ensure good air circulation.",
            "mr": f"रोग: {disease_name}. (MOCK) पाने कोरडी ठेवा आणि खेळती हवा सुनिश्चित करा."
        }

    prompt = f"""
    Explain this cashew plant disease in simple farmer-friendly language.
    Disease: {disease_name}
    Include:
    - what it is
    - why it happens
    - how to treat it
    Keep it short and practical.
    
    Format response as JSON:
    {{
        "en": "Short explanation in English...",
        "mr": "Short explanation in Marathi..."
    }}
    """
    
    try:
        response = gemini_model.generate_content(prompt)
        # Clean the response string from Markdown blocks
        text = response.text.replace('```json', '').replace('```', '').strip()
        return json.loads(text)
    except Exception as e:
        print(f"Gemini error: {str(e)}")
        return {
            "en": f"Diagnosis: {disease_name}. Please consult an expert for detailed treatment.",
            "mr": f"रोग: {disease_name}. अधिक माहितीसाठी कृषी तज्ञांचा सल्ला घ्या."
        }

@app.post("/predict-disease")
async def predict_disease(file: UploadFile = File(...)):
    """Predict cashew disease from uploaded image."""
    try:
        if MOCK_MODE:
            # Simulate a response for testing
            disease_name = "Powdery Mildew"
            confidence = 0.89
            severity = get_severity(confidence)
            explanations = await get_gemini_explanation(disease_name)
            
            return {
                "disease": disease_name,
                "confidence": confidence,
                "severity": severity,
                "explanation_en": explanations["en"],
                "explanation_mr": explanations["mr"]
            }

        # Read and convert image to bytes
        content = await file.read()
        encoded_content = base64.b64encode(content).decode("utf-8")

        # Create the Vertex AI prediction request
        instance = predict.instance.ImageClassificationPredictionInstance(
            content=encoded_content,
        ).to_value()
        
        instances = [instance]
        parameters = predict.params.ImageClassificationPredictionParams(
            confidence_threshold=0.1,
            max_predictions=1,
        ).to_value()

        # Call Vertex AI Endpoint
        response = endpoint.predict(instances=instances, parameters=parameters)
        predictions = response.predictions

        if not predictions:
            raise HTTPException(status_code=400, detail="No predictions found for this image.")

        # Extract results
        prediction = predictions[0]
        # AutoML classification returns lists for labels and confidences
        # The structure can vary, but standard AutoML is:
        # prediction: {'displayNames': ['healthy'], 'confidences': [0.99...]}
        disease_name = prediction['displayNames'][0]
        confidence = prediction['confidences'][0]
        severity = get_severity(confidence)

        # Get explanation from Gemini
        explanations = await get_gemini_explanation(disease_name)

        return {
            "disease": disease_name.replace("_", " ").title(),
            "confidence": round(float(confidence), 2),
            "severity": severity,
            "explanation_en": explanations["en"],
            "explanation_mr": explanations["mr"]
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/")
def health_check():
    return {"status": "ok", "service": "CashewAI Prediction API"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
