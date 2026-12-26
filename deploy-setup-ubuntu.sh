#!/bin/bash
# ==============================================================================
# SCRIPT DE SETUP PONTO-CERTO (UBUNTU)
# ==============================================================================

echo "🚀 Iniciando preparação do servidor Ubuntu..."

# 1. Configuração de swap de contingência
if [ ! -f /swapfile ]; then
    echo "💾 Configurando 2GB de SWAP..."
    sudo fallocate -l 2G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
    
    # Ajustar swappiness para usar menos disco se possível
    sudo sysctl vm.swappiness=10
    echo 'vm.swappiness=10' | sudo tee -a /etc/sysctl.conf
    
    echo "✅ SWAP configurado."
else
    echo "ℹ️ SWAP já existe."
fi

# 2. Atualizar Sistema
echo "🔄 Atualizando pacotes locais..."
sudo apt update && sudo apt upgrade -y

# 3. Instalar dependências base e Nginx
echo "🌐 Instalando ferramentas base e Nginx..."
sudo apt install -y ca-certificates curl gnupg lsb-release nginx certbot python3-certbot-nginx
sudo install -m 644 nginx.conf /etc/nginx/sites-available/pontocerto
sudo ln -sfn /etc/nginx/sites-available/pontocerto /etc/nginx/sites-enabled/pontocerto
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx

# 4. Instalar Docker
echo "🐳 Instalando Docker via repositório oficial..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# 5. Ajustar permissões e rodar no boot
sudo systemctl enable --now docker
sudo usermod -aG docker ubuntu

# 6. Configurar Firewall (UFW no Ubuntu)
# Na OCI, além da Security List na nuvem, você pode ter o firewall local
echo "🛡️ Ajustando Firewall interno..."
sudo ufw allow ssh
sudo ufw allow http
sudo ufw allow https
sudo ufw delete allow 3001/tcp
yes | sudo ufw enable

echo ""
echo "===================================================="
echo "🎉 SETUP CONCLUÍDO (Ubuntu)!"
echo "ATENÇÃO: Você precisa sair (exit) e entrar de novo para acessar o docker sem sudo."
echo "Próximos passos:"
echo "1. Configure o DNS A de bate-ponto.duckdns.org para o IP público desta VM."
echo "2. Copie .env.example para .env e substitua todos os segredos."
echo "3. Emita HTTPS com: sudo certbot --nginx -d bate-ponto.duckdns.org"
echo "4. Suba a API e bancos: docker compose -f docker-compose.prod.yml up -d --build"
echo "5. No Vercel, configure VITE_API_URL=https://bate-ponto.duckdns.org/api e redeploy."
echo "6. Na rede OCI e no UFW, permita 22/80/443; não abra 3001/5432/6379."
echo "===================================================="
