# Instalação — Havit Fuxi-H3 (040b:0897)

## Pré-requisitos

- Fedora Linux 45 (ou compatível)
- PipeWire e WirePlumber instalados
- ALSA utils (amixer, alsactl)
- Acesso root (sudo)

## Execução do Instalador

```bash
cd ~/Documentos/Havit-FUXI-H3-Linux/scripts
sudo ./install.sh
```

O instalador é **idempotente**: pode ser executado múltiplas vezes sem duplicar regras, serviços ou configurações.

## O Que o Instalador Faz

1. Verifica privilégios de root
2. Verifica distribuição e dependências
3. Detecta o headset pelo VID/PID `040b:0897`
4. Cria backups de arquivos existentes em `backups/`
5. Instala a configuração WirePlumber em `/etc/wireplumber/wireplumber.conf.d/`
6. Instala a regra udev em `/etc/udev/rules.d/`
7. Instala o script de correção em `/usr/local/bin/`
8. Instala e habilita o serviço systemd de sistema
9. Recarrega regras udev
10. Executa o script de correção imediatamente (se o dongle estiver conectado)
11. Verifica a instalação

## Execução em Todos os Usuários

A configuração WirePlumber é instalada em `/etc/` (global), afetando todos os usuários do sistema. O serviço systemd é de sistema (não de usuário), funcionando independentemente de sessões gráficas.

## Após a Instalação

Recomenda-se reiniciar o computador para validar a persistência completa.

```bash
sudo reboot
```

## Verificação Pós-Instalação

```bash
sudo ./verify.sh
```

## Requisitos de Rede

Nenhum. Toda a instalação é local.