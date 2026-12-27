# Documentação Técnica — Havit Fuxi-H3 (040b:0897)

## Identificação do Dispositivo

| Propriedade | Valor |
|-------------|-------|
| Fabricante | XiiSound Technology Corporation |
| Produto | Fuxi-H3 |
| Vendor ID | 0x040b |
| Product ID | 0x0897 |
| Interface | USB 2.4 GHz dongle + Bluetooth |
| Driver ALSA | snd_usb_audio |
| Placa ALSA | FuxiH3 (card 0 típico) |

## Arquitetura de Áudio

O sistema utiliza:
- **PipeWire** como servidor de áudio
- **WirePlumber** como gerenciador de sessão/política
- **ALSA** como camada de kernel para áudio

## Controles PCM Descobertos

O dispositivo expõe dois controles de volume PCM:

| numid | Nome | Índice | Valores | Função |
|-------|------|--------|---------|--------|
| 9 | PCM Playback Volume | 0 | 2 (estéreo L/R) | Controle principal estéreo |
| 10 | PCM Playback Volume | 1 | 1 (mono) | Controle secundário defeituoso |

O controle `numid=10` (index 1) apresenta faixa dB anormal de 0.00 a 0.39 dB. Quando zerado, silencia um dos canais de saída.

## Causa Raiz

O firmware do dongle Fuxi-H3 grava incorretamente nos registros PCM de hardware quando recebe comandos de ajuste de volume. O PipeWire, por padrão, ajusta o volume gravando nesses registros ALSA. Quando o controle `numid=10` é definido como 0, um dos canais (geralmente o direito) fica silencioso.

## Solução Implementada

### 1. Volume por software no PipeWire

A configuração WirePlumber (`51-fuxi-h3-soft-mixer.conf`) define as seguintes propriedades para o dispositivo:

| Propriedade | Valor | Efeito |
|-------------|-------|--------|
| `api.alsa.soft-mixer` | `true` | O PipeWire faz mixagem de volume em software (userspace) |
| `api.alsa.enable-hw-volume` | `false` | O PipeWire NÃO grava nos registros de hardware ALSA |
| `api.alsa.ignore-dB` | `true` | Ignora a faixa dB anormal do hardware |
| `api.alsa.headroom` | `0` | Sem headroom adicional |

### 2. Hardware travado em 100%

O script `fix-fuxi-h3.sh` define ambos os controles PCM em 100%:
- `numid=9` (PCM estéreo): 100%,100%
- `numid=10` (PCM secundário): 100%

Este estado é persistido com `alsactl store`.

### 3. Execução automática

| Mecanismo | Gatilho | Escopo |
|-----------|---------|--------|
| systemd (sistema) | Inicialização do sistema | Global, independente de sessão |
| udev | Conexão do dongle USB | Quando o dispositivo é plugado |

## Como os Botões Físicos Continuam Funcionando

Os botões físicos do headset enviam eventos HID (`KEY_VOLUMEUP`, `KEY_VOLUMEDOWN`) que são capturados pelo ambiente de trabalho (KDE) e encaminhados ao PipeWire como ajustes de volume digital. Como o PipeWire está configurado com `enable-hw-volume = false`, esses ajustes são feitos exclusivamente em software, sem tocar os registros PCM defeituosos.

Não há bloqueio de eventos HID. Não há desabilitação de teclas de volume.

## Arquivos Instalados (Sistema)

| Caminho | Propósito |
|---------|-----------|
| `/etc/wireplumber/wireplumber.conf.d/51-fuxi-h3-soft-mixer.conf` | Configuração PipeWire/WirePlumber (global) |
| `/etc/udev/rules.d/99-fuxi-h3.rules` | Regra udev para fix ao conectar dongle |
| `/usr/local/bin/fix-fuxi-h3.sh` | Script que trava PCM em 100% |
| `/etc/systemd/system/fuxi-h3-volume-fix.service` | Serviço de sistema para execução no boot |
| `/var/lib/alsa/asound.state` | Estado ALSA persistido |

## Limitações Conhecidas

- Os botões físicos do headset foram validados indiretamente (mesmo caminho de software das teclas de volume do teclado). Teste físico direto depende da presença do dispositivo.
- A correção é específica para o VID/PID `040b:0897`.
- Não modifica o firmware do dongle.