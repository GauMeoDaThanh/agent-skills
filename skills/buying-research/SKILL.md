---
name: buying-research
description: >-
  Researches product purchases by cross-checking real user feedback from voz.vn
  and Reddit against the user's stated budget, local Vietnam pricing, and
  availability. Compares shortlisted options with pros, cons, product images,
  and a justified Best P/P (price-to-performance) recommendation. Use whenever
  the user wants buying advice, product comparisons, or asks what to buy with
  a budget (e.g., "mua", "nên mua", "tư vấn mua", "tầm giá", "budget", "best
  p/p", "so sánh trước khi mua", "check voz/reddit"). Always write the final
  response to the user in Vietnamese.
---

# Buying Research (voz.vn + Reddit)

Follow this workflow to deliver grounded, practical buying advice combining
**voz.vn** (Vietnamese market pricing, warranty, local durability, Shopee/retail
feedback) and **Reddit** (long-term ownership reviews, technical measurements,
known defects, global alternatives).

> **Language rule:** This skill is written in English, but **always write your
> final reply to the user in natural Vietnamese**.

## Steps

### 1. Capture Requirements & Budget
Extract from the user's message:
- Product category / specific candidate models (if any)
- Budget range (usually in VND; convert roughly to USD when querying Reddit)
- Primary use case & must-have constraints (size, wireless, warranty, ecosystem, gaming/work)

If either the **product category** or **budget** is completely missing, ask one
concise question in Vietnamese before running heavy research. If the user gave
enough context, proceed immediately.

### 2. Search `voz.vn`, `reddit.com`, and Local Pricing in Parallel
Batch independent `search_web` calls in the same turn:
1. **`voz.vn` (local consensus & VN pricing):**
   - Search with `domain: "voz.vn"` using Vietnamese keywords (e.g., `<category> tầm giá <budget> nên mua`, `<model> đánh giá p/p`, `<model> lỗi`).
2. **`reddit.com` (long-term feedback & technical depth):**
   - Search with `domain: "reddit.com"` using English keywords (e.g., `best <category> under $<usd> 2025 2026`, `<model> long term review issues`, `<modelA> vs <modelB>`).
3. **Current Vietnam street price & availability:**
   - Run a quick `search_web` query for real VN retail/street prices so picks fit the user's actual budget locally (not just US MSRP).
4. **Anti-bot / Cloudflare handling:**
   - Prefer `search_web` first. Only use the `browser` subagent when you need to inspect a specific live product/review page or capture a real product image.
   - Both `voz.vn` and `reddit.com` can trigger Cloudflare or login walls. **Never** bypass CAPTCHAs or bot challenges—if blocked, stop inspecting that page, note it briefly, and rely on accessible search results or ask the user to paste/screenshot the thread if needed.

### 3. Cross-Check & Shortlist (3–5 Options)
Filter candidates strictly:
- Keep **3–5 realistic options** actually available in Vietnam within (or very close to) the budget.
- Drop obsolete models, hype-only picks without owner consensus, or models plagued by severe unresolved QC defects.
- Explicitly synthesize **both** sources for each pick:
  - What **voz** highlights (VN price, shop/warranty experience, local preference, common clones/fakes to avoid)
  - What **Reddit** highlights (technical measurements, multi-month durability, firmware/driver quirks, repairability)
- Label recurring flaws clearly rather than repeating marketing specs.

### 4. Gather Real Product Images
Include a real visual image for each shortlisted product:
- Locate verified official manufacturer/product images or clean reputable retailer/review pages (using `browser` inspection or direct download of verified image assets from official sources).
- When saving local image files to embed in chat/artifacts, save them inside the current conversation's artifact directory (`<appDataDir>\brain\<conversation-id>\product_images\`) and embed using absolute paths (`![Model Name](file:///...)` with forward slashes on Windows).
- **Strict honesty rules:**
  - **Never** invent, guess, or fabricate image URLs.
  - **Never** use AI-generated images (`image-generator`) to pretend to represent a real commercial SKU.
  - **Never** bypass hotlink protection or anti-bot gates to scrape images.
  - If a verified image cannot be obtained cleanly for a specific item, explicitly say so in Vietnamese and link the official product page instead.

### 5. Select the Best P/P Winner
Always commit to a clear recommendation instead of hedging:
- **Best P/P (Chốt kèo ngon nhất):** The single strongest performance/durability-per-VND pick, with concrete reasons why it beats the runner-ups.
- Optionally add **Best Budget (Tiết kiệm nhất)** and **Cố thêm chút (Worth Stretching For)** when there is a meaningful tier jump (e.g., +15–25% budget unlocks a major upgrade).

### 6. Format the Final Reply (in Vietnamese)
Use this clean, scannable layout:
1. **Tóm tắt nhu cầu & tầm giá** (1–2 lines)
2. **Bảng so sánh nhanh** (`Mẫu` | `Giá tham khảo VN` | `Điểm mạnh chính` | `Điểm yếu chính` | `Đánh giá`)
3. **Chi tiết từng lựa chọn** (3–5 items):
   - **Real product image** (embedded verified image, or note + official link if unavailable)
   - **Điểm mạnh / Điểm yếu**
   - **Góc nhìn từ voz** & **Góc nhìn từ Reddit** (with real source URLs from tool output)
4. **Chốt kèo Best P/P & lý do chọn** (+ optional *Tiết kiệm nhất* / *Cố thêm chút*)
5. **Lưu ý khi mua tại Việt Nam** (exact variant/revision to pick, fake/gray-market traps, warranty tips)

## Verification Checklist
Before sending the final answer, confirm:
- [ ] Both `voz.vn` and `reddit.com` were searched (and any blocked/unavailable source is stated honestly).
- [ ] Every price, pro/con, image, and URL came directly from tool output in this session—nothing fabricated.
- [ ] No AI-generated mockup is passed off as a real product photo.
- [ ] Best P/P winner is clearly named with concrete reasoning tied to the user's budget.
- [ ] The entire final response is written in natural Vietnamese.
