# api_veterinaria.py
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional, Dict, Any
import pandas as pd
import numpy as np
from sklearn.preprocessing import MultiLabelBinarizer, LabelEncoder
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_selection import mutual_info_classif
from sentence_transformers import SentenceTransformer
from sklearn.metrics.pairwise import cosine_similarity
import re
from collections import defaultdict
import uvicorn

app = FastAPI(title="API Veterinária v9.0")

# CORS para o Flutter
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ========== MODELOS ==========
class DiagnosisRequest(BaseModel):
    text: str
    session_id: Optional[str] = None
    previous_symptoms: List[str] = []
    negative_symptoms: List[str] = []

class DiagnosisResponse(BaseModel):
    success: bool
    diagnosis: str
    probability: float
    confidence: str
    urgency: int
    symptoms_detected: List[str]
    missing_symptoms: List[str]
    contradictory_symptoms: List[str]
    treatment: str
    prevention: str
    explanation: str
    top3: List[Dict[str, Any]]
    clarifying_question: Optional[str] = None

# ========== SISTEMA DE DIAGNÓSTICO ==========
class VeterinaryDiagnosisSystem:
    def __init__(self):
        self.canonical_symptoms = {
            'febre': 'febre', 'tosse': 'tosse', 'diarreia': 'diarreia',
            'perda de apetite': 'anorexia', 'anorexia': 'anorexia',
            'letargia': 'letargia', 'mancando': 'claudicacao',
            'claudicacao': 'claudicacao', 'nodulos': 'nodulo',
            'dificuldade respiratoria': 'dispneia', 'dispneia': 'dispneia',
            'convulsao': 'convulsao', 'paralisia': 'paralisia',
        }
        
        self.disease_database = {
            'Febre Aftosa': {
                'symptoms': ['febre', 'lesao', 'salivacao'],
                'treatment': 'Isolamento imediato, notificação ao órgão sanitário',
                'prevention': 'Vacinação anual, quarentena de animais novos',
                'urgency': 5,
                'explanation': 'Doença viral altamente contagiosa'
            },
            'Pneumonia Bovina': {
                'symptoms': ['tosse', 'dispneia', 'febre', 'secrecao nasal'],
                'treatment': 'Antibióticos de amplo espectro, anti-inflamatórios',
                'prevention': 'Vacinação, evitar estresse térmico',
                'urgency': 4,
                'explanation': 'Infecção respiratória comum em bovinos'
            },
            'Dermatite Nodular': {
                'symptoms': ['nodulo', 'febre', 'lesao', 'emagrecimento'],
                'treatment': 'Isolamento, cuidados de suporte, vacinação',
                'prevention': 'Vacinação, controle de vetores',
                'urgency': 4,
                'explanation': 'Doença viral com nódulos característicos'
            },
            'Clostridiose (Blackleg)': {
                'symptoms': ['claudicacao', 'edema', 'crepitacao', 'febre'],
                'treatment': 'Antibióticos agressivos, suporte intensivo',
                'prevention': 'Vacinação anual, manejo adequado',
                'urgency': 5,
                'explanation': 'Infecção bacteriana aguda e fatal'
            },
            'Raiva Bovina': {
                'symptoms': ['paralisia', 'convulsao', 'cegueira', 'agressividade'],
                'treatment': 'Não há tratamento - notificação imediata',
                'prevention': 'Vacinação anti-rábica, controle de morcegos',
                'urgency': 5,
                'explanation': 'Doença viral fatal, zoonose grave'
            },
            'Brucelose': {
                'symptoms': ['aborto', 'anorexia', 'febre'],
                'treatment': 'Sacrifício sanitário',
                'prevention': 'Vacinação, exames regulares',
                'urgency': 4,
                'explanation': 'Zoonose que causa aborto em bovinos'
            }
        }
        
        # Dados sintéticos para ML (simulando o Random Forest)
        self.load_ml_model()
        
    def load_ml_model(self):
        """Cria modelo ML simplificado para demonstração"""
        all_symptoms = list(self.canonical_symptoms.keys())
        self.mlb = MultiLabelBinarizer(classes=all_symptoms)
        self.diseases = list(self.disease_database.keys())
        self.le = LabelEncoder()
        self.le.fit(self.diseases)
        
        # Criar dados de treino sintéticos
        X_train = []
        y_train = []
        
        for i, (disease, info) in enumerate(self.disease_database.items()):
            for _ in range(30):  # 30 exemplos por doença
                symptoms = info['symptoms']
                vec = [1 if s in symptoms else np.random.random() < 0.1 for s in all_symptoms]
                X_train.append(vec)
                y_train.append(disease)
        
        self.rf = RandomForestClassifier(n_estimators=50, random_state=42)
        self.rf.fit(X_train, y_train)
        
    def extract_symptoms_from_text(self, text: str) -> List[str]:
        """Extrai sintomas do texto usando NLP"""
        text_lower = text.lower()
        detected = []
        
        for symptom, canonical in self.canonical_symptoms.items():
            if symptom in text_lower:
                detected.append(canonical)
        
        # Detecção adicional
        patterns = {
            'febre': ['febre', 'temperatura', 'calor'],
            'tosse': ['tosse', 'tossindo'],
            'diarreia': ['diarreia', 'diarreico'],
            'apetite': ['apetite', 'comer', 'alimenta'],
            'letargia': ['letargia', 'apatia', 'prostrado'],
            'manqueira': ['manqueira', 'mancando', 'claudicacao'],
            'nodulo': ['nodulo', 'caroco', 'inchaço'],
        }
        
        for canonical, keywords in patterns.items():
            if any(kw in text_lower for kw in keywords):
                detected.append(canonical)
                
        return list(set(detected))
    
    def calculate_probability(self, symptoms: List[str], disease: str) -> float:
        """Calcula probabilidade baseada nos sintomas"""
        if disease not in self.disease_database:
            return 0.0
        
        required = self.disease_database[disease]['symptoms']
        if not required:
            return 0.0
        
        matches = sum(1 for s in required if s in symptoms)
        base_prob = matches / len(required)
        
        # Bônus por sintomas críticos
        if disease == 'Clostridiose (Blackleg)' and 'crepitacao' in symptoms:
            base_prob += 0.3
        elif disease == 'Raiva Bovina' and ('paralisia' in symptoms or 'convulsao' in symptoms):
            base_prob += 0.3
            
        return min(base_prob, 1.0)
    
    def diagnose(self, request: DiagnosisRequest) -> DiagnosisResponse:
        """Diagnóstico principal"""
        # Extrair sintomas
        all_symptoms = set(request.previous_symptoms)
        
        if request.text:
            extracted = self.extract_symptoms_from_text(request.text)
            all_symptoms.update(extracted)
        
        symptoms_list = list(all_symptoms)
        
        if not symptoms_list:
            return DiagnosisResponse(
                success=False,
                diagnosis="Sintomas não identificados",
                probability=0.0,
                confidence="low",
                urgency=0,
                symptoms_detected=[],
                missing_symptoms=[],
                contradictory_symptoms=[],
                treatment="",
                prevention="",
                explanation="Não foi possível identificar sintomas claros no texto fornecido.",
                top3=[],
                clarifying_question="Poderia descrever os sintomas com mais detalhes?"
            )
        
        # Calcular scores para cada doença
        scores = []
        for disease in self.diseases:
            prob = self.calculate_probability(symptoms_list, disease)
            scores.append({
                'disease': disease,
                'probability': prob,
                'info': self.disease_database[disease]
            })
        
        # Ordenar por probabilidade
        scores.sort(key=lambda x: x['probability'], reverse=True)
        
        if not scores or scores[0]['probability'] < 0.2:
            return DiagnosisResponse(
                success=False,
                diagnosis="Não identificado",
                probability=0.0,
                confidence="low",
                urgency=0,
                symptoms_detected=symptoms_list,
                missing_symptoms=[],
                contradictory_symptoms=[],
                treatment="Consultar veterinário para avaliação presencial",
                prevention="",
                explanation="Os sintomas não correspondem claramente a nenhuma doença específica.",
                top3=[],
                clarifying_question="Poderia informar mais sintomas ou detalhes sobre o animal?"
            )
        
        top = scores[0]
        disease_info = top['info']
        
        # Determinar sintomas faltantes
        required_symptoms = disease_info['symptoms']
        missing = [s for s in required_symptoms if s not in symptoms_list]
        
        # Gerar top 3
        top3 = [{'disease': s['disease'], 'probability': s['probability']} for s in scores[:3]]
        
        # Determinar confiança
        confidence = "high" if top['probability'] > 0.7 else "medium" if top['probability'] > 0.4 else "low"
        
        # Pergunta de esclarecimento se necessário
        clarifying = None
        if top['probability'] < 0.7 and missing:
            clarifying = f"O animal apresenta '{missing[0]}'?"
        
        return DiagnosisResponse(
            success=True,
            diagnosis=top['disease'],
            probability=top['probability'],
            confidence=confidence,
            urgency=disease_info['urgency'],
            symptoms_detected=symptoms_list,
            missing_symptoms=missing,
            contradictory_symptoms=[],
            treatment=disease_info['treatment'],
            prevention=disease_info['prevention'],
            explanation=disease_info['explanation'],
            top3=top3,
            clarifying_question=clarifying
        )

# Inicializar sistema
diagnosis_system = VeterinaryDiagnosisSystem()

# ========== ENDPOINTS ==========
@app.get("/")
async def root():
    return {"message": "API Veterinária v9.0", "status": "online"}

@app.get("/health")
async def health_check():
    return {"status": "healthy", "system": "veterinary_diagnosis"}

@app.post("/diagnose")
async def diagnose(request: DiagnosisRequest):
    try:
        response = diagnosis_system.diagnose(request)
        return response.dict()
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/symptoms")
async def get_symptoms():
    return {"symptoms": list(diagnosis_system.canonical_symptoms.keys())}

if __name__ == "__main__":
    print("🐮 Iniciando API Veterinária v9.0...")
    print("📍 Acesse: http://localhost:8000")
    print("📖 Documentação: http://localhost:8000/docs")
    uvicorn.run(app, host="0.0.0.0", port=8000)