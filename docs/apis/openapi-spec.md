## AgroTech – Especificação de APIs (Resumo OpenAPI)

Esta especificação descreve, em formato textual, os principais endpoints do backend do AgroTech. Pode ser convertida para um arquivo OpenAPI 3.x completo conforme necessidade.

---

### 1. Metadados

- `openapi`: 3.0.0
- `info`:
  - `title`: AgroTech API
  - `version`: 1.0.0
  - `description`: API de backend para gerenciamento bovino e diagnósticos via IA.

- `servers`:
  - `url`: `http://localhost:3000`
    - `description`: Ambiente de desenvolvimento.

---

### 2. Segurança

```yaml
components:
  securitySchemes:
    BearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT
```

Endpoints protegidos utilizam:

```yaml
security:
  - BearerAuth: []
```

---

### 3. Schemas principais (modelos)

#### 3.1 User

```yaml
User:
  type: object
  properties:
    id:
      type: string
    name:
      type: string
    email:
      type: string
```

#### 3.2 Auth

```yaml
LoginRequest:
  type: object
  required: [email, password]
  properties:
    email:
      type: string
      format: email
    password:
      type: string

LoginResponse:
  type: object
  properties:
    token:
      type: string
    user:
      $ref: '#/components/schemas/User'
```

#### 3.3 Animal

```yaml
Animal:
  type: object
  properties:
    _id:
      type: string
    identifier:
      type: string
    name:
      type: string
    breed:
      type: string
    farm:
      type: string
    birthDate:
      type: string
      format: date-time
    createdAt:
      type: string
      format: date-time

CreateAnimalRequest:
  type: object
  required: [identifier]
  properties:
    identifier:
      type: string
    name:
      type: string
    breed:
      type: string
    farm:
      type: string
    birthDate:
      type: string
      format: date-time
```

#### 3.4 HealthRecord

```yaml
HealthRecord:
  type: object
  properties:
    _id:
      type: string
    animalId:
      type: string
    type:
      type: string
      enum: [Doença, Praga, Outro]
    description:
      type: string
    date:
      type: string
      format: date-time
    createdAt:
      type: string
      format: date-time

CreateHealthRecordRequest:
  type: object
  required: [animalIdentifier, type, description, date]
  properties:
    animalIdentifier:
      type: string
    type:
      type: string
      enum: [Doença, Praga, Outro]
    description:
      type: string
    date:
      type: string
      format: date-time
```

#### 3.5 Analytics / IA

```yaml
Question:
  type: object
  properties:
    key:
      type: string
    question:
      type: string
    description:
      type: string

DiagnosisSuggestion:
  type: object
  properties:
    id:
      type: string
    name:
      type: string
    symptoms:
      type: array
      items:
        type: string
    probability:
      type: number
      format: float
    score:
      type: integer

DiagnoseRequest:
  type: object
  required: [symptoms]
  properties:
    symptoms:
      type: array
      items:
        type: string
    excludedSymptoms:
      type: array
      items:
        type: string

AnalysisHistoryItem:
  type: object
  properties:
    id:
      type: string
    initialInput:
      type: string
    selectedSymptoms:
      type: array
      items:
        type: string
    excludedSymptoms:
      type: array
      items:
        type: string
    finalDiagnosis:
      type: string
    createdAt:
      type: string
      format: date-time

MessageEvent:
  type: object
  properties:
    id:
      type: string
    queue:
      type: string
    routingKey:
      type: string
    exchange:
      type: string
    payload:
      type: object
      additionalProperties: true
    status:
      type: string
      enum: [processed, invalid]
    error:
      type: string
    consumedAt:
      type: string
      format: date-time
```

---

### 4. Endpoints

#### 4.1 Auth

`POST /auth/register`

- Summary: Registrar um novo usuário.
- Request body: `application/json` → `LoginRequest` (mais campo `name` obrigatório).
- Responses:
  - `201` → `User`
  - `400` → erro de validação.
  - `409` → usuário já existe.

`POST /auth/login`

- Summary: Autenticação via e-mail/senha.
- Request body: `LoginRequest`.
- Responses:
  - `200` → `LoginResponse`
  - `401` → credenciais inválidas.

---

#### 4.2 Animals

`GET /animals`

- Summary: Listar animais.
- Security: `BearerAuth`.
- Responses:
  - `200`:
    ```json
    { "data": [ { ...Animal } ] }
    ```
  - `401` → não autenticado.

`POST /animals`

- Summary: Criar animal.
- Security: `BearerAuth`.
- Request body: `CreateAnimalRequest`.
- Responses:
  - `201` → `Animal`
  - `400` → campos obrigatórios ausentes.
  - `409` → identificador já cadastrado.

`GET /animals/{id}`

- Summary: Obter dados de um animal.
- Path params:
  - `id` (string, obrigatório).
- Responses:
  - `200` → `Animal`
  - `404` → não encontrado.

---

#### 4.3 Health Records

`POST /health-records`

- Summary: Criar um registro de ocorrência de saúde.
- Security: `BearerAuth`.
- Request body: `CreateHealthRecordRequest`.
- Responses:
  - `201` → `HealthRecord`
  - `400` → erro de validação.
  - `404` → animal não encontrado.

`GET /health-records/animal/{identifier}`

- Summary: Listar registros de saúde de um animal pelo identificador.
- Path params:
  - `identifier` (string).
- Responses:
  - `200` → array de `HealthRecord`.
  - `404` → animal não encontrado.

---

#### 4.4 Analytics

`GET /analytics/questions`

- Summary: Lista perguntas de sintomas disponíveis.
- Security: `BearerAuth`.
- Responses:
  - `200`:
    ```json
    { "questions": [ { ...Question } ] }
    ```

`POST /analytics/diagnose`

- Summary: Calcula diagnósticos prováveis com base em sintomas.
- Security: `BearerAuth`.
- Request body: `DiagnoseRequest`.
- Responses:
  - `200`:
    ```json
    {
      "symptoms": ["fever"],
      "suggestions": [ { ...DiagnosisSuggestion } ]
    }
    ```
  - `400` → array de sintomas vazio.

`POST /analytics/history`

- Summary: Salvar análise concluída do chat de diagnóstico.
- Security: `BearerAuth` (opcional no ambiente atual; recomendado em produção).
- Request body: payload com entrada inicial, sintomas, sugestões e mensagens do chat.
- Responses:
  - `201`:
    ```json
    { "id": "..." }
    ```
  - `400` → payload inválido.

`GET /analytics/history`

- Summary: Listar análises antigas do chat.
- Responses:
  - `200`:
    ```json
    { "data": [ { ...AnalysisHistoryItem } ] }
    ```

`GET /analytics/message-events?page=1&limit=20`

- Summary: Listar auditoria de eventos consumidos do RabbitMQ.
- Query params:
  - `page` (default 1)
  - `limit` (default 20, máx 100)
- Responses:
  - `200`:
    ```json
    {
      "data": [ { ...MessageEvent } ],
      "pagination": {
        "page": 1,
        "limit": 20,
        "total": 100,
        "totalPages": 5
      }
    }
    ```

---

### 5. Erros comuns

Padrão de erro:

```json
{
  "message": "Descrição do erro."
}
```

Códigos:

- `400` – Erro de validação / dados inválidos.
- `401` – Não autenticado.
- `403` – Acesso negado (reservado para regras futuras).
- `404` – Recurso não encontrado.
- `409` – Conflito (ex.: e-mail ou identificador existente).
- `500` – Erro interno.

