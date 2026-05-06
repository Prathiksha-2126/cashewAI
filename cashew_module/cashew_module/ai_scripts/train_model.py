import os
from google.cloud import aiplatform

# ============================================================
#  CashewAI — Vertex AI AutoML Training Script
#  Run this script once to create the dataset and start training.
# ============================================================

PROJECT_ID = "your-google-cloud-project-id" # CHANGE THIS
REGION = "us-central1"
BUCKET_URI = "gs://cashew-dataset-bucket" # CHANGE THIS (e.g., gs://my-cashew-images)
IMPORT_FILE = "gs://cashew-dataset-bucket/dataset_metadata.csv" # CSV listing GCS paths and labels

def train_cashew_model():
    """Creates a Vertex AI Image Dataset and trains an AutoML Classification model."""
    
    print("🚀 Initializing Vertex AI Platform...")
    aiplatform.init(project=PROJECT_ID, location=REGION, staging_bucket=BUCKET_URI)

    # 1. Create Image Dataset
    print("📂 Creating Image Dataset...")
    dataset = aiplatform.ImageDataset.create(
        display_name="cashew_disease_dataset",
        gcs_source=[IMPORT_FILE],
        import_schema_uri=aiplatform.schema.dataset.import_schema.image.classification,
    )
    print(f"✅ Dataset Created: {dataset.resource_name}")

    # 2. Train AutoML Model
    print("🧠 Starting AutoML Training (Hackathon optimized)...")
    # budget_milli_node_hours=8000 (approx 8 node hours) is the minimum for training.
    # disable_early_stopping=False ensures we save cost if model stops improving.
    job = aiplatform.AutoMLImageTrainingJob(
        display_name="cashew_disease_classifier_v1",
        prediction_type="classification",
        multi_label=False,
        model_type="CLOUD", # CLOUD is faster and more accurate than MOBILE for this use case
    )

    model = job.run(
        dataset=dataset,
        model_display_name="cashew_disease_model",
        budget_milli_node_hours=8000, 
        disable_early_stopping=True, # Set to True for hackathons to stop when accuracy plateaus
    )

    print(f"✅ Model Training Complete: {model.resource_name}")
    
    # 3. Deploy to Endpoint
    print("🌐 Deploying model to Endpoint...")
    endpoint = model.deploy(
        machine_type="n1-standard-2", # Low-cost machine for prediction
    )
    print(f"✅ Model Deployed to Endpoint: {endpoint.resource_name}")
    print(f"📌 ENDPOINT_ID: {endpoint.name}")

if __name__ == "__main__":
    train_cashew_model()
