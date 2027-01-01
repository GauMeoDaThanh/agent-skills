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
Batch focused `search_web` calls in the same turn—split queries by intent
instead of using a single vague query:

1. **`voz.vn` (local consensus, defect reports & VN context):**
   Use `domain: "voz.vn"` with separate focused Vietnamese queries:
   - `site:voz.vn <category or model> đánh giá`
   - `site:voz.vn <category or model> lỗi`
   - `site:voz.vn <category or model> nên mua`
   *(Prefer concise queries per call so QC/defect threads surface cleanly.)*
2. **`reddit.com` (long-term feedback & technical depth):**
   Use `domain: "reddit.com"` with focused English queries:
   - `site:reddit.com best <category> under $<usd> 2025 2026`
   - `site:reddit.com <model> long term review issues`
   - `site:reddit.com <modelA> vs <modelB>`
3. **Current Vietnam street price & availability:**
   - Query `<model> giá` (Vietnam retail/street prices) so picks actually fit the stated VND budget locally (not just US MSRP).
4. **Recency & date tracking:**
   - Prioritize discussions and prices from the **last 12 months**.
   - Record the **date or year of each source** when available (electronics revisions and prices shift quickly).
5. **Direct `voz.vn` browsing, Cloudflare handoff & strict source honesty:**
   - Only attribute feedback to **"voz"** when the returned URL is genuinely on `voz.vn`. Search engines sometimes ignore `domain: "voz.vn"` and return other sites or unattributed summaries—never label those as voz feedback.
   - When `search_web` returns zero genuine `voz.vn` URLs (or when checking live VN buy/sell listings and recent thread replies), **launch the `browser` subagent** (with `Model: "flash"`) to open `https://voz.vn/search/` and relevant `voz.vn/t/...` threads directly. (Direct thread URLs often load cleanly; `voz.vn/search/` may trigger a Cloudflare check.)
   - **Never** click through, wait out, or bypass Cloudflare, CAPTCHAs, login walls, or anti-bot challenges. Instruct the `browser` subagent to **pause immediately** if one appears and report the exact paused URL; then ask the user to complete verification or log in directly in the visible browser pane.
   - Once the user finishes verification, **resume the same `browser` subagent** via `send_message` on its existing `conversationId` (do not start a new subagent) so it continues directly on the verified tab.
   - When summarizing `voz.vn` marketplace threads: track **Post #1 last-edited date vs. latest reply date**, separate **sold/struck-through** items (`DONE`/`SOLD`/`BAY`/`<s>`) from active stock, flag **barebone vs. full RAM/SSD** total cost, and **never copy personal phone numbers, Zalo IDs, Facebook links, or other private contact info** into the reply.
   - If a user declines verification or an important `voz.vn` / Reddit thread still cannot be opened, include its **exact link** in the final reply and invite the user to paste the text or share screenshots.
   - Also use the `browser` subagent when inspecting a specific live product/review page or capturing a real product image.

### 3. Cross-Check & Shortlist (3–5 Options)
Filter candidates strictly:
- Keep **3–5 realistic options** actually available in Vietnam within (or very close to) the budget.
- Drop obsolete models, hype-only picks without owner consensus, or models plagued by severe unresolved QC defects.
- Explicitly separate and synthesize **both** sources for each pick:
  - What **voz** highlights *(only if actual `voz.vn` results/user-pasted content are present)*: VN price, shop/warranty experience, local preference, common clones/fakes to avoid
  - What **Reddit** highlights: technical measurements, multi-month durability, firmware/driver quirks, repairability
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
   - **Góc nhìn từ voz** *(chỉ ghi khi có nguồn `voz.vn` thật hoặc nội dung bạn gửi; nếu không lấy được thì nói rõ)* & **Góc nhìn từ Reddit** — kèm **link nguồn và ngày/năm** của từng nguồn nếu có
4. **Chốt kèo Best P/P & lý do chọn** (+ optional *Tiết kiệm nhất* / *Cố thêm chút*)
5. **Lưu ý khi mua tại Việt Nam** (exact variant/revision to pick, fake/gray-market traps, warranty tips)
6. **Thread cần bổ sung (nếu có):** liệt kê link các thread `voz.vn` / Reddit quan trọng nhưng không mở được để người dùng tự xem và dán nội dung nếu muốn phân tích sâu hơn.

## Verification Checklist
Before sending the final answer, confirm:
- [ ] Split queries were run for `voz.vn` (`đánh giá`, `lỗi`, `nên mua`), `reddit.com`, and VN street prices (`<model> giá`).
- [ ] Sources from the last 12 months were prioritized, and dates/years are noted when available.
- [ ] Only genuinely returned `voz.vn` URLs (via `search_web` or verified `browser` session) or user-provided content are labeled as voz feedback; when `search_web` misses `voz.vn`, the `browser` workflow was used (pausing cleanly for user verification if Cloudflare/login appeared).
- [ ] No personal phone numbers, Zalo IDs, Facebook links, or private contact info from marketplace threads were copied into the reply; barebone vs. full-build costs and sold items are clearly distinguished.
- [ ] Every price, pro/con, image, and URL came directly from tool output in this session—nothing fabricated.
- [ ] No AI-generated mockup is passed off as a real product photo.
- [ ] Best P/P winner is clearly named with concrete reasoning tied to the user's budget.
- [ ] The entire final response is written in natural Vietnamese.
