# smosint

**Social Media OSINT — archive any public account.**

smosint is a web app that lets you download and archive the publicly available
photos and videos from a social media account in one click. Point it at a public
profile, and it bundles everything into a single ZIP file you can download or
have emailed to you.

Built for OSINT investigators, journalists, researchers, and anyone who needs
to preserve public content **before it disappears**.

---

## Why it exists

If you do any kind of online research, you know the problem: you find an account
full of relevant photos or videos, and a week later it's gone — deleted,
suspended, or set to private. Saving it all by hand is slow and painful.

smosint does it for you. It collects the public media from an account, packages
it neatly, and hands you a clean archive — fast, organized, and ready to keep.

---

## What you can do

- **Archive a whole account** — grab every public photo or video from a profile
  in one job.
- **Multi-platform** — Instagram, TikTok, Facebook, X, YouTube, and more
  (added platform by platform).
- **Pick exactly what you want** — preview the account and hand-select
  individual items, or
- **Filter automatically** — e.g. *"every video with #technology"*, a date
  range, photos only, or a minimum quality.
- **Choose your delivery**:
  - **Download here** — wait on the page and grab the ZIP when it's ready
    (nothing leaves until you click).
  - **Email me a link** — get a clean, professional email with a secure
    download link when your archive is done.
- **High quality** — media is saved at the best resolution publicly available.

---

## How it works (in plain terms)

1. **Enter an account** — paste a username or profile link and pick the platform.
2. **Choose what to grab** — everything, a filtered set, or hand-picked items.
3. **Pick delivery** — download on-site or by email.
4. **We do the work** — our cloud workers fetch the media in parallel and zip it
   up, so even large accounts finish quickly.
5. **You get your archive** — one ZIP, neatly organized.

---

## Pricing

Simple and fair — you pay for the **processing**, never for the content.

- **Free** — your first **20 items per account** are on us.
- **Pay as you go** — ~**$0.02 / photo** and ~**$0.05–0.10 / video** beyond the
  free tier.
- **Subscriptions** for power users:
  - **Hobby** — $9/mo
  - **Pro** — $29/mo (priority speed, filters, saved jobs)
  - **Investigator / Team** — $99/mo (high volume, API access, bulk jobs)

*(Pricing is indicative and may change.)*

---

## Responsible use

smosint only accesses **public, unauthenticated** content — it never logs into
accounts or bypasses privacy settings. It's built for legitimate archival,
research, and OSINT work.

- We **don't resell content** — copyright stays with its original owner.
- You are responsible for how you use the material you download, in line with
  applicable laws and the terms of the source platforms.
- Archives are **automatically deleted** from our servers after a short
  retention window for your privacy.

If you believe content was archived in error, contact us for removal.

---

## Project status

🚧 **In development.** Phase 1 (single-platform MVP) is being built on AWS.
See [`ARCHITECTURE.txt`](./ARCHITECTURE.txt) for the full system design and
[`infra/terraform`](./infra/terraform) for the deployable cloud infrastructure.

---

## Roadmap

- [ ] Phase 1 — MVP: one platform, on-site download
- [ ] Phase 2 — accounts, payments, preview/select, email delivery
- [ ] Phase 3 — autoscaling worker fleet, more platforms, resilience
- [ ] Phase 4 — subscriptions, team plans, public API

---

*smosint — preserve what matters, before it's gone.*
