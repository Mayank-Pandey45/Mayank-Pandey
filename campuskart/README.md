# CampusKart 🎓
**Your campus. Your marketplace.** A student-to-student marketplace DBMS project to buy, sell, and reunite lost belongings.

## Features
- Marketplace with search, category filters and price sorting
- Product detail view, saved items and purchase-request demo flow
- Create student listings with category, price, condition and pickup location
- Lost & Found community board with create-notice flow
- Responsive desktop and mobile UI
- Demo product data (clearly labelled); no real payments are processed
- PostgreSQL schema with relational constraints, indexes, enums and Row Level Security policies

## Tech stack
React 18 · Vite 6 · Lucide · Custom responsive CSS · PostgreSQL / Supabase-ready schema

## Run locally
```bash
npm install
npm run dev
```
Build check:
```bash
npm run build
```

## Database setup
1. Create a Supabase project (or PostgreSQL database).
2. Open SQL Editor and run `database/schema.sql`.
3. Configure Supabase Auth and require verified college email addresses before production use.
4. Add storage policies for listing/report images before enabling uploads.

## Database entities
- **profiles** — student accounts and campus identity
- **categories** — marketplace classification
- **listings** — items posted for sale
- **purchase_requests** — buyer-to-seller requests
- **orders** — accepted purchase records (offline campus meetup)
- **lost_found_reports** — lost/found notices
- **saved_listings** — student favourites
- **reviews** — post-transaction feedback

## Important project scope
This repository currently ships a frontend demo with in-memory sample data and a production-oriented SQL schema. Form submissions update the current browser session only. Authentication, persistent database CRUD, image uploads, messaging and payment processing require connecting a Supabase project and configuring environment variables. Never collect payment credentials in this demo.

## Demo listings
Minimalist watch ₹799 · iPhone clear case ₹199 · Scientific calculator ₹450 · Campus backpack ₹599 · Algorithms textbook ₹320 · Wireless headphones ₹999 · Study lamp ₹349 · Stationery set ₹150.

## Suggested DBMS viva topics
Primary/foreign keys, 1-to-many and many-to-many relationships, normalization, CHECK/UNIQUE constraints, indexes, aggregate queries, joins, transactions, RLS and access-control policies.
