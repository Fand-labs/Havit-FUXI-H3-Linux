# Causa Raiz — Havit Fuxi-H3 (040b:0897)

## Sintoma Original

Áudio unilateral: som reproduzido apenas em um dos fones do headset Havit GameNote FUXI-H3. O problema ocorre de forma intermitente, especialmente após alterações de volume pelo sistema operacional.

## Descoberta Técnica

### 1. Dispositivo USB

O dongle é identificado pelo `lsusb` como:

```
Bus 001 Device 011: ID 040b:0897 Weltrend Semiconductor Fuxi-H3
```

### 2. Placa ALSA

O dispositivo aparece como placa ALSA:

```
card 0: FuxiH3 [Fuxi-H3], device 0: USB Audio [USB Audio]
```

### 3. Controles PCM

Via `amixer -c 0 contents`, foram identificados dois controles de volume:

```
numid=9, name='PCM Playback Volume', index=0
  type=INTEGER, values=2, min=0, max=100
  : values=100,100
  | dBminmax-min=0.00dB, max=0.39dB

numid=10, name='PCM Playback Volume', index=1
  type=INTEGER, values=1, min=0, max=100
  : values=100
  | dBminmax-min=0.00dB, max=0.39dB
```

### 4. Comportamento Defeituoso

O controle `numid=10` (index 1) tem uma faixa dB anormalmente estreita (0.00 a 0.39 dB). Quando este controle é definido como 0, um dos canais de saída é silenciado.

O PipeWire, por padrão, ajusta o volume gravando nos registros de hardware ALSA. Cada alteração de volume pelo sistema podia redefinir `numid=10` para 0, causando perda de canal.

### 5. Confirmação

Testes com `speaker-test -c 2` confirmaram que ambos os canais (Front Left e Front Right) reproduzem áudio quando `numid=10` está em 100, e que um canal é perdido quando esse controle é zerado.

## Fatos Comprovados vs Hipóteses

| Item | Status | Base |
|------|--------|------|
| numid=10 em 0 silencia um canal | Comprovado | Teste direto com amixer + speaker-test |
| PipeWire grava nos registros PCM ao mudar volume | Comprovado | Observação de numid=9 zerado após `wpctl set-volume` |
| soft-mixer=true + enable-hw-volume=false impede escritas no hardware | Comprovado | numid=9 e numid=10 permanecem inalterados durante mudanças de volume |
| Botões físicos enviam HID KEY_VOLUMEUP/DOWN | Comprovado | evtest confirmou eventos no /dev/input/event9 |
| Firmware do dongle é a causa raiz | Hipótese forte | Comportamento anormal apenas neste dispositivo; documentação comunitária confirma |