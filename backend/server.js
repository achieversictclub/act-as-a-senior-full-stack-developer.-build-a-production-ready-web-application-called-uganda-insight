/**
 * Uganda Insights Sentinel Edition - Express Backend Server
 * Includes Sentinel Firewall Middleware for IP blocking
 */

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const { PrismaClient } = require('@prisma/client');
const { v4: uuidv4 } = require('uuid');
const path = require('path');

const app = express();
const prisma = new PrismaClient();
const PORT = process.env.PORT || 3001;

// ============================================
// SENTINEL FIREWALL MIDDLEWARE
// ============================================

// African IP ranges (sample - in production, use a proper GeoIP database)
const AFRICAN_IP_RANGES = [
  '41.',    // Uganda, Kenya, Tanzania, etc.
  '41.76.',
  '41.77.',
  '41.78.',
  '41.191.',
  '41.194.',
  '41.198.',
  '41.202.',
  '41.203.',
  '41.204.',
  '41.205.',
  '41.206.',
  '41.207.',
  '41.208.',
  '41.209.',
  '41.210.',
  '41.211.',
  '41.212.',
  '41.213.',
  '41.214.',
  '41.215.',
  '41.216.',
  '41.217.',
  '41.218.',
  '41.219.',
  '41.220.',
  '41.221.',
  '41.222.',
  '41.223.',
  '41.224.',
  '41.225.',
  '154.',   // South Africa
  '196.',   // Various African countries
  '197.',   // Various African countries
  '41.0.',  // East Africa
  '105.',   // West Africa
  '102.',   // North Africa
];

// Sentinel Firewall Middleware
const sentinelFirewall = async (req, res, next) => {
  const clientIP = req.ip || req.connection.remoteAddress || 'unknown';
  const cleanIP = clientIP.replace(/^::ffff:/, '');
  
  // Check if IP is already blocked
  const blockedIP = await prisma.blockedIP.findUnique({
    where: { ipAddress: cleanIP }
  });
  
  if (blockedIP && blockedIP.isActive) {
    const now = new Date();
    if (blockedIP.expiresAt > now) {
      console.log(`[SENTINEL] Blocked request from: ${cleanIP} - Access denied until ${blockedIP.expiresAt}`);
      return res.status(403).json({
        error: 'Access Denied',
        message: 'Your IP has been blocked by Sentinel Firewall',
        blockedUntil: blockedIP.expiresAt
      });
    } else {
      // Unblock expired IPs
      await prisma.blockedIP.update({
        where: { ipAddress: cleanIP },
        data: { isActive: false }
      });
    }
  }
  
  // Check if request is to classified data endpoint
  if (req.path.includes('/api/classified-data')) {
    // Check if IP is from Africa
    const isAfricanIP = AFRICAN_IP_RANGES.some(range => cleanIP.startsWith(range));
    
    // For demo purposes, we'll also check for localhost
    const isLocalhost = cleanIP === '127.0.0.1' || cleanIP === '::1' || cleanIP === 'localhost';
    
    if (!isAfricanIP && !isLocalhost) {
      // Auto-block for 24 hours
      const blockDuration = 24 * 60 * 60 * 1000; // 24 hours in milliseconds
      const expiresAt = new Date(Date.now() + blockDuration);
      
      await prisma.blockedIP.upsert({
        where: { ipAddress: cleanIP },
        update: {
          isActive: true,
          expiresAt: expiresAt,
          reason: 'Non-African IP accessing classified data'
        },
        create: {
          ipAddress: cleanIP,
          country: 'Unknown',
          reason: 'Non-African IP accessing classified data',
          expiresAt: expiresAt,
          isActive: true
        }
      });
      
      console.log(`[SENTINEL] Auto-blocked IP: ${cleanIP} for 24 hours - Access to classified data from non-African IP`);
      return res.status(403).json({
        error: 'Access Denied',
        message: 'Sentinel Firewall: Classified data access restricted to African IPs only',
        blockedUntil: expiresAt
      });
    }
  }
  
  console.log(`[SENTINEL] Allowed request from: ${cleanIP} to ${req.path}`);
  next();
};

// ============================================
// SOVEREIGNTY CREDIT SCORE ENGINE
// ============================================

function calculateSovereigntyScore(localValueAddition, supplyChainTransparency) {
  // Weighted calculation: 60% Local Value Addition, 40% Supply Chain Transparency
  const score = (localValueAddition * 0.6) + (supplyChainTransparency * 0.4);
  return Math.round(Math.min(100, Math.max(0, score)));
}

// ============================================
// MIDDLEWARE CONFIGURATION
// ============================================

app.use(helmet());
app.use(cors());
app.use(express.json());

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: { error: 'Too many requests, please try again later.' }
});
app.use('/api/', limiter);

// Apply Sentinel Firewall
app.use(sentinelFirewall);

// ============================================
// API ROUTES
// ============================================

// Health check
app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'healthy', 
    service: 'Uganda Insights Sentinel Edition',
    version: '1.0.0',
    timestamp: new Date().toISOString()
  });
});

// ============================================
// ECONOMIC DATA ROUTES
// ============================================

// Get all economic data
app.get('/api/economic-data', async (req, res) => {
  try {
    const { category, startDate, endDate } = req.query;
    
    const where = {};
    if (category) where.category = category;
    if (startDate && endDate) {
      where.date = {
        gte: new Date(startDate),
        lte: new Date(endDate)
      };
    }
    
    const data = await prisma.economicData.findMany({
      where,
      orderBy: { date: 'desc' },
      take: 100
    });
    
    res.json(data);
  } catch (error) {
    console.error('Error fetching economic data:', error);
    res.status(500).json({ error: 'Failed to fetch economic data' });
  }
});

// Seed UBOS economic data (for demo)
app.post('/api/economic-data/seed', async (req, res) => {
  try {
    // Sample UBOS inflation and trade data
    const economicData = [
      // Inflation data (UBOS)
      { indicator: 'inflation_rate', value: 2.8, date: new Date('2024-01-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.1, date: new Date('2024-02-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.4, date: new Date('2024-03-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.2, date: new Date('2024-04-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.5, date: new Date('2024-05-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.8, date: new Date('2024-06-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 4.1, date: new Date('2024-07-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.9, date: new Date('2024-08-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 4.2, date: new Date('2024-09-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 4.0, date: new Date('2024-10-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.7, date: new Date('2024-11-01'), source: 'UBOS', category: 'inflation' },
      { indicator: 'inflation_rate', value: 3.5, date: new Date('2024-12-01'), source: 'UBOS', category: 'inflation' },
      
      // Trade balance data (UBOS) in millions USD
      { indicator: 'trade_balance', value: -320.5, date: new Date('2024-01-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -298.2, date: new Date('2024-02-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -345.1, date: new Date('2024-03-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -312.7, date: new Date('2024-04-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -287.4, date: new Date('2024-05-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -356.8, date: new Date('2024-06-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -298.5, date: new Date('2024-07-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -267.2, date: new Date('2024-08-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -289.6, date: new Date('2024-09-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -301.3, date: new Date('2024-10-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -278.9, date: new Date('2024-11-01'), source: 'UBOS', category: 'trade' },
      { indicator: 'trade_balance', value: -254.6, date: new Date('2024-12-01'), source: 'UBOS', category: 'trade' },
      
      // GDP growth rate
      { indicator: 'gdp_growth', value: 5.2, date: new Date('2024-01-01'), source: 'UBOS', category: 'gdp' },
      { indicator: 'gdp_growth', value: 5.4, date: new Date('2024-02-01'), source: 'UBOS', category: 'gdp' },
      { indicator: 'gdp_growth', value: 5.1, date: new Date('2024-03-01'), source: 'UBOS', category: 'gdp' },
      { indicator: 'gdp_growth', value: 5.3, date: new Date('2024-04-01'), source: 'UBOS', category: 'gdp' },
      { indicator: 'gdp_growth', value: 5.6, date: new Date('2024-05-01'), source: 'UBOS', category: 'gdp' },
      { indicator: 'gdp_growth', value: 5.4, date: new Date('2024-06-01'), source: 'UBOS', category: 'gdp' },
    ];
    
    for (const data of economicData) {
      await prisma.economicData.create({ data });
    }
    
    res.json({ message: 'Economic data seeded successfully', count: economicData.length });
  } catch (error) {
    console.error('Error seeding economic data:', error);
    res.status(500).json({ error: 'Failed to seed economic data' });
  }
});

// ============================================
// BUSINESS & SOVEREIGNTY CREDIT SCORE ROUTES
// ============================================

// Get all businesses
app.get('/api/businesses', async (req, res) => {
  try {
    const businesses = await prisma.business.findMany({
      orderBy: { createdAt: 'desc' }
    });
    res.json(businesses);
  } catch (error) {
    console.error('Error fetching businesses:', error);
    res.status(500).json({ error: 'Failed to fetch businesses' });
  }
});

// Create new business with Sovereignty Credit Score calculation
app.post('/api/businesses', async (req, res) => {
  try {
    const { name, registrationNumber, sector, localValueAddition, supplyChainTransparency } = req.body;
    
    // Calculate sovereignty score
    const sovereigntyScore = calculateSovereigntyScore(
      localValueAddition || 0,
      supplyChainTransparency || 0
    );
    
    const business = await prisma.business.create({
      data: {
        name,
        registrationNumber,
        sector,
        localValueAddition: localValueAddition || 0,
        supplyChainTransparency: supplyChainTransparency || 0,
        sovereigntyScore
      }
    });
    
    res.json(business);
  } catch (error) {
    console.error('Error creating business:', error);
    res.status(500).json({ error: 'Failed to create business' });
  }
});

// Update business and recalculate score
app.put('/api/businesses/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { localValueAddition, supplyChainTransparency } = req.body;
    
    // Recalculate sovereignty score
    const sovereigntyScore = calculateSovereigntyScore(
      localValueAddition || 0,
      supplyChainTransparency || 0
    );
    
    const business = await prisma.business.update({
      where: { id: parseInt(id) },
      data: {
        localValueAddition: localValueAddition !== undefined ? localValueAddition : undefined,
        supplyChainTransparency: supplyChainTransparency !== undefined ? supplyChainTransparency : undefined,
        sovereigntyScore
      }
    });
    
    res.json(business);
  } catch (error) {
    console.error('Error updating business:', error);
    res.status(500).json({ error: 'Failed to update business' });
  }
});

// ============================================
// SENTIMENT ANALYSIS ROUTES
// ============================================

// Analyze sentiment
app.post('/api/sentiment/analyze', async (req, res) => {
  try {
    const { text, language = 'en' } = req.body;
    
    // Simple sentiment analysis (in production, call Python NLP service)
    const words = text.toLowerCase().split(/\s+/);
    
    // Positive and negative word lists
    const positiveWords = ['good', 'great', 'excellent', 'growth', 'increase', 'profit', 'stable', 'strong', 'better', 'improvement', 'success', 'positive'];
    const negativeWords = ['bad', 'poor', 'decline', 'decrease', 'loss', 'unstable', 'weak', 'worse', 'crisis', 'negative', 'inflation', 'risk'];
    
    let positiveCount = 0;
    let negativeCount = 0;
    
    words.forEach(word => {
      if (positiveWords.some(pw => word.includes(pw))) positiveCount++;
      if (negativeWords.some(nw => word.includes(nw))) negativeCount++;
    });
    
    const total = positiveCount + negativeCount || 1;
    const polarity = (positiveCount - negativeCount) / total;
    const subjectivity = Math.min(1, (positiveCount + negativeCount) / words.length);
    
    // Calculate volatility score (0-100)
    const volatilityScore = Math.abs(polarity) * 100;
    
    let sentiment = 'neutral';
    if (polarity > 0.2) sentiment = 'positive';
    else if (polarity < -0.2) sentiment = 'negative';
    
    const result = await prisma.sentimentAnalysis.create({
      data: {
        text,
        sentiment,
        polarity,
        subjectivity,
        language,
        volatilityScore
      }
    });
    
    res.json(result);
  } catch (error) {
    console.error('Error analyzing sentiment:', error);
    res.status(500).json({ error: 'Failed to analyze sentiment' });
  }
});

// Get sentiment history
app.get('/api/sentiment/history', async (req, res) => {
  try {
    const { language, limit = 50 } = req.query;
    
    const where = {};
    if (language) where.language = language;
    
    const history = await prisma.sentimentAnalysis.findMany({
      where,
      orderBy: { analyzedAt: 'desc' },
      take: parseInt(limit)
    });
    
    res.json(history);
  } catch (error) {
    console.error('Error fetching sentiment history:', error);
    res.status(500).json({ error: 'Failed to fetch sentiment history' });
  }
});

// ============================================
// CLASSIFIED DATA (Protected by Sentinel Firewall)
// ============================================

app.get('/api/classified-data', async (req, res) => {
  try {
    // This endpoint is protected by Sentinel Firewall
    // Only accessible from African IPs
    res.json({
      message: 'Classified economic intelligence data',
      data: [
        { type: 'strategic_mineral_reserves', value: 'CONFIDENTIAL' },
        { type: 'trade_agreements_draft', status: 'CONFIDENTIAL' },
        { type: 'economic_projection_2025', classification: 'RESTRICTED' }
      ]
    });
  } catch (error) {
    console.error('Error fetching classified data:', error);
    res.status(500).json({ error: 'Failed to fetch classified data' });
  }
});

// ============================================
// FIREWALL MANAGEMENT ROUTES
// ============================================

// Get blocked IPs
app.get('/api/firewall/blocked', async (req, res) => {
  try {
    const blockedIPs = await prisma.blockedIP.findMany({
      where: { isActive: true },
      orderBy: { blockedAt: 'desc' }
    });
    res.json(blockedIPs);
  } catch (error) {
    console.error('Error fetching blocked IPs:', error);
    res.status(500).json({ error: 'Failed to fetch blocked IPs' });
  }
});

// Manually block an IP
app.post('/api/firewall/block', async (req, res) => {
  try {
    const { ipAddress, reason, durationHours = 24 } = req.body;
    
    const expiresAt = new Date(Date.now() + durationHours * 60 * 60 * 1000);
    
    const blocked = await prisma.blockedIP.upsert({
      where: { ipAddress },
      update: {
        isActive: true,
        expiresAt,
        reason
      },
      create: {
        ipAddress,
        reason,
        expiresAt,
        isActive: true
      }
    });
    
    res.json({ message: 'IP blocked successfully', blocked });
  } catch (error) {
    console.error('Error blocking IP:', error);
    res.status(500).json({ error: 'Failed to block IP' });
  }
});

// Unblock an IP
app.delete('/api/firewall/unblock/:ip', async (req, res) => {
  try {
    const { ip } = req.params;
    
    await prisma.blockedIP.update({
      where: { ipAddress: ip },
      data: { isActive: false }
    });
    
    res.json({ message: 'IP unblocked successfully' });
  } catch (error) {
    console.error('Error unblocking IP:', error);
    res.status(500).json({ error: 'Failed to unblock IP' });
  }
});

// ============================================
// ERROR HANDLING
// ============================================

app.use((err, req, res, next) => {
  console.error('Server error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

// ============================================
// START SERVER
// ============================================

async function main() {
  try {
    // Connect to database
    await prisma.$connect();
    console.log('📊 Connected to database');
    
    app.listen(PORT, () => {
      console.log(`🚀 Uganda Insights Sentinel Edition API running on port ${PORT}`);
      console.log(`🛡️  Sentinel Firewall is active`);
    });
  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
}

main();

// Graceful shutdown
process.on('SIGINT', async () => {
  await prisma.$disconnect();
  console.log('Server closed');
  process.exit(0);
});
