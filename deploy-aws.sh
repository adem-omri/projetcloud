#!/bin/bash
# AWS Deployment Script pour Task App

set -e

echo "🚀 Déploiement AWS - Task App"
echo "================================"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Vérifier les prérequis
echo -e "${YELLOW}1️⃣  Vérification des prérequis...${NC}"
command -v aws >/dev/null 2>&1 || { echo -e "${RED}AWS CLI non installée${NC}"; exit 1; }
command -v node >/dev/null 2>&1 || { echo -e "${RED}Node.js non installé${NC}"; exit 1; }
echo -e "${GREEN}✓ Prérequis OK${NC}"

# 2. Configuration AWS
echo -e "${YELLOW}2️⃣  Configuration AWS...${NC}"
read -p "Entrez votre AWS Region (us-east-1): " AWS_REGION
AWS_REGION=${AWS_REGION:-us-east-1}
read -p "Entrez votre RDS Endpoint: " RDS_ENDPOINT
read -p "Entrez DB User (admin): " DB_USER
DB_USER=${DB_USER:-admin}
read -sp "Entrez DB Password: " DB_PASSWORD
echo

# 3. Build Backend
echo -e "${YELLOW}3️⃣  Build Backend...${NC}"
cd backend
npm install --production
echo -e "${GREEN}✓ Backend ready${NC}"
cd ..

# 4. Build Frontend
echo -e "${YELLOW}4️⃣  Build Frontend...${NC}"
cd frontend
npm install
npm run build
echo -e "${GREEN}✓ Frontend built${NC}"
cd ..

# 5. Deploy Frontend to S3
echo -e "${YELLOW}5️⃣  Déploiement Frontend S3...${NC}"
read -p "Entrez le nom du bucket S3: " S3_BUCKET
aws s3 sync frontend/dist/ s3://${S3_BUCKET}/ --region ${AWS_REGION}
echo -e "${GREEN}✓ Frontend déployé${NC}"

# 6. Deploy Backend
echo -e "${YELLOW}6️⃣  Déploiement Backend...${NC}"
cd backend
eb create task-app-backend-env --region ${AWS_REGION} 2>/dev/null || true
eb setenv DB_HOST=${RDS_ENDPOINT} \
          DB_USER=${DB_USER} \
          DB_PASSWORD=${DB_PASSWORD} \
          DB_NAME=task_app \
          NODE_ENV=production
eb deploy
echo -e "${GREEN}✓ Backend déployé${NC}"
cd ..

echo -e "${GREEN}"
echo "✅ DÉPLOIEMENT COMPLÉTÉ!"
echo -e "${NC}"
echo "🔗 URLs:"
echo "  - Frontend: https://$(aws cloudfront list-distributions --region ${AWS_REGION} --query 'DistributionList.Items[0].DomainName' --output text)"
echo "  - Backend: $(eb open --region ${AWS_REGION} 2>/dev/null || echo 'Consultez AWS Console')"
