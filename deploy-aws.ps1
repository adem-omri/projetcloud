# AWS Deployment Script pour Task App (PowerShell)

Write-Host "🚀 Déploiement AWS - Task App" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green

# 1. Vérifier les prérequis
Write-Host "1️⃣  Vérification des prérequis..." -ForegroundColor Yellow
$AWSCheck = aws --version 2>$null
if ($null -eq $AWSCheck) {
    Write-Host "❌ AWS CLI non installée" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Prérequis OK" -ForegroundColor Green

# 2. Demander les infos AWS
Write-Host "2️⃣  Configuration AWS..." -ForegroundColor Yellow
$AWS_REGION = Read-Host "Région AWS (us-east-1)"
if ([string]::IsNullOrEmpty($AWS_REGION)) { $AWS_REGION = "us-east-1" }

$RDS_ENDPOINT = Read-Host "RDS Endpoint (ex: task-app-db.c9akciq32.us-east-1.rds.amazonaws.com)"
$DB_USER = Read-Host "DB User (admin)"
if ([string]::IsNullOrEmpty($DB_USER)) { $DB_USER = "admin" }

$DB_PASSWORD = Read-Host "DB Password" -AsSecureString
$DB_PASSWORD_PLAIN = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToCoTaskMemUnicode($DB_PASSWORD))

# 3. Build Backend
Write-Host "3️⃣  Build Backend..." -ForegroundColor Yellow
Set-Location backend
npm install --production
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Erreur npm install" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Backend ready" -ForegroundColor Green
Set-Location ..

# 4. Build Frontend
Write-Host "4️⃣  Build Frontend..." -ForegroundColor Yellow
Set-Location frontend
npm install
npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Erreur build frontend" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Frontend built" -ForegroundColor Green
Set-Location ..

# 5. Deploy Frontend to S3
Write-Host "5️⃣  Déploiement Frontend S3..." -ForegroundColor Yellow
$S3_BUCKET = Read-Host "Nom du bucket S3"
aws s3 sync frontend/dist/ "s3://$S3_BUCKET/" --region $AWS_REGION
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Erreur S3 sync" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Frontend déployé" -ForegroundColor Green

# 6. Deploy Backend Elastic Beanstalk
Write-Host "6️⃣  Déploiement Backend..." -ForegroundColor Yellow
Set-Location backend

# Initialiser EB si nécessaire
$ebStatus = eb status 2>$null
if ($null -eq $ebStatus) {
    Write-Host "Initialisation Elastic Beanstalk..." -ForegroundColor Yellow
    eb init -p "node.js-18" task-app-backend --region $AWS_REGION
}

# Créer ou mettre à jour l'environnement
Write-Host "Configuration variables d'environnement..." -ForegroundColor Yellow
eb setenv DB_HOST=$RDS_ENDPOINT
eb setenv DB_USER=$DB_USER
eb setenv DB_PASSWORD=$DB_PASSWORD_PLAIN
eb setenv DB_NAME=task_app
eb setenv NODE_ENV=production

# Déployer
Write-Host "Déploiement..." -ForegroundColor Yellow
eb deploy

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Erreur déploiement" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Backend déployé" -ForegroundColor Green
Set-Location ..

Write-Host ""
Write-Host "✅ DÉPLOIEMENT COMPLÉTÉ!" -ForegroundColor Green
Write-Host ""
Write-Host "🔗 URLs importantes:" -ForegroundColor Green
Write-Host "  - Frontend S3: https://$S3_BUCKET.s3.amazonaws.com"
Write-Host "  - CloudFront: Consultez AWS CloudFront Console"
Write-Host "  - Backend EB: Consultez AWS Elastic Beanstalk Console"
Write-Host ""
Write-Host "📊 Prochaines étapes:" -ForegroundColor Cyan
Write-Host "  1. Créer une distribution CloudFront pour S3"
Write-Host "  2. Configurer Route 53 avec votre domaine"
Write-Host "  3. Ajouter SSL certificate"
Write-Host "  4. Mettre à jour CORS dans backend"
