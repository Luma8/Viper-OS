# Viper OS, versão 0.1

## Como testar
1. Instale o Arch numa máquina virtual (o `archinstall` é o caminho mais simples): Btrfs, um usuário com sudo.
2. Copie esta pasta para lá.
3. `bash instalar.sh --simular` para ver o que será feito.
4. `bash instalar.sh`
5. Reinicie, entre no Plasma e rode `~/.local/bin/viperos-visual`.

Faça o teste na máquina virtual antes do notebook, e backup antes de instalar no notebook.

## Uso
- Jogo na placa NVIDIA (Steam > Propriedades > Opções de inicialização):
  `prime-run gamemoderun mangohud %command%`
- Steam: ative o Proton em Configurações > Compatibilidade.
- Não guarde a biblioteca da Steam em partição NTFS.
- Unity: abra o Unity Hub, instale uma versão LTS com os módulos de Windows e Android.
  Em Preferences > External Tools, escolha o VS Code.
- Docker: use `sudo docker ...`. Entrar no grupo `docker` dá acesso equivalente a root,
  por isso o script não faz isso sozinho.

## Limites desta versão
- Ainda não é uma ISO; isso vem depois que o script estiver estável.
- O `linux-lts` é instalado, mas pode ser preciso criar a entrada dele no carregador de boot.
- Os snapshots cobrem o sistema, não a pasta `/home`, e não aparecem sozinhos no boot.

## Controle da Acer (opcional)
- Alternativa comunitária ao NitroSense: DAMX, do AUR. Não é oficial.
- Antes, confira o seu modelo em:
  https://github.com/PXDiv/Div-Acer-Manager-Max/blob/main/Compatibility.md
- Se as ventoinhas ou o desempenho ficarem estranhos: `sudo pacman -Rns div-acer-manager-max` e reinicie.
