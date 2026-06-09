## AgroTech – Guia de UX/UI

### Visão geral

Este documento define a identidade visual, princípios de UX e diretrizes de interface do aplicativo **AgroTech**, servindo como referência para designers, desenvolvedores e stakeholders.

---

### 1. Identidade visual

- **Nome**: AgroTech  
- **Domínio**: Gestão bovina com apoio de IA.  
- **Pilares de marca**:
  - Confiabilidade
  - Assistência inteligente
  - Simplicidade operacional

**Mood do produto**

- Profissional, porém acolhedor.
- Orientado a dados, mas com linguagem simples.
- Visual inspirado em natureza (campo) com toques tecnológicos.

---

### 2. Paleta de cores

**Primárias**

- `primary`: `#2E7D32` – Ações principais, botões primários.
- `onPrimary`: `#FFFFFF`.
- `primaryContainer`: `#A5D6A7`.
- `onPrimaryContainer`: `#0B3F15`.

**Secundárias**

- `secondary`: `#006064` – IA, analytics, áreas de insight.
- `onSecondary`: `#FFFFFF`.
- `secondaryContainer`: `#4DD0E1`.
- `onSecondaryContainer`: `#00363A`.

**Estado**

- `error`: `#B00020`, `onError`: `#FFFFFF`.
- `success`: `#2E7D32`.
- `warning`: `#F9A825`.
- `info`: `#0288D1`.

**Superfície**

- Claro:
  - `background`: `#F2F4F5`
  - `surface`: `#FAFAFA`
  - `onSurface`: `#1A1A1A`
- Escuro:
  - `background`: `#000000`
  - `surface`: `#121212`
  - `onSurface`: `#E0E0E0`

---

### 3. Tipografia

Baseada em Material 3, com foco em legibilidade em ambientes externos (uso em campo).

- **Display** (títulos principais): 32 / 40, peso 600.
- **Title Large**: 20 / 28, peso 600.
- **Title Medium**: 16 / 24, peso 600.
- **Body Large**: 16 / 24, peso 400.
- **Body Medium**: 14 / 20, peso 400.
- **Label Large**: 14 / 20, peso 500.

Regras:

- Texto de corpo mínimo 14 pt.
- Nunca usar menos de 12 pt (apenas em labels secundárias).
- Seguir escala modular; evitar tamanhos arbitrários.

---

### 4. Grid e espaçamentos

Base: **8pt grid system**.

- `space-0` = 0
- `space-1` = 4
- `space-2` = 8
- `space-3` = 12
- `space-4` = 16
- `space-5` = 24
- `space-6` = 32

Aplicações:

- Padding horizontal padrão de telas: 16.
- Espaço entre seções principais: 24–32.
- Espaço entre elementos de formulário: 8–12.

---

### 5. Sistema de ícones

- Padrão: **Material Icons Outlined**.
- Grupos:
  - Navegação: `home`, `list`, `settings`, `person`.
  - Animais: `pets`, `agriculture`.
  - Saúde: `sick`, `healing`, `vaccines`.
  - IA/Analytics: `analytics`, `insights`, `psychology`.
  - Estados: `error`, `check_circle`, `warning`, `info`.

Regra: usar sempre a mesma família de ícones em todo o app, evitando misturar estilos.

---

### 6. Heurísticas de Nielsen aplicadas

- **Visibilidade do status**
  - Loaders em requisições.
  - Estados vazios explicando o que fazer.
  - Feedback visual imediato após ações (salvar, erro).

- **Compatibilidade com o mundo real**
  - Vocabulário de domínio (rebanho, lote, ocorrência de doença, etc.).
  - Nomes de telas intuitivos: “Animais”, “Saúde”, “Chat de sintomas”.

- **Controle e liberdade do usuário**
  - Possibilidade de cancelar formulários.
  - Botão “Iniciar novo diagnóstico” no chat de sintomas.

- **Consistência e padrões**
  - Mesma estrutura de formulários.
  - Padrão de feedback de erro (cor, ícone, mensagem).

- **Prevenção de erros**
  - Validações inline antes de enviar para a API.
  - Máscaras/formatação para datas e campos numéricos (futuro).

- **Reconhecimento em vez de memorização**
  - Listas com informações-chave (nome, raça, fazenda).
  - Preenchimento automático onde possível (futuro).

---

### 7. Acessibilidade (WCAG)

- Contraste mínimo 4.5:1 para texto normal.
- Áreas de toque >= 48x48.
- Suporte a `textScaleFactor`.
- Informação de estado nunca apenas por cor (texto + ícone).
- Elementos focáveis em ordem lógica (importante para acessibilidade futura com teclado/leitores).

---

### 8. Padrões de telas (wireframes conceituais)

#### 8.1 Login

- Logo AgroTech + nome da solução.
- Campos:
  - E-mail
  - Senha
- Ações:
  - Botão primário “Entrar”.
  - Link “Criar conta”.
  - Link “Esqueci a senha” (futuro).

Erros:

- Mensagem clara abaixo do campo com erro.
- Modal em caso de erro do servidor (ex.: indisponibilidade).

#### 8.2 Home

- AppBar com título “AgroTech” + avatar do usuário.
- Cards de resumo:
  - Total de animais.
  - Últimas ocorrências críticas.
  - Atalho para chat de sintomas.
- Lista “Últimos eventos” com datas e icons.

#### 8.3 Lista de Animais

- Barra de busca.
- Filtros (por fazenda, raça – futuro).
- Lista de `ListTile`:
  - Título: nome ou identificador.
  - Subtítulo: raça + fazenda.
  - Ícone de status (ex.: alerta de risco).
- FAB “Novo animal”.

#### 8.4 Detalhe de Animal

- Seção de dados básicos.
- Seção de histórico de saúde (lista curta).
- Ações:
  - “Nova ocorrência”.
  - “Abrir chat de sintomas”.

#### 8.5 Chat de Sintomas

- Conversa em balões:
  - Perguntas (esquerda, cinza).
  - Respostas (direita, verde).
- Botões grandes de Sim/Não.
- Ao final, card de diagnóstico com:
  - Top 3 doenças e probabilidade aproximada.
  - Aviso de que não substitui avaliação veterinária.

---

### 9. Guidelines de uso de componentes

- **Botões**
  - Primário: ações principais (salvar, confirmar).
  - Secundário/outline: ações alternativas (cancelar, voltar).
  - Disabled: opacidade reduzida e sem interação.

- **Formulários**
  - Labels sempre visíveis (não apenas placeholders).
  - Mensagens de ajuda curtas quando necessário.
  - Erros em vermelho com ícone e texto claro.

- **Listas**
  - Nunca mostrar tela vazia “seca”: sempre exibir estado vazio com texto explicando.

- **Diálogos**
  - Usar para confirmações e erros críticos.
  - Mínimo de textos; foco na decisão do usuário.

