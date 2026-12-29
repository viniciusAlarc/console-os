# Blueprint revisado

> Revisão de 29/12/2026 do blueprint "Console OS Bare-Metal & Plataforma de Recompilação Estática". O que ainda é proposta
> está marcado; as decisões em aberto moram no `PENDENCIAS.md`.

## A ideia

**Emulador comum:** traduz o código do jogo enquanto você joga (JIT).
**Recompilação estática (AOT):** traduz antes, uma vez só. 1. executável original → 2. C++ gerado → 3. Clang → 4. programa
nativo.

O programa ainda precisa de um **runtime**: o código que faz o papel do vídeo, do áudio, do controle e do sistema do
console original. Em geral é a parte mais difícil.

## Hardware de referência

Mini PC com Ryzen 5 PRO 4650GE (6 núcleos Zen 2, Radeon Vega 7, 35 W), 16 GB DDR4-3200 em dual-channel e SSD NVMe. **Não
comprado, e pode mudar** (P2-3). O processador de destino fica em `config/alvo.toml`.

Bancada atual: notebook com Ryzen 7 250 e Radeon 780M, mais forte que a referência.

## As camadas do console

| Camada | Como começa | Alvo do blueprint original |
|---|---|---|
| Vídeo | `gamescope` abrindo o jogo em tela cheia (proposta, P3-1) | DRM/KMS + Vulkan direto (`VK_KHR_display`) |
| Áudio | O que o jogo já traz | ALSA direto, menos de 5 ms |
| Controle | O que o jogo já traz | evdev / hidraw |
| Launcher | Lê a ficha de cada jogo; avaliar o Retro-Launcher antes (P3-2) | Launcher próprio em Vulkan, com saves e FSR |
| Sistema | Linux mínimo, sem ambiente desktop (archiso ou mkosi) | Igual |

## Fluxo por jogo

1. Conferir se já existe port pronto.
2. Se não existir: analisar o executável no Ghidra (funções, jump tables, overlays).
3. Separar as funções do SDK do console, que serão substituídas e não recompiladas.
4. Recompilar com a ferramenta do console.
5. Ligar ao runtime e corrigir os erros.
6. Melhorias opcionais: FPS, widescreen, texturas.

## Ajuste fino: só no Mini PC, e com medição

- Kernel: `isolcpus`, `nohz_full`, `rcu_nocbs`, `mitigations=off`, HugePages, governor em performance, `SCHED_FIFO`.
- Compilação: `-O3`, ThinLTO, PGO e BOLT.

Se o gargalo for a GPU, quase nada disso muda o FPS. `mitigations=off` tira proteções de segurança: só com o console offline.

## O que mudou em relação ao original

| Original | Agora | Por quê |
|---|---|---|
| Metal Layer do zero na fase 1 | Fica para depois | Os ports já trazem vídeo, áudio e controle próprios; talvez fosse preciso adaptar um por um |
| `-march=native` | `znver2`, pelo arquivo do alvo | O notebook geraria instruções que o Mini PC não tem |
| 60/120 FPS em todo jogo | Patch por jogo | Em muitos jogos a física depende do FPS |
| PS1 citado sem pipeline | `psxrecomp` | Beta com vários jogos |
| Só XenonRecomp no Xbox 360 | Avaliar também o `rexglue-sdk` | O XenonRecomp não traz runtime |
| 100% recompilação | Modelo misto (proposta, P2-1) | Em vários consoles o emulador já resolve |
| N64 a Xbox 360 | NES a Xbox 360 | Pedido do Vinícius em 29/12/2026 |
