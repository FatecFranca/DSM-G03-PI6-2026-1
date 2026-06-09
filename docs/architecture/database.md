# Banco de Dados (MongoDB) — Estrutura Visual

Este documento descreve a estrutura do banco de dados do **Agrotech** (MongoDB via **Mongoose**), incluindo **coleções**, **campos** e **relacionamentos**.

## Diagrama (ER) — visão geral

```mermaid
erDiagram
  USERS {
    ObjectId _id
    string name
    string email
    string passwordHash
    date createdAt
  }

  ANIMALS {
    ObjectId _id
    string identifier
    string name
    string breed
    string farm
    date birthDate
    date createdAt
  }

  HEALTHRECORDS {
    ObjectId _id
    ObjectId animalId
    string type
    string description
    date date
    date createdAt
  }

  DISEASES {
    ObjectId _id
    string name
    string species
    string[] symptoms
    string rawSymptomsText
  }

  ANIMALS ||--o{ HEALTHRECORDS : "animalId (ref Animal)"
```

## Coleções e campos (detalhado)

### `users` (Usuários)

Arquivo do modelo: `backend/src/modules/auth/user.model.ts`

| Campo | Tipo | Obrigatório | Observações |
|------|------|-------------|------------|
| `_id` | ObjectId | sim | gerado pelo MongoDB |
| `name` | string | sim | trim |
| `email` | string | sim | **unique**, lowercase, trim |
| `passwordHash` | string | sim | hash (bcrypt) |
| `createdAt` | Date | não | default: now |

**Índices**
- `email`: único

---

### `animals` (Animais)

Arquivo do modelo: `backend/src/modules/animals/animal.model.ts`

| Campo | Tipo | Obrigatório | Observações |
|------|------|-------------|------------|
| `_id` | ObjectId | sim | gerado pelo MongoDB |
| `identifier` | string | sim | **unique**, trim (brinco/código) |
| `name` | string | não | nome do animal |
| `breed` | string | não | raça |
| `farm` | string | não | fazenda / propriedade |
| `birthDate` | Date | não | data de nascimento |
| `createdAt` | Date | não | default: now |

**Índices**
- `identifier`: único

---

### `healthrecords` (Ocorrências de saúde)

Arquivo do modelo: `backend/src/modules/health/health.model.ts`

| Campo | Tipo | Obrigatório | Observações |
|------|------|-------------|------------|
| `_id` | ObjectId | sim | gerado pelo MongoDB |
| `animalId` | ObjectId | sim | referência (`ref: "Animal"`) |
| `type` | string | sim | enum: `"Doença" \| "Praga" \| "Outro"` |
| `description` | string | sim | descrição livre |
| `date` | Date | sim | data do evento |
| `createdAt` | Date | não | default: now |

**Relacionamentos**
- `healthrecords.animalId` → `animals._id`

---

### `diseases` (Base de conhecimento veterinária)

Arquivo do modelo: `backend/src/modules/analytics/disease.model.ts`

| Campo | Tipo | Obrigatório | Observações |
|------|------|-------------|------------|
| `_id` | ObjectId | sim | gerado pelo MongoDB |
| `name` | string | sim | nome da doença |
| `species` | string | sim | default: `"cattle"` |
| `symptoms` | string[] | sim | **tags normalizadas** usadas pelo motor de matching |
| `rawSymptomsText` | string | sim | texto original de sintomas vindo do dataset/planilha |

**Como a coleção é populada**
- Por seed (planilha Excel): `backend/src/scripts/seed_vet_xlsx.ts`

## Notas importantes (modelagem)

- **MongoDB não tem “tabelas”** como SQL; aqui usamos o termo “coleções” por precisão, mas mantemos o formato tabular para facilitar leitura.
- O relacionamento mais importante hoje é **Animal → HealthRecord**.
- A coleção `diseases` funciona como base de conhecimento do módulo de IA (matching por sintomas).

