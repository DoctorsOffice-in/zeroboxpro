-- ZEROBOX Database Schema
-- Run this in your Supabase SQL editor

-- Users table (extends NextAuth)
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  name TEXT,
  image TEXT,
  plan TEXT DEFAULT 'free' CHECK (plan IN ('free', 'pro')),
  razorpay_subscription_id TEXT,
  plan_expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Rules table: user-defined sender rules
CREATE TABLE IF NOT EXISTS rules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  domain TEXT NOT NULL,           -- e.g. "amazon.com"
  action TEXT NOT NULL CHECK (action IN ('move', 'remove', 'keep')),
  folder TEXT,                    -- e.g. "Shopping/Amazon" (used when action = move)
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Scan results cache: last scan per user
CREATE TABLE IF NOT EXISTS scan_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  sender_email TEXT NOT NULL,
  sender_name TEXT,
  email_count INTEGER NOT NULL DEFAULT 0,
  ai_action TEXT NOT NULL CHECK (ai_action IN ('remove', 'move', 'keep')),
  user_action TEXT CHECK (user_action IN ('remove', 'move', 'keep')),
  scanned_at TIMESTAMPTZ DEFAULT NOW()
);

-- Usage tracking: monthly action limits
CREATE TABLE IF NOT EXISTS usage (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  action_type TEXT NOT NULL,      -- 'scan', 'move', 'remove', 'keep'
  count INTEGER DEFAULT 0,
  month TEXT NOT NULL,            -- format: "YYYY-MM"
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, action_type, month)
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_scan_results_user_id ON scan_results(user_id);
CREATE INDEX IF NOT EXISTS idx_rules_user_id ON rules(user_id);
CREATE INDEX IF NOT EXISTS idx_usage_user_id_month ON usage(user_id, month);

-- RLS Policies (Row Level Security)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE scan_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE usage ENABLE ROW LEVEL SECURITY;

-- Users can only read/update their own data
CREATE POLICY "Users own data" ON users FOR ALL USING (email = current_user);

-- Rules: users manage their own
CREATE POLICY "Users manage own rules" ON rules FOR ALL USING (
  user_id = (SELECT id FROM users WHERE email = auth.jwt()->>'email')
);

-- Scan results: users see their own
CREATE POLICY "Users see own scans" ON scan_results FOR ALL USING (
  user_id = (SELECT id FROM users WHERE email = auth.jwt()->>'email')
);

-- Usage: users see their own
CREATE POLICY "Users see own usage" ON usage FOR ALL USING (
  user_id = (SELECT id FROM users WHERE email = auth.jwt()->>'email')
);
