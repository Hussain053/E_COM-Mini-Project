# Elegance Perfumes

Static perfume storefront with:
- Supabase auth
- cart and checkout flow
- GPay QR payment proof upload
- admin approval and rejection
- customer order history

## Files You Need

- `index.html`: storefront
- `login.html`: login and register
- `checkout.html`: payment proof submission
- `orders.html`: customer previous orders
- `admin.html`: admin approval panel
- `config.js`: frontend config used by every page
- `supabase-setup.sql`: database, storage, and policy setup

## Before You Deploy

1. Open `supabase-setup.sql` in the Supabase SQL editor and run it.
2. In `supabase-setup.sql`, replace the placeholder admin email with your real admin email.
3. In `config.js`, confirm these values:

```js
window.APP_CONFIG = {
  SUPABASE_URL: "https://your-project-ref.supabase.co",
  SUPABASE_ANON_KEY: "your-supabase-anon-key",
  GPAY_UPI_ID: "your-upi-id@bank"
};
```

## GitHub Pages Deploy

1. Create a GitHub repository and push all project files.
2. Make sure `config.js` is included in the repo.
3. In GitHub, go to `Settings` -> `Pages`.
4. Under `Build and deployment`, choose:
   - `Source`: `Deploy from a branch`
   - `Branch`: `main` or your default branch
   - `Folder`: `/ (root)`
5. Save and wait for GitHub Pages to publish.

Your site URL will look like one of these:
- `https://yourusername.github.io/`
- `https://yourusername.github.io/repository-name/`

## Supabase Auth Settings For GitHub Pages

In Supabase:

1. Open `Authentication` -> `URL Configuration`
2. Add your production site URL as the `Site URL`
3. Add redirect URLs for both local and GitHub Pages

Examples:

```text
http://127.0.0.1:5500/index.html
http://localhost:5500/index.html
https://yourusername.github.io/repository-name/index.html
```

If you use Google login, this redirect URL step is required.

## Important Note About Env Files

This project is a static frontend. That means a real private `.env` file cannot stay secret in the browser.

Use:
- `config.js` for live frontend values
- `config.example.js` as a template
- `.env.example` only as reference for what values exist

This is okay for Supabase `anon` keys, as long as your Row Level Security policies are correct.

## Local Testing

You should run the site with a local server instead of opening the HTML files directly.

Examples:

```bash
python -m http.server 5500
```

Then open:

```text
http://localhost:5500/index.html
```

## Final Checklist

- `supabase-setup.sql` has been run
- admin email has been updated
- `config.js` has your real Supabase URL
- `config.js` has your real Supabase anon key
- `config.js` has your real GPay UPI ID
- Supabase redirect URLs include your GitHub Pages URL
- GitHub Pages is enabled

## Notes

- Product images are loaded from external URLs, so those image hosts must stay available.
- The site uses relative page links, which works well on GitHub Pages.
- Google OAuth redirect handling was updated to work better from a GitHub Pages repo path.
