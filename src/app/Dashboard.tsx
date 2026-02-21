"use client";

import { useState, useEffect } from 'react';
import { 
  LineChart, Line, BarChart, Bar, XAxis, YAxis, CartesianGrid, 
  Tooltip, Legend, ResponsiveContainer, AreaChart, Area 
} from 'recharts';
import { 
  TrendingUp, TrendingDown, DollarSign, Activity, 
  Shield, AlertTriangle, Building2, Globe, Lock,
  RefreshCw, ArrowUpRight, ArrowDownRight
} from 'lucide-react';

// Types
interface EconomicData {
  id: number;
  indicator: string;
  value: number;
  date: string;
  source: string;
  category: string;
}

interface Business {
  id: number;
  name: string;
  registrationNumber: string;
  sector: string;
  localValueAddition: number;
  supplyChainTransparency: number;
  sovereigntyScore: number | null;
}

interface SentimentData {
  id: number;
  text: string;
  sentiment: string;
  polarity: number;
  volatilityScore: number | null;
  analyzedAt: string;
}

// Dashboard Component
export default function Dashboard() {
  const [inflationData, setInflationData] = useState<any[]>([]);
  const [tradeData, setTradeData] = useState<any[]>([]);
  const [gdpData, setGdpData] = useState<any[]>([]);
  const [businesses, setBusinesses] = useState<Business[]>([]);
  const [sentiments, setSentiments] = useState<SentimentData[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Fetch all data
  useEffect(() => {
    fetchData();
  }, []);

  const fetchData = async () => {
    setLoading(true);
    try {
      // Fetch economic data
      const inflationRes = await fetch('http://localhost:3001/api/economic-data?category=inflation');
      if (inflationRes.ok) {
        const inflation = await inflationRes.json();
        setInflationData(Array.isArray(inflation) ? inflation : []);
      }

      const tradeRes = await fetch('http://localhost:3001/api/economic-data?category=trade');
      if (tradeRes.ok) {
        const trade = await tradeRes.json();
        setTradeData(Array.isArray(trade) ? trade : []);
      }

      const gdpRes = await fetch('http://localhost:3001/api/economic-data?category=gdp');
      if (gdpRes.ok) {
        const gdp = await gdpRes.json();
        setGdpData(Array.isArray(gdp) ? gdp : []);
      }

      // Fetch businesses
      const businessRes = await fetch('http://localhost:3001/api/businesses');
      if (businessRes.ok) {
        const businessData = await businessRes.json();
        setBusinesses(Array.isArray(businessData) ? businessData : []);
      }

      // Fetch sentiments
      const sentimentRes = await fetch('http://localhost:3001/api/sentiment/history?limit=20');
      if (sentimentRes.ok) {
        const sentimentData = await sentimentRes.json();
        setSentiments(Array.isArray(sentimentData) ? sentimentData : []);
      }

      setError(null);
    } catch (err) {
      setError('Failed to connect to backend. Make sure the server is running on port 3001.');
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  // Seed data function
  const seedData = async () => {
    try {
      await fetch('http://localhost:3001/api/economic-data/seed', { method: 'POST' });
      await fetchData();
    } catch (err) {
      console.error('Failed to seed data:', err);
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50 flex items-center justify-center">
        <div className="text-center">
          <RefreshCw className="w-8 h-8 animate-spin text-green-600 mx-auto mb-4" />
          <p className="text-gray-600">Loading Uganda Insights...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <header className="bg-gradient-to-r from-green-800 to-green-700 text-white">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-3">
              <Shield className="w-10 h-10" />
              <div>
                <h1 className="text-2xl font-bold">Uganda Insights (Sentinel Edition)</h1>
                <p className="text-green-200 text-sm">Economic Intelligence Platform</p>
              </div>
            </div>
            <div className="flex items-center space-x-4">
              <button 
                onClick={fetchData}
                className="p-2 hover:bg-green-600 rounded-lg transition-colors"
                title="Refresh Data"
              >
                <RefreshCw className="w-5 h-5" />
              </button>
              {inflationData.length === 0 && (
                <button 
                  onClick={seedData}
                  className="bg-green-600 hover:bg-green-500 px-4 py-2 rounded-lg text-sm font-medium transition-colors"
                >
                  Seed Demo Data
                </button>
              )}
            </div>
          </div>
        </div>
      </header>

      {error && (
        <div className="bg-red-50 border-l-4 border-red-500 p-4 mx-4 mt-4 rounded">
          <div className="flex items-center">
            <AlertTriangle className="w-5 h-5 text-red-500 mr-2" />
            <p className="text-red-700">{error}</p>
          </div>
        </div>
      )}

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Stats Cards */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
          <StatCard 
            title="Inflation Rate" 
            value={inflationData.length > 0 ? `${inflationData[0]?.value}%` : 'N/A'}
            change={inflationData.length > 1 ? (inflationData[0]?.value - inflationData[1]?.value).toFixed(1) : '0'}
            icon={TrendingUp}
            color="red"
          />
          <StatCard 
            title="Trade Balance" 
            value={tradeData.length > 0 ? `$${tradeData[0]?.value}M` : 'N/A'}
            change={tradeData.length > 1 ? (tradeData[0]?.value - tradeData[1]?.value).toFixed(1) : '0'}
            icon={DollarSign}
            color="orange"
          />
          <StatCard 
            title="GDP Growth" 
            value={gdpData.length > 0 ? `${gdpData[0]?.value}%` : 'N/A'}
            change={gdpData.length > 1 ? (gdpData[0]?.value - gdpData[1]?.value).toFixed(1) : '0'}
            icon={Activity}
            color="green"
          />
          <StatCard 
            title="Businesses" 
            value={businesses.length.toString()}
            subtitle="Registered"
            icon={Building2}
            color="blue"
          />
        </div>

        {/* Charts Row */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8 mb-8">
          {/* Inflation Chart */}
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h2 className="text-lg font-semibold text-gray-800 mb-4 flex items-center">
              <TrendingUp className="w-5 h-5 text-red-500 mr-2" />
              Uganda Inflation Rate (UBOS)
            </h2>
            <div className="h-72">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={[...inflationData].reverse()}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
                  <XAxis 
                    dataKey="date" 
                    tickFormatter={(value) => new Date(value).toLocaleDateString('en-US', { month: 'short' })}
                    fontSize={12}
                  />
                  <YAxis fontSize={12} />
                  <Tooltip 
                    formatter={(value: number) => [`${value}%`, 'Inflation']}
                    labelFormatter={(label) => new Date(label).toLocaleDateString()}
                  />
                  <Area 
                    type="monotone" 
                    dataKey="value" 
                    stroke="#ef4444" 
                    fill="#fee2e2"
                    strokeWidth={2}
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Trade Balance Chart */}
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h2 className="text-lg font-semibold text-gray-800 mb-4 flex items-center">
              <Globe className="w-5 h-5 text-orange-500 mr-2" />
              Trade Balance (UBOS)
            </h2>
            <div className="h-72">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={[...tradeData].reverse()}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
                  <XAxis 
                    dataKey="date" 
                    tickFormatter={(value) => new Date(value).toLocaleDateString('en-US', { month: 'short' })}
                    fontSize={12}
                  />
                  <YAxis fontSize={12} />
                  <Tooltip 
                    formatter={(value: number) => [`$${value}M`, 'Trade Balance']}
                    labelFormatter={(label) => new Date(label).toLocaleDateString()}
                  />
                  <Bar dataKey="value" fill="#f97316" radius={[4, 4, 0, 0]} />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </div>
        </div>

        {/* GDP & Sovereignty Row */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-8 mb-8">
          {/* GDP Growth */}
          <div className="bg-white rounded-xl shadow-sm p-6">
            <h2 className="text-lg font-semibold text-gray-800 mb-4 flex items-center">
              <Activity className="w-5 h-5 text-green-500 mr-2" />
              GDP Growth Rate
            </h2>
            <div className="h-64">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={[...gdpData].reverse()}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
                  <XAxis 
                    dataKey="date" 
                    tickFormatter={(value) => new Date(value).toLocaleDateString('en-US', { month: 'short' })}
                    fontSize={12}
                  />
                  <YAxis fontSize={12} />
                  <Tooltip 
                    formatter={(value: number) => [`${value}%`, 'GDP Growth']}
                    labelFormatter={(label) => new Date(label).toLocaleDateString()}
                  />
                  <Line 
                    type="monotone" 
                    dataKey="value" 
                    stroke="#22c55e" 
                    strokeWidth={2}
                    dot={{ fill: '#22c55e', strokeWidth: 2 }}
                  />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Sovereignty Credit Scores */}
          <div className="bg-white rounded-xl shadow-sm p-6 lg:col-span-2">
            <h2 className="text-lg font-semibold text-gray-800 mb-4 flex items-center">
              <Shield className="w-5 h-5 text-blue-500 mr-2" />
              Sovereignty Credit Scores
            </h2>
            {businesses.length > 0 ? (
              <div className="overflow-x-auto">
                <table className="w-full">
                  <thead>
                    <tr className="border-b border-gray-200">
                      <th className="text-left py-3 px-4 text-sm font-medium text-gray-600">Business</th>
                      <th className="text-left py-3 px-4 text-sm font-medium text-gray-600">Sector</th>
                      <th className="text-center py-3 px-4 text-sm font-medium text-gray-600">Local Value</th>
                      <th className="text-center py-3 px-4 text-sm font-medium text-gray-600">Supply Chain</th>
                      <th className="text-center py-3 px-4 text-sm font-medium text-gray-600">Score</th>
                    </tr>
                  </thead>
                  <tbody>
                    {businesses.map((business) => (
                      <tr key={business.id} className="border-b border-gray-100 hover:bg-gray-50">
                        <td className="py-3 px-4">
                          <div className="font-medium text-gray-800">{business.name}</div>
                          <div className="text-xs text-gray-500">{business.registrationNumber}</div>
                        </td>
                        <td className="py-3 px-4 text-gray-600">{business.sector}</td>
                        <td className="py-3 px-4 text-center">
                          <span className={`px-2 py-1 rounded-full text-xs font-medium ${
                            business.localValueAddition >= 70 ? 'bg-green-100 text-green-700' :
                            business.localValueAddition >= 40 ? 'bg-yellow-100 text-yellow-700' :
                            'bg-red-100 text-red-700'
                          }`}>
                            {business.localValueAddition}%
                          </span>
                        </td>
                        <td className="py-3 px-4 text-center">
                          <span className={`px-2 py-1 rounded-full text-xs font-medium ${
                            business.supplyChainTransparency >= 70 ? 'bg-green-100 text-green-700' :
                            business.supplyChainTransparency >= 40 ? 'bg-yellow-100 text-yellow-700' :
                            'bg-red-100 text-red-700'
                          }`}>
                            {business.supplyChainTransparency}%
                          </span>
                        </td>
                        <td className="py-3 px-4 text-center">
                          <span className={`inline-flex items-center px-3 py-1 rounded-full text-sm font-bold ${
                            (business.sovereigntyScore || 0) >= 70 ? 'bg-green-600 text-white' :
                            (business.sovereigntyScore || 0) >= 40 ? 'bg-yellow-500 text-white' :
                            'bg-red-500 text-white'
                          }`}>
                            {business.sovereigntyScore || 0}
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            ) : (
              <div className="text-center py-8 text-gray-500">
                <Building2 className="w-12 h-12 mx-auto mb-3 opacity-50" />
                <p>No businesses registered yet.</p>
                <p className="text-sm">Register a business to calculate its Sovereignty Credit Score.</p>
              </div>
            )}
          </div>
        </div>

        {/* Sentiment Analysis */}
        <div className="bg-white rounded-xl shadow-sm p-6">
          <h2 className="text-lg font-semibold text-gray-800 mb-4 flex items-center">
            <Activity className="w-5 h-5 text-purple-500 mr-2" />
            Market Sentiment Analysis
          </h2>
          {sentiments.length > 0 ? (
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              {sentiments.slice(0, 6).map((sentiment) => (
                <div 
                  key={sentiment.id} 
                  className={`p-4 rounded-lg border-l-4 ${
                    sentiment.sentiment === 'positive' ? 'border-green-500 bg-green-50' :
                    sentiment.sentiment === 'negative' ? 'border-red-500 bg-red-50' :
                    'border-gray-400 bg-gray-50'
                  }`}
                >
                  <p className="text-sm text-gray-700 mb-2 line-clamp-2">{sentiment.text}</p>
                  <div className="flex items-center justify-between">
                    <span className={`px-2 py-1 rounded text-xs font-medium ${
                      sentiment.sentiment === 'positive' ? 'bg-green-200 text-green-800' :
                      sentiment.sentiment === 'negative' ? 'bg-red-200 text-red-800' :
                      'bg-gray-200 text-gray-800'
                    }`}>
                      {sentiment.sentiment}
                    </span>
                    <span className="text-xs text-gray-500">
                      Volatility: {sentiment.volatilityScore?.toFixed(0) || 0}%
                    </span>
                  </div>
                </div>
              ))}
            </div>
          ) : (
            <div className="text-center py-8 text-gray-500">
              <Activity className="w-12 h-12 mx-auto mb-3 opacity-50" />
              <p>No sentiment data available yet.</p>
            </div>
          )}
        </div>

        {/* Sentinel Firewall Status */}
        <div className="mt-8 bg-gradient-to-r from-gray-800 to-gray-900 rounded-xl p-6 text-white">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-3">
              <Lock className="w-8 h-8 text-green-400" />
              <div>
                <h3 className="text-lg font-semibold">Sentinel Firewall</h3>
                <p className="text-gray-400 text-sm">Protecting classified economic data</p>
              </div>
            </div>
            <div className="flex items-center space-x-2">
              <span className="w-3 h-3 bg-green-500 rounded-full animate-pulse"></span>
              <span className="text-green-400 font-medium">Active</span>
            </div>
          </div>
          <div className="mt-4 grid grid-cols-3 gap-4 text-center">
            <div className="bg-gray-800 rounded-lg p-3">
              <div className="text-2xl font-bold text-green-400">African IPs</div>
              <div className="text-xs text-gray-400">Allowed Access</div>
            </div>
            <div className="bg-gray-800 rounded-lg p-3">
              <div className="text-2xl font-bold text-red-400">Non-African</div>
              <div className="text-xs text-gray-400">Auto-Blocked (24h)</div>
            </div>
            <div className="bg-gray-800 rounded-lg p-3">
              <div className="text-2xl font-bold text-yellow-400">Classified</div>
              <div className="text-xs text-gray-400">/api/classified-data</div>
            </div>
          </div>
        </div>
      </main>

      {/* Footer */}
      <footer className="bg-gray-800 text-gray-400 py-6 mt-12">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
          <p>© 2024 Uganda Insights (Sentinel Edition). Economic Intelligence for the Pearl of Africa.</p>
          <p className="text-sm mt-2">Data Source: Uganda Bureau of Statistics (UBOS)</p>
        </div>
      </footer>
    </div>
  );
}

// Stat Card Component
function StatCard({ 
  title, 
  value, 
  change, 
  subtitle,
  icon: Icon, 
  color 
}: {
  title: string;
  value: string;
  change?: string;
  subtitle?: string;
  icon: any;
  color: string;
}) {
  const colorClasses = {
    red: 'bg-red-50 text-red-600',
    orange: 'bg-orange-50 text-orange-600',
    green: 'bg-green-50 text-green-600',
    blue: 'bg-blue-50 text-blue-600',
  };

  const numericChange = parseFloat(change || '0');

  return (
    <div className="bg-white rounded-xl shadow-sm p-6">
      <div className="flex items-center justify-between mb-4">
        <div className={`p-3 rounded-lg ${colorClasses[color as keyof typeof colorClasses]}`}>
          <Icon className="w-6 h-6" />
        </div>
        {change !== undefined && (
          <div className={`flex items-center text-sm font-medium ${
            numericChange > 0 ? 'text-green-600' : numericChange < 0 ? 'text-red-600' : 'text-gray-600'
          }`}>
            {numericChange > 0 ? <ArrowUpRight className="w-4 h-4" /> : 
             numericChange < 0 ? <ArrowDownRight className="w-4 h-4" /> : null}
            {Math.abs(numericChange)}%
          </div>
        )}
      </div>
      <h3 className="text-gray-600 text-sm font-medium">{title}</h3>
      <p className="text-2xl font-bold text-gray-800 mt-1">{value}</p>
      {subtitle && <p className="text-xs text-gray-500 mt-1">{subtitle}</p>}
    </div>
  );
}
