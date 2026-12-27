# Correção Definitiva — Headset Havit GameNote FUXI-H3 no Linux

## Visão Geral

Este projeto corrige o problema de áudio unilateral (som apenas em um dos fones) do headset **Havit GameNote FUXI-H3** (USB ID `040b:0897`) no Linux, utilizando o receptor USB 2.4 GHz (dongle).

O problema é causado por um defeito de firmware no dongle: o controle PCM secundário (`numid=10`, index 1) pode silenciar um canal quando seu valor é alterado para zero. O PipeWire, ao ajustar o volume, escrevia nesses registros de hardware, causando perda de canal intermitente.

A solução faz com que todo o ajuste de volume seja realizado exclusivamente por software no PipeWire, mantendo os controles de hardware PCM travados em 100%.

## Estrutura do Projeto

```
Havit-FUXI-H3-Linux/
├── README.md                 # Este arquivo
├── DOCUMENTACAO_TECNICA.md   # Detalhes técnicos completos
├── CAUSA_RAIZ.md             # Análise da causa raiz
├── INSTALACAO.md             # Como instalar
├── TESTES.md                 # Resultados dos testes
├── ROLLBACK.md               # Como reverter
├── HISTORICO.md              # Histórico de versões
├── scripts/
│   ├── install.sh            # Instalador definitivo (idempotente)
│   ├── uninstall.sh          # Desinstalador e rollback
│   ├── diagnose.sh           # Diagnóstico do sistema
│   ├── verify.sh             # Verificação objetiva
│   └── fix-fuxi-h3.sh        # Script de correção PCM
├── config/
│   ├── 51-fuxi-h3-soft-mixer.conf   # Configuração WirePlumber
│   └── 99-fuxi-h3.rules             # Regra udev
├── systemd/
│   └── fuxi-h3-volume-fix.service   # Serviço systemd de sistema
└── backups/                  # Backups automáticos na instalação
```

## Instalação Rápida

```bash
cd ~/Documentos/Havit-FUXI-H3-Linux/scripts
sudo ./install.sh
```

Recomenda-se reiniciar o computador após a instalação para validar a persistência.

## Verificação

```bash
sudo ./verify.sh
```

## Desinstalação

```bash
cd ~/Documentos/Havit-FUXI-H3-Linux/scripts
sudo ./uninstall.sh
```

## Suporte

Para problemas, execute o diagnóstico primeiro:

```bash
sudo ./diagnose.sh
```
