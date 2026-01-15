# ⚡ QUICK START AWS - 30 MINUTES

## 🎯 Objectif Final
```
https://yourdomain.com → CloudFront → S3 (Frontend React)
https://api.yourdomain.com → ALB/EC2 → Node.js Backend → RDS MySQL
```

---

## 📋 CHECKLIST AVANT DE COMMENCER

- [ ] Compte AWS créé
- [ ] AWS CLI installée (`pip install awscli`)
- [ ] AWS credentials configurées (`aws configure`)
- [ ] Git installé
- [ ] Node.js 18+ installé
- [ ] Docker installé (optionnel mais recommandé)

---

## ⏱️ ÉTAPES (30 min)

### ✅ ÉTAPE 1: RDS MySQL (5 min)

```powershell
# AWS Console → RDS → Create Database

Sélectionner:
☐ MySQL
☐ Version: 8.0
☐ Free tier template
☐ DB identifier: task-app-db
☐ Admin password: [mot de passe fort]
☐ Publicly accessible: YES
☐ Initial database name: task_app
☐ Create Database

# Attendre ~5 minutes la création
# Noter l'Endpoint (ex: task-app-db.123456.us-east-1.rds.amazonaws.com)
```

### ✅ ÉTAPE 2: Initialiser la BD (2 min)

```powershell
# Modifier db.js pour utiliser les env vars
# C'est déjà fait dans votre projet ✓

# Connecter et initialiser
$RDS_ENDPOINT = "task-app-db.123456.us-east-1.rds.amazonaws.com"
$DB_USER = "admin"
$DB_PASSWORD = "votre-mot-de-passe"

mysql -h $RDS_ENDPOINT -u $DB_USER -p$DB_PASSWORD < backend/database.sql

# Vérifier
mysql -h $RDS_ENDPOINT -u $DB_USER -p$DB_PASSWORD task_app -e "SELECT * FROM tasks;"
# Devrait montrer une table vide (c'est normal)
```

### ✅ ÉTAPE 3: Backend sur Elastic Beanstalk (10 min)

```powershell
cd backend

# Initialiser EB
eb init -p "node.js-18" task-app-backend --region us-east-1

# Créer l'environnement
eb create task-app-prod

# Configurer les variables d'env
eb setenv DB_HOST=task-app-db.123456.us-east-1.rds.amazonaws.com
eb setenv DB_USER=admin
eb setenv DB_PASSWORD=votre-mot-de-passe
eb setenv DB_NAME=task_app
eb setenv NODE_ENV=production

# Déployer
eb deploy

# Vérifier
eb status
eb open  # Devrait ouvrir l'URL Elastic Beanstalk

# Tester l'API
curl https://task-app-prod.elasticbeanstalk.com/api/health
# Résultat: {"status":"Server is running"}
```

### ✅ ÉTAPE 4: Frontend sur S3 (8 min)

```powershell
cd frontend

# Build
npm install
npm run build

# Créer bucket S3
$BUCKET_NAME = "task-app-frontend-$env:USERNAME"
aws s3 mb s3://$BUCKET_NAME --region us-east-1

# Upload les fichiers
aws s3 sync dist/ s3://$BUCKET_NAME/ --region us-east-1

# Tester
# Allez sur: https://$BUCKET_NAME.s3.amazonaws.com
# La page s'affiche mais l'API ne fonctionne pas (normal, pas de CloudFront encore)
```

### ✅ ÉTAPE 5: CloudFront + Domain (5 min)

```
AWS Console → CloudFront → Create Distribution

Origin:
  - Select: Your S3 bucket
  - Create Origin Access Control (OAC)
  - Allow CloudFront to read S3

Viewer:
  - HTTP → HTTPS redirect
  - Compress objects automatically: ON

Default cache:
  - TTL: 24 hours

Create Distribution

⏳ Attendre 10 min pour activation globale...

# Récupérez le Domain Name CloudFront (ex: d123.cloudfront.net)
```

---

## 🔗 MISE À JOUR CORS (3 min)

Éditer: `backend/src/server.js`

```javascript
const ALLOWED_ORIGINS = [
  'http://localhost:3000',
  'http://localhost:5173',
  'https://d123.cloudfront.net',  // ← Votre CloudFront
  'https://yourdomain.com'         // ← Votre domaine (future)
];
```

Redéployer:
```powershell
cd backend
eb deploy
```

---

## ✅ VÉRIFICATION FINALE

```powershell
# 1. Test backend health
curl https://task-app-prod.elasticbeanstalk.com/api/health
# → {"status":"Server is running"}

# 2. Test créer une tâche
curl -X POST https://task-app-prod.elasticbeanstalk.com/api/tasks `
  -H "Content-Type: application/json" `
  -d '{"title":"Test AWS","description":"Cela fonctionne!"}'
# → {"success":true,"data":{...}}

# 3. Test récupérer les tâches
curl https://task-app-prod.elasticbeanstalk.com/api/tasks
# → {"success":true,"data":[...]}

# 4. Ouvrir le frontend
Start-Process "https://d123.cloudfront.net"
# Ajouter une tâche depuis le navigateur
# Rafraîchir → la tâche persiste ✅
```

---

## 🎁 BONUS: Ajouter un Domaine Personnalisé

```powershell
# 1. Acheter domaine (Route 53 ou autre)

# 2. AWS Console → Route 53 → Create Hosted Zone
#    Zone name: yourdomain.com

# 3. Copier les nameservers fournis par Route 53
#    les mettre chez votre registrar

# 4. Créer enregistrements DNS:

# Frontend (CloudFront)
aws route53 change-resource-record-sets \
  --hosted-zone-id YOUR_ZONE_ID \
  --change-batch '{"Changes":[{"Action":"CREATE","ResourceRecordSet":{"Name":"yourdomain.com","Type":"A","AliasTarget":{"HostedZoneId":"Z2FDTNDATAQYW2","DNSName":"d123.cloudfront.net","EvaluateTargetHealth":false}}}]}'

# Backend (Elastic Beanstalk)
aws route53 change-resource-record-sets \
  --hosted-zone-id YOUR_ZONE_ID \
  --change-batch '{"Changes":[{"Action":"CREATE","ResourceRecordSet":{"Name":"api.yourdomain.com","Type":"CNAME","TTL":300,"ResourceRecords":[{"Value":"task-app-prod.elasticbeanstalk.com"}]}}]}'

# 5. Ajouter SSL Certificate (gratuit)
#    AWS Console → Certificate Manager → Request
#    yourdomain.com, *.yourdomain.com
#    Validation: DNS

# 6. Attacher le certificate à CloudFront
```

---

## 💰 COÛTS

**Avec Free Tier (~12 mois)**
- RDS MySQL t3.micro: $0 ✅
- Elastic Beanstalk t3.micro: $0 ✅
- S3 + CloudFront: ~$1-5/mois
- Route 53: ~$0.50/mois
- **TOTAL: ~$2-5/mois ou $0 si bon usage**

---

## ❌ PROBLÈMES COURANTS

### Frontend s'affiche blanc / erreur CORS
```
Causes:
1. VITE_API_URL mal configuré
2. CloudFront pas encore propagé
3. CORS non configuré côté backend

Solutions:
- Vérifier .env.production
- Attendre 10-15 min pour CloudFront
- Mettre à jour ALLOWED_ORIGINS
- eb deploy
```

### Pas de données dans la BD
```
Cause: database.sql pas exécuté

Solution:
mysql -h endpoint -u admin -p < backend/database.sql
SELECT * FROM tasks;  # Devrait montrer une table vide
```

### Elastic Beanstalk status RED
```
Cause: Variables d'env manquantes ou DB inaccessible

Solutions:
eb logs  # Voir les erreurs
eb setenv DB_HOST=...  # Vérifier les variables
# Vérifier security group RDS permet l'accès
```

---

## 📞 SUPPORT RAPIDE

Si tout ne fonctionne pas:

1. **Vérifier logs**
   ```powershell
   eb logs
   # ou AWS Console → Elastic Beanstalk → Logs
   ```

2. **Tester connexion RDS**
   ```powershell
   mysql -h endpoint -u admin -p
   # Devrait se connecter
   ```

3. **Tester API directement**
   ```powershell
   curl https://task-app-prod.elasticbeanstalk.com/api/tasks
   # Devrait retourner JSON
   ```

4. **Vérifier Security Groups**
   - RDS: Port 3306 ouvert pour EB
   - EB: Port 80/443 ouvert pour CloudFront
   - CloudFront: Distribution active

---

**🎉 Une fois complété, vous avez une app entièrement fonctionnelle sur AWS!**
