# Console OS — Instruções

**Stack:** C++20 · Clang/LLVM · Vulkan (Mesa RADV) · Linux x86-64 mínimo · recompiladores estáticos de terceiros

> Guardrails universais e perfil vêm do `~/.claude/CLAUDE.md` (fonte em `~/Documents/IA/`).
> Aqui fica **só** o que depende deste projeto. Em conflito, este arquivo vence.

## O que este sistema é

Projeto pessoal do Vinícius: um console próprio num Mini PC com Linux, que liga direto num launcher e roda os jogos
favoritos dele, do NES ao Xbox 360, com foco em recompilação estática. Usuário único, uso em casa.

## Estado atual

Só a base: documentos, modelo da ficha e a configuração do alvo. Nenhum jogo integrado, nenhum código e **hardware ainda
não comprado**. Próximo passo: a lista de favoritos (P1-1) e a escolha dos 3 primeiros jogos.

## Documentos de referência

| Documento | Quando consultar |
|---|---|
| `PENDENCIAS.md` | **Antes de codar qualquer coisa**: rastreador único do que está aberto (G6) |
| `PROGRESS.md` | O que foi feito e quando (G5) |
| `docs-dev/a-codar/01-plano-fases.md` | Fases e o critério "pronto quando" de cada uma |
| `docs-dev/context/01-blueprint.md` | Antes de decisão de arquitetura |
| `docs-dev/context/02-consoles.md` | Antes de escolher jogo ou ferramenta de um console |
| `docs-dev/guias/OPERACAO.md` | Onde fazer cada coisa: WSL, Windows ou Linux no USB |

## Regras técnicas deste projeto: invioláveis

1. **Repositório público: arquivo de jogo nunca entra no Git**, nem dado pessoal ou segredo (G13): ROM, ISO, BIOS, executável extraído, asset e
   **C++ gerado a partir do jogo**. Entram configuração, patch nosso, script e ficha. O `.gitignore` bloqueia as extensões
   conhecidas, mas ROM de Mega Drive usa `.md`: conferir à mão. As cópias são as do próprio usuário; não procurar nem
   baixar jogo.
2. **O alvo é o Mini PC com Linux** (diretriz do Vinícius, 29/12/2026). Tudo funciona agora no notebook, mas cada escolha
   responde antes: "isto serve no console final?".
3. **Só entra jogo com versão Linux ou que compile no Linux.** Rodar no Windows serve para experimentar, não basta.
4. **O processador de destino mora só em `config/alvo.toml`.** Nunca `-march=native`: o notebook é mais novo que o alvo e o
   jogo fecharia com instrução inválida no Mini PC.
5. **Port pronto antes de código próprio:** conferir se alguém já fez, e anotar na ficha a versão exata e a licença.
   Vários projetos são GPL-3.0: conferir antes de juntar código ou distribuir.
6. **Todo jogo tem ficha** copiada de `jogos/_modelo/ficha.toml`. O launcher vai ler a ficha: jogo novo não pede código novo.
7. **Tudo se navega pelo controle**, sem depender de teclado ou mouse.
8. **Desempenho só vale medido no Linux de verdade** (SSD USB ou Mini PC). WSL não usa o driver RADV; o notebook é mais
   forte que o alvo, então número bom nele não prova nada sobre o console.
9. **Ajuste fino vem depois da medição:** kernel, `isolcpus`, PGO e BOLT esperam o Mini PC.
10. **Testes (G4):** ainda não há suíte. O que existe é
    `python3 scripts/auditar-referencias.py . --tudo`. O primeiro código traz o comando de teste para cá.
11. **Autorização (G9):** não se aplica: máquina local, usuário único.
12. **Irreversível (G3):** gravar imagem em disco ou USB apaga o destino. Mostrar o dispositivo e o comando e esperar o "pode".

## Regras de processo deste projeto

- **Ao final de cada entrega:** atualizar `PROGRESS.md`, `docs-dev/painel.json` (se a fase andou) e, se algo abriu ou
  fechou, `PENDENCIAS.md`.
- **Gate de fechamento de fase:** o "pronto quando" do plano testado de verdade, com o resultado no `PROGRESS.md`.
