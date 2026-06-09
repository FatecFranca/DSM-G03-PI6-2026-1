## Arquitetura de IA – AgroTech

Este documento descreve como a “IA” do AgroTech funciona do ponto de vista de engenharia, incluindo dataset, pipeline de KDD e uso dentro do app.

---

### 1. Objetivo

Fornecer um **apoio à decisão** para técnicos e produtores ao analisar sintomas relatados em animais, sugerindo doenças prováveis com base em:

- Base de conhecimento de doenças e sintomas.
- Similaridade entre sintomas selecionados e sintomas registrados no dataset.

Importante: o sistema **não substitui** avaliação de médico veterinário. Sempre exibir disclaimer na UI.

---

### 2. Dataset

- **Origem**: HuggingFace Datasets – `Dharine/livestock_411`.
- **Tipo**: Tabela de doenças de animais (com foco em bovinos).
- **Campos de interesse** (nomes podem variar levemente entre versões):
  - `Disease Name` / `Disease` / `disease`
  - `Species`
  - `Symptoms` / `symptoms` / `Signs`

Os dados são consumidos pelo backend via script de seed (`src/scripts/seed_diseases.ts`) e inseridos na coleção `diseases` do MongoDB.

---

### 3. Modelo de dados de doenças

Documento `Disease` no MongoDB:

```json
{
  "_id": "...",
  "name": "Bovine Spongiform Encephalopathy (BSE)",
  "species": "cattle",
  "symptoms": ["fever", "weight_loss", "nasal_discharge"],
  "rawSymptomsText": "Abortion, joint swelling, fever, lethargy, ..."
}
```

- `symptoms`: lista de **tags normalizadas** usadas pelo motor de diagnóstico.
- `rawSymptomsText`: texto original completo de sintomas, mantido para rastreabilidade.

---

### 4. Pipeline KDD (Knowledge Discovery in Databases)

#### 4.1 Seleção

- O script de seed faz `GET` na API do dataset (`datasets-server.huggingface.co`) para obter até N linhas do split `train`.

#### 4.2 Pré-processamento

Para cada linha:

- Conversão de texto para minúsculas.
- Remoção de campos vazios.
- Normalização de nomes de colunas (`Disease Name`, `Disease` etc.).

#### 4.3 Transformação (extração de sintomas)

Aplicação de regras heurísticas sobre `Symptoms` / `Signs`:

- Se o texto contiver “fever” ou “pyrexia” → adiciona `fever`.
- Se contiver “weight loss”, “emaciation” ou “reduced weight” → `weight_loss`.
- Se contiver “nasal discharge”, “cough”, “dyspnea”, “respiratory” → `nasal_discharge`.
- Se contiver “diarrhea” ou “diarrhoea” → `diarrhea`.

Essas tags podem ser estendidas no futuro para cobrir mais sintomas.

#### 4.4 Carga

- Antes de inserir, a coleção `diseases` é limpa (`deleteMany({})`).
- Em seguida, todos os documentos processados são inseridos com:
  - `name`, `species`, `symptoms`, `rawSymptomsText`.

---

### 5. Motor de diagnóstico (fluxo atual)

Endpoint: `POST /analytics/diagnose`

1. Recebe:

```json
{
  "symptoms": ["fever", "diarrhea"]
}
```

2. O backend recebe:
- `symptoms`: sintomas afirmados pelo usuário.
- `excludedSymptoms`: sintomas negados no wizard (sim/não).

3. O motor atual lê a base `mining-service/doencas4.csv` (configurável por env) e:
- limita o universo a `DIAGNOSIS_MAX_DISEASES` (padrão: 5);
- exclui doenças incompatíveis com `excludedSymptoms`;
- calcula score/probabilidade por interseção com `symptoms`.

4. Para cada doença:

- `matches = |symptoms_usuario ∩ symptoms_doenca|`
- `total = |symptoms_doenca|`
- `probability = matches / total` (0 a 1).

5. Retorna doenças ordenadas por `probability` descrescente com campos:

```json
{
  "id": "...",
  "name": "string",
  "symptoms": ["fever", "diarrhea"],
  "probability": 0.75,
  "score": 3
}
```

Este método é um classificador **baseado em similaridade de sintomas** com exclusão explícita de sintomas negados para reduzir falsos positivos.

---

### 6. Perguntas do chat de sintomas

Endpoint: `GET /analytics/questions`

- Lê todas as doenças da base.
- Extrai o conjunto de chaves `symptoms`.
- Para cada chave, há um mapeamento para:
  - `question` (em português, linguagem natural).
  - `description` (explicação curta).

Exemplo (no backend):

```ts
symptomQuestionMap["fever"] = {
  question: "O animal está com febre ou temperatura corporal elevada?",
  description: "Inclui febre, aumento de temperatura, prostração associada a febre."
};
```

O app Flutter consome essa lista e constrói um “wizard” de perguntas Sim/Não.

---

### 7. Fluxo de dados da IA

1. Flutter chama `/analytics/questions` e mostra perguntas para o usuário.
2. Usuário responde (Sim/Não) para cada sintoma.
3. App envia sintomas “Sim” e “Não” para `/analytics/diagnose`:

```json
{
  "symptoms": ["fever", "diarrhea"],
  "excludedSymptoms": ["nasal_discharge", "weight_loss"]
}
```
4. Backend calcula probabilidades e retorna top N doenças prováveis.
5. App mostra:
   - Principal diagnóstico com probabilidade.
   - Até 3 opções mais prováveis, em ordem.
   - Mensagem de alerta sobre necessidade de avaliação veterinária.

6. Ao finalizar, app persiste a sessão:
- `POST /analytics/history`
- consulta histórico em `GET /analytics/history`

---

### 8. Segurança e privacidade

- A API de IA **não recebe dados pessoais do usuário**, apenas sintomas genéricos.
- Associação com um animal específico é opcional e, se usada, deve ser feita por ID interno (sem dados sensíveis do proprietário).
- Logs:
  - Devem ocultar tokens JWT.
  - Podem registrar sintomas e doenças sugeridas de forma anonimizada para melhoria contínua.

---

### 9. Atualização do modelo

- Atualização planejada via execução periódica de:

```bash
npm run seed:diseases
```

- Deve ser parte do processo de deploy em homologação/produção.
- Pode ser agendada em CI/CD (ex.: GitHub Actions, CronJob em Kubernetes).

---

### 10. Evolução futura (ML mais sofisticado)

Possíveis caminhos:

- Treinar um classificador supervisionado (ex.: Naive Bayes, Random Forest) a partir das tuplas **(sintomas → doença)** do dataset.
- Exportar modelo (ex.: ONNX, TensorFlow SavedModel) e carregá-lo em um microserviço separado.
- Manter a API `/analytics/diagnose`, mas mover a lógica de similaridade para o modelo treinado.

Enquanto isso não é necessário, o modelo atual de similaridade de sintomas oferece um equilíbrio adequado entre simplicidade, transparência e utilidade prática.

