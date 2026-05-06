import base64
import httpx
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Configuration
API_URL = "http://localhost:8000/predict-disease"
TEST_IMAGE_PATH = "test_images/leaf.jpg"

async def test_prediction():
    print(f"🧪 Testing CashewAI Prediction API at {API_URL}...")
    
    # Check if backend is running
    try:
        async with httpx.AsyncClient() as client:
            health = await client.get("http://localhost:8000/")
            print(f"📡 Backend Status: {health.json()['status']}")
    except Exception:
        print("❌ Error: Backend is not running on http://localhost:8000")
        print("💡 Please run: python cashew_module/backend/main.py in a separate terminal.")
        return

    # Check for test image
    if not os.path.exists(TEST_IMAGE_PATH):
        # Let's look for any image in the dataset to test
        dataset_path = "/Users/jiya/Desktop/cashewai-backend/cashew_dataset"
        found = False
        for root, dirs, files in os.walk(dataset_path):
            for file in files:
                if file.lower().endswith(('.png', '.jpg', '.jpeg')):
                    test_image = os.path.join(root, file)
                    print(f"📂 Found alternative test image: {test_image}")
                    image_path = test_image
                    found = True
                    break
            if found: break
        
        if not found:
            print("❌ No test images found in cashew_dataset directory.")
            return
    else:
        image_path = TEST_IMAGE_PATH

    # Send Request
    print(f"📤 Uploading image: {os.path.basename(image_path)}...")
    with open(image_path, "rb") as f:
        files = {"file": (os.path.basename(image_path), f, "image/jpeg")}
        try:
            async with httpx.AsyncClient(timeout=60.0) as client:
                response = await client.post(API_URL, files=files)
                
                if response.status_code == 200:
                    result = response.json()
                    print("\n✅ PREDICTION SUCCESSFUL")
                    print("-" * 30)
                    print(f"🏷️ Disease:    {result['disease']}")
                    print(f"🎯 Confidence: {result['confidence'] * 100}%")
                    print(f"⚠️ Severity:   {result['severity'].upper()}")
                    print("\n📖 EXPLANATION (EN):")
                    print(f"{result['explanation_en'][:150]}...")
                    print("\n📖 EXPLANATION (MR):")
                    print(f"{result['explanation_mr'][:150]}...")
                    print("-" * 30)
                else:
                    print(f"❌ Prediction failed with status {response.status_code}")
                    print(f"📝 Detail: {response.text}")
        except Exception as e:
            print(f"❌ Connection Error: {str(e)}")

if __name__ == "__main__":
    import asyncio
    asyncio.run(test_prediction())
