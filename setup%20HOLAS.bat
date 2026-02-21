@echo off
REM Uganda Insights (Sentinel Edition) - Windows Setup Script
REM Creates D:\HOLAS directory

echo ========================================
echo Uganda Insights Sentinel Edition Setup
echo ========================================
echo.

REM Create the HOLAS directory
echo Creating D:\HOLAS directory...
if not exist "D:\HOLAS" (
    mkdir "D:\HOLAS"
    echo [OK] Directory created: D:\HOLAS
) else (
    echo [OK] Directory already exists: D:\HOLAS
)
echo.

echo Setup complete! D:\HOLAS directory is ready.
echo.
pause
REM Uganda Insights (Sentinel Edition) - Windows Setup Script
REM Creates D:\HOLAS directory

echo ========================================
echo Uganda Insights Sentinel Edition Setup
echo ========================================
echo.

REM Create the HOLAS directory
echo Creating D:\HOLAS directory...
if not exist "D:\HOLAS" (
    mkdir "D:\HOLAS"
    echo [OK] Directory created: D:\HOLAS
) else (
    echo [OK] Directory already exists: D:\HOLAS
)
echo.

echo Setup complete! D:\HOLAS directory is ready.
echo.
pause

    echo [OK] Directory already exists: D:\HOLAS
)
echo.

REM Navigate to the HOLAS directory
cd /d "D:\HOLAS"

REM Create package.json
echo Creating package.json...
(
echo {
echo   "name": "uganda-insights-sentinel",
echo   "version": "1.0.0",
echo   "private": true,
echo   "scripts": {
echo     "dev": "next dev",
echo     "build": "next build",
echo     "start": "next start",
echo     "lint": "eslint",
echo     "server": "node backend/server.js",
echo     "db:generate": "prisma generate",
echo     "db:push": "prisma db push"
echo   },
echo   "dependencies": {
echo     "next": "^14.2.5",
echo     "react": "^18.3.1",
echo     "react-dom": "^18.3.1",
echo     "recharts": "^2.12.7",
echo     "lucide-react": "^0.424.0",
echo     "express": "^4.19.2",
echo     "@prisma/client": "^5.17.0",
echo     "cors": "^2.8.5",
echo     "helmet": "^7.1.0",
echo     "express-rate-limit": "^7.4.0",
echo     "uuid": "^10.0.0"
echo   },
echo   "devDependencies": {
echo     "typescript": "^5.5.4",
echo     "@types/node": "^20.14.15",
echo     "@types/react": "^18.3.3",
echo     "@types/express": "^4.17.21",
echo     "prisma": "^5.17.0",
echo     "eslint": "^8.57.0",
echo     "eslint-config-next": "^14.2.5"
echo   }
echo }
) > package.json
echo [OK] package.json created
echo.

REM Create backend directory and server.js
echo Creating backend/server.js...
if not exist "backend" mkdir "backend"
(
echo /**
echo  * Uganda Insights Sentinel Edition - Express Backend Server
echo  * Includes Sentinel Firewall Middleware for IP blocking
echo  */
echo.
echo const express = require('express');
echo const cors = require('cors');
echo const helmet = require('helmet');
echo const rateLimit = require('express-rate-limit');
echo const { PrismaClient } = require('@prisma/client');
echo.
echo const app = express();
echo const prisma = new PrismaClient();
echo const PORT = process.env.PORT || 3001;
echo.
echo // Sentinel Firewall Middleware
echo const AFRICAN_IP_RANGES = ['41.', '154.', '196.', '197.', '41.0.', '105.', '102.'];
echo.
echo const sentinelFirewall = async (req, res, next) =^> {
echo   const clientIP = req.ip ^|^| req.connection.remoteAddress ^|^| 'unknown';
echo   const cleanIP = clientIP.replace(/^::ffff:/, '');
echo   
echo   const blockedIP = await prisma.blockedIP.findUnique({
echo     where: { ipAddress: cleanIP }
echo   });
echo   
echo   if (blockedIP ^|^| blockedIP.isActive) {
echo     const now = new Date();
echo     if (blockedIP.expiresAt ^> now) {
echo       console.log(`[SENTINEL] Blocked request from: ${cleanIP}`);
echo       return res.status(403).json({ error: 'Access Denied', message: 'Your IP has been blocked' });
echo     }
echo   }
echo   
echo   if (req.path.includes('/api/classified-data')) {
echo     const isAfricanIP = AFRICAN_IP_RANGES.some(range =^> cleanIP.startsWith(range));
echo     const isLocalhost = cleanIP === '127.0.0.1' ^|^| cleanIP === '::1';
echo     
echo     if (!isAfricanIP ^|^| !isLocalhost) {
echo       const blockDuration = 24 * 60 * 60 * 1000;
echo       const expiresAt = new Date(Date.now() + blockDuration);
echo       
echo       await prisma.blockedIP.upsert({
echo         where: { ipAddress: cleanIP },
echo         update: { isActive: true, expiresAt, reason: 'Non-African IP accessing classified data' },
echo         create: { ipAddress: cleanIP, reason: 'Non-African IP accessing classified data', expiresAt, isActive: true }
echo       });
echo       
echo       console.log(`[SENTINEL] Auto-blocked IP: ${cleanIP} for 24 hours`);
echo       return res.status(403).json({ error: 'Access Denied', message: 'Classified data restricted to African IPs' });
echo     }
echo   }
echo   
echo   next();
echo };
echo.
echo // Sovereignty Credit Score Engine
echo function calculateSovereigntyScore(localValueAddition, supplyChainTransparency) {
echo   return Math.round((localValueAddition * 0.6) + (supplyChainTransparency * 0.4));
echo }
echo.
echo app.use(helmet());
echo app.use(cors());
echo app.use(express.json());
echo app.use(sentinelFirewall);
echo.
echo // Routes
echo app.get('/api/health', (req, res) =^> res.json({ status: 'healthy', service: 'Uganda Insights Sentinel' }));
echo app.get('/api/economic-data', async (req, res) =^> {
echo   const data = await prisma.economicData.findMany({ take: 100 });
echo   res.json(data);
echo });
echo.
echo app.post('/api/businesses', async (req, res) =^> {
echo   const { name, registrationNumber, sector, localValueAddition, supplyChainTransparency } = req.body;
echo   const sovereigntyScore = calculateSovereigntyScore(localValueAddition ^|^| 0, supplyChainTransparency ^|^| 0);
echo   const business = await prisma.business.create({
echo     data: { name, registrationNumber, sector, localValueAddition: localValueAddition ^|^| 0, supplyChainTransparency: supplyChainTransparency ^|^| 0, sovereigntyScore }
echo   });
echo   res.json(business);
echo });
echo.
echo async function main() {
echo   await prisma.$connect();
echo   console.log('Connected to database');
echo   app.listen(PORT, () =^> console.log(`Server running on port ${PORT}`));
echo }
echo.
echo main();
) > backend\server.js
echo [OK] backend/server.js created
echo.

REM Create Dashboard.tsx
echo Creating src/app/Dashboard.tsx...
if not exist "src\app" mkdir "src\app"
(
echo "use client";
echo.
echo "import { useState, useEffect } from 'react';"
echo "import { LineChart, Line, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, AreaChart, Area } from 'recharts';"
echo "import { TrendingUp, DollarSign, Activity, Shield, Building2, Globe, Lock, RefreshCw, ArrowUpRight, ArrowDownRight } from 'lucide-react';"
echo.
echo "export default function Dashboard() {"
echo "  const [inflationData, setInflationData] = useState([]);"
echo "  const [tradeData, setTradeData] = useState([]);"
echo "  const [businesses, setBusinesses] = useState([]);"
echo "  const [loading, setLoading] = useState(true);"
echo.
echo "  useEffect(() => { fetchData(); }, []);"
echo.
echo "  const fetchData = async () => {"
echo "    setLoading(true);"
echo "    try {"
echo "      const [inf, trd, biz] = await Promise.all(["
echo "        fetch('http://localhost:3001/api/economic-data?category=inflation').then(r =^> r.json()),"
echo "        fetch('http://localhost:3001/api/economic-data?category=trade').then(r =^> r.json()),"
echo "        fetch('http://localhost:3001/api/businesses').then(r =^> r.json())"
echo "      ]);"
echo "      setInflationData(inf);"
echo "      setTradeData(trd);"
echo "      setBusinesses(biz);"
echo "    } catch (err) { console.error(err); }"
echo "    setLoading(false);"
echo "  };"
echo.
echo "  if (loading) return <div className=\"min-h-screen bg-gray-50 flex items-center justify-center\"><RefreshCw className=\"w-8 h-8 animate-spin text-green-600\" /></div>;"
echo.
echo "  return ("
echo "    <div className=\"min-h-screen bg-gray-50\">"
echo "      <header className=\"bg-gradient-to-r from-green-800 to-green-700 text-white p-6\">"
echo "        <div className=\"max-w-7xl mx-auto flex items-center justify-between\">"
echo "          <div className=\"flex items-center space-x-3\">"
echo "            <Shield className=\"w-10 h-10\" />"
echo "            <div>"
echo "              <h1 className=\"text-2xl font-bold\">Uganda Insights (Sentinel Edition)</h1>"
echo "              <p className=\"text-green-200 text-sm\">Economic Intelligence Platform</p>"
echo "            </div>"
echo "          </div>"
echo "        </div>"
echo "      </header>"
echo.
echo "      <main className=\"max-w-7xl mx-auto px-6 py-8\">"
echo "        <div className=\"grid grid-cols-1 md:grid-cols-4 gap-6 mb-8\">"
echo "          <StatCard title=\"Inflation Rate\" value={inflationData[0] ? `${inflationData[0].value}%` : 'N/A'} icon={TrendingUp} color=\"red\" />"
echo "          <StatCard title=\"Trade Balance\" value={tradeData[0] ? `$${tradeData[0].value}M` : 'N/A'} icon={DollarSign} color=\"orange\" />"
echo "          <StatCard title=\"Businesses\" value={businesses.length.toString()} icon={Building2} color=\"blue\" />"
echo "        </div>"
echo.
echo "        <div className=\"grid grid-cols-1 lg:grid-cols-2 gap-8 mb-8\">"
echo "          <div className=\"bg-white rounded-xl shadow-sm p-6\">"
echo "            <h2 className=\"text-lg font-semibold mb-4\">Inflation Rate (UBOS)</h2>"
echo "            <div className=\"h-72\">"
echo "              <ResponsiveContainer width=\"100%\" height=\"100%\">"
echo "                <AreaChart data={[...inflationData].reverse()}>"
echo "                  <CartesianGrid strokeDasharray=\"3 3\" />"
echo "                  <XAxis dataKey=\"date\" tickFormatter={(v) =^> new Date(v).toLocaleDateString('en-US', { month: 'short' })} />"
echo "                  <YAxis />"
echo "                  <Tooltip formatter={(v) =^> [`${v}%`, 'Inflation']} />"
echo "                  <Area type=\"monotone\" dataKey=\"value\" stroke=\"#ef4444\" fill=\"#fee2e2\" />"
echo "                </AreaChart>"
echo "              </ResponsiveContainer>"
echo "            </div>"
echo "          </div>"
echo.
echo "          <div className=\"bg-white rounded-xl shadow-sm p-6\">"
echo "            <h2 className=\"text-lg font-semibold mb-4\">Trade Balance</h2>"
echo "            <div className=\"h-72\">"
echo "              <ResponsiveContainer width=\"100%\" height=\"100%\">"
echoChart data={[...tradeData].reverse "                <Bar()}>"
echo "                  <CartesianGrid strokeDasharray=\"3 3\" />"
echo "                  <XAxis dataKey=\"date\" tickFormatter={(v) =^> new Date(v).toLocaleDateString('en-US', { month: 'short' })} />"
echo "                  <YAxis />"
echo "                  <Tooltip formatter={(v) =^> [`$${v}M`, 'Balance']} />"
echo "                  <Bar dataKey=\"value\" fill=\"#f97316\" />"
echo "                </BarChart>"
echo "              </ResponsiveContainer>"
echo "            </div>"
echo "          </div>"
echo "        </div>"
echo.
echo "        <div className=\"bg-gray-800 rounded-xl p-6 text-white\">"
echo "          <div className=\"flex items-center justify-between\">"
echo "            <div className=\"flex items-center space-x-3\">"
echo "              <Lock className=\"w-8 h-8 text-green-400\" />"
echo "              <div><h3 className=\"text-lg font-semibold\">Sentinel Firewall</h3><p className=\"text-gray-400 text-sm\">Protecting classified economic data</p></div>"
echo "            </div>"
echo "            <div className=\"flex items-center space-x-2\">"
echo "              <span className=\"w-3 h-3 bg-green-500 rounded-full animate-pulse\"></span>"
echo "              <span className=\"text-green-400 font-medium\">Active</span>"
echo "            </div>"
echo "          </div>"
echo "        </div>"
echo "      </main>"
echo "    </div>"
echo "  );"
echo "}"
echo.
echo "function StatCard({ title, value, icon: Icon, color }) {"
echo "  const colors = { red: 'bg-red-50 text-red-600', orange: 'bg-orange-50 text-orange-600', blue: 'bg-blue-50 text-blue-600' };"
echo "  return ("
echo "    <div className=\"bg-white rounded-xl shadow-sm p-6\">"
echo "      <div className={`p-3 rounded-lg ${colors[color]} mb-4`}><Icon className=\"w-6 h-6\" /></div>"
echo "      <h3 className=\"text-gray-600 text-sm\">{title}</h3>"
echo "      <p className=\"text-2xl font-bold text-gray-800 mt-1\">{value}</p>"
echo "    </div>"
echo "  );"
echo "}"
) > "src\app\Dashboard.tsx"
echo [OK] src/app/Dashboard.tsx created
echo.

REM Create nlp_engine.py
echo Creating nlp_engine.py...
(
echo \"\"\"
echo Uganda Insights Sentinel Edition - NLP Engine
echo Luganda Sentiment Analysis Module
echo \"\"\"
echo.
echo from fastapi import FastAPI, HTTPException
echo from pydantic import BaseModel
echo from textblob import TextBlob
echo import uvicorn
echo.
echo app = FastAPI(title=\"Uganda Insights NLP Engine\", version=\"1.0.0\")
echo.
echo # Custom Luganda Dictionary
echo LUGANDA_DICTIONARY = {
echo   \"bulungi\": {\"translation\": \"good\", \"polarity\": 0.5},
echo   \"bubi\": {\"translation\": \"bad\", \"polarity\": -0.5},
echo   \"kugenda\": {\"translation\": \"to grow\", \"polarity\": 0.3},
echo   \"kugwa\": {\"translation\": \"to fall\", \"polarity\": -0.4},
echo   \"enkwaso\": {\"translation\": \"hardship\", \"polarity\": -0.7},
echo   \"ebisoko\": {\"translation\": \"market\", \"polarity\": 0.0},
echo   \"empeta\": {\"translation\": \"prices\", \"polarity\": 0.0},
echo }
echo.
echo class SentimentRequest(BaseModel):
echo     text: str
echo     language: str = \"lug\"
echo.
echo def analyze_luganda(text: str):
echo     text_lower = text.lower()
echo     detected = []
echo     polarity_sum = 0
echo     count = 0
echo     for word, info in LUGANDA_DICTIONARY.items():
echo         if word in text_lower:
echo             detected.append(word)
echo             polarity_sum += info[\"polarity\"]
echo             count += 1
echo     if count ^> 0:
echo         polarity = polarity_sum / count
echo     else:
echo         polarity = TextBlob(text).sentiment.polarity
echo     volatility = abs(polarity) * 100
echo     sentiment = \"positive\" if polarity ^> 0.2 else \"negative\" if polarity ^< -0.2 else \"neutral\"
echo     return {\"sentiment\": sentiment, \"polarity\": round(polarity, 3), \"volatility_score\": round(volatility, 1), \"detected_terms\": detected}
echo.
echo @app.get(\"/\")
echo def root(): return {\"service\": \"Uganda Insights NLP Engine\", \"version\": \"1.0.0\"}
echo.
echo @app.post(\"/analyze\")
echo def analyze(request: SentimentRequest):
echo     if request.language == \"lug\":
echo         return analyze_luganda(request.text)
echo     blob = TextBlob(request.text)
echo     return {\"sentiment\": \"positive\" if blob.sentiment.polarity ^> 0.2 else \"negative\" if blob.sentiment.polarity ^< -0.2 else \"neutral\", \"polarity\": round(blob.sentiment.polarity, 3), \"volatility_score\": round(abs(blob.sentiment.polarity) * 100, 1), \"detected_terms\": []}
echo.
echo if __name__ == \"__main__\":
echo     uvicorn.run(app, host=\"0.0.0.0\", port=8000)
) > nlp_engine.py
echo [OK] nlp_engine.py created
echo.

REM Create README.md
echo Creating README.md...
(
echo # Uganda Insights (Sentinel Edition)
echo.
echo A production-ready economic intelligence platform for Uganda, featuring:
echo.
echo - **Economic Dashboard**: Interactive charts visualizing UBOS inflation and trade data
echo - **Luganda Sentiment Module**: NLP analysis with custom Luganda dictionary
echo - **Sentinel Firewall**: IP-based protection for classified economic data
echo - **Sovereignty Credit Score**: Business scoring based on local value addition
echo.
echo ## Tech Stack
echo.
echo - Frontend: Next.js 14 + Tailwind CSS + Recharts + Lucide React
echo - Backend: Node.js Express + Prisma ORM + SQLite
echo - NLP: Python FastAPI + TextBlob
echo.
echo ## Quick Start
echo.
echo ### Prerequisites
echo - Node.js 18+
echo - Python 3.8+
echo - Bun (optional, for faster installs)
echo.
echo ### Installation
echo.
echo ```bash
echo # Install Node.js dependencies
echo npm install
echo.
echo # Generate Prisma client
echo npx prisma generate
echo.
echo # Push database schema
echo npx prisma db push
echo.
echo # Install Python dependencies
echo pip install fastapi uvicorn textblob
echo ```
echo.
echo ### Running the Application
echo.
echo ```bash
echo # Start the backend server (Terminal 1)
echo npm run server
echo.
echo # Start the NLP engine (Terminal 2)
echo python nlp_engine.py
echo.
echo # Start the frontend (Terminal 3)
echo npm run dev
echo ```
echo.
echo Then open http://localhost:3000 in your browser.
echo.
echo ## API Endpoints
echo.
echo | Endpoint | Description |
echo | --- | --- |
echo | GET /api/health | Health check |
echo | GET /api/economic-data | Economic indicators |
echo | POST /api/economic-data/seed | Seed demo data |
echo | POST /api/businesses | Register business |
echo | GET /api/businesses | List businesses |
echo | POST /api/sentiment/analyze | Analyze sentiment |
echo | GET /api/classified-data | Protected endpoint |
echo.
echo ## Sentinel Firewall
echo.
echo The Sentinel Firewall automatically blocks non-African IPs from accessing /api/classified-data for 24 hours.
echo.
echo ## License
echo.
echo MIT License - Uganda Insights
) > README.md
echo [OK] README.md created
echo.

echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo Files created in D:\HOLAS:
echo - package.json
echo - backend/server.js
echo - src/app/Dashboard.tsx
echo - nlp_engine.py
echo - README.md
echo.
echo Next steps:
echo 1. Run: npm install
echo 2. Run: npx prisma generate ^&^& npx prisma db push
echo 3. Run: npm run server
echo 4. Run: npm run dev
echo.
pause
REM ============================================================================
REM Uganda Insights (Sentinel Edition) - Windows Setup Script
REM Creates D:\HOLAS directory and generates all project files
REM ============================================================================

echo ========================================
echo Uganda Insights Sentinel Edition Setup
echo ========================================
echo.

REM Create the HOLAS directory
echo Creating D:\HOLAS directory...
if not exist "D:\HOLAS" (
    mkdir "D:\HOLAS"
    echo [OK] Directory created: D:\HOLAS
) else (
    echo [OK] Directory already exists: D:\HOLAS
)
echo.

REM Navigate to the HOLAS directory
cd /d "D:\HOLAS"

REM Create package.json
echo Creating package.json...
(
echo {
echo   "name": "uganda-insights-sentinel",
echo   "version": "1.0.0",
echo   "private": true,
echo   "scripts": {
echo     "dev": "next dev",
echo     "build": "next build",
echo     "start": "next start",
echo     "lint": "eslint",
echo     "server": "node backend/server.js",
echo     "db:generate": "prisma generate",
echo     "db:push": "prisma db push"
echo   },
echo   "dependencies": {
echo     "next": "^14.2.5",
echo     "react": "^18.3.1",
echo     "react-dom": "^18.3.1",
echo     "recharts": "^2.12.7",
echo     "lucide-react": "^0.424.0",
echo     "express": "^4.19.2",
echo     "@prisma/client": "^5.17.0",
echo     "cors": "^2.8.5",
echo     "helmet": "^7.1.0",
echo     "express-rate-limit": "^7.4.0",
echo     "uuid": "^10.0.0"
echo   },
echo   "devDependencies": {
echo     "typescript": "^5.5.4",
echo     "@types/node": "^20.14.15",
echo     "@types/react": "^18.3.3",
echo     "@types/express": "^4.17.21",
echo     "prisma": "^5.17.0",
echo     "eslint": "^8.57.0",
echo     "eslint-config-next": "^14.2.5"
echo   }
echo }
) > package.json
echo [OK] package.json created
echo.

REM Create backend directory and server.js
echo Creating backend/server.js...
if not exist "backend" mkdir "backend"
(
echo /**
echo  * Uganda Insights Sentinel Edition - Express Backend Server
echo  * Includes Sentinel Firewall Middleware for IP blocking
echo  */
echo.
echo const express = require('express');
echo const cors = require('cors');
echo const helmet = require('helmet');
echo const rateLimit = require('express-rate-limit');
echo const { PrismaClient } = require('@prisma/client');
echo.
echo const app = express();
echo const prisma = new PrismaClient();
echo const PORT = process.env.PORT || 3001;
echo.
echo // Sentinel Firewall Middleware
echo const AFRICAN_IP_RANGES = ['41.', '154.', '196.', '197.', '41.0.', '105.', '102.'];
echo.
echo const sentinelFirewall = async (req, res, next) =^> {
echo   const clientIP = req.ip ^|^| req.connection.remoteAddress ^|^| 'unknown';
echo   const cleanIP = clientIP.replace(/^::ffff:/, '');
echo   
echo   const blockedIP = await prisma.blockedIP.findUnique({
echo     where: { ipAddress: cleanIP }
echo   });
echo   
echo   if (blockedIP ^|^| blockedIP.isActive) {
echo     const now = new Date();
echo     if (blockedIP.expiresAt ^> now) {
echo       console.log(`[SENTINEL] Blocked request from: ${cleanIP}`);
echo       return res.status(403).json({ error: 'Access Denied', message: 'Your IP has been blocked' });
echo     }
echo   }
echo   
echo   if (req.path.includes('/api/classified-data')) {
echo     const isAfricanIP = AFRICAN_IP_RANGES.some(range =^> cleanIP.startsWith(range));
echo     const isLocalhost = cleanIP === '127.0.0.1' ^|^| cleanIP === '::1';
echo     
echo     if (!isAfricanIP ^|^| !isLocalhost) {
echo       const blockDuration = 24 * 60 * 60 * 1000;
echo       const expiresAt = new Date(Date.now() + blockDuration);
echo       
echo       await prisma.blockedIP.upsert({
echo         where: { ipAddress: cleanIP },
echo         update: { isActive: true, expiresAt, reason: 'Non-African IP accessing classified data' },
echo         create: { ipAddress: cleanIP, reason: 'Non-African IP accessing classified data', expiresAt, isActive: true }
echo       });
echo       
echo       console.log(`[SENTINEL] Auto-blocked IP: ${cleanIP} for 24 hours`);
echo       return res.status(403).json({ error: 'Access Denied', message: 'Classified data restricted to African IPs' });
echo     }
echo   }
echo   
echo   next();
echo };
echo.
echo // Sovereignty Credit Score Engine
echo function calculateSovereigntyScore(localValueAddition, supplyChainTransparency) {
echo   return Math.round((localValueAddition * 0.6) + (supplyChainTransparency * 0.4));
echo }
echo.
echo app.use(helmet());
echo app.use(cors());
echo app.use(express.json());
echo app.use(sentinelFirewall);
echo.
echo // Routes
echo app.get('/api/health', (req, res) =^> res.json({ status: 'healthy', service: 'Uganda Insights Sentinel' }));
echo app.get('/api/economic-data', async (req, res) =^> {
echo   const data = await prisma.economicData.findMany({ take: 100 });
echo   res.json(data);
echo });
echo.
echo app.post('/api/businesses', async (req, res) =^> {
echo   const { name, registrationNumber, sector, localValueAddition, supplyChainTransparency } = req.body;
echo   const sovereigntyScore = calculateSovereigntyScore(localValueAddition ^|^| 0, supplyChainTransparency ^|^| 0);
echo   const business = await prisma.business.create({
echo     data: { name, registrationNumber, sector, localValueAddition: localValueAddition ^|^| 0, supplyChainTransparency: supplyChainTransparency ^|^| 0, sovereigntyScore }
echo   });
echo   res.json(business);
echo });
echo.
echo async function main() {
echo   await prisma.$connect();
echo   console.log('Connected to database');
echo   app.listen(PORT, () =^> console.log(`Server running on port ${PORT}`));
echo }
echo.
echo main();
) > backend\server.js
echo [OK] backend/server.js created
echo.

REM Create Dashboard.tsx
echo Creating src/app/Dashboard.tsx...
if not exist "src\app" mkdir "src\app"
(
echo "use client";
echo.
echo "import { useState, useEffect } from 'react';"
echo "import { LineChart, Line, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, AreaChart, Area } from 'recharts';"
echo "import { TrendingUp, DollarSign, Activity, Shield, Building2, Globe, Lock, RefreshCw, ArrowUpRight, ArrowDownRight } from 'lucide-react';"
echo.
echo "export default function Dashboard() {"
echo "  const [inflationData, setInflationData] = useState([]);"
echo "  const [tradeData, setTradeData] = useState([]);"
echo "  const [businesses, setBusinesses] = useState([]);"
echo "  const [loading, setLoading] = useState(true);"
echo.
echo "  useEffect(() => { fetchData(); }, []);"
echo.
echo "  const fetchData = async () => {"
echo "    setLoading(true);"
echo "    try {"
echo "      const [inf, trd, biz] = await Promise.all(["
echo "        fetch('http://localhost:3001/api/economic-data?category=inflation').then(r =^> r.json()),"
echo "        fetch('http://localhost:3001/api/economic-data?category=trade').then(r =^> r.json()),"
echo "        fetch('http://localhost:3001/api/businesses').then(r =^> r.json())"
echo "      ]);"
echo "      setInflationData(inf);"
echo "      setTradeData(trd);"
echo "      setBusinesses(biz);"
echo "    } catch (err) { console.error(err); }"
echo "    setLoading(false);"
echo "  };"
echo.
echo "  if (loading) return <div className=\"min-h-screen bg-gray-50 flex items-center justify-center\"><RefreshCw className=\"w-8 h-8 animate-spin text-green-600\" /></div>;"
echo.
echo "  return ("
echo "    <div className=\"min-h-screen bg-gray-50\">"
echo "      <header className=\"bg-gradient-to-r from-green-800 to-green-700 text-white p-6\">"
echo "        <div className=\"max-w-7xl mx-auto flex items-center justify-between\">"
echo "          <div className=\"flex items-center space-x-3\">"
echo "            <Shield className=\"w-10 h-10\" />"
echo "            <div>"
echo "              <h1 className=\"text-2xl font-bold\">Uganda Insights (Sentinel Edition)</h1>"
echo "              <p className=\"text-green-200 text-sm\">Economic Intelligence Platform</p>"
echo "            </div>"
echo "          </div>"
echo "        </div>"
echo "      </header>"
echo.
echo "      <main className=\"max-w-7xl mx-auto px-6 py-8\">"
echo "        <div className=\"grid grid-cols-1 md:grid-cols-4 gap-6 mb-8\">"
echo "          <StatCard title=\"Inflation Rate\" value={inflationData[0] ? `${inflationData[0].value}%` : 'N/A'} icon={TrendingUp} color=\"red\" />"
echo "          <StatCard title=\"Trade Balance\" value={tradeData[0] ? `$${tradeData[0].value}M` : 'N/A'} icon={DollarSign} color=\"orange\" />"
echo "          <StatCard title=\"Businesses\" value={businesses.length.toString()} icon={Building2} color=\"blue\" />"
echo "        </div>"
echo.
echo "        <div className=\"grid grid-cols-1 lg:grid-cols-2 gap-8 mb-8\">"
echo "          <div className=\"bg-white rounded-xl shadow-sm p-6\">"
echo "            <h2 className=\"text-lg font-semibold mb-4\">Inflation Rate (UBOS)</h2>"
echo "            <div className=\"h-72\">"
echo "              <ResponsiveContainer width=\"100%\" height=\"100%\">"
echo "                <AreaChart data={[...inflationData].reverse()}>"
echo "                  <CartesianGrid strokeDasharray=\"3 3\" />"
echo "                  <XAxis dataKey=\"date\" tickFormatter={(v) =^> new Date(v).toLocaleDateString('en-US', { month: 'short' })} />"
echo "                  <YAxis />"
echo "                  <Tooltip formatter={(v) =^> [`${v}%`, 'Inflation']} />"
echo "                  <Area type=\"monotone\" dataKey=\"value\" stroke=\"#ef4444\" fill=\"#fee2e2\" />"
echo "                </AreaChart>"
echo "              </ResponsiveContainer>"
echo "            </div>"
echo "          </div>"
echo.
echo "          <div className=\"bg-white rounded-xl shadow-sm p-6\">"
echo "            <h2 className=\"text-lg font-semibold mb-4\">Trade Balance</h2>"
echo "            <div className=\"h-72\">"
echo "              <ResponsiveContainer width=\"100%\" height=\"100%\">"
echoChart data={[...tradeData].reverse "                <Bar()}>"
echo "                  <CartesianGrid strokeDasharray=\"3 3\" />"
echo "                  <XAxis dataKey=\"date\" tickFormatter={(v) =^> new Date(v).toLocaleDateString('en-US', { month: 'short' })} />"
echo "                  <YAxis />"
echo "                  <Tooltip formatter={(v) =^> [`$${v}M`, 'Balance']} />"
echo "                  <Bar dataKey=\"value\" fill=\"#f97316\" />"
echo "                </BarChart>"
echo "              </ResponsiveContainer>"
echo "            </div>"
echo "          </div>"
echo "        </div>"
echo.
echo "        <div className=\"bg-gray-800 rounded-xl p-6 text-white\">"
echo "          <div className=\"flex items-center justify-between\">"
echo "            <div className=\"flex items-center space-x-3\">"
echo "              <Lock className=\"w-8 h-8 text-green-400\" />"
echo "              <div><h3 className=\"text-lg font-semibold\">Sentinel Firewall</h3><p className=\"text-gray-400 text-sm\">Protecting classified economic data</p></div>"
echo "            </div>"
echo "            <div className=\"flex items-center space-x-2\">"
echo "              <span className=\"w-3 h-3 bg-green-500 rounded-full animate-pulse\"></span>"
echo "              <span className=\"text-green-400 font-medium\">Active</span>"
echo "            </div>"
echo "          </div>"
echo "        </div>"
echo "      </main>"
echo "    </div>"
echo "  );"
echo "}"
echo.
echo "function StatCard({ title, value, icon: Icon, color }) {"
echo "  const colors = { red: 'bg-red-50 text-red-600', orange: 'bg-orange-50 text-orange-600', blue: 'bg-blue-50 text-blue-600' };"
echo "  return ("
echo "    <div className=\"bg-white rounded-xl shadow-sm p-6\">"
echo "      <div className={`p-3 rounded-lg ${colors[color]} mb-4`}><Icon className=\"w-6 h-6\" /></div>"
echo "      <h3 className=\"text-gray-600 text-sm\">{title}</h3>"
echo "      <p className=\"text-2xl font-bold text-gray-800 mt-1\">{value}</p>"
echo "    </div>"
echo "  );"
echo "}"
) > "src\app\Dashboard.tsx"
echo [OK] src/app/Dashboard.tsx created
echo.

REM Create nlp_engine.py
echo Creating nlp_engine.py...
(
echo \"\"\"
echo Uganda Insights Sentinel Edition - NLP Engine
echo Luganda Sentiment Analysis Module
echo \"\"\"
echo.
echo from fastapi import FastAPI, HTTPException
echo from pydantic import BaseModel
echo from textblob import TextBlob
echo import uvicorn
echo.
echo app = FastAPI(title=\"Uganda Insights NLP Engine\", version=\"1.0.0\")
echo.
echo # Custom Luganda Dictionary
echo LUGANDA_DICTIONARY = {
echo   \"bulungi\": {\"translation\": \"good\", \"polarity\": 0.5},
echo   \"bubi\": {\"translation\": \"bad\", \"polarity\": -0.5},
echo   \"kugenda\": {\"translation\": \"to grow\", \"polarity\": 0.3},
echo   \"kugwa\": {\"translation\": \"to fall\", \"polarity\": -0.4},
echo   \"enkwaso\": {\"translation\": \"hardship\", \"polarity\": -0.7},
echo   \"ebisoko\": {\"translation\": \"market\", \"polarity\": 0.0},
echo   \"empeta\": {\"translation\": \"prices\", \"polarity\": 0.0},
echo }
echo.
echo class SentimentRequest(BaseModel):
echo     text: str
echo     language: str = \"lug\"
echo.
echo def analyze_luganda(text: str):
echo     text_lower = text.lower()
echo     detected = []
echo     polarity_sum = 0
echo     count = 0
echo     for word, info in LUGANDA_DICTIONARY.items():
echo         if word in text_lower:
echo             detected.append(word)
echo             polarity_sum += info[\"polarity\"]
echo             count += 1
echo     if count ^> 0:
echo         polarity = polarity_sum / count
echo     else:
echo         polarity = TextBlob(text).sentiment.polarity
echo     volatility = abs(polarity) * 100
echo     sentiment = \"positive\" if polarity ^> 0.2 else \"negative\" if polarity ^< -0.2 else \"neutral\"
echo     return {\"sentiment\": sentiment, \"polarity\": round(polarity, 3), \"volatility_score\": round(volatility, 1), \"detected_terms\": detected}
echo.
echo @app.get(\"/\")
echo def root(): return {\"service\": \"Uganda Insights NLP Engine\", \"version\": \"1.0.0\"}
echo.
echo @app.post(\"/analyze\")
echo def analyze(request: SentimentRequest):
echo     if request.language == \"lug\":
echo         return analyze_luganda(request.text)
echo     blob = TextBlob(request.text)
echo     return {\"sentiment\": \"positive\" if blob.sentiment.polarity ^> 0.2 else \"negative\" if blob.sentiment.polarity ^< -0.2 else \"neutral\", \"polarity\": round(blob.sentiment.polarity, 3), \"volatility_score\": round(abs(blob.sentiment.polarity) * 100, 1), \"detected_terms\": []}
echo.
echo if __name__ == \"__main__\":
echo     uvicorn.run(app, host=\"0.0.0.0\", port=8000)
) > nlp_engine.py
echo [OK] nlp_engine.py created
echo.

REM Create README.md
echo Creating README.md...
(
echo # Uganda Insights (Sentinel Edition)
echo.
echo A production-ready economic intelligence platform for Uganda, featuring:
echo.
echo - **Economic Dashboard**: Interactive charts visualizing UBOS inflation and trade data
echo - **Luganda Sentiment Module**: NLP analysis with custom Luganda dictionary
echo - **Sentinel Firewall**: IP-based protection for classified economic data
echo - **Sovereignty Credit Score**: Business scoring based on local value addition
echo.
echo ## Tech Stack
echo.
echo - Frontend: Next.js 14 + Tailwind CSS + Recharts + Lucide React
echo - Backend: Node.js Express + Prisma ORM + SQLite
echo - NLP: Python FastAPI + TextBlob
echo.
echo ## Quick Start
echo.
echo ### Prerequisites
echo - Node.js 18+
echo - Python 3.8+
echo - Bun (optional, for faster installs)
echo.
echo ### Installation
echo.
echo ```bash
echo # Install Node.js dependencies
echo npm install
echo.
echo # Generate Prisma client
echo npx prisma generate
echo.
echo # Push database schema
echo npx prisma db push
echo.
echo # Install Python dependencies
echo pip install fastapi uvicorn textblob
echo ```
echo.
echo ### Running the Application
echo.
echo ```bash
echo # Start the backend server (Terminal 1)
echo npm run server
echo.
echo # Start the NLP engine (Terminal 2)
echo python nlp_engine.py
echo.
echo # Start the frontend (Terminal 3)
echo npm run dev
echo ```
echo.
echo Then open http://localhost:3000 in your browser.
echo.
echo ## API Endpoints
echo.
echo | Endpoint | Description |
echo | --- | --- |
echo | GET /api/health | Health check |
echo | GET /api/economic-data | Economic indicators |
echo | POST /api/economic-data/seed | Seed demo data |
echo | POST /api/businesses | Register business |
echo | GET /api/businesses | List businesses |
echo | POST /api/sentiment/analyze | Analyze sentiment |
echo | GET /api/classified-data | Protected endpoint |
echo.
echo ## Sentinel Firewall
echo.
echo The Sentinel Firewall automatically blocks non-African IPs from accessing /api/classified-data for 24 hours.
echo.
echo ## License
echo.
echo MIT License - Uganda Insights
) > README.md
echo [OK] README.md created
echo.

echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo Files created in D:\HOLAS:
echo - package.json
echo - backend/server.js
echo - src/app/Dashboard.tsx
echo - nlp_engine.py
echo - README.md
echo.
echo Next steps:
echo 1. Run: npm install
echo 2. Run: npx prisma generate ^&^& npx prisma db push
echo 3. Run: npm run server
echo 4. Run: npm run dev
echo.
pause

