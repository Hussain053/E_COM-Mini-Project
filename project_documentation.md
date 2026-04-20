# Elegance Perfumes Project Documentation

## 1. Project Overview

Elegance Perfumes is a static frontend ecommerce-style website built with plain HTML, CSS, and JavaScript, and powered by Supabase for backend features.

The project supports:
- product browsing
- search and price filtering
- cart management
- user authentication
- Google login
- checkout with GPay QR payment
- payment screenshot upload
- admin approval and rejection flow
- customer order history

This project is not built with React, Node.js, or a custom backend server. It is a static multi-page frontend application that uses Supabase as Backend-as-a-Service.

## 2. Main Technologies Used

### Frontend
- HTML
- CSS
- Vanilla JavaScript

### Backend / Platform
- Supabase Auth
- Supabase Database
- Supabase Storage
- Supabase Row Level Security (RLS)

### External Services
- Google Fonts
- QR generation service: `https://api.qrserver.com/v1/create-qr-code/`
- Google OAuth through Supabase

## 3. Project Structure

### Core Pages
- `index.html`
  - home page
  - product listing
  - cart logic
  - checkout handoff

- `login.html`
  - user login
  - user registration
  - CAPTCHA validation
  - Google sign-in

- `checkout.html`
  - order summary
  - dynamic UPI QR code generation
  - payment proof upload
  - Supabase Storage upload
  - order submission insert

- `orders.html`
  - customer can view previous orders
  - customer can track approval/rejection status
  - customer can see admin review notes

- `admin.html`
  - admin login entry
  - admin order review dashboard
  - screenshot preview
  - approve/reject actions

### Configuration / Setup Files
- `config.js`
  - live frontend configuration
  - Supabase URL
  - Supabase anon key
  - GPay UPI ID

- `config.example.js`
  - example config template

- `.env.example`
  - reference only

- `supabase-setup.sql`
  - database tables
  - storage bucket
  - RLS policies
  - admin access setup

- `README.md`
  - GitHub Pages deployment instructions

- `.gitignore`
  - ignores local-only and editor files

## 4. Architecture Summary

This application follows a frontend-first architecture:

1. The browser renders static HTML pages.
2. JavaScript handles UI interactions and page logic.
3. Supabase provides:
   - authentication
   - database reads and writes
   - storage for uploaded screenshots
   - access control using RLS

There is no custom server between the frontend and Supabase.

## 5. Functional Modules

### 5.1 Product Catalog
The home page shows a catalog of perfume products.

Each product includes:
- product name
- price
- image
- category tag
- add to cart button

Products are currently hardcoded directly in `index.html`.

### 5.2 Search and Filtering
Users can:
- search products by name
- filter products by price range

Filtering is done in the browser using JavaScript and the product card dataset values.

### 5.3 Cart System
Cart functionality is managed in `index.html`.

Cart features:
- add item
- remove item
- increase quantity
- decrease quantity
- total calculation
- cart badge count
- drawer-based cart UI

Cart data is stored in:
- `localStorage` key: `ep_cart`

This allows cart persistence across refreshes.

### 5.4 Checkout Draft
When the user clicks checkout, the app creates a draft object and saves it in:
- `localStorage` key: `ep_checkout_draft`

This draft includes:
- items
- total
- created time

The checkout page reads this draft to display the correct order and generate the payment QR.

## 6. Authentication System

Authentication is handled by Supabase Auth.

### Supported Auth Methods
- email + password sign up
- email + password sign in
- Google OAuth login

### Login Page Features
The `login.html` page includes:
- login tab
- register tab
- CAPTCHA validation
- password strength UI
- Google login button

### Session Handling
Every major page checks for the current Supabase session.

If a session exists:
- the user is treated as authenticated
- user-specific UI is shown

If a session does not exist:
- protected pages redirect to `login.html`

### Auth State Usage
The site uses the authenticated user to:
- allow cart checkout
- save order submission under the correct user
- allow customer to view only their own orders
- check whether the signed-in user is an admin

## 7. Payment Flow

### 7.1 Payment Method Used
This project uses a manual payment verification method with GPay / UPI QR.

It does not use:
- Stripe
- Razorpay
- PhonePe API
- automatic payment verification APIs

### 7.2 How the QR is Generated
The QR is generated dynamically on `checkout.html`.

The flow:
1. Cart total is calculated in `index.html`
2. Checkout draft is saved in `localStorage`
3. `checkout.html` reads the total
4. A UPI payment URL is created
5. The QR code image API converts that UPI URL into a QR code

The UPI payment URL includes:
- payee UPI ID
- merchant name
- order amount
- currency
- payment note

Example UPI format:

```text
upi://pay?pa=UPI_ID&pn=Elegance Perfumes&am=TOTAL&cu=INR&tn=Perfume Order
```

The important part is:
- `am=TOTAL`

This is how the scanner QR is generated according to the price.

### 7.3 Payment Submission Flow
After scanning the QR and completing payment:
- customer uploads a screenshot of the payment confirmation
- screenshot is uploaded to Supabase Storage
- order record is inserted into Supabase Database
- order status starts as `pending`

### 7.4 Why This Approach Was Used
This approach is simpler for:
- static hosting
- low-complexity projects
- manual verification
- no payment gateway backend required

## 8. Database Design

Database setup is defined in `supabase-setup.sql`.

### 8.1 `payment_submissions` Table
This is the main business table.

It stores:
- `id`
- `user_id`
- `customer_name`
- `customer_email`
- `customer_phone`
- `upi_transaction_id`
- `note`
- `amount`
- `currency`
- `cart_items`
- `screenshot_path`
- `screenshot_filename`
- `status`
- `created_at`
- `admin_note`
- `reviewed_at`
- `reviewed_by`

### Purpose
This table is used to:
- store customer payment submissions
- track order review state
- store admin review notes
- power both customer and admin dashboards

### 8.2 `admin_users` Table
This table stores emails of users who are allowed to use the admin panel.

Fields:
- `admin_email`
- `created_at`

### Purpose
This table is used to:
- determine whether a signed-in user is an admin
- restrict access to `admin.html`

## 9. Storage Design

Supabase Storage bucket used:
- `payment-proofs`

### What is stored there
- uploaded screenshots of GPay / UPI payment proof

### File organization
Files are stored under the user ID folder path:

```text
<user_id>/<timestamp>-<filename>
```

This helps:
- organize files per user
- support storage access policies

## 10. Row Level Security (RLS)

RLS is the most important security layer in this project.

### Customer permissions
Customers can:
- insert only their own payment submissions
- view only their own payment submissions
- upload only their own payment screenshots
- view only their own screenshots

### Admin permissions
Admins can:
- view all payment submissions
- update any payment submission
- view all uploaded payment proof files

### Why RLS matters
Because this is a frontend-only project, the browser can directly call Supabase APIs.

That means:
- frontend code is visible
- requests can be inspected
- anon key is public

So security depends on correct RLS policies.

## 11. Admin Workflow

### Access Control
Admins use the same auth system as customers.

When an authenticated user opens `admin.html`:
1. the page checks session
2. it queries `admin_users`
3. if email exists there, access is allowed
4. otherwise admin view is denied

### Admin Features
The admin page supports:
- loading all payment submissions
- filtering by status
- searching by customer or order details
- viewing uploaded screenshots
- approving an order
- rejecting an order
- writing admin notes

### Status Values
The `status` field currently uses:
- `pending`
- `approved`
- `rejected`

### Review Metadata
When admin takes action, the system updates:
- `status`
- `admin_note`
- `reviewed_at`
- `reviewed_by`

## 12. Customer Order Tracking

The `orders.html` page lets customers see:
- previous orders
- payment status
- transaction ID
- customer note
- admin review note
- review timestamp

This page reads from the same `payment_submissions` table.

The customer only sees their own records because of RLS.

## 13. Local Storage Usage

The project uses `localStorage` for browser-side temporary state.

### Keys used
- `ep_cart`
  - current cart items

- `ep_checkout_draft`
  - current checkout draft before submission

### Why localStorage is used
- simple persistence
- no backend cart table needed
- works well for static frontend architecture

### Limitation
Local storage is browser-specific.
If a user changes browser or device:
- cart data will not follow them

## 14. Configuration Model

Shared frontend configuration is stored in:
- `config.js`

Fields:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `GPAY_UPI_ID`

### Why shared config was added
Originally the same values were repeated in multiple HTML files.

Now configuration is centralized so:
- updates are easier
- GitHub Pages deployment is cleaner
- maintenance is simpler

### Important Security Note
`config.js` is public in the browser.

That is acceptable for:
- Supabase anon key

That is not acceptable for:
- service role keys
- admin secrets
- private API keys

Never place private backend secrets in frontend files.

## 15. Deployment Model

The project is designed for static hosting, especially:
- GitHub Pages

### Hosting characteristics
- no Node server required
- no build system required
- plain HTML pages served directly

### Deploy requirements
- push all project files to GitHub
- enable GitHub Pages
- keep `config.js` in repo
- set Supabase Auth redirect URLs correctly

## 16. GitHub Pages Considerations

### Relative Links
The site uses relative links such as:
- `index.html`
- `login.html`
- `checkout.html`
- `orders.html`
- `admin.html`

This is good for GitHub Pages.

### Google OAuth Redirect Fix
Google OAuth redirect logic was updated to build the redirect using the current folder path.

This is important because GitHub Pages can be hosted under:

```text
https://username.github.io/repository-name/
```

instead of the domain root.

## 17. Security Considerations

### Safe parts of current design
- UPI PIN/password is never collected by the website
- user login passwords are handled by Supabase Auth
- uploaded screenshots are access-controlled through storage policies
- admin access is restricted by database-driven email allowlist

### Risks to keep in mind
- weak or incorrect RLS can expose data
- frontend code is public
- payment screenshot may contain sensitive personal info
- external image URLs may change or break
- fake/phishing copies of the site can still trick users

### Best Practices
- never expose Supabase service role key
- keep RLS enabled
- use HTTPS
- verify redirect URLs in Supabase Auth
- review admin email list carefully
- consider sanitizing customer-uploaded content and reviewing future feature additions for XSS

## 18. Limitations of Current Project

### Technical limitations
- products are hardcoded in HTML
- no backend order fulfillment system
- no automatic payment confirmation
- no real shipping workflow
- no inventory management
- cart is not synced across devices
- no email notifications

### Operational limitations
- admin must manually verify screenshots
- customer can upload fake screenshot attempts
- payment proof review depends on human action

## 19. Future Improvement Ideas

### Backend / Data
- move product catalog into Supabase table
- create an orders table separate from payment submissions
- add shipment tracking status
- add customer addresses

### Payments
- integrate real payment gateway
- auto-verify payments instead of screenshot proof
- generate invoice numbers

### UX
- add customer profile page
- add success redirect to `orders.html`
- improve mobile polish further
- add toast notifications and order timeline

### Admin
- add admin analytics dashboard
- add bulk status actions
- add screenshot zoom and download
- add date filters and export

## 20. End-to-End User Journey

### Customer Journey
1. User opens home page
2. User signs in or registers
3. User adds perfumes to cart
4. User opens checkout
5. QR is generated based on cart total
6. User pays in GPay
7. User uploads payment screenshot
8. Submission is saved with `pending` status
9. User checks `My Orders`
10. User later sees `approved` or `rejected`

### Admin Journey
1. Admin signs in
2. Admin opens `admin.html`
3. Admin system checks `admin_users`
4. Admin sees pending submissions
5. Admin opens screenshot proof
6. Admin writes note
7. Admin approves or rejects
8. Customer sees updated status in `My Orders`

## 21. APIs and Browser Features Used

### Supabase APIs
- `auth.getSession()`
- `auth.signInWithPassword()`
- `auth.signUp()`
- `auth.signOut()`
- `auth.signInWithOAuth()`
- `storage.from(...).upload()`
- `storage.from(...).createSignedUrl()`
- `from(...).select()`
- `from(...).insert()`
- `from(...).update()`

### Browser APIs
- `localStorage`
- `URL.createObjectURL()`
- file input upload
- DOM manipulation

### QR API
- QR code image generation via remote QR service using encoded UPI URL

## 22. File-Level Responsibility Summary

### `index.html`
- product catalog UI
- cart logic
- cart persistence
- checkout routing
- auth-aware nav state

### `login.html`
- user authentication
- CAPTCHA logic
- password strength UI
- Google OAuth login

### `checkout.html`
- checkout draft loading
- QR generation from amount
- screenshot preview
- proof upload
- payment submission insert

### `orders.html`
- customer order history
- status and review note visibility

### `admin.html`
- admin-only dashboard
- proof review workflow
- approve/reject action handling

### `config.js`
- shared runtime config for frontend

### `supabase-setup.sql`
- tables
- storage bucket
- policies
- admin access seed

## 23. Team Handover Notes

When sharing this project with team members, they should know:

- this is a static frontend app, not a server app
- Supabase is the backend
- security depends on RLS
- payment verification is manual
- `config.js` is the main place for runtime values
- `supabase-setup.sql` must be run before the app works fully
- GitHub Pages deployment requires proper Supabase redirect URLs

## 24. Recommended Team Workflow

### For frontend updates
- edit page HTML/CSS/JS directly
- test page navigation
- test login flow

### For backend updates
- update `supabase-setup.sql`
- rerun SQL changes carefully in Supabase
- verify policies still work

### For deployment updates
- update `config.js`
- push to GitHub
- verify GitHub Pages deployment
- verify Supabase redirect URLs

## 25. Conclusion

Elegance Perfumes is a lightweight, production-style static web application using Supabase for real backend capabilities.

Its biggest strengths are:
- simple architecture
- easy hosting
- working auth and admin roles
- real order review workflow
- low infrastructure complexity

Its current model is best suited for:
- demos
- student / assignment projects
- MVPs
- low-volume manual verification businesses

For scaling further, the next major step would be moving from screenshot-based manual payment verification to a real payment gateway or a more formal backend order system.
