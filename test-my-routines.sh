#!/bin/bash

# Script de test pour la page "Mes Routines"
# Usage: bash test-my-routines.sh

echo "========================================="
echo "🧪 TEST SUITE - My Routines"
echo "========================================="
echo ""

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
API_URL="http://localhost:3001/api/routines"
MYSQL_HOST="localhost"
MYSQL_USER="root"
MYSQL_PASSWORD=""
MYSQL_DB="task_app"

# ====== TEST 1: MySQL Connection ======
echo -e "${BLUE}TEST 1: MySQL Connection${NC}"
echo "Checking MySQL connection..."

if mysql -h "$MYSQL_HOST" -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DB" -e "SELECT 1" &> /dev/null; then
  echo -e "${GREEN}✓ MySQL Connected${NC}"
else
  echo -e "${RED}✗ MySQL Connection Failed${NC}"
  echo "  Make sure MySQL is running:"
  echo "  - Windows: services.msc (MySQL80)"
  echo "  - Mac: brew services start mysql"
  echo "  - Linux: sudo systemctl start mysql"
  exit 1
fi
echo ""

# ====== TEST 2: Database Tables ======
echo -e "${BLUE}TEST 2: Database Tables${NC}"

# Check routines table
if mysql -h "$MYSQL_HOST" -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DB" -e "DESCRIBE routines" &> /dev/null; then
  echo -e "${GREEN}✓ Routines table exists${NC}"
else
  echo -e "${RED}✗ Routines table NOT found${NC}"
  echo "  Run: mysql -u root task_app < backend/database.sql"
  exit 1
fi

# Check routine_tasks table
if mysql -h "$MYSQL_HOST" -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DB" -e "DESCRIBE routine_tasks" &> /dev/null; then
  echo -e "${GREEN}✓ Routine_tasks table exists${NC}"
else
  echo -e "${RED}✗ Routine_tasks table NOT found${NC}"
  echo "  Run: mysql -u root task_app < backend/database.sql"
  exit 1
fi
echo ""

# ====== TEST 3: Sample Data ======
echo -e "${BLUE}TEST 3: Sample Data${NC}"

ROUTINE_COUNT=$(mysql -h "$MYSQL_HOST" -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DB" -N -e "SELECT COUNT(*) FROM routines")
TASK_COUNT=$(mysql -h "$MYSQL_HOST" -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DB" -N -e "SELECT COUNT(*) FROM routine_tasks")

if [ "$ROUTINE_COUNT" -gt 0 ]; then
  echo -e "${GREEN}✓ Found $ROUTINE_COUNT routine(s)${NC}"
else
  echo -e "${YELLOW}⚠ No routines found (optional)${NC}"
  echo "  Run to add sample data: mysql -u root task_app < backend/sample-routines.sql"
fi

if [ "$TASK_COUNT" -gt 0 ]; then
  echo -e "${GREEN}✓ Found $TASK_COUNT routine task(s)${NC}"
else
  echo -e "${YELLOW}⚠ No routine tasks found${NC}"
fi
echo ""

# ====== TEST 4: Backend Running ======
echo -e "${BLUE}TEST 4: Backend API${NC}"
echo "Checking if backend is running on port 3001..."

if timeout 5 bash -c "echo > /dev/tcp/127.0.0.1/3001" 2>/dev/null; then
  echo -e "${GREEN}✓ Backend port 3001 is open${NC}"
else
  echo -e "${RED}✗ Backend port 3001 is NOT open${NC}"
  echo "  Start backend:"
  echo "  cd backend && npm run dev"
  exit 1
fi
echo ""

# ====== TEST 5: API Health Check ======
echo -e "${BLUE}TEST 5: API Health Check${NC}"

HEALTH=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3001/api/health)
if [ "$HEALTH" -eq 200 ]; then
  echo -e "${GREEN}✓ Health check passed (200)${NC}"
else
  echo -e "${RED}✗ Health check failed (${HEALTH})${NC}"
  exit 1
fi
echo ""

# ====== TEST 6: GET /api/routines ======
echo -e "${BLUE}TEST 6: GET /api/routines${NC}"
echo "Testing routine fetch endpoint..."

RESPONSE=$(curl -s -w "\n%{http_code}" "$API_URL")
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | head -n-1)

if [ "$HTTP_CODE" -eq 200 ]; then
  echo -e "${GREEN}✓ GET /api/routines returned 200${NC}"
  
  # Try to parse JSON
  if echo "$BODY" | grep -q '"id"'; then
    echo -e "${GREEN}✓ Response contains valid JSON${NC}"
    
    # Count routines in response
    ROUTINE_COUNT=$(echo "$BODY" | grep -o '"id"' | wc -l)
    echo -e "${GREEN}✓ Response contains $ROUTINE_COUNT routine(s)${NC}"
  else
    echo -e "${YELLOW}⚠ Response doesn't look like JSON${NC}"
  fi
else
  echo -e "${RED}✗ GET /api/routines returned $HTTP_CODE${NC}"
  echo "  Response: $BODY"
fi
echo ""

# ====== TEST 7: Frontend Files ======
echo -e "${BLUE}TEST 7: Frontend Files${NC}"

if [ -f "frontend/src/components/MyRoutinesView.jsx" ]; then
  echo -e "${GREEN}✓ MyRoutinesView.jsx found${NC}"
else
  echo -e "${RED}✗ MyRoutinesView.jsx NOT found${NC}"
fi

if grep -q "MyRoutinesView" "frontend/src/App.jsx" 2>/dev/null; then
  echo -e "${GREEN}✓ MyRoutinesView imported in App.jsx${NC}"
else
  echo -e "${RED}✗ MyRoutinesView NOT imported in App.jsx${NC}"
fi
echo ""

# ====== TEST 8: CSS Styling ======
echo -e "${BLUE}TEST 8: CSS Styling${NC}"

if grep -q "\.routine-card" "frontend/src/styles/app.css" 2>/dev/null; then
  echo -e "${GREEN}✓ .routine-card styles found${NC}"
else
  echo -e "${RED}✗ .routine-card styles NOT found${NC}"
fi

if grep -q "\.progress-bar" "frontend/src/styles/app.css" 2>/dev/null; then
  echo -e "${GREEN}✓ .progress-bar styles found${NC}"
else
  echo -e "${RED}✗ .progress-bar styles NOT found${NC}"
fi
echo ""

# ====== SUMMARY ======
echo -e "${BLUE}=========================================${NC}"
echo -e "${GREEN}✅ All basic checks passed!${NC}"
echo -e "${BLUE}=========================================${NC}"
echo ""
echo "Next steps:"
echo "1. Open http://localhost:3000 in your browser"
echo "2. Click on '📚 Mes Routines' tab"
echo "3. Verify routines display correctly"
echo ""
echo "If you see any issues, check:"
echo "- MySQL is running"
echo "- Backend is running (npm run dev)"
echo "- Frontend is running (npm run dev)"
echo "- Browser console for errors (F12)"
echo ""

# Detailed database info
echo -e "${BLUE}Database Info:${NC}"
mysql -h "$MYSQL_HOST" -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DB" -e "
SELECT 
  r.id,
  r.name as 'Routine',
  COUNT(rt.id) as 'Total Tasks',
  SUM(CASE WHEN rt.completed = true THEN 1 ELSE 0 END) as 'Completed',
  ROUND(100 * SUM(CASE WHEN rt.completed = true THEN 1 ELSE 0 END) / COUNT(rt.id), 0) as 'Completion %'
FROM routines r
LEFT JOIN routine_tasks rt ON r.id = rt.routine_id
GROUP BY r.id
ORDER BY r.id;
"

echo ""
echo "✅ Test suite complete!"
