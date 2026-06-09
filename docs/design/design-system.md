## AgroTech – Design System

Este documento descreve o sistema de design do AgroTech, com foco em componentes, tokens, temas e padrões reutilizáveis.

---

### 1. Tokens de design

#### 1.1 Cores

```text
color.primary            = #2E7D32
color.onPrimary          = #FFFFFF
color.primaryContainer   = #A5D6A7
color.onPrimaryContainer = #0B3F15

color.secondary          = #006064
color.onSecondary        = #FFFFFF
color.secondaryContainer = #4DD0E1
color.onSecondaryContainer = #00363A

color.error              = #B00020
color.onError            = #FFFFFF

color.success            = #2E7D32
color.warning            = #F9A825
color.info               = #0288D1

light.background         = #F2F4F5
light.surface            = #FAFAFA
light.onSurface          = #1A1A1A

dark.background          = #000000
dark.surface             = #121212
dark.onSurface           = #E0E0E0
```

#### 1.2 Espaçamentos (8pt grid)

```text
space.0  = 0
space.1  = 4
space.2  = 8
space.3  = 12
space.4  = 16
space.5  = 24
space.6  = 32
space.7  = 40
space.8  = 48
```

#### 1.3 Radius

```text
radius.xs = 4
radius.sm = 8
radius.md = 12
radius.lg = 16
radius.pill = 999
```

#### 1.4 Tipografia

```text
typo.displayLarge   = 32 / 40 / w600
typo.titleLarge     = 20 / 28 / w600
typo.titleMedium    = 16 / 24 / w600
typo.bodyLarge      = 16 / 24 / w400
typo.bodyMedium     = 14 / 20 / w400
typo.labelLarge     = 14 / 20 / w500
```

---

### 2. Temas (Material 3)

#### 2.1 Tema Claro

- Utiliza `ColorScheme.fromSeed(seedColor: #2E7D32)`.
- Sobrepõe apenas cores de estado específicas (erro, sucesso, warning).
- Elevação padrão:
  - AppBar: `elevation-1`.
  - Cards principais: `elevation-1` ou `elevation-2`.
  - Diálogos: `elevation-3`.

#### 2.2 Tema Escuro

- Mesmo esquema de cores, adaptado para `brightness: Brightness.dark`.
- Fundo quase preto para melhor contraste em ambientes externos.

#### 2.3 Seleção de tema

- Opções:
  - Seguir sistema (padrão).
  - Forçar claro.
  - Forçar escuro.
- Gerenciado por um provider global (`appThemeProvider`) e persistido em storage local.

---

### 3. Componentes base

#### 3.1 `AgButton`

Variações:

- `AgButton.primary`
- `AgButton.secondary`
- `AgButton.outline`
- `AgButton.destructive`

Propriedades:

- `label`, `icon`, `onPressed`, `isLoading`, `fullWidth`.

Regras:

- Textos curtos (1–3 palavras).
- Em telas com mais de uma ação, primário à direita.

#### 3.2 `AgTextField`

Padroniza:

- Estilos de label, hint, borda.
- Ícones prefix/suffix.
- Exibição de erros abaixo do campo.

Regras:

- Sempre mostrar label, mesmo com placeholder.
- Mensagens de erro com texto claro (“Informe o identificador do animal”).

#### 3.3 `AgCard`

Tipos:

- Padrão (conteúdo neutro).
- Informativo (`info`).
- Sucesso (`success`).
- Erro (`error`).

Usos:

- Resumos de home.
- Cards de diagnóstico no chat de sintomas.

#### 3.4 `AgDialog`

Funções auxiliares:

- `showErrorDialog(context, message)`
- `showSuccessDialog(context, message)`
- `showConfirmDialog(context, title, message)`

Padrões:

- Título curto e objetivo.
- Botões nomeados com o verbo da ação (“Excluir”, “Cancelar”).

---

### 4. Layouts

#### 4.1 `AgScaffold`

Responsável por:

- AppBar padrão.
- Padding consistente nas bordas.
- Tratamento de estados comuns:
  - loading
  - empty
  - error (com botão de tentar novamente).

#### 4.2 Responsividade

- Em telas até 600dp:
  - Layout single-column.
  - Cards 100% da largura.
- Em telas > 600dp:
  - Possibilidade de listas com 2 colunas (ex.: dashboard).
  - Side panel para detalhes (futuro).

---

### 5. Estados de interface

Cada tela deve definir explicitamente estados:

- `loading`
- `success` (com dados)
- `empty` (sem dados)
- `error`

Representação:

- `loading`: `CircularProgressIndicator` central ou em botões.
- `empty`: componente `AgEmptyState` com ícone + texto + CTA.
- `error`: `AgDialog` ou `AgCard.error` ancorado no topo da tela.

---

### 6. Guidelines de composição

- Nunca misturar mais de 2–3 tamanhos de fonte por tela.
- Usar no máximo duas cores de destaque simultaneamente.
- Respeitar margens laterais de 16dp em mobile.
- Priorizar hierarquia:
  - Título da tela (Title Large).
  - Seções (Title Medium).
  - Itens de lista (Body Large).
  - Texto auxiliar (Body Medium).

