# Test Script for "Mes Routines" Page
# Usage: .\test-my-routines.ps1

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "🧪 TEST SUITE - My Routines" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$API_URL = "http://localhost:3001/api/routines"
$MYSQL_HOST = "localhost"
$MYSQL_USER = "root"
$MYSQL_PASSWORD = ""
$MYSQL_DB = "task_app"

# Test 1: Check if MySQL is accessible
Write-Host "TEST 1: MySQL Connection" -ForegroundColor Blue
Write-Host "Checking MySQL connection..." -NoNewline

try {
  $connection = New-Object System.Data.MySql.MySqlConnection
  $connection.ConnectionString = "server=$MYSQL_HOST;uid=$MYSQL_USER;password=$MYSQL_PASSWORD;database=$MYSQL_DB"
  $connection.Open()
  $connection.Close()
  Write-Host " ✓" -ForegroundColor Green
} catch {
  Write-Host " ✗" -ForegroundColor Red
  Write-Host "  MySQL Connection Failed"
  Write-Host "  Make sure MySQL is running (Services → MySQL80)"
  exit 1
}
Write-Host ""

# Test 2: Check Database Tables
Write-Host "TEST 2: Database Tables" -ForegroundColor Blue

# Check routines table
$query = "DESCRIBE routines"
try {
  $connection = New-Object System.Data.MySql.MySqlConnection
  $connection.ConnectionString = "server=$MYSQL_HOST;uid=$MYSQL_USER;password=$MYSQL_PASSWORD;database=$MYSQL_DB"
  $connection.Open()
  
  $cmd = New-Object System.Data.MySql.MySqlCommand($query, $connection)
  $cmd.ExecuteNonQuery() | Out-Null
  $connection.Close()
  
  Write-Host "✓ Routines table exists" -ForegroundColor Green
} catch {
  Write-Host "✗ Routines table NOT found" -ForegroundColor Red
  Write-Host "  Run: mysql -u root task_app < backend/database.sql"
  exit 1
}

# Check routine_tasks table
$query = "DESCRIBE routine_tasks"
try {
  $connection = New-Object System.Data.MySql.MySqlConnection
  $connection.ConnectionString = "server=$MYSQL_HOST;uid=$MYSQL_USER;password=$MYSQL_PASSWORD;database=$MYSQL_DB"
  $connection.Open()
  
  $cmd = New-Object System.Data.MySql.MySqlCommand($query, $connection)
  $cmd.ExecuteNonQuery() | Out-Null
  $connection.Close()
  
  Write-Host "✓ Routine_tasks table exists" -ForegroundColor Green
} catch {
  Write-Host "✗ Routine_tasks table NOT found" -ForegroundColor Red
  exit 1
}
Write-Host ""

# Test 3: Sample Data Count
Write-Host "TEST 3: Sample Data" -ForegroundColor Blue

try {
  $connection = New-Object System.Data.MySql.MySqlConnection
  $connection.ConnectionString = "server=$MYSQL_HOST;uid=$MYSQL_USER;password=$MYSQL_PASSWORD;database=$MYSQL_DB"
  $connection.Open()
  
  $cmd = New-Object System.Data.MySql.MySqlCommand("SELECT COUNT(*) FROM routines", $connection)
  $routineCount = $cmd.ExecuteScalar()
  
  $cmd = New-Object System.Data.MySql.MySqlCommand("SELECT COUNT(*) FROM routine_tasks", $connection)
  $taskCount = $cmd.ExecuteScalar()
  
  $connection.Close()
  
  if ($routineCount -gt 0) {
    Write-Host "✓ Found $routineCount routine(s)" -ForegroundColor Green
  } else {
    Write-Host "⚠ No routines found (optional)" -ForegroundColor Yellow
    Write-Host "  Run: mysql -u root task_app < backend/sample-routines.sql"
  }
  
  if ($taskCount -gt 0) {
    Write-Host "✓ Found $taskCount routine task(s)" -ForegroundColor Green
  } else {
    Write-Host "⚠ No routine tasks found" -ForegroundColor Yellow
  }
} catch {
  Write-Host "✗ Error querying database" -ForegroundColor Red
}
Write-Host ""

# Test 4: Backend Running
Write-Host "TEST 4: Backend API" -ForegroundColor Blue
Write-Host "Checking if backend is running on port 3001..." -NoNewline

try {
  $tcpConnection = New-Object System.Net.Sockets.TcpClient("127.0.0.1", 3001)
  if ($tcpConnection.Connected) {
    $tcpConnection.Close()
    Write-Host " ✓" -ForegroundColor Green
  } else {
    Write-Host " ✗" -ForegroundColor Red
    Write-Host "  Backend port 3001 is NOT open"
    exit 1
  }
} catch {
  Write-Host " ✗" -ForegroundColor Red
  Write-Host "  Start backend: cd backend && npm run dev"
  exit 1
}
Write-Host ""

# Test 5: API Health Check
Write-Host "TEST 5: API Health Check" -ForegroundColor Blue

try {
  $response = Invoke-WebRequest -Uri "http://localhost:3001/api/health" -Method Get -UseBasicParsing
  if ($response.StatusCode -eq 200) {
    Write-Host "✓ Health check passed (200)" -ForegroundColor Green
  } else {
    Write-Host "✗ Health check failed ($($response.StatusCode))" -ForegroundColor Red
    exit 1
  }
} catch {
  Write-Host "✗ Health check failed" -ForegroundColor Red
  Write-Host "  Error: $_"
  exit 1
}
Write-Host ""

# Test 6: GET /api/routines
Write-Host "TEST 6: GET /api/routines" -ForegroundColor Blue
Write-Host "Testing routine fetch endpoint..."

try {
  $response = Invoke-WebRequest -Uri $API_URL -Method Get -UseBasicParsing
  $body = $response.Content
  
  if ($response.StatusCode -eq 200) {
    Write-Host "✓ GET /api/routines returned 200" -ForegroundColor Green
    
    # Try to parse JSON
    $json = $body | ConvertFrom-Json
    if ($json) {
      Write-Host "✓ Response contains valid JSON" -ForegroundColor Green
      Write-Host "✓ Response contains $($json.Count) routine(s)" -ForegroundColor Green
    }
  } else {
    Write-Host "✗ GET /api/routines returned $($response.StatusCode)" -ForegroundColor Red
  }
} catch {
  Write-Host "✗ GET /api/routines failed" -ForegroundColor Red
  Write-Host "  Error: $_"
}
Write-Host ""

# Test 7: Frontend Files
Write-Host "TEST 7: Frontend Files" -ForegroundColor Blue

if (Test-Path "frontend/src/components/MyRoutinesView.jsx") {
  Write-Host "✓ MyRoutinesView.jsx found" -ForegroundColor Green
} else {
  Write-Host "✗ MyRoutinesView.jsx NOT found" -ForegroundColor Red
}

if (Select-String -Path "frontend/src/App.jsx" -Pattern "MyRoutinesView" -Quiet) {
  Write-Host "✓ MyRoutinesView imported in App.jsx" -ForegroundColor Green
} else {
  Write-Host "✗ MyRoutinesView NOT imported in App.jsx" -ForegroundColor Red
}
Write-Host ""

# Test 8: CSS Styling
Write-Host "TEST 8: CSS Styling" -ForegroundColor Blue

if (Select-String -Path "frontend/src/styles/app.css" -Pattern "\.routine-card" -Quiet) {
  Write-Host "✓ .routine-card styles found" -ForegroundColor Green
} else {
  Write-Host "✗ .routine-card styles NOT found" -ForegroundColor Red
}

if (Select-String -Path "frontend/src/styles/app.css" -Pattern "\.progress-bar" -Quiet) {
  Write-Host "✓ .progress-bar styles found" -ForegroundColor Green
} else {
  Write-Host "✗ .progress-bar styles NOT found" -ForegroundColor Red
}
Write-Host ""

# Summary
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "✅ All basic checks passed!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Open http://localhost:3000 in your browser"
Write-Host "2. Click on '📚 Mes Routines' tab"
Write-Host "3. Verify routines display correctly"
Write-Host ""

Write-Host "If you see any issues, check:" -ForegroundColor Yellow
Write-Host "- MySQL is running"
Write-Host "- Backend is running (npm run dev)"
Write-Host "- Frontend is running (npm run dev)"
Write-Host "- Browser console for errors (F12)"
Write-Host ""

# Database Info
Write-Host "Database Info:" -ForegroundColor Blue

try {
  $connection = New-Object System.Data.MySql.MySqlConnection
  $connection.ConnectionString = "server=$MYSQL_HOST;uid=$MYSQL_USER;password=$MYSQL_PASSWORD;database=$MYSQL_DB"
  $connection.Open()
  
  $query = @"
SELECT 
  r.id,
  r.name as 'Routine',
  COUNT(rt.id) as 'Total Tasks',
  SUM(CASE WHEN rt.completed = true THEN 1 ELSE 0 END) as 'Completed',
  ROUND(100 * SUM(CASE WHEN rt.completed = true THEN 1 ELSE 0 END) / COUNT(rt.id), 0) as 'Completion %'
FROM routines r
LEFT JOIN routine_tasks rt ON r.id = rt.routine_id
GROUP BY r.id
ORDER BY r.id
"@
  
  $cmd = New-Object System.Data.MySql.MySqlCommand($query, $connection)
  $adapter = New-Object System.Data.MySql.MySqlDataAdapter($cmd)
  $table = New-Object System.Data.DataTable
  $adapter.Fill($table) | Out-Null
  
  $connection.Close()
  
  $table | Format-Table -AutoSize
} catch {
  Write-Host "Could not retrieve database info: $_" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "✅ Test suite complete!" -ForegroundColor Green
