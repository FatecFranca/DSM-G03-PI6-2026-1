# DSM-G03-PI6-2026-1
Repositório do GRUPO 03 do Projeto Interdisciplinar do 6º semestre DSM 2026/1. Alunos: Ellen Dias, Habbiner Soares e Gabriel Abramovick

## Agrotech 🐄🌱  
Sistema multiplataforma de gerenciamento bovino

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)  
[![Node.js](https://img.shields.io/badge/Node.js-18.x-339933?logo=nodedotjs&logoColor=white)](https://nodejs.org)  
[![MongoDB](https://img.shields.io/badge/MongoDB-Atlas%20%7C%20Community-47A248?logo=mongodb&logoColor=white)](https://www.mongodb.com)  
[![JWT](https://img.shields.io/badge/Auth-JWT-000000?logo=jsonwebtokens&logoColor=white)](https://jwt.io)  
[![Status](https://img.shields.io/badge/Status-Em%20desenvolvimento-yellow)]()  
[![License](https://img.shields.io/badge/License-MIT-blue)](#licença)

---

## Sumário

- [Visão Geral](#visão-geral)
- [Arquitetura do Sistema](#arquitetura-do-sistema)
- [Tecnologias Utilizadas](#tecnologias-utilizadas)
- [Estrutura de Pastas (Exemplo)](#estrutura-de-pastas-exemplo)
- [Pré-requisitos](#pré-requisitos)
- [Instalação e Configuração](#instalação-e-configuração)
  - [Backend (Node.js)](#backend-nodejs)
  - [Frontend (Flutter)](#frontend-flutter)
- [Variáveis de Ambiente](#variáveis-de-ambiente)
- [Como Executar o Projeto](#como-executar-o-projeto)
  - [Ambiente de Desenvolvimento](#ambiente-de-desenvolvimento)
  - [Ambiente de Produção](#ambiente-de-produção)
- [Endpoints Principais da API](#endpoints-principais-da-api)
- [Fluxo de Autenticação com JWT](#fluxo-de-autenticação-com-jwt)
- [Módulo de Mineração de Dados](#módulo-de-mineração-de-dados)
- [Chat IA e Histórico de Análises](#chat-ia-e-histórico-de-análises)
- [Mensageria RabbitMQ (Publish/Consume)](#mensageria-rabbitmq-publishconsume)
- [Funcionalidades Futuras (Roadmap)](#funcionalidades-futuras-roadmap)
- [Contribuição](#contribuição)
- [Licença](#licença)
- [Equipe de Desenvolvimento](#equipe-de-desenvolvimento)
- [Contato](#contato)

---

## Visão Geral

**Agrotech** é um sistema multiplataforma de gerenciamento bovino desenvolvido em **Flutter** (Android, iOS e Web) com backend em **Node.js** e banco de dados **MongoDB**.  
O objetivo do projeto é apoiar produtores rurais e fazendas no controle de:

- **Cadastro e histórico de animais**
- **Cadastro e gerenciamento de histórico de saúde**
- **Controle de pragas e doenças**
- **Monitoramento de ganho e perda de peso**
- **Sistema de autenticação com login e JWT**
- **Integração com módulo de mineração de dados para previsões**
- **Arquitetura baseada em serviços com mensageria**

O sistema é projetado com uma **arquitetura baseada em serviços**, utilizando **mensageria** para integração entre módulos e garantindo escalabilidade em ambientes **Cloud**.

---

## Arquitetura do Sistema

A arquitetura do **Agrotech** é orientada a serviços, com separação clara entre camadas e responsabilidades:

- **Frontend (Flutter)**  
  - Aplicação multiplataforma (Android, iOS e Web).  
  - Comunicação com o backend via **HTTP/HTTPS** (REST API).  
  - Gerenciamento de estado (ex.: `Provider`, `Bloc` ou similar).  
  - Módulos de UI específicos para:
    - Cadastro de animais  
    - Histórico de saúde  
    - Controle de pragas e doenças  
    - Monitoramento de peso  
    - Visualização de predições (mineração de dados)

- **Backend (Node.js)**  
  - API RESTful responsável por:
    - Autenticação e autorização via **JWT**  
    - CRUD de animais, histórico de saúde, pragas, doenças e pesagens  
    - Exposição de endpoints para o módulo de mineração de dados  
  - Organização em camadas:
    - **Routes** (rotas HTTP)
    - **Controllers** (lógica de orquestração)
    - **Services** (regras de negócio)
    - **Repositories/Models** (acesso ao MongoDB)

- **Banco de Dados (MongoDB)**  
  - Coleções para:
    - `users`  
    - `animals`  
    - `health_records`  
    - `diseases_pests`  
    - `weight_records`  
    - `predictions` (resultados da mineração de dados)  

- **Mensageria**  
  - Integração entre o backend principal e o módulo de mineração de dados via serviço de mensageria (ex.: **RabbitMQ**, **Kafka** ou similar).  
  - Utilizada para:
    - Enfileirar eventos relevantes (ex.: novo registro de saúde, nova pesagem).  
    - Desacoplar o fluxo principal de requisições HTTP da execução de rotinas intensivas de processamento (mineração de dados).

- **Módulo de Mineração de Dados**  
  - Serviço independente (pode ser um microserviço) consumindo eventos da fila de mensageria.  
  - Responsável por:
    - Análise de séries temporais de peso  
    - Identificação e previsão de fases de pragas  
    - Identificação e previsão de doenças  
    - Geração de *scores* de risco e recomendações  
  - Os resultados são persistidos no MongoDB e expostos pelo backend principal.

- **Infraestrutura e Hospedagem (Cloud)**  
  - Deploy da API e serviços em ambiente Cloud (ex.: AWS, GCP, Azure ou similar).  
  - Banco de dados gerenciado (ex.: MongoDB Atlas ou cluster gerenciado próprio).  
  - Integração com pipeline de CI/CD (opcional, mas recomendado).

---

## Tecnologias Utilizadas

- **Frontend**
  - **Flutter** (Dart)
  - Gerenciamento de estado (ex.: `Provider`, `Bloc`, `Riverpod` – conforme implementação)
  - Consumo de API REST

- **Backend**
  - **Node.js** (ex.: versão 18.x ou superior)
  - Framework HTTP (ex.: `Express` ou similar)
  - **JWT** para autenticação

- **Banco de Dados**
  - **MongoDB** (local ou em nuvem – ex.: MongoDB Atlas)

- **Mensageria**
  - Serviço de mensageria (ex.: **RabbitMQ**, **Kafka** ou similar)

- **Mineração de Dados**
  - Serviço/módulo de análise (ex.: Node.js, Python ou outro stack adequado a data mining/ML)
  - Algoritmos de predição e análise (ex.: regressão, classificação, time series – conforme implementação)

- **Infraestrutura**
  - Ambiente **Cloud** para deploy (ex.: Docker + orquestrador / VM / PaaS)
  - Git e GitHub para versionamento

---

## Estrutura de Pastas (Exemplo)

```text
agrotech/
  README.md
  LICENSE
  backend/
    package.json
    src/
      config/
        env/
        database/
      modules/
        auth/
          auth.controller.ts
          auth.service.ts
          auth.routes.ts
        animals/
          animals.controller.ts
          animals.service.ts
          animals.routes.ts
          animals.model.ts
        health/
          health.controller.ts
          health.service.ts
          health.routes.ts
          health.model.ts
        analytics/
          analytics.controller.ts
          analytics.service.ts
          analytics.routes.ts
      middleware/
      utils/
      app.ts
      server.ts
  frontend/
    pubspec.yaml
    lib/
      main.dart
      core/
      features/
        auth/
        animals/
        health/
        analytics/
      shared/
  mining-service/        # opcional: módulo separado de mineração
    src/
      consumers/
      models/
      services/
  docs/
    api/
    architecture/
```

---

## Pré-requisitos

- **Geral**
  - Git  
  - Conta no GitHub (para *forks* e contribuições)  
  - Acesso a um ambiente Cloud (opcional, para produção)

- **Backend**
  - **Node.js** 18.x ou superior  
  - **npm** ou **yarn**  
  - Instância do **MongoDB** (local ou remota)  
  - Serviço de mensageria (ex.: RabbitMQ/Kafka) se o módulo de mineração estiver ativo  

- **Frontend**
  - **Flutter SDK** (versão compatível com o projeto)  
  - **Dart SDK** (normalmente incluso com o Flutter)  
  - Android Studio / Xcode (para builds mobile)  
  - Navegador moderno (para Web)  

---

## Instalação e Configuração

### Backend (Node.js)

1. **Clonar o repositório**

```bash
git clone https://github.com/SEU_USUARIO/agrotech.git
cd agrotech/backend
```

2. **Instalar dependências**

```bash
npm install
# ou
yarn install
```

3. **Configurar variáveis de ambiente**  
Crie um arquivo `.env` na pasta `backend` (ver seção [Variáveis de Ambiente](#variáveis-de-ambiente)).

4. **Configurar banco de dados e mensageria**
- Certifique-se de que o **MongoDB** está em execução e acessível pela aplicação.  
- Se for utilizar o módulo de mineração baseado em mensagens, configure o serviço de mensageria (RabbitMQ, Kafka, etc.) e ajuste as variáveis de ambiente.  

---

### Frontend (Flutter)

1. **Acessar o diretório do frontend**

```bash
cd agrotech/frontend
```

2. **Instalar dependências do Flutter**

```bash
flutter pub get
```

3. **Configurar ambiente**
- Ajuste arquivos de configuração (por exemplo, `lib/core/config/api_config.dart`) com a URL do backend (ex.: `http://localhost:3000` em desenvolvimento).

---

## Variáveis de Ambiente

Crie um arquivo `.env` no diretório do **backend** com, pelo menos, as seguintes variáveis:

```env
# Servidor
PORT=3000
NODE_ENV=development

# Banco de Dados
MONGODB_URI=mongodb://localhost:27017/agrotech

# Autenticação
JWT_SECRET=sua_chave_secreta_segura
JWT_EXPIRES_IN=1d

# Mensageria (RabbitMQ)
# Opção A (URL completa):
# RABBITMQ_URL=amqp://usuario:senha@host:5672
#
# Opção B (campos separados):
RABBITMQ_HOST=localhost
RABBITMQ_PORT=5672
RABBITMQ_USER=guest
RABBITMQ_PASS=guest
RABBITMQ_EXCHANGE=agrotech.events
RABBITMQ_QUEUE=agrotech.analytics.events
RABBITMQ_BINDING_KEY=analytics.#

# Diagnóstico por planilha
DIAGNOSIS_SPREADSHEET=../mining-service/doencas4.csv
DIAGNOSIS_MAX_DISEASES=5
```

Para produção, utilize valores seguros, preferencialmente via mecanismos de *secrets* do provedor Cloud.

---

## Como Executar o Projeto

### Ambiente de Desenvolvimento

**Backend**

```bash
cd backend
npm run dev
# ou
yarn dev
```

Servidor iniciará, por exemplo, em `http://localhost:3000`.

**Frontend (Mobile/Web)**

```bash
cd frontend
# Web
flutter run -d chrome

# Android
flutter run -d emulator-5554

# iOS (macOS)
flutter run -d ios
```

Certifique-se de que a URL do backend está correta na configuração do frontend.

---

### Ambiente de Produção

- **Backend** – build/execução:

```bash
cd backend
npm run build    # se houver passo de build (TypeScript, por exemplo)
npm run start
```

- **Frontend** – Web:

```bash
cd frontend
flutter build web
# Gera arquivos estáticos em build/web para servir via servidor HTTP ou CDN
```

Para Android/iOS, gerar APK/AAB/IPA conforme o fluxo padrão do Flutter.

- **Infraestrutura**
  - Containers Docker para backend, mensageria e módulo de mineração  
  - Orquestrador (Kubernetes, ECS, etc.) ou PaaS  
  - MongoDB gerenciado em nuvem  

---

## Endpoints Principais da API

> Exemplo de modelagem. Ajuste conforme a implementação real.

### Autenticação

- **POST** `/auth/register`  
  **Descrição**: Registro de novo usuário.  

```json
{
  "name": "Nome do Usuário",
  "email": "user@example.com",
  "password": "senhaSegura123"
}
```

- **POST** `/auth/login`  
  **Descrição**: Autenticação e emissão de JWT.  

```json
{
  "email": "user@example.com",
  "password": "senhaSegura123"
}
```

**Resposta (200)**:

```json
{
  "token": "JWT_TOKEN_AQUI",
  "user": {
    "id": "123",
    "name": "Nome do Usuário",
    "email": "user@example.com"
  }
}
```

---

### Animais

- **GET** `/animals` – lista todos os animais cadastrados (JWT obrigatório).  
- **POST** `/animals` – cria um novo animal.  

```json
{
  "identifier": "BR-0001",
  "name": "Vaca 01",
  "breed": "Nelore",
  "birthDate": "2020-01-10",
  "farm": "Fazenda Exemplo"
}
```

- **GET** `/animals/:id` – detalhes de um animal.

---

### Histórico de Saúde

- **GET** `/animals/:id/health-records` – lista o histórico de saúde de um animal.  
- **POST** `/animals/:id/health-records` – adiciona novo registro de saúde.  

```json
{
  "date": "2026-03-01",
  "diagnosis": "Verminose",
  "treatment": "Vermífugo X",
  "notes": "Reaplicar em 30 dias"
}
```

---

### Controle de Peso

- **GET** `/animals/:id/weights` – lista registros de peso de um animal.  
- **POST** `/animals/:id/weights` – adiciona novo registro de peso.  

```json
{
  "date": "2026-03-01",
  "weightKg": 450.2
}
```

---

### Mineração de Dados / Previsões

- **GET** `/analytics/animals/:id/weight/predictions` – previsão de ganho/perda de peso.  
- **GET** `/analytics/pests/forecast` – previsão de fases de pragas.  
- **GET** `/analytics/diseases/forecast` – previsão de risco de doenças.  

### Chat IA (implementado)

- **GET** `/analytics/questions` – perguntas de triagem de sintomas.
- **POST** `/analytics/diagnose` – diagnóstico por sintomas selecionados.
- **POST** `/analytics/history` – salva uma análise concluída do chat.
- **GET** `/analytics/history` – lista análises antigas (até 30 mais recentes).
- **GET** `/analytics/message-events?page=1&limit=20` – auditoria de eventos consumidos da fila.

---

## Fluxo de Autenticação com JWT

1. **Registro/Login**
   - Usuário registra ou faz login via `/auth/register` ou `/auth/login`.  
   - Backend gera um **JWT** assinado com `JWT_SECRET`.

2. **Armazenamento do Token**
   - Frontend armazena o token de forma segura (ex.: `SecureStorage` no mobile, cookies `httpOnly` ou armazenamento seguro na Web).

3. **Requisições Autenticadas**
   - Endpoints protegidos exigem cabeçalho:
     - `Authorization: Bearer <JWT_TOKEN>`.

4. **Validação no Backend**
   - Middleware valida assinatura, verifica expiração (`JWT_EXPIRES_IN`) e anexa os dados do usuário à requisição.

5. **Renovação / Logout**
   - Renovação via emissão de novo token (rota de *refresh*, se existir).  
   - Logout removendo o token no frontend e, opcionalmente, invalidando no backend (ex.: *blacklist*).

---

## Módulo de Mineração de Dados

O módulo de **mineração de dados** tem como objetivo extrair conhecimento dos dados operacionais da fazenda para apoiar decisões:

- **Entradas**
  - Novos registros de saúde  
  - Novas pesagens  
  - Atualizações de cadastro de animais  
  - Dados ambientais (opcional, ex.: clima)  

- **Processamento**
  - Consumo de eventos via serviço de mensageria (**RabbitMQ**, **Kafka** ou similar).  
  - Aplicação de algoritmos estatísticos e/ou de *machine learning* para:
    - Identificar padrões históricos  
    - Modelar séries temporais de peso  
    - Detectar tendência de pragas ou doenças  

- **Saídas**
  - Previsões de:
    - **Fases de pragas**  
    - **Risco de doenças**  
    - **Ganho ou perda de peso** dos animais  
  - Resultados armazenados em coleções como `predictions` no MongoDB.  
  - Exposição via API (ex.: `/analytics/...`) para consumo pelo frontend.

- **Integração com o Frontend**
  - App Flutter consome endpoints de analytics para:
    - Exibir gráficos de evolução de peso  
    - Alertas de risco de doença  
    - Recomendações de manejo  

---

## Chat IA e Histórico de Análises

O chat de diagnóstico foi integrado com fluxo de triagem por sintomas:

1. Frontend chama `GET /analytics/questions`.
2. Usuário responde perguntas (sim/não).
3. Frontend envia:
   - `symptoms` (respostas "sim")
   - `excludedSymptoms` (respostas "não")
   para `POST /analytics/diagnose`.
4. Backend calcula o diagnóstico com base em planilha de doenças.
5. Ao finalizar, frontend salva a sessão em `POST /analytics/history`.
6. Chats antigos são exibidos via `GET /analytics/history`.

Estrutura mínima do payload de histórico:

```json
{
  "initialInput": "Febre",
  "selectedSymptoms": ["fever"],
  "excludedSymptoms": ["diarrhea"],
  "suggestions": [
    {
      "id": "sheet-1",
      "name": "Febre_Aftosa",
      "symptoms": ["fever"],
      "probability": 1,
      "score": 1
    }
  ],
  "finalDiagnosis": "Febre_Aftosa",
  "chatMessages": [
    { "tipo": "usuario", "texto": "Febre", "hora": "2026-05-06T14:00:00.000Z" },
    { "tipo": "ia", "texto": "Diagnóstico final calculado pelo algoritmo.", "hora": "2026-05-06T14:00:03.000Z" }
  ]
}
```

---

## Mensageria RabbitMQ (Publish/Consume)

O backend publica eventos de analytics e também consome a fila para auditoria:

- Exchange: `agrotech.events` (topic)
- Queue: `agrotech.analytics.events`
- Binding key: `analytics.#`

Eventos publicados atualmente:

- `analytics.questions.requested`
- `analytics.diagnosis.completed`

Consumer:

- Iniciado no bootstrap do backend.
- Faz `ack` de mensagens válidas.
- Faz `nack` sem requeue em payload inválido.
- Persiste auditoria em Mongo na coleção `MessageEvent`.

Teste rápido:

1. Suba o backend (`npm run dev`).
2. Faça uma chamada para `/analytics/diagnose`.
3. Consulte:
   - `GET /analytics/message-events?page=1&limit=10`
   para validar consumo com `status: "processed"`.

---

## Funcionalidades Futuras (Roadmap)

- **Integração com dispositivos IoT**
  - Coleira inteligente / balança automatizada para registro automático de peso.

- **Dashboard gerencial avançado**
  - KPIs, relatórios customizáveis e exportação (PDF/Excel).

- **Integração com outros sistemas**
  - ERPs agrícolas, sistemas de compra de insumos e venda de gado.

- **Módulo offline**
  - Operação offline com sincronização automática quando houver conexão.

- **Notificações em tempo real**
  - Alertas via push notifications, SMS ou e-mail para eventos críticos.

- **Aprimoramento dos modelos de predição**
  - Ajuste fino de modelos de ML e inclusão de mais variáveis (clima, solo, histórico regional).

---

## Contribuição

Contribuições são bem-vindas! Para colaborar:

1. **Faça um fork** do repositório.  
2. Crie uma **branch** para sua feature/bugfix:

```bash
git checkout -b feature/minha-feature
```

3. Implemente suas alterações, incluindo **testes** quando aplicável.  
4. Garanta que o código esteja formatado e passe por linters (se configurados).  
5. Faça o **commit** das mudanças:

```bash
git commit -m "feat: descreva sua mudança"
```

6. Envie a branch:

```bash
git push origin feature/minha-feature
```

7. Abra um **Pull Request** descrevendo:
   - O problema que você resolveu  
   - A solução proposta  
   - Passos para testar  

---

## Licença

Este projeto é licenciado sob os termos da **MIT License**.  
Veja o arquivo `LICENSE` para mais detalhes.

---

## Equipe de Desenvolvimento

- **Habbiner Soares de Andrade** – Backend / Arquitetura  
  - GitHub: [https://github.com/habbiner](https://github.com/habbiner)

- **Éllen Dias** – Frontend / UX  
  - GitHub: [https://github.com/ellendias01](https://github.com/ellendias01)

- **Gabriel Abramovick** – Backend / Data & Analytics  
  - GitHub: [https://github.com/Bortoliero](https://github.com/Bortoliero)

---

## Contato

Para dúvidas, sugestões ou interesse em utilizar o **Agrotech** em produção, abra uma **issue** no repositório ou entre em contato pelos perfis GitHub da [Equipe de Desenvolvimento](#equipe-de-desenvolvimento).  
