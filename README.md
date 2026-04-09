# ZEROBOX — Inbox Cleaner AI MVP

## Quick Setup

### 1. Prerequisites
- Node.js 18+
- Supabase account
- Google Cloud Console project
- Razorpay account

### 2. Clone & Install
```bash
git clone <your-repo>
cd zerobox
npm install
```

### 3. Environment Variables
Copy `.env.example` to `.env.local` and fill in values:
```bash
cp .env.example .env.local
```

### 4. Supabase Setup
Run the SQL in `supabase/schema.sql` in your Supabase SQL editor.

### 5. Google OAuth Setup
1. Go to Google Cloud Console → APIs & Services → Credentials
2. Create OAuth 2.0 Client ID (Web Application)
3. Add authorized redirect URI: `http://localhost:3000/api/auth/callback/google`
4. Enable Gmail API in your project
5. Add scopes: `gmail.readonly`, `gmail.modify`, `gmail.labels`

### 6. Run Locally
```bash
npm run dev
```

### 7. Deploy to Vercel
```bash
npm install -g vercel
vercel
# Add all env vars in Vercel dashboard
```

## File Structure
```
/app
  /dashboard        → Main inbox cleaner UI
  /rules            → Custom rules management
  /pricing          → Pricing & upgrade page
  /api
    /scan           → Gmail scanning endpoint
    /clean          → Action execution endpoint
    /rules          → Rules CRUD
    /subscription   → Razorpay payment
/lib
  gmail.js          → Gmail API helpers
  rules.js          → Rules engine
  usage.js          → Usage tracking
/components
  Navbar.jsx        → Top navigation
  SenderTable.jsx   → Email sender table
  RulesForm.jsx     → Rules creation form
/supabase
  schema.sql        → Database schema
```
