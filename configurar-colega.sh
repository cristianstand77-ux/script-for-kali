#!/bin/bash
# #####################################################################
#
#   CONFIGURAR O KALI PARA EMPRESTAR A UM COLEGA
#
# #####################################################################
#
#   A IDEIA
#   -------
#   Você roda este script UMA VEZ, na sua conta. Depois disso:
#     - Quando o seu colega entrar com o usuário e a senha DELE, tudo já
#       está bloqueado, automaticamente, sempre (inclusive depois de
#       reiniciar o computador).
#     - Quando VOCÊ entrar na SUA conta, fica tudo normal, sem bloqueio.
#   Você não precisa "ativar" nada a cada uso.
#
#   O QUE FICA BLOQUEADO NA CONTA DO COLEGA
#   ---------------------------------------
#   1. Ele não é administrador: para instalar programas ou mexer no
#      sistema, precisa da SUA senha. Ele não abre nem apaga os seus arquivos.
#   2. Redes sociais e CHATS: Instagram, Facebook, TikTok, WhatsApp,
#      Discord, Telegram, Signal, Snapchat, X/Twitter, Teams, Slack,
#      chats de vídeo aleatórios e outros (lista completa mais abaixo).
#   3. Sites adultos, e a Busca Segura do Google fica travada.
#   4. A página de criar conta Google (Gmail).
#   5. Internet só pelo navegador: programas de chat, jogos online,
#      torrent etc. não conectam (só sites funcionam).
#   6. Programas baixados não rodam (ex.: baixar o Discord ou o Telegram
#      e tentar abrir não funciona).
#   7. Limite de tempo por login: avisa 5 min antes e depois trava.
#   8. Horário: às 22:30 o computador bloqueia para ele, e só libera
#      sozinho às 06:00.
#   9. Ele vê o tempo que já usou e quanto falta: num atalho "Tempo de uso"
#      na área de trabalho dele e num aviso que aparece quando ele entra.
#
#   A ÚNICA COISA QUE TAMBÉM APARECE NA SUA CONTA:
#   o bloqueio da página de CRIAR conta Google no Firefox/Chrome/Chromium
#   (o navegador não permite regra diferente para cada usuário).
#   Entrar no Gmail continua normal para os dois.
#
# =====================================================================
#   TUTORIAL - COMO USAR
# =====================================================================
#
#   PASSO 1 - Abrir o terminal na pasta onde o script está
#   -------------------------------------------------------
#       cd ~/Downloads        (entra na pasta Downloads)
#       ls                    (lista os arquivos; o script tem que aparecer)
#
#   PASSO 2 - (Opcional) Ajustar as configurações
#   ----------------------------------------------
#       mousepad configurar-colega.sh
#
#   Mude o que quiser na parte "CONFIGURAÇÕES" (logo abaixo deste tutorial),
#   salve com Ctrl + S e feche o editor.
#
#   PASSO 3 - Rodar o script (na SUA conta, com internet ligada)
#   -------------------------------------------------------------
#       sudo bash configurar-colega.sh
#
#   - "sudo" = rodar como administrador. Ele pede a SUA senha.
#   - Na primeira vez, ele pede para criar a senha do colega
#     (se o usuário ainda não existir).
#   - Se faltar algum programa, ele instala sozinho (precisa de internet).
#   - No final aparece "Tudo pronto!".
#
#   PASSO 4 - Testar
#   ----------------
#   Saia da sua conta (menu do canto superior direito -> Log Out).
#   Entre com o usuário "colega" e tente abrir o Instagram: NÃO pode abrir.
#   Saia, entre na SUA conta e abra o Instagram: TEM que abrir.
#
# =====================================================================
#   REGRA DE OURO: MUDOU O ARQUIVO? RODE DE NOVO!
# =====================================================================
#
#   Este script é uma "receita". Editar o arquivo NÃO muda nada no sistema.
#   Depois de qualquer alteração, rode de novo:
#
#       sudo bash configurar-colega.sh
#
#   Pode rodar quantas vezes quiser: ele troca a configuração antiga
#   pela nova, sem duplicar nada.
#
# =====================================================================
#   COMO ADICIONAR OU REMOVER UM SITE BLOQUEADO
# =====================================================================
#
#   Os sites ficam numa lista só: "DOMINIOS", na seção "LISTA DE SITES".
#   Escreva só o nome principal, sem "www" e sem "https://".
#   Todos os subdomínios já são bloqueados juntos
#   (ex.: "instagram.com" já bloqueia "www.instagram.com").
#
#   Para ADICIONAR: escreva o site na lista. Ex.:   reddit.com
#   Para LIBERAR:   apague o site da lista (ou coloque # na frente).
#   Depois:         sudo bash configurar-colega.sh
#
# =====================================================================
#   COMANDOS DO DIA A DIA (rodar na SUA conta)
# =====================================================================
#
#   sudo liberar-colega
#       -> destrava a conta do colega depois que o LIMITE DE TEMPO acabou.
#          (O bloqueio das 22:30 libera sozinho às 06:00.)
#
#   sudo passwd colega
#       -> troca a senha do colega.
#
#   systemctl status bloqueio-colega
#       -> mostra se o filtro de internet dele está ligado
#          (tem que aparecer "active (running)" em verde).
#
#   systemctl list-timers 'colega-*'
#       -> mostra os próximos horários de bloqueio e liberação.
#
#   tempo-colega
#       -> mostra quanto tempo o colega já usou, quanto falta e a que
#          horas o computador vai bloquear (não precisa de sudo).
#          O colega também pode usar esse comando, ou clicar no atalho
#          "Tempo de uso" na área de trabalho dele.
#
#   sudo bash configurar-colega.sh desfazer
#       -> remove TODOS os bloqueios
#          (o usuário "colega" continua existindo).
#
#   sudo deluser --remove-home colega
#       -> apaga o usuário do colega e os arquivos dele.
#
#   rm configurar-colega.sh
#       -> apaga este script.
#
#   ORDEM PARA APAGAR TUDO:
#       1) sudo bash configurar-colega.sh desfazer
#       2) sudo deluser --remove-home colega     (se quiser)
#       3) rm configurar-colega.sh
#   Se apagar o script ANTES do "desfazer", os bloqueios continuam no
#   sistema e você perde o jeito fácil de tirá-los.
#
# =====================================================================
#   SEGURANÇA - SEPARAR VOCÊ (ADMIN) DELE (USUÁRIO COMUM)
# =====================================================================
#
#   - Nunca passe a sua senha para ele. Com ela, ele desfaz tudo.
#   - Saia da sua conta (Log Out) antes de entregar o computador.
#     Só bloquear a tela não basta.
#   - Para conferir quem é administrador:
#         groups           -> na sua conta, TEM que aparecer "sudo"
#         groups colega    -> NÃO pode aparecer "sudo"
#   - Nenhum bloqueio é 100%: alguém que entende muito de Linux sempre
#     pode achar uma brecha. Para uso normal, isto segura bem.
#
# #####################################################################


# =====================================================================
#   CONFIGURAÇÕES  (pode mudar à vontade)
# =====================================================================

USUARIO="colega"          # Nome do usuário que o seu colega usa para entrar.
                          # Só letras minúsculas, sem espaço e sem acento.

LIMITE_MIN=120            # Tempo de uso, em minutos, contado a partir do login.
                          # Ex.: 60 = 1 hora | 120 = 2 horas | 180 = 3 horas
                          # O tempo continua contando se ele sair e entrar.
                          # Depois do limite, só VOCÊ libera (sudo liberar-colega).
                          # Coloque 0 para NÃO ter limite de tempo.

AVISO_MIN=5               # Quantos minutos antes de bloquear aparece o aviso.

HORARIO_BLOQUEIO="22:30"  # A partir desse horário o computador bloqueia para ele.
                          # Formato HH:MM (24 horas). Deixe "" para desligar.

HORARIO_LIBERACAO="06:00" # Horário em que ele volta a poder usar, sozinho.

SO_NAVEGADOR="sim"        # "sim" = a internet dele funciona SÓ para sites
                          # (no navegador). Programas de chat, jogos online,
                          # torrent etc. não conectam.
                          # "nao" = qualquer programa pode usar a internet
                          # (os sites da lista continuam bloqueados).

BLOQUEAR_PROGRAMAS="sim"  # "sim" = ele não consegue rodar programas que
                          # baixar (nada dentro da pasta dele pode ser executado).
                          # Os programas que já vêm no Kali funcionam normal.
                          # Se ele precisar programar em C/C++ ou rodar
                          # ./programas que ele mesmo criou, coloque "nao".
                          # (Scripts Python com "python3 arquivo.py" funcionam
                          # nos dois casos.)


# =====================================================================
#   LISTA DE SITES BLOQUEADOS PARA O COLEGA
# =====================================================================
# Só o nome principal, separado por espaço (sem www, sem https://).
# Os subdomínios entram automaticamente.
# Linhas começando com # são comentários e são ignoradas.
# Para LIBERAR um site, apague ele ou coloque # no começo da linha.

DOMINIOS=(
  # --- Instagram ---
  instagram.com cdninstagram.com
  # --- Facebook, Messenger e Threads ---
  facebook.com fbcdn.net fb.com fb.me messenger.com threads.net threads.com
  # --- TikTok ---
  tiktok.com tiktokcdn.com tiktokv.com
  # --- WhatsApp ---
  whatsapp.com whatsapp.net wa.me
  # --- Discord ---
  discord.com discord.gg discordapp.com discordapp.net discord.media
  # --- Telegram ---
  telegram.org telegram.me t.me telegra.ph
  # --- Signal ---
  signal.org signal.art whispersystems.org
  # --- Snapchat ---
  snapchat.com sc-cdn.net
  # --- X / Twitter ---
  x.com twitter.com twimg.com t.co
  # --- Outros mensageiros ---
  skype.com kik.com line.me viber.com wechat.com element.io matrix.org
  # --- Chat do Google (o Gmail continua funcionando) ---
  chat.google.com hangouts.google.com
  # --- Chats de trabalho e chamadas de vídeo ---
  # (se ele precisar de algum para os trabalhos, apague a linha)
  teams.microsoft.com teams.live.com slack.com slack-edge.com zoom.us
  meet.google.com
  # --- Chats com desconhecidos ---
  ome.tv chatroulette.com emeraldchat.com chatib.us chathub.cam
  uhmegle.com monkey.app camsurf.com
  # --- Lives com chat ---
  twitch.tv kick.com
  # --- Chats de inteligência artificial (tire o # para bloquear) ---
  # chatgpt.com openai.com claude.ai gemini.google.com copilot.microsoft.com
  # --- Adicione novos sites aqui ---
  # reddit.com
)


# =====================================================================
#   PREPARAÇÃO  (não precisa mexer daqui para baixo)
# =====================================================================

# Faz o script PARAR se algum comando der erro, em vez de continuar
# e deixar a configuração pela metade.
set -euo pipefail

# Confere se foi rodado com sudo. O administrador (root) é sempre o número 0.
if [ "$(id -u)" -ne 0 ]; then
  echo "Rode com sudo:  sudo bash $0"
  exit 1
fi

# Pastas e arquivos que o script cria ou altera:
PASTA="/etc/bloqueio-colega"                       # configs do filtro
ESTADO="/var/lib/bloqueio-colega"                  # marca POR QUE a conta travou
DNSMASQ_CONF="$PASTA/dnsmasq.conf"                 # lista de bloqueio (gerada)
NFT_REGRAS="$PASTA/regras.nft"                     # regras do firewall (geradas)
UNIDADES="/etc/systemd/system"                     # onde ficam os serviços
PORTA_FILTRO=5399                                  # porta do filtro local
PAM_ARQ="/etc/pam.d/common-session"                # o que roda no login
PAM_LINHA="session optional pam_exec.so /usr/local/sbin/colega-limite-inicio.sh"
CHROME_POLITICAS=(
  /etc/chromium/policies/managed/bloqueio-colega.json      # Chromium
  /etc/opt/chrome/policies/managed/bloqueio-colega.json    # Google Chrome
)
FF_POLITICAS=(
  /etc/firefox/policies/policies.json
  /etc/firefox-esr/policies/policies.json
  /usr/lib/firefox-esr/distribution/policies.json
)

# Todos os serviços e cronômetros que este script cria.
TODAS_UNIDADES=(
  bloqueio-colega.service colega-noexec.service
  colega-horario.timer colega-horario.service
  colega-horario-aviso.timer colega-horario-aviso.service
  colega-libera.timer colega-libera.service
  colega-horario-boot.service
)
UNIDADES_HORARIO=(
  colega-horario.timer colega-horario.service
  colega-horario-aviso.timer colega-horario-aviso.service
  colega-libera.timer colega-libera.service
  colega-horario-boot.service
)

# Todos os scripts auxiliares que este script cria.
SCRIPTS_AUX=(
  /usr/local/sbin/colega-limite-inicio.sh /usr/local/sbin/colega-travar.sh
  /usr/local/sbin/colega-destravar.sh /usr/local/sbin/colega-avisar.sh
  /usr/local/sbin/colega-checar-horario.sh /usr/local/sbin/liberar-colega
  /usr/local/sbin/colega-bloquear.sh
  /usr/local/bin/tempo-colega /usr/local/bin/colega-sessao
  /usr/share/applications/tempo-colega.desktop /etc/xdg/autostart/colega-tempo.desktop
)

# Coisas que a versão ANTIGA deste script fazia para o computador todo.
MARCA_INI="# >>> bloqueio-colega"
MARCA_FIM="# <<< bloqueio-colega"
NM_CONF_ANTIGO="/etc/NetworkManager/conf.d/90-bloqueio-colega.conf"

# Serviços de "DNS seguro" que poderiam ser usados para furar o filtro.
DNS_SEGURO=(
  dns.google cloudflare-dns.com dns.quad9.net doh.opendns.com
  dns.nextdns.io doh.cleanbrowsing.org dns.adguard-dns.com dns.adguard.com
  doh.mullvad.net dns.controld.com doh.dns.sb
)

# Endereços dos servidores do Telegram (o aplicativo do Telegram conecta
# direto neles, sem passar pelo DNS). Lista oficial em
# https://core.telegram.org/resources/cidr.txt
TELEGRAM_IPV4="91.108.56.0/22, 91.108.4.0/22, 91.108.8.0/22, 91.108.16.0/22, 91.108.12.0/22, 149.154.160.0/20, 91.105.192.0/23, 91.108.20.0/22, 185.76.151.0/24"
TELEGRAM_IPV6="2001:b28:f23d::/48, 2001:b28:f23f::/48, 2001:67c:4e8::/48, 2001:b28:f23c::/48, 2a0a:f280::/32"

# Confere se os horários estão no formato certo (HH:MM).
hora_valida() { [[ "$1" =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]]; }
if [ -n "$HORARIO_BLOQUEIO" ]; then
  if ! hora_valida "$HORARIO_BLOQUEIO" || ! hora_valida "$HORARIO_LIBERACAO"; then
    echo "Horário inválido. Use o formato HH:MM, por exemplo 22:30 e 06:00."
    exit 1
  fi
fi

# Desliga e apaga um serviço/cronômetro (se existir).
remover_unidade() {
  systemctl disable --now "$1" >/dev/null 2>&1 || true
  rm -f "$UNIDADES/$1"
}


# =====================================================================
#   LIMPEZA DA VERSÃO ANTIGA
# =====================================================================
# A primeira versão bloqueava o computador inteiro (arquivo hosts e DNS
# do sistema). Esta função tira isso, para os bloqueios ficarem só no colega.

limpar_versao_antiga() {
  sed -i "/^$MARCA_INI/,/^$MARCA_FIM/d" /etc/hosts
  if [ -f "$NM_CONF_ANTIGO" ]; then
    rm -f "$NM_CONF_ANTIGO"
    systemctl restart NetworkManager 2>/dev/null || true
  fi
  if [ -f /etc/resolv.conf.bak-colega ]; then
    rm -f /etc/resolv.conf
    mv /etc/resolv.conf.bak-colega /etc/resolv.conf
  fi
}


# =====================================================================
#   MODO "DESFAZER"
# =====================================================================
# Roda só quando você usa:  sudo bash configurar-colega.sh desfazer
# Volta tudo como era antes, menos o usuário do colega, que continua existindo.

desfazer() {
  echo "Removendo bloqueios..."

  # Desliga todos os serviços e cronômetros e apaga os arquivos deles.
  for u in "${TODAS_UNIDADES[@]}"; do remover_unidade "$u"; done
  systemctl stop colega-limite.timer colega-aviso.timer 2>/dev/null || true
  systemctl daemon-reload

  # Apaga as regras do firewall e as configurações do filtro.
  nft delete table inet bloqueio_colega 2>/dev/null || true
  rm -rf "$PASTA" "$ESTADO"

  # Apaga as regras dos navegadores (e devolve as antigas, se existiam).
  for f in "${FF_POLITICAS[@]}"; do
    if [ -f "$f" ] && grep -q "bloqueio-colega" "$f"; then
      rm -f "$f"
      [ -f "$f.bak-colega" ] && mv "$f.bak-colega" "$f"
    fi
  done
  rm -f "${CHROME_POLITICAS[@]}"

  # Tira restos da primeira versão do script, se houver.
  limpar_versao_antiga

  # Desliga o que roda no login, destrava a conta e apaga os scripts auxiliares.
  sed -i "\|colega-limite-inicio.sh|d" "$PAM_ARQ"
  id "$USUARIO" &>/dev/null && usermod -U "$USUARIO" >/dev/null 2>&1 || true
  rm -f "${SCRIPTS_AUX[@]}"
  # Apaga o atalho "Tempo de uso" da área de trabalho do colega.
  if id "$USUARIO" &>/dev/null; then
    rm -f "$(getent passwd "$USUARIO" | cut -d: -f6)"/*/tempo-de-uso.desktop
  fi

  echo "Pronto. Todos os bloqueios foram removidos."
  echo "O usuário '$USUARIO' continua existindo. Para apagar ele e os arquivos dele:"
  echo "  sudo deluser --remove-home $USUARIO"
}

if [ "${1:-}" = "desfazer" ]; then
  desfazer
  exit 0
fi


# =====================================================================
#   SEÇÃO 1 - CRIAR O USUÁRIO DO COLEGA (SEM PODER DE ADMIN)
# =====================================================================
# No Linux, quem está no grupo "sudo" é administrador. O usuário criado
# aqui NÃO entra nesse grupo, então:
#   - não instala nem remove programas;
#   - não mexe em arquivos do sistema (nem consegue desfazer os bloqueios);
#   - qualquer ação de administrador pede a SUA senha.

echo "== 1/6  Usuário do colega =="
if id "$USUARIO" &>/dev/null; then
  echo "Usuário '$USUARIO' já existe, mantendo."
else
  # -m = cria a pasta pessoal dele | -s = terminal padrão | -c = nome na tela de login
  useradd -m -s /bin/bash -c "Colega" "$USUARIO"
  echo "Crie a senha que o seu colega vai usar para entrar:"
  passwd "$USUARIO"
fi

# Garante que ele NÃO está em nenhum grupo de administrador.
for g in sudo kali-trusted wheel adm; do
  gpasswd -d "$USUARIO" "$g" &>/dev/null || true
done

# Fecha a SUA pasta pessoal (700 = só o dono entra). "SUDO_USER" é você.
DONO="${SUDO_USER:-}"
if [ -n "$DONO" ] && [ "$DONO" != "root" ] && [ -d "/home/$DONO" ]; then
  chmod 700 "/home/$DONO"
  echo "Sua pasta /home/$DONO ficou fechada para outros usuários."
fi

# Número de identificação do colega e a pasta pessoal dele.
UID_COLEGA="$(id -u "$USUARIO")"
HOME_COLEGA="$(getent passwd "$USUARIO" | cut -d: -f6)"


# =====================================================================
#   SEÇÃO 2 - FILTRO DE INTERNET SÓ PARA O COLEGA
# =====================================================================
# Como funciona (só para entender):
#
#   Para abrir um site, o computador primeiro pergunta ao "DNS" qual é o
#   endereço dele (como procurar um nome numa agenda).
#
#   a) Este script cria uma "agenda própria" para o colega: um pequeno
#      programa (dnsmasq) que roda escondido no computador. Nessa agenda:
#        - sites da lista DOMINIOS -> endereço que não existe (não abre)
#        - Google -> endereço da Busca Segura (esconde conteúdo adulto)
#        - todo o resto -> perguntado ao Cloudflare for Families
#          (1.1.1.3), que recusa sites adultos e de vírus.
#
#   b) O firewall (nftables) mexe SÓ no que sai da conta do colega:
#        - desvia as perguntas de DNS dele para essa agenda;
#        - bloqueia os servidores do Telegram;
#        - se SO_NAVEGADOR="sim", só deixa passar acesso a sites
#          (portas 80 e 443). Programas de chat, jogos, torrent etc.
#          que usam outras portas não conectam.
#      O que sai da SUA conta segue normal.
#
#   c) Tudo isso vira um "serviço" que liga sozinho junto com o computador.
#
#   Se o filtro parar por algum motivo, a internet do colega para de
#   funcionar (em vez de ficar sem bloqueio). A sua continua normal.

echo "== 2/6  Filtro de internet do colega =="

# Tira o bloqueio geral da primeira versão (se você já tinha rodado antes).
limpar_versao_antiga

# Instala os programas necessários, se ainda não tiver.
if ! command -v dnsmasq &>/dev/null || ! command -v nft &>/dev/null; then
  echo "Instalando programas necessários (dnsmasq e nftables)..."
  apt-get update -qq
  apt-get install -y -qq dnsmasq-base nftables
fi
# zenity mostra a janela do "Tempo de uso" (se não instalar, usa notificação).
if ! command -v zenity &>/dev/null; then
  apt-get install -y -qq zenity >/dev/null 2>&1 || true
fi

mkdir -p "$PASTA"

# ---- a) A "agenda" do colega (configuração do dnsmasq) ----
{
  echo "# Gerado por configurar-colega.sh - não edite aqui, edite o script."
  echo "port=$PORTA_FILTRO"            # porta onde o filtro escuta
  echo "listen-address=127.0.0.1"      # só dentro do próprio computador
  echo "listen-address=::1"
  echo "bind-interfaces"
  echo "no-resolv"                     # ignora o DNS normal do sistema
  echo "no-hosts"
  echo "domain-needed"
  echo "bogus-priv"
  echo "filter-AAAA"                   # usa só IPv4 (evita furar a Busca Segura)
  echo "cache-size=1000"
  echo "user=nobody"
  echo "group=nogroup"
  echo "server=1.1.1.3"                # Cloudflare for Families (bloqueia adulto)
  echo "server=1.0.0.3"
  # Avisa o Firefox para não usar "DNS seguro" (que furaria o filtro).
  echo "local=/use-application-dns.net/"
  # Sites da lista DOMINIOS (o site e todos os subdomínios).
  for d in "${DOMINIOS[@]}"; do
    echo "address=/$d/0.0.0.0"
  done
  # Serviços de DNS seguro que poderiam furar o filtro.
  for d in "${DNS_SEGURO[@]}"; do
    echo "address=/$d/0.0.0.0"
  done
  # Busca Segura do Google travada.
  for g in www.google.com google.com www.google.com.br google.com.br; do
    echo "host-record=$g,216.239.38.120"
  done
} > "$DNSMASQ_CONF"

# Confere se a configuração está correta antes de usar.
dnsmasq --test --conf-file="$DNSMASQ_CONF"

# ---- b) Regras do firewall (só para o colega) ----
# "meta skuid" = "o que sai da conta com este número de usuário".
if [ "$SO_NAVEGADOR" = "sim" ]; then
  # Só sites: portas 80 (http) e 443 (https), mais o filtro de DNS.
  REGRA_FINAL="tcp dport { 80, 443 } accept
    udp dport 443 accept
    reject"
else
  # Qualquer porta, menos DNS criptografado (porta 853).
  REGRA_FINAL="tcp dport 853 reject
    udp dport 853 reject"
fi

cat > "$NFT_REGRAS" <<EOF
# Gerado por configurar-colega.sh - não edite aqui, edite o script.
table inet bloqueio_colega
delete table inet bloqueio_colega
table inet bloqueio_colega {
  set telegram4 { type ipv4_addr; flags interval; elements = { $TELEGRAM_IPV4 } }
  set telegram6 { type ipv6_addr; flags interval; elements = { $TELEGRAM_IPV6 } }

  # Desvia o DNS do colega (porta 53) para o filtro.
  chain desvio_dns {
    type nat hook output priority -100; policy accept;
    meta skuid $UID_COLEGA udp dport 53 redirect to :$PORTA_FILTRO
    meta skuid $UID_COLEGA tcp dport 53 redirect to :$PORTA_FILTRO
  }

  # Decide o que pode sair da conta do colega.
  chain saida {
    type filter hook output priority 0; policy accept;
    meta skuid != $UID_COLEGA return
    oifname "lo" accept
    udp dport $PORTA_FILTRO accept
    tcp dport $PORTA_FILTRO accept
    ip daddr @telegram4 reject
    ip6 daddr @telegram6 reject
    $REGRA_FINAL
  }
}
EOF

# Confere se as regras estão corretas antes de usar.
nft -c -f "$NFT_REGRAS"

# ---- c) O serviço que liga tudo sozinho quando o computador inicia ----
cat > "$UNIDADES/bloqueio-colega.service" <<EOF
[Unit]
Description=Filtro de internet do usuario $USUARIO (bloqueio-colega)
After=network.target

[Service]
ExecStartPre=/usr/sbin/nft -f $NFT_REGRAS
ExecStart=/usr/sbin/dnsmasq --keep-in-foreground --conf-file=$DNSMASQ_CONF
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable bloqueio-colega.service >/dev/null 2>&1
systemctl restart bloqueio-colega.service
sleep 1
if systemctl is-active --quiet bloqueio-colega.service; then
  echo "Filtro do colega ligado."
else
  echo "ATENÇÃO: o filtro não ligou. Veja o erro com:  systemctl status bloqueio-colega"
fi


# =====================================================================
#   SEÇÃO 3 - IMPEDIR PROGRAMAS BAIXADOS
# =====================================================================
# Sem ser administrador, ele não instala nada pelo sistema. Mas daria
# para baixar um programa (ex.: Discord, Telegram) na pasta dele e abrir.
#
# Aqui a pasta pessoal dele é "remontada" com a opção "noexec": o Linux
# passa a recusar executar QUALQUER programa que esteja dentro dela.
# Os programas que já vêm no Kali (que ficam fora da pasta dele)
# continuam funcionando normalmente. Ele pode criar e editar arquivos,
# documentos etc. sem problema.

echo "== 3/6  Programas baixados =="
if [ "$BLOQUEAR_PROGRAMAS" = "sim" ]; then
  cat > "$UNIDADES/colega-noexec.service" <<EOF
[Unit]
Description=Impede o usuario $USUARIO de executar programas baixados
After=local-fs.target
Before=systemd-user-sessions.service display-manager.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c 'mountpoint -q "$HOME_COLEGA" || mount --bind "$HOME_COLEGA" "$HOME_COLEGA"; mount -o remount,bind,noexec,nosuid,nodev "$HOME_COLEGA"'
ExecStop=-/bin/umount -l "$HOME_COLEGA"

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload
  systemctl enable colega-noexec.service >/dev/null 2>&1
  systemctl restart colega-noexec.service
  echo "Programas baixados bloqueados na pasta $HOME_COLEGA."
else
  remover_unidade colega-noexec.service
  systemctl daemon-reload
  echo "Bloqueio de programas baixados DESLIGADO (BLOQUEAR_PROGRAMAS=\"nao\")."
fi


# =====================================================================
#   SEÇÃO 4 - REGRAS DENTRO DOS NAVEGADORES
# =====================================================================
# Os navegadores aceitam "políticas": regras do administrador que o
# usuário comum não consegue desligar. Elas valem para TODAS as contas
# (o navegador não deixa separar por usuário), por isso aqui só tem o
# que não atrapalha você:
#
#   a) Desliga o "DNS seguro" do navegador (ele furaria o filtro da
#      seção 2). Na sua conta você não vai notar diferença nenhuma.
#   b) Bloqueia a página de CRIAR conta Google. Entrar no Gmail
#      continua funcionando normalmente.
#
# Para conferir se o Firefox leu as regras, digite na barra de endereço:
#     about:policies

echo "== 4/6  Regras nos navegadores =="

read -r -d '' FF_JSON <<'EOF' || true
{
  "policies": {
    "_comentario": "bloqueio-colega",
    "DNSOverHTTPS": { "Enabled": false, "Locked": true },
    "WebsiteFilter": {
      "Block": [
        "*://accounts.google.com/signup*",
        "*://accounts.google.com/SignUp*",
        "*://accounts.google.com/lifecycle/steps/signup*"
      ]
    }
  }
}
EOF

for f in "${FF_POLITICAS[@]}"; do
  # Só grava na pasta do Firefox ESR se ele estiver instalado.
  if [[ "$f" == /usr/lib/firefox-esr/* ]] && [ ! -d /usr/lib/firefox-esr ]; then
    continue
  fi
  mkdir -p "$(dirname "$f")"
  # Se já existia uma regra que NÃO é deste script, guarda uma cópia.
  if [ -f "$f" ] && ! grep -q "bloqueio-colega" "$f" && [ ! -f "$f.bak-colega" ]; then
    cp "$f" "$f.bak-colega"
  fi
  printf '%s\n' "$FF_JSON" > "$f"
done

# Chromium e Google Chrome. As regras são gravadas mesmo que eles ainda
# não estejam instalados: se você instalar depois, já vão estar valendo.
for f in "${CHROME_POLITICAS[@]}"; do
  mkdir -p "$(dirname "$f")"
  cat > "$f" <<'EOF'
{
  "DnsOverHttpsMode": "off",
  "URLBlocklist": [
    "accounts.google.com/signup",
    "accounts.google.com/SignUp",
    "accounts.google.com/lifecycle/steps/signup"
  ]
}
EOF
done


# =====================================================================
#   SEÇÃO 5 - LIMITE DE TEMPO E HORÁRIO DE BLOQUEIO (SÓ PARA O COLEGA)
# =====================================================================
# Como a conta é travada:
#   - "usermod -L" trava a senha (ele não consegue entrar).
#   - "loginctl terminate-user" fecha a sessão e os programas dele.
#   - Uma "etiqueta" em /var/lib/bloqueio-colega diz POR QUE travou:
#       trava-tempo   -> acabou o limite de tempo (só VOCÊ libera)
#       trava-horario -> passou das 22:30 (libera sozinho às 06:00)
#     A conta só destrava quando não sobra nenhuma etiqueta.
#
# LIMITE DE TEMPO:
#   No login dele, liga dois cronômetros: AVISO e BLOQUEIO.
#   Se ele sair e entrar de novo, o cronômetro NÃO zera.
#
# HORÁRIO:
#   - Às 22:25 aparece o aviso; às 22:30 a conta trava.
#   - Às 06:00 a conta destrava sozinha (se não tiver outro motivo).
#   - Se o computador estiver desligado nesses horários, ele confere
#     na hora que liga. Se ele tentar entrar de madrugada, é expulso.

echo "== 5/6  Limite de tempo e horário =="
mkdir -p "$ESTADO"

# ---- Trava a conta. Uso: colega-travar.sh <motivo> ----
cat > /usr/local/sbin/colega-travar.sh <<EOF
#!/bin/bash
mkdir -p $ESTADO
touch "$ESTADO/trava-\${1:-manual}"
usermod -L $USUARIO >/dev/null 2>&1 || true
loginctl terminate-user $USUARIO >/dev/null 2>&1 || true
EOF

# ---- Tira um motivo de trava. Uso: colega-destravar.sh <motivo|tudo> ----
cat > /usr/local/sbin/colega-destravar.sh <<EOF
#!/bin/bash
if [ "\${1:-}" = "tudo" ]; then
  rm -f $ESTADO/trava-*
else
  rm -f "$ESTADO/trava-\${1:-}"
fi
# Só destrava a conta se não sobrou nenhum motivo.
if ! ls $ESTADO/trava-* >/dev/null 2>&1; then
  usermod -U $USUARIO >/dev/null 2>&1 || true
fi
EOF

# ---- Mostra um aviso na tela dele. Uso: colega-avisar.sh "mensagem" ----
cat > /usr/local/sbin/colega-avisar.sh <<EOF
#!/bin/bash
U=\$(id -u $USUARIO) || exit 0
[ -S /run/user/\$U/bus ] || exit 0
runuser -u $USUARIO -- env DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/\$U/bus \\
  notify-send -u critical "Aviso" "\${1:-O computador vai bloquear em breve.}" || true
EOF

# ---- Confere se agora está no horário bloqueado ----
# Uso: colega-checar-horario.sh status | login | boot
if [ -n "$HORARIO_BLOQUEIO" ]; then
  INI="${HORARIO_BLOQUEIO/:/}"
  FIM="${HORARIO_LIBERACAO/:/}"
  cat > /usr/local/sbin/colega-checar-horario.sh <<EOF
#!/bin/bash
agora=\$((10#\$(date +%H%M))); ini=\$((10#$INI)); fim=\$((10#$FIM))
if [ \$ini -lt \$fim ]; then
  { [ \$agora -ge \$ini ] && [ \$agora -lt \$fim ]; } && dentro=1 || dentro=0
else
  { [ \$agora -ge \$ini ] || [ \$agora -lt \$fim ]; } && dentro=1 || dentro=0
fi
case "\${1:-}" in
  status) [ \$dentro = 1 ] && exit 0 || exit 1 ;;
  login)  if [ \$dentro = 1 ]; then
            systemd-run --quiet --collect --on-active=5s /usr/local/sbin/colega-travar.sh horario >/dev/null 2>&1 || true
          fi ;;
  boot)   if [ \$dentro = 1 ]; then
            /usr/local/sbin/colega-travar.sh horario
          else
            /usr/local/sbin/colega-destravar.sh horario
          fi ;;
esac
exit 0
EOF
else
  rm -f /usr/local/sbin/colega-checar-horario.sh
fi

# ---- Roda em todo login: confere o horário e liga o limite de tempo ----
cat > /usr/local/sbin/colega-limite-inicio.sh <<EOF
#!/bin/bash
[ "\${PAM_USER:-}" = "$USUARIO" ] || exit 0
[ "\${PAM_TYPE:-}" = "open_session" ] || exit 0
[ -x /usr/local/sbin/colega-checar-horario.sh ] && /usr/local/sbin/colega-checar-horario.sh login
[ $LIMITE_MIN -gt 0 ] || exit 0
systemctl is-active --quiet colega-limite.timer && exit 0
# Anota a hora em que o tempo começou a contar (usado pelo "tempo-colega").
mkdir -p $ESTADO
date +%s > $ESTADO/inicio-tempo
chmod 644 $ESTADO/inicio-tempo
systemd-run --quiet --collect --unit=colega-limite --on-active=${LIMITE_MIN}min \\
  --timer-property=AccuracySec=1s --timer-property=RemainAfterElapse=no \\
  /usr/local/sbin/colega-travar.sh tempo >/dev/null 2>&1 || true
if [ $LIMITE_MIN -gt $AVISO_MIN ]; then
  systemd-run --quiet --collect --unit=colega-aviso --on-active=$((LIMITE_MIN - AVISO_MIN))min \\
    --timer-property=AccuracySec=1s --timer-property=RemainAfterElapse=no \\
    /usr/local/sbin/colega-avisar.sh "O tempo de uso acaba em $AVISO_MIN minutos. Salve seus trabalhos." >/dev/null 2>&1 || true
fi
exit 0
EOF

# ---- O comando "sudo liberar-colega" ----
cat > /usr/local/sbin/liberar-colega <<EOF
#!/bin/bash
if [ "\$(id -u)" -ne 0 ]; then echo "Use:  sudo liberar-colega"; exit 1; fi
systemctl stop colega-limite.timer colega-aviso.timer 2>/dev/null || true
rm -f $ESTADO/inicio-tempo
/usr/local/sbin/colega-destravar.sh tempo
/usr/local/sbin/colega-destravar.sh manual
if [ -x /usr/local/sbin/colega-checar-horario.sh ] && /usr/local/sbin/colega-checar-horario.sh status; then
  echo "Limite de tempo zerado, mas agora é horário bloqueado."
  echo "Ele poderá entrar a partir das $HORARIO_LIBERACAO."
else
  echo "Conta '$USUARIO' liberada. O tempo recomeça no próximo login dele."
fi
EOF

rm -f /usr/local/sbin/colega-bloquear.sh   # arquivo da versão anterior
chmod 755 /usr/local/sbin/colega-travar.sh /usr/local/sbin/colega-destravar.sh \
          /usr/local/sbin/colega-avisar.sh /usr/local/sbin/colega-limite-inicio.sh \
          /usr/local/sbin/liberar-colega
[ -f /usr/local/sbin/colega-checar-horario.sh ] && chmod 755 /usr/local/sbin/colega-checar-horario.sh

# ---- Cronômetros fixos do horário (22:25 aviso, 22:30 trava, 06:00 libera) ----
if [ -n "$HORARIO_BLOQUEIO" ]; then
  HORARIO_AVISO="$(date -d "$HORARIO_BLOQUEIO $AVISO_MIN minutes ago" +%H:%M)"

  # Às 22:30: trava.
  cat > "$UNIDADES/colega-horario.service" <<EOF
[Unit]
Description=Bloqueia o usuario $USUARIO no horario limite
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/colega-travar.sh horario
EOF
  cat > "$UNIDADES/colega-horario.timer" <<EOF
[Unit]
Description=Horario de bloqueio do usuario $USUARIO ($HORARIO_BLOQUEIO)
[Timer]
OnCalendar=*-*-* $HORARIO_BLOQUEIO:00
AccuracySec=1s
[Install]
WantedBy=timers.target
EOF

  # Às 22:25: aviso.
  cat > "$UNIDADES/colega-horario-aviso.service" <<EOF
[Unit]
Description=Aviso de bloqueio do usuario $USUARIO
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/colega-avisar.sh "O computador vai bloquear às $HORARIO_BLOQUEIO. Salve seus trabalhos."
EOF
  cat > "$UNIDADES/colega-horario-aviso.timer" <<EOF
[Unit]
Description=Aviso antes do bloqueio do usuario $USUARIO ($HORARIO_AVISO)
[Timer]
OnCalendar=*-*-* $HORARIO_AVISO:00
AccuracySec=1s
[Install]
WantedBy=timers.target
EOF

  # Às 06:00: libera.
  cat > "$UNIDADES/colega-libera.service" <<EOF
[Unit]
Description=Libera o usuario $USUARIO depois do horario de bloqueio
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/colega-destravar.sh horario
EOF
  cat > "$UNIDADES/colega-libera.timer" <<EOF
[Unit]
Description=Horario de liberacao do usuario $USUARIO ($HORARIO_LIBERACAO)
[Timer]
OnCalendar=*-*-* $HORARIO_LIBERACAO:00
AccuracySec=1s
[Install]
WantedBy=timers.target
EOF

  # Quando o computador liga: confere o horário antes de liberar o login.
  cat > "$UNIDADES/colega-horario-boot.service" <<EOF
[Unit]
Description=Confere o horario de bloqueio do usuario $USUARIO ao ligar
Before=systemd-user-sessions.service display-manager.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/colega-checar-horario.sh boot
[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload
  for t in colega-horario.timer colega-horario-aviso.timer colega-libera.timer; do
    systemctl enable "$t" >/dev/null 2>&1
    systemctl restart "$t"
  done
  systemctl enable colega-horario-boot.service >/dev/null 2>&1
  # Aplica agora (se já passou do horário, a conta dele trava agora).
  systemctl restart colega-horario-boot.service
  echo "Horário: bloqueia às $HORARIO_BLOQUEIO (aviso às $HORARIO_AVISO) e libera às $HORARIO_LIBERACAO."
else
  for u in "${UNIDADES_HORARIO[@]}"; do remover_unidade "$u"; done
  systemctl daemon-reload
  /usr/local/sbin/colega-destravar.sh horario
  echo "Bloqueio por horário DESLIGADO."
fi

# Liga o script de login ao sistema. "optional" garante que, se der
# algum erro, o login continua funcionando normalmente.
grep -qF "colega-limite-inicio.sh" "$PAM_ARQ" || echo "$PAM_LINHA" >> "$PAM_ARQ"


# =====================================================================
#   SEÇÃO 6 - VER O TEMPO RESTANTE (para você e para o colega)
# =====================================================================
# Cria 3 coisas:
#
#   a) O comando "tempo-colega": qualquer pessoa digita no terminal e vê
#      o tempo usado, o tempo restante e a que horas o computador bloqueia.
#      Você também pode usar na sua conta para acompanhar.
#
#   b) Um atalho "Tempo de uso" (com ícone de relógio) que abre uma
#      janelinha com essas informações. Ele aparece no menu de aplicativos
#      e na ÁREA DE TRABALHO do colega.
#
#   c) Um aviso automático: quando o colega entra, aparece uma notificação
#      com o tempo restante. É nesse momento também que o atalho é colocado
#      na área de trabalho dele (se ele apagar, volta no próximo login).
#
# Como o tempo é calculado: quando o colega faz login, o sistema anota a
# hora em /var/lib/bloqueio-colega/inicio-tempo. O "tempo-colega" compara
# essa hora com o relógio e com o horário de bloqueio (22:30).

echo "== 6/6  Atalho do tempo restante =="

# ---- a) O comando "tempo-colega" ----
{
  echo '#!/bin/bash'
  echo "# Gerado por configurar-colega.sh"
  echo "LIMITE=$LIMITE_MIN"
  echo "HB=\"$HORARIO_BLOQUEIO\""
  echo "HL=\"$HORARIO_LIBERACAO\""
  echo "ESTADO=\"$ESTADO\""
  echo "NOME=\"$USUARIO\""
  cat <<'EOF'
# Mostra o tempo de uso do colega.
# Uso: tempo-colega            -> mostra no terminal
#      tempo-colega --janela   -> mostra numa janela
#      tempo-colega --aviso    -> mostra numa notificação

# Transforma minutos em "1h 25min".
fmt() {
  local m=$1
  if [ "$m" -ge 60 ] && [ $((m%60)) -eq 0 ]; then echo "$((m/60))h"
  elif [ "$m" -ge 60 ]; then echo "$((m/60))h $((m%60))min"
  else echo "${m}min"; fi
}

agora=$(date +%s)
linhas=""
bloqueio_ts=""   # data/hora (em segundos) do próximo bloqueio
motivo=""

# Limite de tempo por login
if [ "$LIMITE" -gt 0 ]; then
  if systemctl is-active --quiet colega-limite.timer && [ -r "$ESTADO/inicio-tempo" ]; then
    inicio=$(cat "$ESTADO/inicio-tempo")
    usado=$(( (agora - inicio) / 60 ))
    resta=$(( LIMITE - usado )); [ "$resta" -lt 0 ] && resta=0
    linhas+="Tempo usado: $(fmt "$usado") de $(fmt "$LIMITE")\n"
    linhas+="Tempo restante: $(fmt "$resta")\n"
    bloqueio_ts=$(( inicio + LIMITE * 60 )); motivo="fim do tempo de uso"
  elif [ -e "$ESTADO/trava-tempo" ]; then
    linhas+="O tempo de uso acabou. Peça para liberar a conta.\n"
  else
    linhas+="Limite por login: $(fmt "$LIMITE") (começa a contar no próximo login).\n"
  fi
fi

# Horário de bloqueio
if [ -n "$HB" ]; then
  if [ -x /usr/local/sbin/colega-checar-horario.sh ] && /usr/local/sbin/colega-checar-horario.sh status; then
    linhas+="Agora é horário bloqueado (libera às $HL).\n"
  else
    alvo=$(date -d "today $HB" +%s)
    [ "$alvo" -le "$agora" ] && alvo=$(date -d "tomorrow $HB" +%s)
    ate=$(( (alvo - agora) / 60 ))
    linhas+="Horário limite: $HB (faltam $(fmt "$ate"))\n"
    if [ -z "$bloqueio_ts" ] || [ "$alvo" -lt "$bloqueio_ts" ]; then
      bloqueio_ts=$alvo; motivo="horário limite"
    fi
  fi
fi

if [ -n "$bloqueio_ts" ]; then
  hora=$(date -d "@$bloqueio_ts" +%H:%M)
  linhas+="\nO computador bloqueia às $hora ($motivo)."
fi
[ -n "$linhas" ] || linhas="Nenhum limite de tempo configurado."
texto=$(printf "%b" "$linhas")

case "${1:-}" in
  --janela)
    if command -v zenity >/dev/null 2>&1; then
      zenity --info --title="Tempo de uso" --width=380 --text="$texto"
    else
      notify-send -u normal "Tempo de uso" "$texto"
    fi ;;
  --aviso)
    notify-send -u normal "Tempo de uso" "$texto" 2>/dev/null || true ;;
  *)
    echo "== Tempo de uso ($NOME) =="
    echo "$texto" ;;
esac
EOF
} > /usr/local/bin/tempo-colega

# ---- b) O atalho "Tempo de uso" (menu de aplicativos) ----
cat > /usr/share/applications/tempo-colega.desktop <<'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Tempo de uso
Comment=Mostra quanto tempo de uso ainda resta
Exec=/usr/local/bin/tempo-colega --janela
Icon=appointment-soon
Terminal=false
Categories=Utility;
EOF

# ---- c) Roda quando alguém entra: só faz algo na conta do colega ----
{
  echo '#!/bin/bash'
  echo "# Gerado por configurar-colega.sh"
  echo "NOME=\"$USUARIO\""
  cat <<'EOF'
# Coloca o atalho "Tempo de uso" na área de trabalho do colega e mostra
# uma notificação com o tempo restante. Em outras contas, não faz nada.
[ "$(id -un)" = "$NOME" ] || exit 0
sleep 8   # espera a área de trabalho terminar de carregar

# Descobre a pasta da área de trabalho ("Desktop" ou "Área de Trabalho").
dir=$(xdg-user-dir DESKTOP 2>/dev/null)
{ [ -n "$dir" ] && [ "$dir" != "$HOME" ]; } || dir="$HOME/Desktop"
mkdir -p "$dir"

# Copia o atalho e marca como confiável (para abrir sem perguntar).
f="$dir/tempo-de-uso.desktop"
cp /usr/share/applications/tempo-colega.desktop "$f"
chmod +x "$f"
gio set "$f" metadata::trusted true 2>/dev/null || true
gio set "$f" metadata::xfce-exe-checksum "$(sha256sum "$f" | cut -d' ' -f1)" 2>/dev/null || true

/usr/local/bin/tempo-colega --aviso
EOF
} > /usr/local/bin/colega-sessao

cat > /etc/xdg/autostart/colega-tempo.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Tempo de uso (colega)
Exec=/usr/local/bin/colega-sessao
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF

chmod 755 /usr/local/bin/tempo-colega /usr/local/bin/colega-sessao
chmod 644 /usr/share/applications/tempo-colega.desktop /etc/xdg/autostart/colega-tempo.desktop
echo "Atalho 'Tempo de uso' criado. Comando: tempo-colega"


# =====================================================================
#   FIM - RESUMO
# =====================================================================
echo
echo "Tudo pronto!"
echo " - Usuário do colega: $USUARIO (sem permissão de administrador)"
echo " - Na conta dele: redes sociais, chats, sites adultos e criação de Gmail bloqueados"
[ "$SO_NAVEGADOR" = "sim" ] && echo " - Internet dele só funciona para sites (programas de chat não conectam)"
[ "$BLOQUEAR_PROGRAMAS" = "sim" ] && echo " - Programas baixados não rodam na conta dele"
[ "$LIMITE_MIN" -gt 0 ] && echo " - Limite: $LIMITE_MIN min por login, aviso $AVISO_MIN min antes"
[ -n "$HORARIO_BLOQUEIO" ] && echo " - Horário: bloqueia às $HORARIO_BLOQUEIO, libera às $HORARIO_LIBERACAO"
echo " - Tempo restante: atalho 'Tempo de uso' na área de trabalho dele, ou o comando  tempo-colega"
echo " - Na SUA conta continua tudo normal"
echo " - Depois do limite de tempo, libere com:  sudo liberar-colega"
echo " - Para desfazer tudo:                     sudo bash $0 desfazer"
echo "Feche e abra o Firefox para as regras valerem."
