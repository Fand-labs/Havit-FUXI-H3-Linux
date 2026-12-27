# Rollback — Havit Fuxi-H3 (040b:0897)

## Desinstalação Completa

```bash
cd ~/Documentos/Havit-FUXI-H3-Linux/scripts
sudo ./uninstall.sh
```

O desinstalador:
1. Para e desabilita o serviço systemd `fuxi-h3-volume-fix.service`
2. Remove os arquivos instalados pelo projeto:
   - `/etc/wireplumber/wireplumber.conf.d/51-fuxi-h3-soft-mixer.conf`
   - `/etc/udev/rules.d/99-fuxi-h3.rules`
   - `/usr/local/bin/fix-fuxi-h3.sh`
   - `/etc/systemd/system/fuxi-h3-volume-fix.service`
3. Recarrega udev (`udevadm control --reload-rules`)
4. Recarrega systemd (`systemctl daemon-reload`)
5. Reinicia os serviços de áudio (wireplumber, pipewire, pipewire-pulse)

## Restauração de Backups

Backups são criados automaticamente em `~/Documentos/Havit-FUXI-H3-Linux/backups/` antes de qualquer alteração. O nome do arquivo inclui um timestamp.

Para restaurar um backup manualmente:

```bash
# Exemplo: restaurar configuração WirePlumber
sudo cp ~/Documentos/Havit-FUXI-H3-Linux/backups/51-fuxi-h3-soft-mixer.conf.YYYYMMDD_HHMMSS.bak \
    /etc/wireplumber/wireplumber.conf.d/51-fuxi-h3-soft-mixer.conf
```

## Comportamento Após Rollback

Após a desinstalação, o sistema volta ao comportamento padrão do PipeWire/WirePlumber. O problema de áudio unilateral pode retornar quando o volume é alterado, pois os controles PCM de hardware passam a ser modificados pelo servidor de áudio novamente.

## Verificação de Rollback

```bash
sudo ./verify.sh
```

Após rollback, este script reportará falhas (esperadas), confirmando que os arquivos do projeto foram removidos.