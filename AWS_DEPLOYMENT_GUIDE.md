# 🚀 GUIDE DÉPLOIEMENT AWS COMPLET

## Phase 1️⃣ : PRÉPARATION AWS

### 1. Créer un compte AWS
- Allez sur [aws.amazon.com](https://aws.amazon.com)
- Cliquez "Create AWS Account"
- Complétez l'inscription

### 2. Créer une RDS MySQL Database
```
AWS Console → RDS → Databases → Create database

Configuration:
- Engine: MySQL 8.0
- Instance: db.t3.micro (Free tier eligible)
- Identifier: task-app-db
- Master username: admin
- Master password: [créez un mot de passe fort]
- Storage: 20 GB (Free tier)
- Public accessibility: YES (pour accéder depuis local)
- Create database
```

**Important:** 
- Notez l'endpoint RDS (ex: `task-app-db.c9akciq32.us-east-1.rds.amazonaws.com`)
- Notez le port (3306 par défaut)
- Modifiez le Security Group pour autoriser votre IP

### 3. Configuration Security Group RDS
```
AWS Console → RDS → Databases → task-app-db → Security groups

Inbound rules:
- Type: MySQL/Aurora
  Port: 3306
  Source: Your IP (ou 0.0.0.0/0 pour dev)
```

### 4. Initialiser la Base de Données
```powershell
# Depuis votre machine locale
mysql -h task-app-db.c9akciq32.us-east-1.rds.amazonaws.com -u admin -p < backend/database.sql
# Entrez votre mot de passe
```

---

## Phase 2️⃣ : DÉPLOYER LE BACKEND

### Option A : Avec Elastic Beanstalk (RECOMMANDÉ)

```powershell
# 1. Installer AWS CLI et EB CLI
pip install awsebcli

# 2. Configurer AWS credentials
aws configure
# Entrez: Access Key ID
# Entrez: Secret Access Key
# Region: us-east-1

# 3. Initialiser Elastic Beanstalk
cd backend
eb init -p node.js-18 task-app-backend --region us-east-1

# 4. Créer l'environnement
eb create task-app-backend-env

# 5. Définir les variables d'environnement
eb setenv DB_HOST=task-app-db.c9akciq32.us-east-1.rds.amazonaws.com
eb setenv DB_USER=admin
eb setenv DB_PASSWORD=your-password
eb setenv DB_NAME=task_app
eb setenv NODE_ENV=production

# 6. Déployer
eb deploy

# 7. Voir l'URL
eb open
```

### Option B : Avec EC2 + Docker

```powershell
# 1. Créer une instance EC2
AWS Console → EC2 → Instances → Launch instances

Configuration:
- AMI: Ubuntu Server 22.04 LTS
- Instance type: t3.micro (Free tier)
- Key pair: Create new (téléchargez task-app-key.pem)
- Security group: Allow SSH (22) + HTTP (80) + HTTPS (443)
- Storage: 30 GB
- Launch

# 2. Se connecter à l'instance
ssh -i task-app-key.pem ubuntu@your-ec2-public-ip

# 3. Sur l'instance EC2 - Installer Docker
sudo apt update
sudo apt install -y docker.io docker-compose
sudo usermod -aG docker ubuntu
exit
ssh -i task-app-key.pem ubuntu@your-ec2-public-ip

# 4. Cloner votre repo
git clone https://github.com/your-username/projetcloud.git
cd projetcloud

# 5. Créer .env
cat > .env << EOF
DB_HOST=task-app-db.c9akciq32.us-east-1.rds.amazonaws.com
DB_USER=admin
DB_PASSWORD=your-password
DB_NAME=task_app
NODE_ENV=production
EOF

# 6. Lancer Docker
docker-compose up -d

# 7. Voir les logs
docker-compose logs -f
```

---

## Phase 3️⃣ : DÉPLOYER LE FRONTEND

### Option A : S3 + CloudFront (MEILLEUR)

```powershell
# 1. Créer un bucket S3
AWS Console → S3 → Create bucket
- Bucket name: task-app-frontend-yourname
- Region: us-east-1
- Block public access: Uncheck all (pour CloudFront)
- Create

# 2. Build le frontend
cd frontend
npm run build
# Génère un dossier 'dist'

# 3. Uploader sur S3
aws s3 sync dist/ s3://task-app-frontend-yourname/

# 4. Créer CloudFront Distribution
AWS Console → CloudFront → Create distribution
- Origin: votre bucket S3
- Origin access: Create OAC (Origin Access Control)
- Default cache: 24h
- Viewer protocol: Redirect HTTP to HTTPS
- Create distribution

# 5. Notez le CloudFront Domain Name (ex: d1234.cloudfront.net)

# 6. Mettre à jour le S3 bucket policy (CloudFront l'ajoute automatiquement)
```

### Option B : Hébergement EC2 avec Nginx

```powershell
# Sur l'instance EC2 (même que le backend)
sudo apt install -y nginx

# Build frontend
npm run build

# Copier les fichiers
sudo cp -r dist/* /var/www/html/

# Configuration Nginx (créer /etc/nginx/sites-available/default)
sudo nano /etc/nginx/sites-available/default

# Coller ceci:
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    root /var/www/html;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}

# Restart Nginx
sudo systemctl restart nginx
```

---

## Phase 4️⃣ : CONFIGURATION API & CORS

### Mettre à jour server.js pour CORS AWS

```javascript
// backend/src/server.js
import cors from 'cors';

const ALLOWED_ORIGINS = [
  'http://localhost:3000',
  'http://localhost:5173',
  'https://d1234.cloudfront.net',
  'https://your-domain.com'
];

app.use(cors({
  origin: ALLOWED_ORIGINS,
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type']
}));
```

---

## Phase 5️⃣ : DOMAINE & SSL

### Avec Route 53 + Certificate Manager

```
1. Acheter un domaine (ou utiliser un existant)
   AWS Console → Route 53 → Hosted zones

2. SSL Certificate (GRATUIT)
   AWS Console → Certificate Manager → Request
   - Domain names: yourdomain.com, *.yourdomain.com
   - Validation: DNS
   - Create

3. Ajouter les enregistrements DNS que AWS vous propose

4. Créer enregistrements A
   - api.yourdomain.com → Elastic Load Balancer ou EC2 IP
   - www.yourdomain.com → CloudFront Distribution
```

---

## Phase 6️⃣ : VÉRIFICATIONS FINALES

```powershell
# Test backend health
curl https://api.yourdomain.com/api/health

# Test frontend (depuis CloudFront)
https://yourdomain.com

# Test création tâche
curl -X POST https://api.yourdomain.com/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"Test","description":"AWS test"}'
```

---

## 📊 COÛTS ESTIMÉS (Free Tier)

- **RDS MySQL**: ~$0 (750h/mois gratuit, t3.micro)
- **EC2/Elastic Beanstalk**: ~$0 (750h/mois gratuit, t3.micro)
- **S3 + CloudFront**: ~$1-5/mois
- **Route 53**: ~$0.50/mois
- **SSL Certificate**: Gratuit ✅

**Total**: ~$2-5/mois (voire $0 si bon usage du free tier)

---

## 🔧 TROUBLESHOOTING

### Backend ne se connecte pas à RDS
```
✅ Vérifiez Security Group RDS autorise votre IP
✅ Vérifiez credentials dans .env
✅ Testez: telnet endpoint 3306
```

### Frontend blanc/erreur CORS
```
✅ Vérifiez VITE_API_URL dans .env.production
✅ Vérifiez CORS dans backend/src/server.js
✅ Vérifiez domaine CloudFront en allowlist
```

### Base de données vide
```
✅ Réexécutez: mysql -h endpoint -u admin -p < database.sql
✅ Vérifiez les données: SELECT * FROM tasks;
```

---

## ✅ CHECKLIST FINALE

- [ ] RDS MySQL créée et initialisée
- [ ] Backend déployé sur Elastic Beanstalk/EC2
- [ ] Frontend buildé et sur S3/CloudFront
- [ ] Variables d'env configurées
- [ ] CORS autorise les domaines
- [ ] SSL Certificate valide
- [ ] Domain name pointé sur AWS
- [ ] Health check répond (200 OK)
- [ ] Tests CRUD fonctionnent
- [ ] Mobile responsive OK

---

## 📞 BESOIN D'AIDE?

Pour chaque service AWS mentionné, consultez:
- AWS Documentation officielle
- Assurez-vous d'être sur FREE TIER
- AWS Free Tier eligible services uniquement
