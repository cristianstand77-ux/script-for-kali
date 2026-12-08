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
#     - Quando VOCÊ entrar na SUA conta, a internet fica normal, sem
#       bloqueio nenhum.
#   Você não precisa "ativar" nada a cada uso.
#
#   O QUE FICA BLOQUEADO NA CONTA DO COLEGA
#   ---------------------------------------
#   1. Ele não é administrador: para instalar programas ou mexer no
#      sistema, precisa da SUA senha. Ele não abre nem apaga os seus arquivos.
#   2. Instagram, Facebook, TikTok e WhatsApp não abrem.
#   3. Sites adultos não abrem, e a Busca Segura do Google fica travada.
#   4. A página de criar conta Google (Gmail) não abre no Firefox/Chromium.
#   5. Limite de tempo: avisa 5 min antes, depois fecha a sessão dele e
#      trava a conta até VOCÊ liberar.
#
#   A ÚNICA COISA QUE TAMBÉM APARECE NA SUA CONTA:
#   o bloqueio da página de CRIAR conta Google no Firefox/Chromium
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
#   - Na primeira vez, ele pede para criar a senha do colega.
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
#   Para ADICIONAR: escreva o site na lista. Ex.:   x.com twitter.com
#   Para LIBERAR:   apague o site da lista.
#   Depois:         sudo bash configurar-colega.sh
#
# =====================================================================
#   COMANDOS DO DIA A DIA (rodar na SUA conta)
# =====================================================================
#
#   sudo liberar-colega
#       -> destrava a conta do colega depois que o tempo acabou.
#
#   sudo passwd colega
#       -> troca a senha do colega.
#
#   systemctl status bloqueio-colega
#       -> mostra se o filtro de internet dele está ligado
#          (tem que aparecer "active (running)" em verde).
#
#   sudo bash configurar-colega.sh desfazer
#       -> remove TODOS os bloqueios e o limite de tempo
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
#
# #####################################################################


# =====================================================================
#   CONFIGURAÇÕES  (pode mudar à vontade)
# =====================================================================

USUARIO="colega"   # Nome do usuário que o seu colega vai usar para entrar.
                   # Use só letras minúsculas, sem espaço e sem acento.

LIMITE_MIN=120     # Tempo de uso, em minutos, contado a partir do login.
                   # Exemplos: 60 = 1 hora | 120 = 2 horas | 180 = 3 horas
                   # O tempo continua contando mesmo se ele sair e entrar de novo.

AVISO_MIN=5        # Quantos minutos antes do fim aparece o aviso na tela.


# =====================================================================
#   LISTA DE SITES BLOQUEADOS PARA O COLEGA
# =====================================================================
# Só o nome principal, separado por espaço (sem www, sem https://).
# Os subdomínios entram automaticamente.
# Linhas começando com # são comentários e são ignoradas.

DOMINIOS=(
  # Instagram
  instagram.com cdninstagram.com
  # Facebook e Messenger
  facebook.com fbcdn.net fb.com messenger.com
  # TikTok
  tiktok.com tiktokcdn.com tiktokv.com
  # WhatsApp (inclusive o WhatsApp Web)
  whatsapp.com whatsapp.net
  # Adicione novos sites aqui, por exemplo:
  # x.com twitter.com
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
DNSMASQ_CONF="$PASTA/dnsmasq.conf"                 # lista de bloqueio (gerada)
NFT_REGRAS="$PASTA/regras.nft"                     # regras do firewall (geradas)
SERVICO="/etc/systemd/system/bloqueio-colega.service"
PORTA_FILTRO=5399                                  # porta do filtro local
PAM_ARQ="/etc/pam.d/common-session"                # o que roda no login
PAM_LINHA="session optional pam_exec.so /usr/local/sbin/colega-limite-inicio.sh"
CHROMIUM_POLITICA="/etc/chromium/policies/managed/bloqueio-colega.json"
FF_POLITICAS=(
  /etc/firefox/policies/policies.json
  /etc/firefox-esr/policies/policies.json
  /usr/lib/firefox-esr/distribution/policies.json
)

# Coisas que a versão ANTIGA deste script fazia para o computador todo.
# A versão nova apaga elas para a sua conta ficar livre.
MARCA_INI="# >>> bloqueio-colega"
MARCA_FIM="# <<< bloqueio-colega"
NM_CONF_ANTIGO="/etc/NetworkManager/conf.d/90-bloqueio-colega.conf"

# Serviços de "DNS seguro" que poderiam ser usados para furar o filtro.
DNS_SEGURO=(
  dns.google cloudflare-dns.com dns.quad9.net doh.opendns.com
  dns.nextdns.io doh.cleanbrowsing.org dns.adguard-dns.com dns.adguard.com
  doh.mullvad.net
)


# =====================================================================
#   LIMPEZA DA VERSÃO ANTIGA
# =====================================================================
# A versão anterior bloqueava o computador inteiro (arquivo hosts e DNS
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

  # Desliga o filtro de internet do colega e apaga as regras do firewall.
  systemctl disable --now bloqueio-colega.service 2>/dev/null || true
  nft delete table inet bloqueio_colega 2>/dev/null || true
  rm -f "$SERVICO"
  rm -rf "$PASTA"
  systemctl daemon-reload

  # Apaga as regras dos navegadores (e devolve as antigas, se existiam).
  for f in "${FF_POLITICAS[@]}"; do
    if [ -f "$f" ] && grep -q "bloqueio-colega" "$f"; then
      rm -f "$f"
      [ -f "$f.bak-colega" ] && mv "$f.bak-colega" "$f"
    fi
  done
  rm -f "$CHROMIUM_POLITICA"

  # Tira restos da versão antiga do script, se houver.
  limpar_versao_antiga

  # Desliga o limite de tempo e destrava a conta do colega.
  sed -i "\|colega-limite-inicio.sh|d" "$PAM_ARQ"
  systemctl stop colega-limite.timer colega-aviso.timer 2>/dev/null || true
  id "$USUARIO" &>/dev/null && usermod -U "$USUARIO" 2>/dev/null || true
  rm -f /usr/local/sbin/colega-limite-inicio.sh /usr/local/sbin/colega-bloquear.sh \
        /usr/local/sbin/colega-avisar.sh /usr/local/sbin/liberar-colega

  echo "Pronto. Bloqueios e limite de tempo removidos."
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
# Os arquivos que ele mesmo criar, ele consegue apagar normalmente.

echo "== 1/4  Usuário do colega =="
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

# Número de identificação do colega no sistema (usado pelo firewall).
UID_COLEGA="$(id -u "$USUARIO")"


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
#        - redes sociais da lista -> endereço que não existe (não abre)
#        - Google -> endereço da Busca Segura (esconde conteúdo adulto)
#        - todo o resto -> perguntado ao Cloudflare for Families
#          (1.1.1.3), que recusa sites adultos e de vírus.
#
#   b) O firewall (nftables) desvia SÓ as perguntas feitas pela conta do
#      colega para essa agenda. As suas perguntas seguem o caminho normal.
#
#   c) Tudo isso vira um "serviço" que liga sozinho junto com o computador.
#      Por isso você não precisa ativar nada a cada uso.
#
#   Se o filtro parar por algum motivo, a internet do colega para de
#   funcionar (em vez de ficar sem bloqueio). A sua continua normal.

echo "== 2/4  Filtro de internet do colega =="

# Tira o bloqueio geral da versão antiga (se você já tinha rodado antes).
limpar_versao_antiga

# Instala os programas necessários, se ainda não tiver.
if ! command -v dnsmasq &>/dev/null || ! command -v nft &>/dev/null; then
  echo "Instalando programas necessários (dnsmasq e nftables)..."
  apt-get update -qq
  apt-get install -y -qq dnsmasq-base nftables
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
  # Redes sociais da lista DOMINIOS (o site e todos os subdomínios).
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

# ---- b) Regras do firewall: desvia só o DNS do colega ----
# "meta skuid" = "pacotes que saem da conta com este número de usuário".
# Porta 53 = DNS normal -> desviada para o filtro.
# Porta 853 = DNS criptografado -> bloqueada (seria um jeito de furar).
cat > "$NFT_REGRAS" <<EOF
# Gerado por configurar-colega.sh - não edite aqui, edite o script.
table inet bloqueio_colega
delete table inet bloqueio_colega
table inet bloqueio_colega {
  chain desvio_dns {
    type nat hook output priority -100; policy accept;
    meta skuid $UID_COLEGA udp dport 53 redirect to :$PORTA_FILTRO
    meta skuid $UID_COLEGA tcp dport 53 redirect to :$PORTA_FILTRO
  }
  chain bloqueio {
    type filter hook output priority 0; policy accept;
    meta skuid $UID_COLEGA tcp dport 853 reject
    meta skuid $UID_COLEGA udp dport 853 reject
  }
}
EOF

# Confere se as regras estão corretas antes de usar.
nft -c -f "$NFT_REGRAS"

# ---- c) O serviço que liga tudo sozinho quando o computador inicia ----
cat > "$SERVICO" <<EOF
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
#   SEÇÃO 3 - REGRAS DENTRO DOS NAVEGADORES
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

echo "== 3/4  Regras nos navegadores =="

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

# Chromium (só se estiver instalado).
if command -v chromium &>/dev/null || [ -d /etc/chromium ]; then
  mkdir -p "$(dirname "$CHROMIUM_POLITICA")"
  cat > "$CHROMIUM_POLITICA" <<'EOF'
{
  "DnsOverHttpsMode": "off",
  "URLBlocklist": [
    "accounts.google.com/signup",
    "accounts.google.com/SignUp",
    "accounts.google.com/lifecycle/steps/signup"
  ]
}
EOF
fi


# =====================================================================
#   SEÇÃO 4 - LIMITE DE TEMPO (SÓ PARA O COLEGA)
# =====================================================================
# Como funciona:
#   1. Quando ALGUÉM faz login, o sistema roda "colega-limite-inicio.sh".
#      Se não for o colega (se for você), ele não faz nada.
#   2. Se for o colega, liga dois cronômetros:
#        - um para o AVISO (ex.: aos 115 minutos)
#        - um para o BLOQUEIO (ex.: aos 120 minutos)
#   3. No aviso, aparece uma notificação na tela dele.
#   4. No bloqueio, a conta dele é travada e a sessão é fechada.
#      Ele só entra de novo depois que você rodar:  sudo liberar-colega
#
# Se ele sair e entrar de novo, o cronômetro NÃO zera. Só zera quando
# você libera a conta.

echo "== 4/4  Limite de tempo ($LIMITE_MIN min) =="

# ---- Arquivo 1: roda em todo login e liga os cronômetros ----
cat > /usr/local/sbin/colega-limite-inicio.sh <<EOF
#!/bin/bash
[ "\${PAM_USER:-}" = "$USUARIO" ] || exit 0
[ "\${PAM_TYPE:-}" = "open_session" ] || exit 0
systemctl is-active --quiet colega-limite.timer && exit 0
systemd-run --quiet --collect --unit=colega-limite --on-active=${LIMITE_MIN}min \\
  --timer-property=AccuracySec=1s --timer-property=RemainAfterElapse=no \\
  /usr/local/sbin/colega-bloquear.sh >/dev/null 2>&1 || true
if [ $LIMITE_MIN -gt $AVISO_MIN ]; then
  systemd-run --quiet --collect --unit=colega-aviso --on-active=$((LIMITE_MIN - AVISO_MIN))min \\
    --timer-property=AccuracySec=1s --timer-property=RemainAfterElapse=no \\
    /usr/local/sbin/colega-avisar.sh >/dev/null 2>&1 || true
fi
exit 0
EOF

# ---- Arquivo 2: quando o tempo acaba, trava a conta e fecha a sessão ----
cat > /usr/local/sbin/colega-bloquear.sh <<EOF
#!/bin/bash
usermod -L $USUARIO || true
loginctl terminate-user $USUARIO || true
EOF

# ---- Arquivo 3: aviso na tela alguns minutos antes ----
cat > /usr/local/sbin/colega-avisar.sh <<EOF
#!/bin/bash
U=\$(id -u $USUARIO) || exit 0
runuser -u $USUARIO -- env DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/\$U/bus \\
  notify-send -u critical "Tempo quase acabando" \\
  "O computador vai bloquear em $AVISO_MIN minutos. Salve seus trabalhos." || true
EOF

# ---- Arquivo 4: o comando "sudo liberar-colega" ----
cat > /usr/local/sbin/liberar-colega <<EOF
#!/bin/bash
if [ "\$(id -u)" -ne 0 ]; then echo "Use:  sudo liberar-colega"; exit 1; fi
usermod -U $USUARIO
systemctl stop colega-limite.timer colega-aviso.timer 2>/dev/null || true
echo "Conta '$USUARIO' liberada. O tempo recomeça no próximo login dele."
EOF

chmod 755 /usr/local/sbin/colega-limite-inicio.sh /usr/local/sbin/colega-bloquear.sh \
          /usr/local/sbin/colega-avisar.sh /usr/local/sbin/liberar-colega

# Liga o Arquivo 1 ao login do sistema. "optional" garante que, se der
# algum erro, o login continua funcionando normalmente.
grep -qF "colega-limite-inicio.sh" "$PAM_ARQ" || echo "$PAM_LINHA" >> "$PAM_ARQ"


# =====================================================================
#   FIM - RESUMO
# =====================================================================
echo
echo "Tudo pronto!"
echo " - Usuário do colega: $USUARIO (sem permissão de administrador)"
echo " - Na conta dele: redes sociais, sites adultos e criação de Gmail bloqueados"
echo " - Limite: $LIMITE_MIN min por login, aviso $AVISO_MIN min antes"
echo " - Na SUA conta a internet continua normal"
echo " - Depois do limite, libere com:  sudo liberar-colega"
echo " - Para desfazer tudo:            sudo bash $0 desfazer"
echo "Feche e abra o Firefox para as regras valerem."
