# Histórico — Havit Fuxi-H3 (040b:0897)

## Versão 1.0 (2026-12-27)

### Implementação Inicial
- Diagnóstico do problema de áudio unilateral
- Identificação do controle `numid=10` como causa do silenciamento de canal
- Correção inicial com `alsactl store`, regra udev e script de fix
- Configuração WirePlumber com `api.alsa.soft-mixer = true`

### Regressão Identificada
- Alterações de volume pelo sistema redefiniam os registros PCM de hardware
- O controle `numid=9` era zerado pelo PipeWire durante ajustes de volume

## Versão 2.0 (2026-12-27) — Correção Definitiva

### Mudanças
- Adição de `api.alsa.enable-hw-volume = false` (impede escritas no hardware)
- Adição de `api.alsa.ignore-dB = true` (ignora faixa dB anormal)
- Adição de `api.alsa.headroom = 0`
- Serviço systemd alterado de usuário para sistema (global, independente de sessão)
- Regra udev corrigida para `SUBSYSTEM=="usb"` (detecção confiável por VID/PID)
- Script de fix refinado com retry loop e controles nomeados (`PCM`,0 e `PCM`,1)
- Criação de instalador idempotente, desinstalador, diagnóstico e verificação
- Documentação completa

### Validação
- Testes de regressão de volume (100%, 80%, 50%, 20%): aprovados
- Testes de mudanças rápidas de volume: aprovados
- Teste de áudio estéreo real: aprovado
- Verificação de persistência dos registros PCM: aprovada

### Próximos Passos
- Reinicialização completa para validar persistência após reboot