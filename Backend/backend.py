from google.colab import drive
drive.mount('/content/drive')

!pip install fastapi uvicorn transformers torch pyngrok nest-asyncio -q

import torch
import torch.nn as nn
from transformers import BertTokenizer, BertModel
from fastapi import FastAPI
from pydantic import BaseModel
import uvicorn
import nest_asyncio
from pyngrok import ngrok
import numpy as np
import pandas as pd
from sklearn.preprocessing import LabelEncoder

# =====================
# Load Dataset
# =====================
df = pd.read_csv('/content/drive/MyDrive/automotive_diagnostic_augmented.csv')

# Label Encoders
label_encoders = {}
TARGETS = ["target_symptom", "target_system", "target_component", "severity_encoded"]

for col in TARGETS:
    le = LabelEncoder()
    le.fit(df[col])
    label_encoders[col] = le

print("Label encoders created ✅")

# Confidence map من الداتا ست مباشرة
confidence_map = df.groupby('target_symptom')['confidence_score'].mean().to_dict()
print("Confidence map created ✅")

# Cost map من الداتا ست مباشرة
cost_map = df.groupby('target_symptom')['avg_cost'].mean().round(0).fillna(0).astype(int).to_dict()
print("Cost map created ✅")

# =====================
# Load Model
# =====================
checkpoint = torch.load('/content/drive/MyDrive/best_multitask_bert.pt', map_location='cpu')

class MultiTaskBERT(nn.Module):
    def __init__(self, num_labels_dict):
        super(MultiTaskBERT, self).__init__()
        self.bert = BertModel.from_pretrained('bert-base-uncased')
        hidden = self.bert.config.hidden_size
        self.symptom   = nn.Linear(hidden, num_labels_dict["target_symptom"])
        self.system    = nn.Linear(hidden, num_labels_dict["target_system"])
        self.component = nn.Linear(hidden, num_labels_dict["target_component"])
        self.severity  = nn.Linear(hidden, num_labels_dict["severity_encoded"])

    def forward(self, input_ids, attention_mask):
        out = self.bert(input_ids=input_ids, attention_mask=attention_mask)
        cls = out.last_hidden_state[:, 0]
        return {
            "target_symptom":   self.symptom(cls),
            "target_system":    self.system(cls),
            "target_component": self.component(cls),
            "severity_encoded": self.severity(cls),
        }

num_labels_dict = checkpoint['num_labels']
model = MultiTaskBERT(num_labels_dict)
model.load_state_dict(checkpoint['model_state_dict'])
model.eval()

tokenizer = BertTokenizer.from_pretrained('bert-base-uncased')
MAX_LENGTH = checkpoint['max_length']
severity_map = {0: 'Low', 1: 'Medium', 2: 'High'}

print("Model loaded ✅")

# =====================
# FastAPI
# =====================
app = FastAPI()

@app.get("/")
def root():
    return {"status": "ok"}

class DiagnoseRequest(BaseModel):
    text: str

@app.post("/diagnose")
def diagnose(request: DiagnoseRequest):
    inputs = tokenizer(
        request.text,
        max_length=MAX_LENGTH,
        padding='max_length',
        truncation=True,
        return_tensors='pt'
    )
    with torch.no_grad():
        outputs = model(inputs['input_ids'], inputs['attention_mask'])

    symptom_idx   = torch.argmax(outputs['target_symptom'], dim=1).item()
    system_idx    = torch.argmax(outputs['target_system'], dim=1).item()
    component_idx = torch.argmax(outputs['target_component'], dim=1).item()
    severity_idx  = torch.argmax(outputs['severity_encoded'], dim=1).item()

    symptom   = label_encoders['target_symptom'].inverse_transform([symptom_idx])[0]
    system    = label_encoders['target_system'].inverse_transform([system_idx])[0]
    component = label_encoders['target_component'].inverse_transform([component_idx])[0]
    severity  = severity_map.get(severity_idx, 'Medium')

    # Confidence من الداتا ست مباشرة
    confidence = confidence_map.get(symptom, 0.80)

    # Cost من الداتا ست مباشرة
    avg_cost = int(cost_map.get(symptom, 0))

    return {
        "symptom":    symptom,
        "system":     system,
        "component":  component,
        "severity":   severity,
        "confidence": round(float(confidence), 2),
        "avg_cost":   avg_cost,
    }

# =====================
# Run Server
# =====================
from pyngrok import ngrok
ngrok.set_auth_token("3Fh4Z1frQclJve1PKyfTssp97dW_2g65T6R6rBVspMz9o7RXF")

nest_asyncio.apply()
public_url = ngrok.connect(8000)
public_url = ngrok.connect(8000, bind_tls=True)
print("🚀 API URL:", public_url)
print("📌 Use this URL in Flutter app!")

config = uvicorn.Config(app, host="0.0.0.0", port=8000)
server = uvicorn.Server(config)
await server.serve()