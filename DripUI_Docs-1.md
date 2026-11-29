# DripUI — Documentação completa

Biblioteca de interface do **Drip Menu**: só a GUI, sem opções embutidas.

Você hospeda o `DripUI.lua` (GitHub raw, Pastebin, etc.) e o menu só chama os métodos abaixo.  
A sintaxe é compatível com WindUI (`Window:Tab`, `Tab:Section`, `Toggle`, `Dropdown`…), então migrar é trocar a linha de load.

---

## Sumário

1. [Carregar](#1-carregar)
2. [Criar a janela](#2-criar-a-janela)
3. [Métodos da janela](#3-métodos-da-janela)
4. [Abas](#4-abas)
5. [Organização das opções](#5-organização-das-opções)
6. [Elementos](#6-elementos)
7. [Notificações e tags](#7-notificações-e-tags)
8. [Ícones](#8-ícones)
9. [Tema](#9-tema)
10. [Prefixos e atalhos](#10-prefixos-e-atalhos)
11. [Observações](#11-observações)
12. [Exemplo completo](#12-exemplo-completo)
13. [Migração do Drip Menu](#13-migração-do-drip-menu)

---

## 1. Carregar

```lua
local Drip = loadstring(game:HttpGet("https://raw.githubusercontent.com/SEU_USUARIO/SEU_REPO/main/DripUI.lua"))()
```

Depois do load, a biblioteca também fica em:

```lua
getgenv().DripUI
```

Você pode usar `Drip` ou `getgenv().DripUI` — é o mesmo objeto.

---

## 2. Criar a janela

```lua
local Window = Drip:CreateWindow({
    Title      = "Drip Menu",
    Author     = "willz",
    Version    = "V8.7.1",
    Icon       = "rbxassetid://123456789",
    Background = "https://raw.githubusercontent.com/.../fundo.jpg",
    FabImage   = "https://github.com/.../botao.png",
    FabSize    = 52,
    ToggleKey  = Enum.KeyCode.RightShift,
})
```

Atalho equivalente:

```lua
local Window = Drip:Create({ Title = "Drip Menu" })
```

### Campos aceitos

| Campo | Tipo | Padrão | Descrição |
|---|---|---|---|
| `Title` | string | `"Drip Menu"` | Nome na barra superior |
| `Author` | string | — | Mostra `por: <Author>` ao lado do título |
| `Version` | string | — | Aparece antes do autor (telas largas) |
| `Icon` | string/number | — | Logo da barra e, se não houver Fab, do botão flutuante |
| `Background` | URL | — | Imagem de fundo (baixa com `writefile` + `getcustomasset`) |
| `FabIcon` | `rbxassetid://` | — | Imagem do botão flutuante |
| `FabImage` | URL | — | Imagem do FAB baixada por URL (prioridade sobre `FabIcon`) |
| `FabSize` | number | `52` | Lado do botão flutuante |
| `FabPosition` | UDim2 | centro esquerdo | Posição inicial do FAB |
| `ToggleKey` | KeyCode | `RightShift` | Tecla que abre/fecha |
| `Theme` | table | — | Cores (veja [Tema](#9-tema)) |

Campos desconhecidos (`Folder`, `Size`, `Transparent`…) são **ignorados**. Scripts feitos para WindUI não quebram.

### Comportamento

- **Uma janela por vez**: criar outra destrói a anterior (evita menu duplicado).
- **Tamanho automático**: ~60% da largura e ~74% da altura da tela, com limites.
- **Responsivo**:
  - tela estreita → sidebar com ícone + nome curto centralizado
  - tela larga → sidebar com ícone + nome completo
- **Botão `–`**: minimiza e deixa o FAB (quadrado arredondado, arrastável, borda em gradiente).
- **Botão `×`**: pede confirmação antes de fechar.

---

## 3. Métodos da janela

```lua
Window:Tab({ Title = "Visual", Icon = "pallet" })
Window:Tag({ Title = "ON", Color = Color3.fromRGB(88, 214, 141) })
Window:Notify({ Title = "Oi", Content = "Texto", Duration = 4, Type = "success" })
Window:SetToggleKey(Enum.KeyCode.F4)
Window:SetTitle("Novo título")
Window:SelectTab("Visual")   -- por nome ou pelo objeto da aba
Window:Open()
Window:Close()
Window:Toggle()
Window:EditOpenButton({ Icon = "rbxassetid://123" })
Window:Destroy()
```

### Propriedades úteis

| Propriedade | O que é |
|---|---|
| `Window.Gui` | ScreenGui principal |
| `Window.Fab` | Botão flutuante (ImageButton) |
| `Window.Tabs` | Tabela `{ [nome] = Tab }` |

---

## 4. Abas

```lua
local Tab = Window:Tab({
    Title = "Visual",
    Icon  = "pallet",   -- opcional
})
```

### Ícone da aba

Aceita, nesta ordem:

1. `Icon` passado no `Tab({...})`
2. Nome interno mapeado (ex.: `"Visual"` → `pallet`)
3. Fallback: `spark`

### Nomes das abas

- Sempre visíveis (incluindo mobile / tela estreita).
- Em layout compacto: ícone em cima, nome curto embaixo (fonte menor, centralizado).
- Em layout largo: ícone à esquerda + nome completo ao lado.

### Métodos da aba

```lua
Tab:Section({ Title = "Jogador" })
Tab:Divider()
Tab:Select()
Tab:Button({ ... })
Tab:Toggle({ ... })
-- todos os elementos da seção 6 também funcionam direto na aba
```

---

## 5. Organização das opções

O layout foi pensado para **não confundir** quem monta o menu.

### Regras simples

1. **Crie elementos na ordem em que quer que apareçam.**
2. Use `Section` para agrupar opções com um título.
3. Use `Divider` quando quiser **começar um grupo novo sem título**.
4. Elementos criados direto na `Tab` (sem Section) caem no grupo atual; se não houver grupo, a lib cria um automaticamente.

### Section

```lua
local Sec = Tab:Section({ Title = "Movimento" })
Sec:Toggle({ Title = "Speed" })
Sec:Slider({ Title = "Valor", Min = 16, Max = 100, Value = 16 })
```

- Gera um título em negrito + cartões das opções embaixo.
- `Sec:Destroy()` remove a seção inteira.

### Divider

```lua
Tab:Divider()
Tab:Toggle({ Title = "Outra opção" })  -- começa grupo novo, sem título
```

### Colunas

- **1 coluna** quando há poucas opções ou a janela é estreita.
- **2 colunas** só quando a janela é larga **e** há conteúdo suficiente (~7 itens somados).
- A distribuição é recalculada sozinha ~0,25 s depois da última opção criada.

Você **não precisa** escolher coluna manualmente. Só organize com `Section` / `Divider`.

### Fluxo recomendado

```lua
local Tab = Window:Tab({ Title = "Principal", Icon = "settings" })

local Mov = Tab:Section({ Title = "Movimento" })
Mov:Toggle({ Title = "Speed", Callback = function(on) end })
Mov:Slider({ Title = "WalkSpeed", Min = 16, Max = 80, Value = 16, Callback = function(v) end })

Tab:Divider()

local Vis = Tab:Section({ Title = "Visual" })
Vis:Toggle({ Title = "ESP" })
Vis:Dropdown({ Title = "Estilo", Values = { "Box", "Corner" }, Value = "Box" })
```

---

## 6. Elementos

Todos funcionam em `Tab` e em `Section`.  
O `Callback` roda em `task.spawn` protegido: erro vira `[DripUI] ...` no console e **não** derruba o menu.

### Button

```lua
Sec:Button({
    Title = "Executar",
    Desc = "Dica (hover / desktop)",
    Callback = function() end,
})
```

Métodos: `:SetTitle(t)`, `:Destroy()`.

### Toggle

```lua
local t = Sec:Toggle({
    Title = "ESP",
    Value = false,
    Callback = function(on) end,
})
t:Set(true)           -- muda sem Callback
t:Set(true, false)    -- muda e dispara Callback
t:Get()               -- true/false
```

### Slider

```lua
local s = Sec:Slider({
    Title = "Velocidade",
    Min = 16,
    Max = 100,
    Value = 16,
    Step = 1,
    Suffix = " st/s",
    Callback = function(v) end,
})
s:Set(50)
s:Get()
```

Com `Step` decimal (ex.: `0.1`), o valor exibido ganha casas decimais.

### Dropdown

```lua
local d = Sec:Dropdown({
    Title = "Método",
    Values = { "Matar", "Observar" },
    Value = "Matar",
    Callback = function(v) end,
})
d:Refresh({ "A", "B", "C" })
d:Select("B")   -- sem Callback
d:Set("B")      -- alias de Select
```

`Values` aceita strings ou tabelas com `Title` / `Name`.

### Input

```lua
local i = Sec:Input({
    Title = "Nome",
    Value = "",
    Placeholder = "digite...",
    Callback = function(texto) end,  -- no FocusLost
})
i:Set("novo texto")
```

### Keybind

```lua
Sec:Keybind({
    Title = "Tecla",
    Value = Enum.KeyCode.F,   -- ou "F"
    Callback = function(key) end,
})
```

Toque no cartão e aperte uma tecla. `Esc` mantém a atual.

### Paragraph

```lua
local p = Sec:Paragraph({
    Title = "Aviso",
    Desc = "Texto mais longo, sempre visível.",
})
p:SetTitle("...")
p:SetDesc("...")
```

Use Paragraph quando o texto precisa aparecer **sempre** (no celular, `Desc` de outros elementos não aparece).

### Loader remoto (padrão útil)

```lua
Sec:Button({
    Title = "Drone",
    Desc = "Controla um drone.",
    Callback = function()
        local ok, err = pcall(function()
            loadstring(game:HttpGet("URL"))()
        end)
        Window:Notify({
            Title = "Drone",
            Content = ok and "Carregado!" or "Erro ao carregar.",
            Type = ok and "success" or "error",
        })
        if not ok then warn(err) end
    end,
})
```

---

## 7. Notificações e tags

### Notify

```lua
Window:Notify({
    Title = "Pronto",
    Content = "Tudo certo",
    Duration = 3,
    Type = "success",  -- success | error | warn | info
})

-- também:
Drip:Notify({ Title = "Info", Content = "..." })
```

| Type | Cor |
|---|---|
| `success` | verde |
| `error` | vermelho |
| `warn` | amarelo |
| `info` | azul (accent) |
| *(omitido)* | cor padrão |

### Tag

```lua
local tag = Window:Tag({
    Title = "v1",
    Color = Color3.fromRGB(92, 176, 255),
})
tag:SetTitle("v2")
tag:SetColor(Color3.fromRGB(88, 214, 141))
tag:Destroy()
```

Aparece na barra superior, ao lado do título.

---

## 8. Ícones

### Lista interna

| Nome | Uso típico |
|---|---|
| `crosshairs` | Combat / aim |
| `ghost` | Troll / invis |
| `mouse` | Input / gravar |
| `user` | Players / chars |
| `pallet` | Visual |
| `hammer` | Tools / config |
| `code` | Scripts / IA |
| `save` | Downloads / configs |
| `feather` | Parkours / leve |
| `crown` | Credits / VIP |
| `dagger` | Bypass |
| `baby` | Farm / fazenda |
| `ad` | Auxílios |
| `axe` | Atividades |
| `settings` | Config |
| `spark` | Padrão / destaques |

### Registrar ícone novo

```lua
Drip:AddIcon("raio", 123456789)           -- id numérico ou "rbxassetid://..."
Drip:SetTabIcon("Gravar Rota", "raio")   -- liga título da aba → ícone
```

`Icon` em Tab também aceita `rbxassetid://...` ou número direto.

> **Nota:** `Icon` em `Button` é aceito na tabela, mas **não é desenhado** nos cartões.

---

## 9. Tema

Aplique **antes** de `CreateWindow` (o que já foi criado não muda de cor).

```lua
Drip:SetTheme({
    Accent  = Color3.fromRGB(120, 255, 170),
    Accent2 = Color3.fromRGB(80, 200, 255),
})

-- ou:
Drip:CreateWindow({
    Title = "Hub",
    Theme = { Accent = Color3.fromRGB(168, 92, 255) },
})
```

### Chaves de cor

| Chave | Uso |
|---|---|
| `Accent`, `Accent2` | Gradientes (toggles, sliders, destaques) |
| `Deep` | Tom secundário de gradiente |
| `Text`, `Muted`, `Dim` | Texto principal / secundário / apagado |
| `Window`, `Title`, `Side` | Fundos da janela, barra superior e sidebar |
| `Card`, `CardHi` | Cartões (normal e hover) |
| `Track` | Trilhos de controles |
| `Outline` | Contornos finos |

---

## 10. Prefixos e atalhos

Para escrever menos e manter o código legível:

| Prefixo / atalho | Equivalente |
|---|---|
| `Drip` | biblioteca retornada pelo loadstring |
| `getgenv().DripUI` | mesmo objeto global |
| `Drip:Create({...})` | `Drip:CreateWindow({...})` |
| `Drip:Notify({...})` | `Window:Notify({...})` (se a janela existir) |
| `Window.Tabs["Visual"]` | objeto da aba pelo nome |
| `el:Set(...)` | em Toggle/Slider/Dropdown/Input |
| `el:Get()` | Toggle / Slider |
| `d:Select` / `d:Set` | Dropdown |

### Padrão curto de aba

```lua
local W = Drip:Create({ Title = "Hub", Author = "eu" })
local T = W:Tab({ Title = "Main", Icon = "settings" })
local S = T:Section({ Title = "Player" })
S:Toggle({ Title = "Speed", Callback = function(on) end })
```

---

## 11. Observações

- `Desc` aparece como tooltip no desktop; no celular **não** aparece. Texto sempre visível → use `Paragraph`.
- Callbacks rodam em thread nova; use `Window:Notify` para feedback.
- A janela **abre sozinha** ao ser criada. Use `Window:Close()` logo depois se quiser começar minimizada.
- Não há lag extra no layout: o recálculo de colunas é debounced (0,25 s) e só roda quando o conteúdo muda.
- Escopos e `end` da biblioteca estão fechados; erros em callback não derrubam a UI.

---

## 12. Exemplo completo

```lua
local Drip = loadstring(game:HttpGet("https://raw.githubusercontent.com/SEU_USUARIO/SEU_REPO/main/DripUI.lua"))()

local Window = Drip:Create({
    Title = "Meu Hub",
    Author = "eu",
    Version = "v1",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Tab = Window:Tab({ Title = "Principal", Icon = "settings" })
local Sec = Tab:Section({ Title = "Jogador" })

Sec:Toggle({
    Title = "Pulo infinito",
    Callback = function(on)
        print("pulo", on)
    end,
})

Sec:Slider({
    Title = "Velocidade",
    Min = 16,
    Max = 80,
    Value = 16,
    Suffix = " st/s",
    Callback = function(v)
        local h = game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end,
})

Sec:Dropdown({
    Title = "Modo",
    Values = { "Normal", "Rápido" },
    Value = "Normal",
    Callback = function(v) print(v) end,
})

Sec:Button({
    Title = "Aviso",
    Callback = function()
        Window:Notify({ Title = "Pronto", Content = "Funcionou", Type = "success" })
    end,
})

Window:Tag({ Title = "v1", Color = Color3.fromRGB(92, 176, 255) })
```

---

## 13. Migração do Drip Menu

No script atual existe algo como:

```lua
local function DripUI()
    -- centenas de linhas de GUI
end
WindUI = DripUI()
```

**Troque por:**

```lua
WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/SEU_USUARIO/SEU_REPO/main/DripUI.lua"))()
```

O resto permanece igual:

```lua
Window = WindUI:CreateWindow({ Title = "Drip Menu", ... })
local Tab = Window:Tab({ Title = "Config", Icon = "settings" })
Tab:Section({ Title = "..." })
Tab:Toggle({ ... })
```

Nenhuma opção do menu precisa ser reescrita — só a origem da biblioteca muda.
