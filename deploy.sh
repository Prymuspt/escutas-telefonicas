#!/bin/bash
set -e

echo "🚀 Iniciando deploy do Sistema de Escutas Telefônicas (VERSÃO LEVE)"
echo "⚙️  Configuração: Modelo Whisper BASE + CPU"
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Verificar .env
if [ ! -f .env ]; then
    echo -e "${RED}❌ Arquivo .env não encontrado!${NC}"
    echo "Criando .env com configurações otimizadas..."
    
    cat > .env << 'EOF'
# Configuração OTIMIZADA para servidor leve
HF_TOKEN=substituir_pelo_seu_token_aqui
SECRET_KEY=$(openssl rand -hex 32)
WHISPER_MODEL=base
DEVICE=cpu
COMPUTE_TYPE=int8
BATCH_SIZE=4
DATABASE_URL=postgresql://escutas_user:escutas_pass_2024@db:5432/escutas_db
REDIS_URL=redis://redis:6379/0
DEBUG=false
LOG_LEVEL=INFO
EOF
    
    echo -e "${YELLOW}⚠️  EDITE o arquivo .env e adicione seu HF_TOKEN!${NC}"
    echo "   nano .env"
    echo ""
    exit 1
fi

# Verificar HF_TOKEN
if ! grep -q "HF_TOKEN=" .env || grep -q "HF_TOKEN=$" .env || grep -q "HF_TOKEN=substituir" .env; then
    echo -e "${RED}❌ HF_TOKEN não configurado no .env${NC}"
    echo ""
    echo "Instruções:"
    echo "1. Crie conta gratuita em: https://huggingface.co/join"
    echo "2. Obtenha token em: https://huggingface.co/settings/tokens"
    echo "3. Aceite os termos em:"
    echo "   - https://huggingface.co/pyannote/speaker-diarization"
    echo "   - https://huggingface.co/pyannote/segmentation"
    echo "4. Edite .env: nano .env"
    echo "5. Adicione: HF_TOKEN=hf_seu_token_aqui"
    echo ""
    exit 1
fi

# Verificar Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker não instalado${NC}"
    echo "Instale em: https://docs.docker.com/get-docker/"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose não instalado${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Docker encontrado${NC}"

# Mostrar configuração atual
echo ""
echo "⚙️  Configuração atual:"
grep -E "^(WHISPER_MODEL|DEVICE|BATCH_SIZE)=" .env | while read line; do
    echo "   $line"
done
echo ""

# Perguntar se deseja continuar
read -p "Deseja continuar com o deploy? (s/n): " confirm
if [[ ! $confirm =~ ^[Ss]$ ]]; then
    echo "Deploy cancelado."
    exit 0
fi

echo ""
echo "📦 Baixando imagens e construindo containers..."
echo "⏳ Isso pode levar 10-15 minutos na primeira vez..."
docker-compose pull
docker-compose build --no-cache

echo ""
echo "🗄️  Iniciando serviços..."
docker-compose up -d

echo ""
echo "⏳ Aguardando banco de dados (30 segundos)..."
sleep 30

# Verificar saúde dos serviços
echo ""
echo "🔍 Verificando saúde dos serviços..."

MAX_RETRIES=20
RETRY_COUNT=0
API_READY=false

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if docker-compose ps | grep -q "Up (healthy)" || curl -s http://localhost:8000/health > /dev/null 2>&1; then
        echo -e "${GREEN}✅ API está respondendo!${NC}"
        API_READY=true
        break
    fi
    
    RETRY_COUNT=$((RETRY_COUNT + 1))
    echo "   Tentativa $RETRY_COUNT/$MAX_RETRIES..."
    sleep 5
done

if [ "$API_READY" = false ]; then
    echo -e "${YELLOW}⚠️  API não respondeu ainda, mas os containers estão iniciando.${NC}"
    echo "   Verifique logs: docker-compose logs -f api"
fi

echo ""
echo -e "${GREEN}════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}    ✅ DEPLOY CONCLUÍDO!${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════${NC}"
echo ""
echo "📍 Acesse o sistema:"
echo "   • Frontend: http://localhost (ou IP do servidor)"
echo "   • API Docs: http://localhost:8000/docs"
echo ""
echo "📋 Informações:"
echo "   • Modelo: Whisper BASE (rápido e leve)"
echo "   • Processamento: CPU (sem necessidade de GPU)"
echo "   • Memória recomendada: 4GB+"
echo ""
echo "📖 Comandos úteis:"
echo "   • Ver logs: docker-compose logs -f api"
echo "   • Ver status: docker-compose ps"
echo "   • Parar: docker-compose down"
echo "   • Reiniciar: docker-compose restart"
echo ""
echo "⚡ DICA: O primeiro upload demora mais porque baixa o modelo."
echo "   Os próximos serão mais rápidos!"
echo ""
