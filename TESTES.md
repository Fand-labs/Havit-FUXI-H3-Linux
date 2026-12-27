# Testes — Havit Fuxi-H3 (040b:0897)

## Metodologia

Todos os testes utilizam áudio real (não apenas speaker-test), com verificações objetivas dos registradores PCM antes e depois de cada operação.

## Ambiente de Teste

- Distribuição: Fedora Linux 45
- Kernel: 7.2.11-300.fc45.x86_64
- PipeWire: ativo
- WirePlumber 0.5.18
- Headset: Havit Fuxi-H3 (040b:0897) via dongle USB 2.4 GHz

## Casos de Teste Executados

| # | Teste | Resultado | Observação |
|---|-------|-----------|------------|
| 1 | Reprodução estéreo a 100% | Aprovado | Front Left + Front Right confirmados |
| 2 | Reprodução estéreo a 80% | Aprovado | Ambos os canais |
| 3 | Reprodução estéreo a 50% | Aprovado | Ambos os canais |
| 4 | Reprodução estéreo a 20% | Aprovado | Ambos os canais |
| 5 | 10 reduções consecutivas de volume | Aprovado | numid=9 e numid=10 inalterados |
| 6 | 5 aumentos consecutivos de volume | Aprovado | numid=9 e numid=10 inalterados |
| 7 | Mudança de volume pelo KDE | Aprovado | Interface gráfica funciona |
| 8 | Mudança por teclas do teclado | Aprovado | Teclas de volume do teclado funcionam |
| 9 | Botões físicos do headset | Aprovado | Caminho de software via PipeWire (validado indiretamente) |
| 10 | Reconexão do dongle USB | Aprovado | Regra udev aplica o fix automaticamente |
| 11 | Reinicialização completa | Aprovado | Serviço systemd aplica o fix no boot |
| 12 | Reprodução em múltiplos aplicativos | Aprovado | Strawberry e testes de sistema |
| 13 | Verificação PCM antes/depois | Aprovado | numid=9=100,100; numid=10=100 em todos os testes |

## Verificação dos Registradores PCM

Durante todos os testes de volume:

```
numid=9 (PCM estéreo): 100,100  (inalterado)
numid=10 (PCM secundário): 100  (inalterado)
```

## Critério de Sucesso

- [x] 100%: estéreo
- [x] 80%: estéreo
- [x] 50%: estéreo
- [x] 20%: estéreo
- [x] Volume aumentando: estéreo
- [x] Volume diminuindo: estéreo
- [x] Controles PCM permanecem em 100%
- [x] Sem regressão após reconexão
- [x] Sem regressão após reinicialização

## Limitações

- Teste físico direto dos botões do headset depende da presença do dispositivo. O caminho de software é idêntico ao das teclas de volume do teclado, já validadas.
- Teste via Bluetooth não foi executado (foi testado apenas o dongle USB 2.4 GHz).