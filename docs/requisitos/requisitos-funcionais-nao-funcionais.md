## Requisitos do Sistema – AgroTech

Este documento consolida requisitos funcionais, não funcionais, casos de uso e regras de negócio do AgroTech.

---

### 1. Requisitos Funcionais

**RF01 – Cadastro de usuários**

- O sistema deve permitir o cadastro de usuários com nome, e-mail e senha.

**RF02 – Autenticação**

- O sistema deve autenticar usuários via e-mail e senha e emitir um token JWT.

**RF03 – Cadastro de animais**

- O sistema deve permitir o cadastro de animais com pelo menos:
  - Identificador único (ex.: brinco, código).
  - Campos opcionais: nome, raça, fazenda, data de nascimento.

**RF04 – Listagem de animais**

- O sistema deve listar todos os animais cadastrados, com busca e filtros básicos (futuro).

**RF05 – Detalhe de animal**

- O sistema deve exibir detalhes de cada animal, incluindo histórico de saúde associado.

**RF06 – Cadastro de ocorrências de saúde**

- O sistema deve permitir registrar ocorrências de doenças, pragas ou outros eventos de saúde por animal.

**RF07 – Consulta de ocorrências por animal**

- O sistema deve permitir consultar todas as ocorrências de saúde para um animal específico.

**RF08 – Chat de sintomas**

- O sistema deve oferecer um fluxo guiado de perguntas sobre sintomas, com respostas Sim/Não.

**RF09 – Diagnóstico baseado em sintomas**

- O sistema deve, a partir dos sintomas selecionados, sugerir doenças prováveis.

**RF10 – Atualização da base de doenças**

- O sistema deve permitir a atualização da base de doenças e sintomas a partir do dataset externo (script de seed).

---

### 2. Requisitos Não Funcionais

**RNF01 – Desempenho**

- Tempo de resposta da API deve ser inferior a 1 segundo na maioria das requisições, em condições normais.

**RNF02 – Disponibilidade**

- A solução em produção deve buscar disponibilidade >= 99% em janelas mensais.

**RNF03 – Segurança**

- Todo tráfego em produção deve ser feito via HTTPS.
- Tokens JWT não devem ser logados em texto plano.

**RNF04 – Manutenibilidade**

- O código deve seguir a arquitetura proposta (Clean Architecture + separação de camadas).

**RNF05 – Testabilidade**

- O projeto deve permitir:
  - Testes unitários de use cases e repositórios.
  - Testes de widget das principais telas (login, cadastro de animal, chat de sintomas).

**RNF06 – Usabilidade**

- A interface deve seguir guidelines de acessibilidade e boas práticas de UX, com feedback claro e mensagens de erro amigáveis.

---

### 3. Casos de Uso (exemplos)

#### UC-01 – Cadastrar Animal

- **Ator**: Usuário autenticado.
- **Pré-condições**: usuário autenticado; backend e banco disponíveis.
- **Fluxo básico**:
  1. Usuário acessa “Novo animal”.
  2. Informa identificador, dados opcionais.
  3. Sistema valida os dados localmente.
  4. Sistema envia `POST /animals`.
  5. Backend valida, persiste e retorna o animal criado.
  6. Sistema exibe confirmação e redireciona para detalhe ou lista.
- **Fluxos alternativos**:
  - 3a. Campos inválidos → sistema exibe mensagens de erro.
  - 5a. Backend retorna 409 (identificador duplicado) → mensagem clara avisando conflito.

#### UC-02 – Registrar Ocorrência de Saúde

- **Ator**: Usuário autenticado.
- **Pré-condições**: Animal previamente cadastrado.
- **Fluxo básico**:
  1. Usuário abre detalhe do animal.
  2. Seleciona “Nova ocorrência”.
  3. Preenche tipo (Doença/Praga/Outro), descrição, data.
  4. Sistema valida campos.
  5. Sistema envia `POST /health-records`.
  6. Backend persiste registro.
  7. Sistema exibe confirmação e atualiza histórico do animal.

#### UC-03 – Diagnosticar via Chat de Sintomas

- **Ator**: Técnico em saúde animal.
- **Pré-condições**: Base de doenças carregada; usuário autenticado.
- **Fluxo básico**:
  1. Usuário abre “Chat de sintomas”.
  2. Sistema chama `/analytics/questions` e exibe perguntas em sequência.
  3. Usuário responde Sim/Não para cada pergunta.
  4. Ao final, sistema envia `POST /analytics/diagnose` com sintomas positivos.
  5. Backend retorna lista de doenças prováveis com probabilidades.
  6. Sistema exibe top 3 diagnósticos com probabilidade.

---

### 4. Regras de Negócio

- Identificador de animal deve ser único.
- Não é permitido registrar ocorrência de saúde com data futura.
- Apenas usuários autenticados podem acessar recursos protegidos.
- Diagnóstico do chat é suporte; sempre exibir aviso para consultar veterinário.

---

### 5. Regras de Validação

- E-mail:
  - Deve ter formato válido (`x@y.z`).
- Senha:
  - Mínimo 6 caracteres (regras podem ser fortalecidas).
- Cadastro de animal:
  - `identifier` obrigatório e não vazio.
- Ocorrência de saúde:
  - `animalIdentifier`, `type`, `description`, `date` obrigatórios.

---

### 6. Diagrama de Componentes (descrição textual)

Componentes principais:

- **FlutterApp**: cliente móvel que consome a API.
- **BackendAPI**: serviço Node.js/Express responsável por autenticação, CRUD de dados e IA.
- **MongoDB**: banco de dados para usuários, animais, registros de saúde e doenças.
- **IAEngine**: lógica de diagnóstico implementada dentro da camada de analytics do BackendAPI.

Relacionamentos:

- `FlutterApp` → `BackendAPI`: via HTTP/JSON.
- `BackendAPI` → `MongoDB`: via driver do Mongo.
- `BackendAPI` → `IAEngine`: chamadas internas de código.

---

### 7. Diagrama de Sequência (descrição curta – Diagnóstico)

1. Usuário inicia chat no `FlutterApp`.
2. App chama `GET /analytics/questions` no `BackendAPI`.
3. `BackendAPI` consulta `MongoDB` (coleção `diseases`) e retorna perguntas.
4. Usuário responde.
5. App envia `POST /analytics/diagnose`.
6. `BackendAPI` chama o `IAEngine`, que consulta o `MongoDB`, calcula probabilidades e retorna lista de doenças prováveis.
7. App exibe o resultado ao usuário.

