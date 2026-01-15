#!/bin/bash

# Daily Task App - Quick Start Script for Linux/macOS

set -e

echo "=========================================="
echo "Daily Task App - Setup Script"
echo "=========================================="

# Check Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js not found. Please install Node.js 16+"
    exit 1
fi

echo "✓ Node.js version: $(node -v)"
echo "✓ npm version: $(npm -v)"

# Backend Setup
echo ""
echo "Setting up Backend..."
cd backend
npm install
echo "✓ Backend dependencies installed"

# Check .env file
if [ ! -f .env ]; then
    echo "⚠️  Creating .env from .env.example"
    cp .env.example .env
    echo "   Please update backend/.env with your MySQL credentials"
fi

cd ..

# Frontend Setup
echo ""
echo "Setting up Frontend..."
cd frontend
npm install
echo "✓ Frontend dependencies installed"

# Check .env file
if [ ! -f .env ]; then
    echo "⚠️  Creating .env from .env.example"
    cp .env.example .env
fi

cd ..

echo ""
echo "=========================================="
echo "✓ Setup Complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo ""
echo "1. Database Setup (MySQL):"
echo "   mysql -u root -p < backend/database.sql"
echo ""
echo "2. Start Backend (Terminal 1):"
echo "   cd backend && npm run dev"
echo ""
echo "3. Start Frontend (Terminal 2):"
echo "   cd frontend && npm run dev"
echo ""
echo "4. Open in Browser:"
echo "   http://localhost:3000"
echo ""
echo "For detailed setup instructions, see SETUP_GUIDE.md"
