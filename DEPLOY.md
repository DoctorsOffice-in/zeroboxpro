# ZEROBOX — Deployment Guide

## Local Development

```bash
# 1. Install deps
npm install

# 2. Set up env
cp .env.example .env.local
# Fill in all values

# 3. Run Supabase schema
# Go to Supabase > SQL Editor > paste contents of supabase/schema.sql

# 4. Start dev server
npm run dev
# Visit http://localhost:3000
```

---

## Deploy to Vercel + Supabase

### Supabase Setup
1. Create project at https://supabase.com
2. Go to SQL Editor → run `supabase/schema.sql`
3. Copy: Project URL, anon key, service_role key

### Google Cloud Setup
1. https://console.cloud.google.com → New Project
2. APIs & Services → Enable **Gmail API**
3. OAuth consent screen → Add scopes:
   - `gmail.readonly`, `gmail.modify`, `gmail.labels`, `gmail.settings.basic`
4. Credentials → Create OAuth 2.0 Client ID (Web App)
5. Authorized redirect URIs:
   - `http://localhost:3000/api/auth/callback/google` (dev)
   - `https://your-app.vercel.app/api/auth/callback/google` (prod)

### Razorpay Setup
1. https://razorpay.com → Create account
2. Settings → API Keys → Generate test key
3. Copy Key ID + Secret

### Vercel Deploy
```bash
npm install -g vercel
vercel

# In Vercel dashboard, add Environment Variables:
# NEXTAUTH_URL = https://your-app.vercel.app
# NEXTAUTH_SECRET = (generate: openssl rand -base64 32)
# GOOGLE_CLIENT_ID
# GOOGLE_CLIENT_SECRET
# NEXT_PUBLIC_SUPABASE_URL
# NEXT_PUBLIC_SUPABASE_ANON_KEY
# SUPABASE_SERVICE_ROLE_KEY
# RAZORPAY_KEY_ID
# RAZORPAY_KEY_SECRET
# NEXT_PUBLIC_RAZORPAY_KEY_ID
```

---

## Architecture Summary

```
User → Google OAuth → NextAuth
                         ↓
                    Session (with Gmail access_token)
                         ↓
          /api/scan → Gmail API (fetch 30 days)
                         ↓
               Group by sender + count
                         ↓
            Rules Engine (DB rules → AI fallback)
                         ↓
              Dashboard Table (user reviews)
                         ↓
          /api/clean → Gmail API (delete/move/filter)
                         ↓
            Usage tracking → Supabase
```

## AI Decision Logic

```
count > 50  →  Remove  (bulk spam)
count > 20  →  Move    (newsletters, promos)
else        →  Keep    (real people, banks)

User rules override AI. Domain or exact email match.
```

## Free vs Pro
- Free: 50 move/remove actions per month
- Pro (₹299/mo): Unlimited, paid via Razorpay
- Payment verified server-side using HMAC signature

---

## Alternative: Railway + Supabase

```bash
# Install Railway CLI
npm install -g @railway/cli

# Login and deploy
railway login
railway init
railway up

# Add env vars in Railway dashboard (same as Vercel)
# Set custom domain or use railway.app subdomain
```
