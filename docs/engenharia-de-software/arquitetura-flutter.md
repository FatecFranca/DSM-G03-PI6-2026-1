## Arquitetura Flutter – AgroTech

Este documento descreve a arquitetura do aplicativo Flutter do AgroTech, baseada em **Clean Architecture**, **feature-first** e **Riverpod** para gerenciamento de estado.

---

### 1. Visão geral

Objetivos da arquitetura:

- Separar claramente regras de negócio, infraestrutura e UI.
- Facilitar testes unitários, de widget e de integração.
- Permitir evolução do app com novas features sem grande acoplamento.

A arquitetura é organizada em camadas:

- `presentation` (UI + estado da UI)
- `domain` (regras de negócio, entidades, use cases)
- `data` (integração com APIs, bancos, cache)
- `core`/`shared` (infraestruturas cross-cutting)

---

### 2. Estrutura de pastas

```text
lib/
  core/
    config/
      environment.dart
      router.dart
      theme.dart
    errors/
      exceptions.dart
      failure.dart
    network/
      dio_client.dart
      interceptors/
    storage/
      secure_storage.dart
    utils/
      validators.dart
      formatters.dart
  shared/
    widgets/
      ag_button.dart
      ag_text_field.dart
      ag_card.dart
      ...
    providers/
      app_theme_provider.dart
      auth_state_provider.dart
  features/
    auth/
      domain/
        entities/user.dart
        repositories/auth_repository.dart
        usecases/login_usecase.dart
        usecases/register_usecase.dart
      data/
        datasources/auth_remote_datasource.dart
        models/user_model.dart
        repositories/auth_repository_impl.dart
      presentation/
        providers/auth_providers.dart
        pages/login_page.dart
        pages/register_page.dart
        widgets/login_form.dart
    animals/
      domain/
        entities/animal.dart
        repositories/animal_repository.dart
        usecases/get_animals_usecase.dart
        usecases/create_animal_usecase.dart
      data/
        datasources/animal_remote_datasource.dart
        models/animal_model.dart
        repositories/animal_repository_impl.dart
      presentation/
        providers/animal_providers.dart
        pages/animal_list_page.dart
        pages/animal_form_page.dart
        pages/animal_detail_page.dart
    health/
      ...
    analytics/
      ...
  app.dart
  main.dart
```

---

### 3. Camadas e responsabilidades

#### 3.1 Domain

Contém:

- **Entidades** (`User`, `Animal`, `HealthRecord`, `DiagnosisSuggestion`).
- **Interfaces de repositório**: contratos que definem operações (ex.: `AuthRepository.login`).
- **Use cases**:
  - Uma classe por ação de negócio:
    - `LoginUseCase`
    - `RegisterUseCase`
    - `GetAnimalsUseCase`
    - `CreateAnimalUseCase`
    - `GetQuestionsUseCase`
    - `DiagnoseUseCase`

Características:

- Totalmente agnóstico de Flutter, HTTP, UI.
- Focado em **o que** o app faz, não em **como**.

#### 3.2 Data

Contém:

- **Models** (DTOs) que espelham o formato da API.
- **Data sources**:
  - `RemoteDataSource` (REST, GraphQL, etc.).
  - `LocalDataSource` (cache local, banco embarcado – futuro).
- **Implementações de repositórios**:
  - Ex.: `AuthRepositoryImpl` implementa `AuthRepository` usando `AuthRemoteDataSource`.

Responsabilidade:

- Traduzir dados externos para entidades de domínio e vice-versa.
- Tratar erros técnicos (HTTP, parsing, timeouts) e convertê-los em exceções ou `Failure`.

#### 3.3 Presentation

Contém:

- **Páginas** e widgets (Flutter).
- **Providers Riverpod** para estado de UI.

Exemplos:

- `AuthController` (StateNotifier) controla:
  - estado de login (loading/success/error).
  - chama `LoginUseCase`.
- `AnimalListController` (AsyncNotifier) gerencia:
  - carregamento da lista de animais.
  - tratamento de erros e estado vazio.

#### 3.4 Core e Shared

- `core`:
  - Infraestrutura genérica (HTTP client, interceptors, storage).
  - Tratamento de erros (exceptions, failure).
  - Configuração de tema, rotas, environment.
- `shared`:
  - Widgets reutilizáveis (design system).
  - Providers globais (auth state, tema).

---

### 4. Fluxo de dados (exemplo: Diagnóstico de sintomas)

1. `AnalyticsPage` (presentation) coleta respostas do usuário.
2. Provider `diagnoseProvider` chama `DiagnoseUseCase` com os sintomas.
3. `DiagnoseUseCase` chama `AnalyticsRepository.diagnose(symptoms)`.
4. `AnalyticsRepositoryImpl` delega a `AnalyticsRemoteDataSource.diagnose`.
5. `AnalyticsRemoteDataSource` faz `POST /analytics/diagnose` com o `DioClient`.
6. Resposta JSON é convertida em `DiagnosisSuggestionModel` e depois em `DiagnosisSuggestion`.
7. Use case retorna `Either<Failure, List<DiagnosisSuggestion>>`.
8. Provider ajusta o estado de UI e o chat mostra o resultado.

---

### 5. Gerenciamento de estado com Riverpod

- `Provider` para dependências puras (ex.: `DioClient`).
- `StateNotifierProvider`/`AsyncNotifierProvider` para fluxos com mutações.
- Separação:
  - Providers de domínio (chamam use cases).
  - Providers de UI (filtros, seleção, etc.).

Benefícios:

- Estados previsíveis.
- Fácil mocking em testes.
- Integração com `ConsumerWidget` sem boilerplate excessivo.

---

### 6. Escalabilidade

Estratégias:

- Cada `feature` isolada em seu próprio módulo (`features/animals`, `features/analytics`, etc.).
- Interfaces de repositório permitem trocar implementações (ex.: trocar backend ou adicionar cache).
- Estender com novas plataformas (Web, Desktop) sem alterações na camada de domínio.

---

### 7. Boas práticas adicionais

- Seguir SOLID:
  - Use cases pequenos (Single Responsibility).
  - Repositórios envolvidos apenas com orquestração de dados (Open/Closed).
- Evitar lógica de negócio em widgets.
- Evitar acesso direto ao `DioClient` a partir da UI.
- Padronizar tratamento de erros e mensagens (UI recicla strings de erro de `Failure`).

