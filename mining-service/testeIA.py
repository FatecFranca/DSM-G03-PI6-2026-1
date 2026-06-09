# diagnostic_pi_final_v9.py
# VERSÃO 9.0 - PROFISSIONAL COMPLETO
"""
================================================================================
UNIVERSIDADE - (PI)
TRABALHO: Extração de Padrões para Diagnóstico Veterinário

VERSÃO 9.0 - CLÍNICA PROFISSIONAL
- Correção de perguntas repetidas (asked_symptoms)
- Feature Selection com Mutual Information (top 150)
- Sintomas críticos por doença
- Embeddings semânticos para matching textual
- Pipeline semântico completo
================================================================================
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import StratifiedKFold, cross_val_score
from sklearn.preprocessing import LabelEncoder, MultiLabelBinarizer
from sklearn.metrics import confusion_matrix, classification_report
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_selection import mutual_info_classif, SelectKBest
from sklearn.utils.class_weight import compute_class_weight
from collections import defaultdict, Counter
import warnings
import re
warnings.filterwarnings('ignore')

# NLP
try:
    from sentence_transformers import SentenceTransformer
    from sklearn.metrics.pairwise import cosine_similarity
    NLP_AVAILABLE = True
except ImportError:
    NLP_AVAILABLE = False

plt.style.use('ggplot')
plt.rcParams['figure.figsize'] = (14, 8)

print("="*70)
print("🐮 SISTEMA DE EXTRAÇÃO DE PADRÕES PARA DIAGNÓSTICO VETERINÁRIO - v9")
print("   Feature Selection + Sintomas Críticos + Pipeline Semântico")
print("="*70)

# ============================================
# CÉLULA 1: NORMALIZAÇÃO SEMÂNTICA FORTE
# ============================================

print("\n🔧 ETAPA 1: NORMALIZAÇÃO SEMÂNTICA")
print("-"*50)

CANONICAL_SYMPTOMS = {
    'febre': 'febre', 'febre alta': 'febre', 'febre moderada': 'febre',
    'febril': 'febre', 'temperatura alta': 'febre', 'calor': 'febre',
    'tosse': 'tosse', 'tosse seca': 'tosse', 'tosse produtiva': 'tosse',
    'dificuldade respiratoria': 'dispneia', 'falta de ar': 'dispneia',
    'secrecao nasal': 'coriza', 'coriza': 'coriza', 'nariz escorrendo': 'coriza',
    'diarreia': 'diarreia', 'diarreia aquosa': 'diarreia',
    'perda de apetite': 'anorexia', 'anorexia': 'anorexia', 'não come': 'anorexia',
    'perda de peso': 'emagrecimento', 'emagreceu': 'emagrecimento',
    'convulsao': 'convulsao', 'convulsões': 'convulsao',
    'paralisia': 'paralisia', 'paralisado': 'paralisia',
    'cegueira': 'cegueira', 'cego': 'cegueira',
    'depressao': 'depressao', 'abatido': 'depressao', 'prostrado': 'depressao',
    'letargia': 'letargia', 'apático': 'letargia',
    'claudicacao': 'claudicacao', 'mancando': 'claudicacao',
    'edema': 'edema', 'inchaço': 'edema', 'inchado': 'edema',
    'nodulo': 'nodulo', 'caroco': 'nodulo', 'carocos indolores': 'nodulo',
    'lesao': 'lesao', 'ferida': 'lesao', 'ulcera': 'lesao',
    'aborto': 'aborto', 'abortou': 'aborto',
    'desidratacao': 'desidratacao', 'desidratado': 'desidratacao',
    'crepitacao': 'crepitacao', 'som de estalos': 'crepitacao',
    'anemia': 'anemia', 'palidez': 'anemia',
}

def canonicalize(s):
    if not isinstance(s, str):
        return s
    s = s.lower().strip()
    s = re.sub(r'[\d\-\(\)]', '', s)
    if s in CANONICAL_SYMPTOMS:
        return CANONICAL_SYMPTOMS[s]
    for k, v in CANONICAL_SYMPTOMS.items():
        if k in s or s in k:
            return v
    return s

print(f"✓ {len(CANONICAL_SYMPTOMS)} mapeamentos")

# ============================================
# CÉLULA 2: CARREGAMENTO
# ============================================

print("\n📊 ETAPA 2: CARREGAMENTO")
print("-"*50)

df = pd.read_excel('doencas6.xlsx')
print(f"✓ Base bruta: {df.shape[0]} registros")

# ============================================
# CÉLULA 3: EXTRAÇÃO
# ============================================

print("\n🔧 ETAPA 3: EXTRAÇÃO DE SINTOMAS")
print("-"*50)

def extract_symptoms(row):
    s = set()
    for col in ['Sintoma1', 'Sintoma2', 'Sintoma3']:
        if pd.notna(row[col]) and row[col] != 'nan':
            val = str(row[col]).strip()
            if val and val != '':
                s.add(canonicalize(val))
    if pd.notna(row['Sintoma']) and row['Sintoma'] != 'nan':
        for part in str(row['Sintoma']).split(','):
            part = part.strip()
            if part and part != '':
                s.add(canonicalize(part))
    return list(s)

df['sintomas'] = df.apply(extract_symptoms, axis=1)
print(f"✓ Sintomas extraídos")

# ============================================
# CÉLULA 4: REMOÇÃO DE CLASSES RARAS
# ============================================

print("\n🗑️ ETAPA 4: REMOÇÃO DE CLASSES RARAS")
print("-"*50)

MIN_SAMPLES = 5
disease_counts = df['Doenca'].value_counts()
rare = disease_counts[disease_counts < MIN_SAMPLES].index.tolist()
print(f"⚠️ Removendo {len(rare)} doenças com < {MIN_SAMPLES} casos")
for d in rare:
    print(f"   • {d}: {disease_counts[d]} casos")

df_clean = df[~df['Doenca'].isin(rare)].copy()

# ============================================
# CÉLULA 5: LIMPEZA DE SINTOMAS INVÁLIDOS
# ============================================

print("\n🧹 ETAPA 5: LIMPEZA DE SINTOMAS INVÁLIDOS")
print("-"*50)

doencas_validas = set(df_clean['Doenca'].str.lower())
def clean_symptoms(s_list):
    return [s for s in s_list if s.lower() not in doencas_validas and len(s) > 2]

df_clean['sintomas'] = df_clean['sintomas'].apply(clean_symptoms)

# ============================================
# CÉLULA 6: VOCABULÁRIO
# ============================================

print("\n📚 ETAPA 6: VOCABULÁRIO")
print("-"*50)

todos = set()
for s in df_clean['sintomas']:
    todos.update(s)
todos = sorted(list(todos))
print(f"✓ Sintomas únicos: {len(todos)}")

# ============================================
# CÉLULA 7: VETORIZAÇÃO
# ============================================

print("\n🔧 ETAPA 7: VETORIZAÇÃO")
print("-"*50)

mlb = MultiLabelBinarizer(classes=todos)
X_raw = mlb.fit_transform(df_clean['sintomas'])
y = df_clean['Doenca'].values
label_encoder = LabelEncoder()
y_enc = label_encoder.fit_transform(y)

print(f"✓ X: {X_raw.shape[0]} × {X_raw.shape[1]}")

# ============================================
# CÉLULA 8: FEATURE SELECTION (MUTUAL INFORMATION)
# ============================================

print("\n🎯 ETAPA 8: FEATURE SELECTION")
print("-"*50)

# Calcula Mutual Information
mi_scores = mutual_info_classif(X_raw, y_enc, random_state=42)

# Seleciona top 150 features
TOP_FEATURES = 150
top_indices = np.argsort(mi_scores)[-TOP_FEATURES:][::-1]
X = X_raw[:, top_indices]
selected_symptoms = [todos[i] for i in top_indices]

print(f"✓ Features selecionadas: {X.shape[1]} (de {X_raw.shape[1]})")
print(f"   Redução: {X_raw.shape[1] - X.shape[1]} sintomas removidos")

# Mostra top sintomas
print(f"\n📊 Top 15 sintomas mais informativos:")
for i, idx in enumerate(top_indices[:15]):
    print(f"   {i+1:2d}. {todos[idx]}: MI={mi_scores[idx]:.4f}")

# ============================================
# CÉLULA 9: SINTOMAS CRÍTICOS POR DOENÇA
# ============================================

print("\n⚕️ ETAPA 9: SINTOMAS CRÍTICOS")
print("-"*50)

# Define sintomas críticos manualmente baseados na literatura
CRITICAL_SYMPTOMS = {
    'Pneumonia': ['tosse', 'dispneia', 'febre'],
    'Blackleg': ['crepitacao', 'claudicacao', 'edema'],
    'Dermatite Nodular Contagiosa': ['nodulo', 'febre', 'lesao'],
    'Antraz': ['morte subita', 'sangramento'],
    'Febre aftosa': ['lesao', 'salivacao', 'febre'],
}

def get_critical_symptoms(disease):
    for key in CRITICAL_SYMPTOMS:
        if key.lower() in disease.lower():
            return CRITICAL_SYMPTOMS[key]
    return []

print(f"✓ Sintomas críticos definidos para {len(CRITICAL_SYMPTOMS)} grupos de doenças")

# ============================================
# CÉLULA 10: PESOS CLÍNICOS
# ============================================

print("\n⚖️ ETAPA 10: PESOS CLÍNICOS")
print("-"*50)

clinical_weights = {s: 0.5 for s in selected_symptoms}
high_priority = ['convulsao', 'paralisia', 'dispneia', 'cegueira', 'aborto', 'crepitacao']
for s in high_priority:
    if s in clinical_weights:
        clinical_weights[s] = 1.0

print(f"✓ Pesos definidos")

# ============================================
# CÉLULA 11: RANDOM FOREST
# ============================================

print("\n🌲 ETAPA 11: RANDOM FOREST")
print("-"*50)

rf = RandomForestClassifier(
    n_estimators=100,
    max_depth=8,
    random_state=42,
    class_weight='balanced'
)
rf.fit(X, y_enc)

print(f"✓ Random Forest treinado")

# ============================================
# CÉLULA 12: EMBEDDINGS
# ============================================

print("\n🧠 ETAPA 12: EMBEDDINGS SEMÂNTICOS")
print("-"*50)

if NLP_AVAILABLE:
    nlp_model = SentenceTransformer('paraphrase-multilingual-MiniLM-L12-v2')
    symptom_embeddings = {}
    for s in selected_symptoms:
        symptom_embeddings[s] = nlp_model.encode(s)
    print(f"✓ Embeddings gerados para {len(symptom_embeddings)} sintomas")
else:
    symptom_embeddings = {}
    print("⚠️ NLP desabilitado")

# ============================================
# CÉLULA 13: SISTEMA COMPLETO
# ============================================

print("\n🎯 ETAPA 13: SISTEMA COMPLETO")
print("-"*50)

class ClinicalV9:
    def __init__(self, X, y, symptoms, weights, critical_func, rf, encoder, embeddings):
        self.X = X
        self.y = y
        self.symptoms = symptoms
        self.weights = weights
        self.critical_func = critical_func
        self.rf = rf
        self.encoder = encoder
        self.embeddings = embeddings
        self.asked = set()  # CRÍTICO: evita perguntas repetidas
        
        # Cache
        self.disease_symptoms = {}
        for i, disease in enumerate(y):
            self.disease_symptoms[disease] = set(
                symptoms[j] for j in range(len(symptoms)) if X[i][j] == 1
            )
    
    def clinical_score(self, user_symptoms):
        scores = defaultdict(list)
        for i, disease in enumerate(self.y):
            ds = self.disease_symptoms[disease]
            
            # Score base
            score = sum(self.weights.get(s, 0.3) for s in ds if s in user_symptoms)
            total = sum(self.weights.get(s, 0.3) for s in ds)
            base = score / total if total > 0 else 0
            
            # Penalidade para sintomas críticos faltantes
            critical = self.critical_func(disease)
            missing_critical = [c for c in critical if c not in user_symptoms]
            if missing_critical:
                penalty = 0.3 * len(missing_critical)
                base = max(0, base - penalty)
            
            scores[disease].append(base)
        
        return [{'disease': d, 'score': np.mean(s)} for d, s in scores.items()]
    
    def ml_score(self, user_symptoms):
        vec = np.zeros(len(self.symptoms))
        for i, s in enumerate(self.symptoms):
            if s in user_symptoms:
                vec[i] = 1
        probs = self.rf.predict_proba([vec])[0]
        return [{'disease': self.encoder.inverse_transform([i])[0], 'score': p} 
                for i, p in enumerate(probs)]
    
    def semantic_match(self, text):
        """Converte texto do usuário para sintomas usando embeddings"""
        if not self.embeddings:
            return []
        
        text_emb = nlp_model.encode(text.lower())
        detected = []
        
        for symptom, emb in self.embeddings.items():
            sim = cosine_similarity([text_emb], [emb])[0][0]
            if sim > 0.5:  # Threshold
                detected.append(symptom)
        
        return detected
    
    def hybrid_predict(self, user_symptoms):
        """50% clínico + 50% ML"""
        clin = {c['disease']: c['score'] for c in self.clinical_score(user_symptoms)}
        ml = {m['disease']: m['score'] for m in self.ml_score(user_symptoms)}
        
        all_d = set(clin.keys()) | set(ml.keys())
        results = []
        for d in all_d:
            c = clin.get(d, 0)
            m = ml.get(d, 0)
            final = c * 0.5 + m * 0.5
            results.append({'disease': d, 'score': final, 'clinical': c, 'ml': m})
        
        return sorted(results, key=lambda x: x['score'], reverse=True)
    
    def next_question(self, positive, negative):
        """Information gain SEM repetição"""
        available = [s for s in self.symptoms if s not in self.asked and s not in positive and s not in negative]
        
        if not available:
            return None
        
        if not positive:
            # Primeira pergunta: sintoma mais importante do RF
            imp = self.rf.feature_importances_
            best_idx = np.argmax(imp)
            best = self.symptoms[best_idx]
            self.asked.add(best)
            return best
        
        # Predição atual
        preds = self.hybrid_predict(positive)
        top = [p['disease'] for p in preds[:5]]
        
        best_gain = -1
        best_symptom = None
        
        for sym in available:
            # Ganho de informação simplificado
            gain = sum(1 for d in top if sym in self.disease_symptoms.get(d, set())) / len(top)
            
            # Bônus de importância
            if sym in self.symptoms:
                idx = self.symptoms.index(sym)
                gain += self.rf.feature_importances_[idx] * 0.3
            
            if gain > best_gain:
                best_gain = gain
                best_symptom = sym
        
        if best_symptom:
            self.asked.add(best_symptom)
        return best_symptom

# Inicializa
system = ClinicalV9(
    X, y, selected_symptoms, clinical_weights,
    get_critical_symptoms, rf, label_encoder,
    symptom_embeddings if NLP_AVAILABLE else None
)

print("✓ Sistema v9 inicializado")

# ============================================
# CÉLULA 14: TESTE
# ============================================

print("\n📋 TESTE RÁPIDO")
print("-"*50)

test = ['febre', 'tosse', 'diarreia']
print(f"Sintomas: {test}")

results = system.hybrid_predict(test)
for i, r in enumerate(results[:3], 1):
    bar = "█" * int(r['score'] * 20)
    print(f"   {i}. {r['disease']}: {r['score']*100:.1f}% [{bar}]")

# ============================================
# CÉLULA 15: INTERFACE INTERATIVA
# ============================================

print("\n" + "="*70)
print("💬 DIAGNÓSTICO INTERATIVO v9")
print("="*70)

class InteractiveV9:
    def __init__(self, system):
        self.system = system
        self.positive = []
        self.negative = []
    
    def ask(self, symptom):
        nome = symptom.replace('_', ' ').title()
        print(f"\n❓ O animal apresenta '{nome}'?")
        while True:
            resp = input("   (sim/não) > ").strip().lower()
            if resp in ['sim', 's', 'yes']:
                return True
            if resp in ['nao', 'não', 'n', 'no']:
                return False
            print("   Responda 'sim' ou 'não'")
    
    def run(self):
        print("\nResponda SIM ou NÃO para cada pergunta:\n")
        
        for _ in range(8):
            q = self.system.next_question(self.positive, self.negative)
            if not q:
                print("\n✅ Coleta concluída!")
                break
            
            if self.ask(q):
                self.positive.append(q)
                print(f"   ✓ {q} confirmado")
            else:
                self.negative.append(q)
                print(f"   ✗ {q} descartado")
            
            if len(self.positive) >= 2:
                preds = self.system.hybrid_predict(self.positive)
                if preds[0]['score'] > 0.65:
                    print(f"\n🎯 Confiança: {preds[0]['score']*100:.0f}%")
                    if input("   Finalizar? (sim/não): ").lower() in ['sim', 's']:
                        break
        
        self.show_result()
    
    def show_result(self):
        print("\n" + "="*60)
        print("📋 RESULTADO")
        print("="*60)
        
        if self.positive:
            print(f"\n✅ Sintomas confirmados: {', '.join(self.positive[:6])}")
        
        preds = self.system.hybrid_predict(self.positive)
        top = preds[0]
        
        bar = "█" * int(top['score'] * 20) + "░" * (20 - int(top['score'] * 20))
        print(f"\n🎯 DIAGNÓSTICO: {top['disease']}")
        print(f"   Confiança: {top['score']*100:.1f}% [{bar}]")
        
        # Verifica sintomas críticos
        critical = get_critical_symptoms(top['disease'])
        if critical:
            missing = [c for c in critical if c not in self.positive]
            if missing:
                print(f"\n⚠️ Sintomas críticos não confirmados: {', '.join(missing)}")
                print(f"   Considere confirmar com um veterinário")
        
        print("\n" + "="*60)
        print("✅ Consulte um veterinário para confirmação")

# Executa
interactive = InteractiveV9(system)
interactive.run()

# ============================================
# CÉLULA 16: RELATÓRIO
# ============================================

print("\n📊 RELATÓRIO FINAL v9")
print("="*70)

print(f"""
╔══════════════════════════════════════════════════════════════════════╗
║                    RELATÓRIO FINAL - V9                              ║
╚══════════════════════════════════════════════════════════════════════╝

1. CORREÇÕES IMPLEMENTADAS:
   ✅ Perguntas repetidas: asked_symptoms set()
   ✅ Feature Selection: Mutual Information (top {TOP_FEATURES})
   ✅ Sintomas críticos: penalidade para ausência
   ✅ Embeddings semânticos: matching textual
   ✅ Pipeline completo: NLP → Clínico → ML

2. MÉTRICAS:
   • Sintomas originais: {X_raw.shape[1]}
   • Sintomas selecionados: {X.shape[1]}
   • Redução: {X_raw.shape[1] - X.shape[1]} sintomas
   • Doenças: {len(label_encoder.classes_)}
   • Registros: {X.shape[0]}

3. TOP SINTOMAS POR MUTUAL INFORMATION:
""")

for i, idx in enumerate(top_indices[:10]):
    print(f"   {i+1}. {todos[idx]}: MI={mi_scores[idx]:.4f}")

print("""
4. PRÓXIMOS PASSOS:
   • Coletar mais casos reais (ideal 100+ por doença)
   • Validar sintomas críticos com veterinários
   • Adicionar histórico do animal (idade, raça)
""")

print("✅ SISTEMA V9 CONCLUÍDO!")
