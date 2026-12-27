# Havit GameNote FUXI-H3 — Correção de Áudio no Linux

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: Linux](https://img.shields.io/badge/Platform-Linux-informational.svg)](https://www.kernel.org/)
[![PipeWire](https://img.shields.io/badge/Audio-PipeWire-purple.svg)](https://pipewire.org/)
[![WirePlumber](https://img.shields.io/badge/Session-WirePlumber-purple.svg)](https://pipewire.pages.freedesktop.org/wireplumber/)
[![Status: Stable](https://img.shields.io/badge/Status-Stable-success.svg)](#)

> Correção definitiva para o problema de **áudio unilateral** (som em apenas um dos fones) do headset **Havit GameNote FUXI-H3** (USB ID `040b:0897`) no Linux, utilizando o receptor USB 2.4 GHz (dongle).

---

## Sumário

- [Problema](#problema)
- [Solução](#solução)
- [Compatibilidade](#compatibilidade)
- [Instalação](#instalação)
- [Verificação](#verificação)
- [Desinstalação](#desinstalação)
- [Diagnóstico](#diagnóstico)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Documentação Complementar](#documentação-complementar)
- [Licença](#licença)

---

## Problema

O dongle do headset Havit FUXI-H3 possui um defeito de firmware: o controle PCM secundário (`numid=10`, index 1) pode silenciar um canal quando seu valor é alterado para zero. O PipeWire, ao ajustar o volume, escrevia nesses registros de hardware, causando perda intermitente de um dos canais.

## Solução

Toda a mixagem de volume passa a ser feita **exclusivamente em software** pelo PipeWire, mantendo os controles de hardware PCM **travados em 100%**:

- `api.alsa.soft-mixer = true`
- `api.alsa.enable-hw-volume = false`
- `api.alsa.ignore-dB = true`
- `api.alsa.headroom = 0`

O serviço systemd e a regra udev garantem a persistência após boot e reconexão do dongle.

## Compatibilidade

| Item | Suporte |
|------|---------|
| Dispositivo | Havit GameNote FUXI-H3 (`040b:0897`) |
| Conexão | Dongle USB 2.4 GHz |
| Distribuição | Fedora Linux 45 (ou compatível) |
| Servidor de áudio | PipeWire + WirePlumber |
| Camada de kernel | ALSA (`snd_usb_audio`) |

## Instalação

```bash
cd ~/Documentos/Havit-FUXI-H3-Linux/scripts
sudo ./install.sh
```

O instalador é **idempotente**. Recomenda-se reiniciar após a instalação.

## Verificação

```bash
sudo ./verify.sh
```

## Desinstalação

```bash
cd ~/Documentos/Havit-FUXI-H3-Linux/scripts
sudo ./uninstall.sh
```

## Diagnóstico

```bash
sudo ./diagnose.sh
```

## Estrutura do Projeto

```
Havit-FUXI-H3-Linux/
├── README.md
├── DOCUMENTACAO_TECNICA.md
├── CAUSA_RAIZ.md
├── INSTALACAO.md
├── TESTES.md
├── ROLLBACK.md
├── HISTORICO.md
├── scripts/
├── config/
├── systemd/
└── backups/
```

## Documentação Complementar

- [Documentação Técnica](DOCUMENTACAO_TECNICA.md)
- [Causa Raiz](CAUSA_RAIZ.md)
- [Instalação](INSTALACAO.md)
- [Testes](TESTES.md)
- [Rollback](ROLLBACK.md)
- [Histórico](HISTORICO.md)

## Licença

Distribuído sob a licença MIT. Veja [LICENSE](LICENSE).
" 