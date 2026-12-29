# Operação local: onde fazer cada coisa

> A tabela logo abaixo é lida pela Fábrica de agentes (G14); o resto é para gente.

## Subir (lido pela Fábrica de agentes)

<!-- Vazia de propósito: ainda não há programa. Preencher quando o launcher existir. -->

| Lado | Pasta | Comando | Porta |
|------|-------|---------|-------|
| back | | | |
| front | | | |

## Onde fazer cada etapa

| Etapa | Onde |
|---|---|
| Código, recompilação e launcher | WSL, na pasta do Linux (não em `/mnt/c`) |
| Experimentar um jogo já pronto | Windows |
| Medir FPS, latência, controle e boot | Linux num SSD USB; depois, o Mini PC |

O WSL não usa o driver RADV e não enxerga controles por padrão.

## Pré-requisitos

Na máquina em 29/12/2026: `clang` instalado; `cmake` e `ninja` faltando. Instalar só quando o primeiro jogo pedir.

## Comandos do dia a dia

Na raiz do repositório.

| Quero | Comando |
|---|---|
| Conferir os documentos | `python3 scripts/auditar-referencias.py . --tudo` |
