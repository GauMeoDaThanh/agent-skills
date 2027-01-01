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
- Primary use case & must-have constraints (e.g., size/fit, material, capacity, compatibility, warranty, intended use)

If either the **product category** or **budget** is completely missing, ask one
concise question in Vietnamese before running heavy research. If the user gave
enough context, proceed immediately.

### 2. Search `voz.vn`, `reddit.com`, and Local Pricing in Parallel
Batch focused web search calls in the same turn—split queries by intent
instead of using a single vague query:

1. **`voz.vn` (local consensus, defect reports & VN context):**
   Search `voz.vn` with separate focused Vietnamese queries:
   - `site:voz.vn <category or model> đánh giá`
   - `site:voz.vn <category or model> lỗi`
   - `site:voz.vn <category or model> nên mua`
   *(Prefer concise queries per call so QC/defect threads surface cleanly.)*
2. **`reddit.com` (long-term feedback & technical depth):**
   Search `reddit.com` with focused English queries:
   - `site:reddit.com best <category> under $<usd> 2025 2026`
   - `site:reddit.com <model> long term review issues`
   - `site:reddit.com <modelA> vs <modelB>`
3. **Current Vietnam street price & availability:**
   - Query `<model> giá` (Vietnam retail/street prices) so picks actually fit the stated VND budget locally (not just US MSRP).
4. **Recency & date tracking:**
   - Prioritize discussions and prices from the **last 12 months**.
   - Record the **date or year of each source** when available (product versions, quality, and prices shift over time).
5. **Direct `voz.vn` browsing, Cloudflare handoff & strict source honesty:**
   - Only attribute feedback to **"voz"** when the returned URL is genuinely on `voz.vn`. Search engines sometimes ignore domain filters and return other sites or unattributed summaries—never label those as voz feedback.
   - When web search returns zero genuine `voz.vn` URLs (or when checking live VN buy/sell listings and recent thread replies) **and your runtime has an interactive browser tool**, open `https://voz.vn/search/` or relevant `voz.vn/t/...` threads directly in **a single browser session/tab** and reuse that verified tab for follow-up `voz.vn` checks instead of opening parallel tabs.
     - *(In Antigravity, delegate to the `browser` subagent with `Model: "flash"`, pause cleanly on Cloudflare/login, and resume the same `conversationId` via `send_message` once the user finishes verifying.)*
   - **If your runtime has no interactive browser tool** (e.g., CLI-only environments), skip direct browsing and list key thread links for the user to paste or screenshot.
   - **Never** click through, wait out, or bypass Cloudflare, CAPTCHAs, login walls, or anti-bot challenges. Always pause immediately and ask the user to complete verification or log in directly in the visible browser pane.
   - When summarizing **used/marketplace** threads on `voz.vn`:
     - Track **Post #1 last-edited date vs. latest reply date**.
     - Separate **sold/struck-through** items (`DONE`/`SOLD`/`BAY`/`<s>`) from active stock.
     - Compare **apples-to-apples** (matching configuration/variant, included accessories, condition, and remaining warranty—e.g., base/unbundled unit vs. full bundle).
     - Compare the used price against **current new retail price + warranty** (flag deals where used saves too little—e.g., <15%—relative to buying new with full warranty).
     - **Never** copy personal phone numbers, Zalo IDs, Facebook links, or other private contact info into the reply.
   - If a user declines verification or an important `voz.vn` / Reddit thread still cannot be opened, include its **exact link** in the final reply and invite the user to paste the text or share screenshots.
   - Also use the interactive browser (when available) to inspect a specific live product/review page or capture a real product image.

### 3. Cross-Check & Shortlist (3–5 Options)
Filter candidates strictly:
- Keep **3–5 realistic options** actually available in Vietnam within (or very close to) the budget.
- Drop obsolete models, hype-only picks without owner consensus, or items plagued by severe unresolved quality defects.
- Explicitly separate and synthesize **both** sources for each pick:
  - What **voz** highlights *(only if actual `voz.vn` results/user-pasted content are present)*: VN price, shop/warranty experience, local availability, common fakes/low-quality variants to avoid
  - What **Reddit** highlights: long-term durability, real-world testing, recurring flaws or maintenance quirks, overall value vs. alternatives
- Label recurring flaws clearly rather than repeating marketing specs.

### 4. Gather Real Product Images
Include a real visual image for each shortlisted product:
- Locate verified official manufacturer/product images or clean reputable retailer/review pages (using browser inspection or direct download of verified image assets from official sources).
- When saving local image files to embed in chat/artifacts, save them inside the current conversation's artifact directory (e.g., `<appDataDir>\brain\<conversation-id>\product_images\`) and embed using absolute paths (`![Model Name](file:///...)` with forward slashes on Windows).
- **Strict honesty rules:**
  - **Never** invent, guess, or fabricate image URLs.
  - **Never** use AI-generated images to pretend to represent a real commercial SKU.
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
   - **Góc nhìn từ voz** *(chỉ ghi khi có nguồn `voz.vn` thật hoặc nội dung bạn gửi; nếu không lấy được thì nói rõ)* & **Góc nhìn từ Reddit** — kèm **link nguồn và ngày/năm** của từng nguồn nếu có
4. **Chốt kèo Best P/P & lý do chọn** (+ optional *Tiết kiệm nhất* / *Cố thêm chút*)
5. **Lưu ý khi mua tại Việt Nam** (exact variant/size/version to pick, new vs. used value gap, counterfeit/gray-market traps, warranty/return tips)
6. **Thread cần bổ sung (nếu có):** liệt kê link các thread `voz.vn` / Reddit quan trọng nhưng không mở được để người dùng tự xem và dán nội dung nếu muốn phân tích sâu hơn.

## Verification Checklist
Before sending the final answer, confirm:
- [ ] Split queries were run for `voz.vn` (`đánh giá`, `lỗi`, `nên mua`), `reddit.com`, and VN street prices (`<model> giá`).
- [ ] Sources from the last 12 months were prioritized, and dates/years are noted when available.
- [ ] Only genuinely returned `voz.vn` URLs (via web search or verified browser session) or user-provided content are labeled as voz feedback; when search misses `voz.vn`, the single-tab browser workflow (if available) or link fallback was used without bypassing Cloudflare/login.
- [ ] No personal phone numbers, Zalo IDs, Facebook links, or private contact info from marketplace threads were copied into the reply; sold items, variant/bundle differences, and used-vs-new price/warranty gaps are clearly flagged.
- [ ] Every price, pro/con, image, and URL came directly from tool output in this session—nothing fabricated.
- [ ] No AI-generated mockup is passed off as a real product photo.
- [ ] Best P/P winner is clearly named with concrete reasoning tied to the user's budget.
- [ ] The entire final response is written in natural Vietnamese.
