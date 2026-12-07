# Analytics Explorer – QA checklist

**Before you start**
- Use the same merchant and the same date range (e.g. Last 30 days) on Explorer and on the legacy analytics page.
- Rates: Explorer shows 1 decimal, legacy shows 2. Counts: legacy shortens them (12.3K). Treat this rounding as equal.
- **Result:** ✅ pass · ❌ bug · ⚠️ question · ⏭ not run

**Legacy column:**
- **=** must match legacy
- **≠ Cn** expected difference, see section 8
- **DEV-nn** known issue, see section 7
- **–** new in Explorer, nothing to compare

**Rule for every rate:** Success rate = Approved ÷ (Approved + Failed). Failure rate = Failed ÷ (Approved + Failed). The two always add up to **100 %**. If there is nothing to divide by, the value shows **–**.

† next to a status = its bucket is not final yet (Q1).

---

## Test run – integ, 7 Dec 2026

**Setup:** integ.hyperswitch.io · prajwal.nl@juspay.in (org_admin) · merchant vasanth_test (merchant_1759991703) · **Last 30 days** (Nov 8 – Dec 7) on all pages · legacy pages on **View data for: Organization**.

**Main issues to raise:**
1. Explorer always shows org-wide data, not the merchant's (DEV-25).
   - There's no switcher on Explorer, so a merchant-level view isn't possible (DEV-03, now with the wrong data scope).
2. Error reasons don't match legacy. Legacy shows the error message, Explorer groups by error reason, and many of those are blank. For example, Worldpay WPG is "external authentication failure 7" in legacy and "No error reason 7" in Explorer (DEV-26).
3. The Trend line joins straight across days with no data instead of leaving a gap (DEV-27).
4. Smaller issues:
   - The Mix chart has an extra Nov 07 day. (Date range selected "Last 30 days" Nov 8 – Dec 7) (DEV-28)

**What passed:**
- Still open as described: DEV-01, 02, 03, 04, 07, 08, 14, 17, 18, 19, 21, 23, 24.

**Not run:**
- Disputes: no disputes in the last 30 days, and integ has no legacy Disputes page.
- Sandbox test payments (E1–E9).
- The error-toast check (G9): inconclusive.

**Reference numbers (Last 30 days, org)**

| Tab | Approved | Failed | Not completed | Total |
|---|---|---|---|---|
| Attempts | 874 (Charged 870, Authorized 2, Partial Charged 2) | 117 (Failure 116, Expired 1) | 915 (Payment Method Awaited 872, Authentication Pending 25, Pending 7, Device Data Collection Pending 6, Voided 4, Confirmation Awaited 1) | 1,906 |
| Intents | 873 (Succeeded 869, Requires Capture 2, Partially Captured 2) | 104 (Failed 103, Expired 1) | 910 (Requires Payment Method 868, Requires Customer Action 30, Processing 7, Cancelled 4, Requires Confirmation 1) | 1,887 |
| Refunds | 8 | 0 | 1 | 9 |
| Disputes | – | – | – | 0 |

Authentication Failed (3DS) = 0, so Authorization rate = Success rate everywhere.
Legacy Payments (Org): Overall Success Rate 45.65 % · Confirmed SR 81.08 % · Overall Payments 1.91k · Success Payments 870 · Authorised Uncaptured 2 · Processed USD 31.97K · Smart retries 11 made / 7 successful / USD 465.
Legacy Refunds: Success Rate 88.89 % · Overall 9 · Success 8 · Processed Amount 605.

---

## 1. Payments › Attempts

Compare with legacy **Payments Analytics**.
Open: Analytics › Explorer › **Payments** tab › **Attempts** tab.

| Outcome bar | Statuses (as shown on screen) |
|---|---|
| **Approved** | Charged, Partial Charged, Authorized, Partially Authorized, Partial Charged And Chargeable, Capture Initiated, Capture Review, Capture Failed†, Void Initiated, Void Failed†, Voided Post Charge, Auto Refunded |
| **Failed** | Failure, Authorization Failed, Router Declined, Authentication Failed, Expired† |
| **Not submitted, in progress or voided** | Payment Method Awaited, Confirmation Awaited, Started, Authentication Pending, Device Data Collection Pending, Authentication Successful, Authorizing, Pending, Unresolved, Integrity Failure, Cod Initiated, Voided† |

### 1.1 Status mapping – do this first

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| A1 | Show **Attempts** › split by **Status** › **Table**. Note each status count | – | – | ✅ 12 status rows (2 pages) |
| A2 | Remove the split › **Table** | 3 rows: Approved, Failed, Not submitted… Each = sum of its statuses from A1 (table above). No *Other* row | – | ✅ Approved 874 · Failed 117 · Not submitted… 915; no Other |
| A3 | Same table | Approved + Failed + Not submitted… = **Attempts** card | – | ✅ 874 + 117 + 915 = 1,906 |

Note down: **Approved**, **Failed**, **Not submitted** (= NS), **Attempts**, and from A1 **Authentication Failed** (= 3DS) and **Charged**.

### 1.2 Show dropdown

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| A4 | Open **Show** | Success rate, Failure rate, Authorization rate, Authorization failure rate, Not completed rate, Attempts, Successful attempts, Failed attempts, Not completed attempts, Processed amount | – | ✅ 10 measures as listed |
| A5 | Same list | No *Average ticket* | DEV-24 (legacy Avg Ticket Size) | ✅ No Average ticket – DEV-24 open (legacy Avg Ticket USD 40.12) |
| A6 | Same list | No *Confirmed success rate* | DEV-02 | ✅ No Confirmed success rate – DEV-02 open (legacy 81.08 %) |
| A7 | Same list | No Smart retries measures | DEV-01 | ✅ No Smart retries – DEV-01 open |

### 1.3 Metric cards

Pick each **Show** value and check the 4 cards.

| # | Show | Cards (left → right) | First card value | Legacy | Result |
|---|---|---|---|---|---|
| A8 | Success rate | Success rate · Attempts · Successful attempts · Failed attempts | Approved ÷ (Approved + Failed) | ≠ C11 (legacy *Overall Success Rate* = Charged ÷ Attempts) | ✅ 88.2 % (874 ÷ 991). Legacy 45.65 % (C11) |
| A9 | Failure rate | Failure rate · Success rate · Attempts · Successful attempts | Failed ÷ (Approved + Failed). A8 + A9 = 100 % | – · no Failed card, DEV-21 | ✅ 11.8 %; 88.2 + 11.8 = 100. No Failed card – DEV-21 open |
| A10 | Authorization rate | Authorization rate · Success rate · Attempts · Successful attempts | Approved ÷ (Approved + Failed − 3DS). Same as A8 if 3DS = 0, otherwise higher | – | ✅ 88.2 % (3DS = 0) |
| A11 | Authorization failure rate | Authorization failure rate · Success rate · Attempts · Successful attempts | (Failed − 3DS) ÷ (Approved + Failed − 3DS). A10 + A11 = 100 % | – | ✅ 11.8 % |
| A12 | Not completed rate | Not completed rate · Success rate · Attempts · Successful attempts | NS ÷ Attempts | – | ✅ 48.0 % (915 ÷ 1,906) |
| A13 | Attempts | Attempts · Success rate · Successful attempts · Failed attempts | Attempts | = *Overall Payments* | ✅ 1,906 = legacy 1.91k |
| A14 | Successful attempts | Successful attempts · Success rate · Attempts · Failed attempts | Approved | ≠ C12 (legacy *Success Payments* = Charged) | ✅ 874 vs legacy 870 (C12: +2 Authorized, +2 Partial Charged) |
| A15 | Failed attempts | Failed attempts · Success rate · Attempts · Successful attempts | Failed | – | ✅ 117 |
| A16 | Not completed attempts | Not completed attempts · Success rate · Attempts · Successful attempts | NS | – | ✅ 915 |
| A17 | Processed amount › pick currency in **in** | Processed amount · Success rate · Attempts · Successful attempts | Amount of Charged attempts, that currency only | = *Processed Amount* | ✅ USD 31,972.65 = legacy USD 31.97K |
| A18 | Attempts › Add a filter › Status = **Charged** | Attempts · Successful attempts · Failed attempts (no rate cards) | Charged | = *Success Payments* | ✅ 870 = legacy Success Payments; cards Attempts · Successful · Failed |
| A19 | Attempts › Add a filter › Status = **Authorized** | Same as A18 | Authorized count | = *Authorised Uncaptured Payments*. If Authorized isn't in the list, it has 0 records (DEV-16) | ✅ 2 = legacy Authorised Uncaptured |

**Change chip** (small text under each card value)

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| A20 | Any rate card | "+x pp" / "−x pp". Success / Authorization rate up = green. Failure / Authorization failure / Not completed up = red | ≠ C6 | ✅ SR +7.3 pp green; Failure rate −7.3 pp green; counts red when down |
| A21 | Any count card | "+x %" / "−x %". "new" if last period had none | – | ✅ "+x %", "new", "no change" seen |
| A22 | Filter to a connector with only pending attempts › Show Success rate | Card shows **–** and "No decided attempts in this period" | – | ⏭ No filter value with only undecided attempts in 30 days |

**Tooltips** (hover ⓘ on the card)

| # | Card | Tooltip text | Result |
|---|---|---|---|
| A23 | Success rate | Share of decided attempts that were approved. Attempts never submitted, in progress or voided are excluded. | ✅ Text matches |
| A24 | Failure rate | Share of decided attempts that were declined, failed 3DS authentication or expired. Attempts never submitted, in progress or voided are excluded. | ✅ Text matches |
| A25 | Authorization rate | Share of attempts sent for authorization that were approved. Attempts that failed 3DS authentication are left out. | ✅ Text matches |
| A26 | Authorization failure rate | Share of attempts sent for authorization that were declined or expired. Attempts that failed 3DS authentication are left out. | ✅ Text matches |
| A27 | Successful attempts | Attempts that were approved, whether captured or not. | ✅ Text matches |
| A28 | Not completed attempts | Attempts with no final outcome: never submitted, in progress or voided. These attempts are left out of the success, failure and authorization rates. | ✅ Text matches |

### 1.4 Headline and outcome bar

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| A29 | Show Success rate | Headline: "Success rate for all attempts was **x %** in <dates>, up/down y percentage points from <dates>." x = A8 | – | ✅ "Success rate for all attempts was 88.2% in Nov 8 – Dec 7, up 7.3 percentage points from Oct 9 – Nov 7." |
| A30 | Show Attempts | Headline: "Attempts totalled **n** in <dates>, up/down z % from <dates>." | – | ✅ "Attempts totalled 1,906 … down 2.9% …" |
| A31 | Any Show | Bar segments Approved, Failed, Not submitted… with the counts from A2 | – | ✅ Bar 874 / 117 / 915 |
| A32 | Show Success rate (NS > 0) | Grey note under bar: *Attempts marked "Not submitted, in progress or voided" are excluded from the success rate.* | – | ✅ Grey note shown (also for Failure, Authorization, Authorization failure rate) |
| A33 | Show Attempts | No grey note | – | ✅ No note on counts / Not completed rate |

### 1.5 Views – no split

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| A34 | Show Success rate › **Trend** | One line per day + previous-period line. Each day = Approved ÷ (Approved + Failed) for that day | – | ✅ Daily line + previous period |
| A35 | Same, range with a day that has no Approved or Failed | Gap on that day, not 0 % | – | ❌ Line bridges empty days – DEV-27 |
| A36 | Show Attempts › **Breakdown** | 3 bars: Approved, Failed, Not submitted… = A2 | – | ✅ 3 bars + previous period |
| A37 | Show Attempts › **Mix** | Each day split into the 3 outcomes; hover = 100 % | – | ✅ / ⚠️ 100 % per day; extra Nov 07 bar – DEV-28 |
| A38 | Show Attempts › **Table** | Columns Outcome · Attempts · Change · Share of attempts. Share adds up to 100 % | – | ✅ Share 45.9 + 6.1 + 48.0 = 100 |

### 1.6 Split by Connector

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| A39 | Show Success rate › split by **Connector** › **Table** | Each row = that connector's Approved ÷ (Approved + Failed) | ≠ C11 (legacy *Success Rate* column) | ✅ e.g. Worldpay WPG 94.2 %, Stripe 90.1 %, TrustPay 100 %, Santander 0.0 % (legacy 86.49 / 90.06 / 51.43 / 0.00 – C11) |
| A40 | Same table › **Attempts** column | Attempts per connector | = *Payment Count* | ✅ All 15 connectors equal legacy Payment Count (WPG 185, Stripe 171, Checkout 126, Cybersource 126, Adyen 121, Datatrans 112, Nuvei 109, TrustPay 35, BoA 34, Santander 17, Rapyd 16, Citigate 10, Elavon 4, JPM 4, Fiserv 3); legacy NA 833 = Explorer *No connector* |
| A41 | Show Failure rate › same table | Each row: A39 + this = 100 % | – | ✅ Every row SR + FR = 100 |
| A42 | Show Successful attempts › same table | Approved per connector | ≠ C12 (legacy *Payment Success Count*) | ✅ / ⚠️ WPG 161 vs 160, Checkout 96 vs 95, Adyen 104 vs 103, Rapyd 7 vs 6, rest equal (C12). Page didn't reset – DEV-29 |
| A43 | Same table | Rows sorted by Attempts, not by Successful attempts; headers not clickable | DEV-19 | ✅ Sorted by Attempts (Checkout 96 above Cybersource 111) – DEV-19 open. Zero rows – DEV-32 |
| A44 | Show Success rate › Table › **Change** column | "+x pp" / "−x pp"; **–** if the connector had nothing Approved or Failed last period | ≠ C6 (legacy *Current Week S.R*) | ⚠️ Shows "new" (not –) for Rapyd, Citigate, Fiserv with no previous-period data |
| A45 | Connector with only pending / voided attempts › Show Success rate › split by Connector | Not shown as 0 %. Note under the view: *Excluded from the success rate: <Connector> (n attempts, no decided attempts).* | – | ✅ "Excluded from the success rate: No connector (833 attempts, no decided attempts)." |
| A46 | Show Success rate › split by Connector › **Trend** | One line per connector, each point = that connector's daily rate | ≠ C11 · only top 5 connectors, DEV-18 | ✅ 5 lines (WPG, Stripe, Checkout, Cybersource, Adyen); legacy draws 16 – DEV-18 open |
| A47 | Show Attempts › split by Connector › **Trend** | Daily count per connector | = legacy *Volume* chart · top 5 only, DEV-18 | ✅ 5 lines incl. No connector – DEV-18 |
| A48 | Show Success rate › split by Connector › **Breakdown** | Up to 12 bars, values = A39 | – | ✅ 12 bars |
| A49 | Show Attempts › split by Connector › **Mix** | Top 5 connectors + Other per day; hover = 100 % | – | ✅ Top 5 + Other |
| A50 | Show Failed attempts › split by Connector › then by **Error reason** › Table | Count per connector + error = legacy *Top 5 Error Reasons* counts. Share is % of all attempts | Counts =, % ≠ C7, DEV-09 | ❌ Error reasons ≠ legacy – DEV-26 |

### 1.7 Split by – each legacy tab

Show **Attempts** › split by ▢ › **Table**, then compare row by row with the same tab on legacy.

| # | Split by | Expected | Legacy | Result |
|---|---|---|---|---|
| A51 | Connector | Counts equal | = | ✅ Connector counts equal (A40) |
| A52 | Payment method | Counts equal | = | ✅ / ⚠️ wallet 886, card 155, pay_later 31, bank_transfer 18, voucher 3, No payment method 813 = legacy. Raw labels – DEV-31 |
| A53 | Payment method › then by Payment method type | Counts equal | = | ✅ Spot check: wallet › paypal 3 = legacy; No payment method 813 = NA 813 |
| A54 | Payment method type | Counts equal | = | ⏭ Needs legacy custom tab |
| A55 | Currency | Counts equal | = | ⏭ Needs legacy custom tab |
| A56 | Authentication type | Counts equal | = | ✅ three_ds 1,504 · no_three_ds 359 · No authentication type 43 (Explorer only) |
| A57 | Status | Counts equal | = | ⏭ Needs legacy custom tab |
| A58 | Client source | Counts equal | = | ⏭ Needs legacy custom tab |
| A59 | Client version | Counts equal | = | ⏭ Needs legacy custom tab |
| A60 | Profile (shows profile name) | Counts equal | = | ⏭ Needs legacy custom tab |
| A61 | Card network | Counts equal | = | ⏭ Needs legacy custom tab |
| A62 | Routing approach | Counts equal | = | ⏭ Needs legacy custom tab |
| A63 | Error reason (blank shows as *No error reason*) | Counts equal | = · DEV-13 | ⏭ Needs legacy custom tab |
| A64 | Merchant | Not in the list | DEV-08 | ✅ No Merchant – DEV-08 open |
| A65 | Any 2, e.g. Connector › Card network | Counts equal | = (legacy custom tab) | ⏭ Needs legacy custom tab |
| A66 | A 3rd level | Not possible; no saved tabs | DEV-20 | ⏭ Not run |
| A67 | Show Success rate › open split by | Status and Currency not in the list | by design | ✅ Status not offered for rates |

### 1.8 Filters

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| A68 | Show Attempts › **Add a filter** | Connector, Payment method, Payment method type, Currency, Authentication type, Status, Client source, Client version, Profile, Card network, Routing approach, Error reason | = (Merchant missing, DEV-08) | ✅ 12 filters, no Merchant |
| A69 | Show Success rate › Add a filter | No Status | by design | ✅ No Status for rates |
| A70 | Show Attempts › Status = Charged › change Show to Success rate | Status chip disappears, no message | DEV-07 | ✅ Chip removed with no message – DEV-07 open |
| A71 | Show Authorization rate › Authentication type = **No Three Ds** | Authorization rate = Success rate | – | ✅ no_three_ds: Authorization rate 84.4 % = Success rate 84.4 % |
| A72 | Show Authorization rate › Authentication type = **Three Ds** | Approved ÷ (Approved + Failed − 3DS) for 3DS attempts | – | ✅ three_ds: 90.1 % (= SR, 3DS failed = 0) |

---

## 2. Payments › Intents

There's no legacy page for Intents, so nothing to compare here.
Open: Explorer › **Payments** tab › **Intents** tab.

| Outcome bar | Statuses (as shown on screen) |
|---|---|
| **Approved** | Succeeded, Requires Capture, Partially Authorized And Requires Capture, Partially Captured, Partially Captured And Capturable, Partially Captured And Processing, Cancelled Post Capture |
| **Failed** | Failed, Expired† |
| **In progress, under review or cancelled** | Requires Payment Method, Requires Confirmation, Requires Customer Action, Requires Merchant Action, Processing, Conflicted, Review, Cancelled† |

### 2.1 Status mapping

| # | Steps | Expected | Result |
|---|---|---|---|
| I1 | Show **Payments** › split by **Status** › **Table**. Note each status count | – | ✅ 10 status rows |
| I2 | Remove split › **Table** | 3 rows: Approved, Failed, In progress… Each = sum of its statuses from I1. No *Other* row | ✅ Approved 873 · Failed 104 · In progress 910; no Other |

Note down: **Approved**, **Failed**, **In progress** (= IP), **Payments**.

### 2.2 Show dropdown and cards

| # | Show | Cards (left → right) | First card value | Result |
|---|---|---|---|---|
| I3 | Open Show | Success rate, Failure rate, Not completed rate, Payments, Succeeded payments, Failed payments, Not completed payments, Processed amount. **No** Authorization rate | – | ✅ 8 measures, no Authorization rate |
| I4 | Success rate | Success rate · Payments · Succeeded payments · Failed payments | Approved ÷ (Approved + Failed) | ✅ 89.4 % (873 ÷ 977) |
| I5 | Failure rate | Failure rate · Success rate · Payments · Succeeded payments | Failed ÷ (Approved + Failed). I4 + I5 = 100 % | ✅ 10.6 %; sum 100 |
| I6 | Not completed rate | Not completed rate · Success rate · Payments · Succeeded payments | IP ÷ Payments | ✅ 48.2 % (910 ÷ 1,887) |
| I7 | Payments | Payments · Success rate · Succeeded payments · Failed payments | Payments (≤ Attempts on the Attempts tab) | ✅ 1,887 ≤ 1,906 attempts |
| I8 | Succeeded payments | Succeeded payments · Success rate · Payments · Failed payments | Approved | ✅ 873 |
| I9 | Failed payments | Failed payments · Success rate · Payments · Succeeded payments | Failed | ✅ 104 |
| I10 | Not completed payments | Not completed payments · Success rate · Payments · Succeeded payments | IP | ✅ 910 |
| I11 | Processed amount › pick currency | Processed amount · … | Amount of Succeeded payments, that currency only | ✅ USD 31,872.65 |
| I12 | Hover ⓘ on Success rate | Tooltip: Share of decided payments that were approved. Payments in progress, under review or cancelled are excluded. | – | ✅ Tooltip matches |

### 2.3 Headline, bar, views

| # | Steps | Expected | Result |
|---|---|---|---|
| I13 | Show Success rate | Headline "Success rate for all payments was x % …", x = I4 | ✅ "Success rate for all payments was 89.4% …" |
| I14 | Any Show | Bar: Approved, Failed, In progress… = I2 | ✅ 873 / 104 / 910 |
| I15 | Show Success rate (IP > 0) | Grey note: *Payments marked "In progress, under review or cancelled" are excluded from the success rate.* | ✅ Grey note shown |
| I16 | Show Success rate › Trend | Daily rate; empty days are gaps | ⏭ Not checked visually |
| I17 | Show Payments › Breakdown / Mix / Table | Same outcomes as I2; Mix and Share = 100 % | ⏭ Not checked visually |

### 2.4 Flow and splits

| # | Steps | Expected | Result |
|---|---|---|---|
| I18 | **for** dropdown = MIT | Cards and bar show MIT payments only; Success + Failure rate = 100 % | ✅ MIT: 257 payments, 237 / 6 / 14, SR 97.5 % |
| I19 | Show Success rate › split by **Flow** › Table | Rows CIT, CIT saving card, MIT; each = Approved ÷ (Approved + Failed) | ✅ CIT saving card 88.6 % (1,526) · MIT 97.5 % (257) · CIT 62.5 % (104); FR rows add to 100 |
| I20 | Show Success rate › split by Flow › Trend | One line per flow | ✅ 3 lines (CIT saving card, MIT, CIT) |
| I21 | Open split by / Add a filter | Flow, Status (counts only), Currency, Profile | ✅ Split: Flow, Status (counts only), Currency, Profile. Filter (rate): Currency, Profile |

---

## 3. Refunds

Compare with legacy **Refunds Analytics**.
Open: Explorer › **Refunds** tab.

| Outcome bar | Refund status (as shown on screen) |
|---|---|
| **Succeeded** | Success |
| **Failed** | Failure, Transaction Failure |
| **Pending or in review** | Pending, Manual Review |

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| R1 | Show Refunds › split by **Refund status** › Table, then remove split | Succeeded / Failed / Pending rows = sums from table above | – | ✅ Success 8, Pending 1, Failure 0 → Succeeded 8 / Failed 0 / Pending 1 |
| R2 | Open Show | Success rate, Failure rate, Pending rate, Refunds, Successful refunds, Failed refunds, Pending refunds, Refunded amount | – | ✅ 8 measures |
| R3 | Show Success rate | Card 1 = Succeeded ÷ (Succeeded + Failed). Cards: Success rate · Refunds · Successful refunds · Failed refunds | ≠ C13 (legacy = Success ÷ all refunds) | ✅ 100.0 % vs legacy 88.89 % (C13) |
| R4 | Show Failure rate | Failed ÷ (Succeeded + Failed). R3 + R4 = 100 % | – | ✅ 0.0 %; sum 100 |
| R5 | Show Pending rate | Pending ÷ Refunds | – | ✅ 11.1 % |
| R6 | Show Refunds | Total refunds | = *Overall Refunds* | ✅ 9 = legacy 9 |
| R7 | Show Successful refunds | Succeeded | = *Success Refunds* | ✅ 8 = legacy 8 |
| R8 | Show Refunded amount › pick currency | Amount of successful refunds | = *Processed Amount* for USD; ≠ C2 / C4 for others | ✅ USD 605.00 = legacy 605 |
| R9 | Show Success rate (pending > 0) | Grey note: *Refunds marked "Pending or in review" are excluded from the success rate.* | – | ✅ Grey note shown |
| R10 | Show Refunds › split by Connector › Trend | Daily count per connector | = · top 5 only, DEV-18 | ⏭ Not run |
| R11 | Show Success rate › split by Connector › Table | Each row = Succeeded ÷ (Succeeded + Failed) | ≠ C13 | ✅ Split by Currency: USD 100 % (9); legacy table USD 88.89 % / 9 / 8 |
| R12 | Same table, Show Refunds, then Successful refunds | Counts per connector | = | ⏭ Not run |
| R13 | Split by each: Connector, Refund status, Refund type, Refund reason, Refund error, Currency, Profile › Table | Counts equal | = | ⏭ Not run |
| R14 | Add a filter | Same 7 as R13 (Refund status hidden for rates and amounts) | = | ✅ 7 filters; Refund status hidden for amount |

---

## 4. Disputes

Compare with legacy **Disputes Analytics**.
Open: Explorer › **Disputes** tab.
7 Dec run: no disputes in Last 30 days ("No data for this selection. Widen the dates or remove a filter."); legacy Disputes page isn't in the integ menu.

| Outcome bar | Meaning |
|---|---|
| **Won** | Dispute won |
| **Lost** | Dispute lost |
| **Challenged** | Challenged, not decided yet |
| **Open, accepted, expired or cancelled** | Everything else |

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| D1 | Show Disputes › Table (no split) | Rows Won, Lost, Challenged, Open… add up to Disputes | – | ⏭ No disputes in range |
| D2 | Open Show | Win rate, Loss rate, Disputes, Disputes won, Disputes lost, Amount won, Amount lost | – | ✅ 7 measures |
| D3 | Show Win rate | Won ÷ (Won + Lost). Cards: Win rate · Disputes · Disputes won · Disputes lost | – | ⏭ No disputes in range |
| D4 | Show Loss rate | Lost ÷ (Won + Lost). D3 + D4 = 100 % | – · no Disputes lost card, DEV-21 | ⏭ No disputes in range |
| D5 | Range with only open / challenged disputes › Show Win rate | **–** and "No decided disputes in this period" | – | ⏭ No disputes in range |
| D6 | Show Win rate (Challenged > 0) | Grey note: *Disputes marked "Challenged" are excluded from the win rate.* | – | ⏭ No disputes in range |
| D7 | Show Amount won › pick currency | Sum of won disputes | = *Total Amount Disputed* (title ≠, C1) | ⏭ No disputes in range |
| D8 | Show Amount lost › pick currency | Sum of lost disputes | = *Total Dispute Lost Amount* | ⏭ No disputes in range |
| D9 | Amount won in JPY or KRW | 100 × legacy | ≠ C4 | ⏭ No disputes in range |
| D10 | Show Amount won › split by Connector › Trend | Daily amount per connector | = · top 5 only, DEV-18 | ⏭ No disputes in range |
| D11 | Split by Connector, then Dispute stage › Table, Show Amount won then Amount lost | Amounts per row | = | ⏭ No disputes in range |
| D12 | Show Win rate › split by Connector › Table | Each row = Won ÷ (Won + Lost) | – | ⏭ No disputes in range |
| D13 | Add a filter | Connector, Dispute stage, Currency | = | ✅ Connector, Dispute stage, Currency (also split options) |

---

## 5. Whole page (check once)

| # | Steps | Expected | Legacy | Result |
|---|---|---|---|---|
| G1 | Open Explorer fresh › Payments | Opens on **Intents**, no hint to use Attempts | DEV-04 | ✅ Opens on Intents – DEV-04 open |
| G2 | Log in as org / platform user | No Org / Merchant / Profile switcher, no platform banner | DEV-03 | ❌ No switcher, and data is org-wide – DEV-25 |
| G3 | Date picker | Presets 30 min, 1 h, 6 h, Today, Yesterday, 7 days, 30 days, This month, Last month (no 2 h). Max 180 days. Default **This month** | = | ✅ Same as legacy |
| G4 | Date = Last 1 hour › Trend | Only one point (daily only) | DEV-05 | ⏭ Not run – range fixed to last 30 days |
| G5 | Add a filter › **Clear filters** | Only removes filter chips; Show / split / currency stay. No Reset button | DEV-17 | ✅ Clear filters removes chip only; no Reset – DEV-17 open |
| G6 | Click a **Break down by** suggestion › try to remove it | No ✕ / Clear split; only by re-clicking the value in split by | DEV-23 | ✅ Suggestion applied, no clear control – DEV-23 open |
| G7 | Table with a split › click a row | Row values become filter chips, split clears | – | ✅ Row click → chip "Connector: Worldpay WPG", split cleared |
| G8 | Set a query › copy URL › open in new tab | Same query shows | – | ❌ Query not kept in URL – DEV-30 |
| G9 | DevTools › Network › block the metrics request › reload | Toast "Failed to fetch explorer data" only | DEV-11 | ⏭ Inconclusive (forced 500 didn't trigger a refetch) |
| G10 | DevTools › Network › filter "mixpanel" › change date, tab, Show | No Mixpanel calls | DEV-14 | ✅ Only `page_view` sent for Explorer; no interaction events – DEV-14 open |

**Preset cards** – click each and check the query it sets

| # | Card | Sets | Result |
|---|---|---|---|
| G11 | How do CIT and MIT payments compare? | Intents · Success rate · Flow · Trend | ✅ |
| G12 | Are payments left unfinished? | Intents · Not completed rate · Flow · Breakdown | ✅ |
| G13 | Which connector underperforms? | Attempts · Success rate · Connector · Breakdown | ✅ |
| G14 | Which errors are attempts failing with? | Attempts · Failed attempts · Error reason › Connector · Table | ✅ |
| G15 | When did failures start? | Attempts · Failure rate · Connector · Trend | ✅ |
| G16 | Which card networks approve the least? | Attempts · Authorization rate · Card network · Breakdown | ✅ |
| G17 | Why do refunds fail? | Refunds · Failed refunds · Refund error › Connector · Table | ✅ |
| G18 | Where are we losing disputes? | Disputes · Loss rate · Connector · Breakdown | ✅ |

---

## 6. Test payments (create in sandbox, then check Explorer for today)

| # | Create | Attempts tab | Intents tab | Result |
|---|---|---|---|---|
| E1 | Manual capture, don't capture | Authorized → Approved +1 | Requires Capture → Approved +1 | ⏭ Not run – needs sandbox payments |
| E2 | Capture E1 | Charged → still Approved, no change | Succeeded → no change | ⏭ Not run – needs sandbox payments |
| E3 | Manual capture, then cancel | Voided† → Not submitted… +1 | Cancelled† → In progress… +1 | ⏭ Not run – needs sandbox payments |
| E4 | Create, don't confirm | Payment Method Awaited → Not submitted… +1; rates unchanged | Requires Payment Method → In progress… +1 | ⏭ Not run – needs sandbox payments |
| E5 | 3DS card, fail the challenge | Authentication Failed → Failed +1; Authorization rate unchanged | Failed +1 | ⏭ Not run – needs sandbox payments |
| E6 | 3DS card, close the challenge | Authentication Pending → Not submitted… +1 | Requires Customer Action → In progress… +1 | ⏭ Not run – needs sandbox payments |
| E7 | Declined card | Failure → Failed +1 | Failed +1 | ⏭ Not run – needs sandbox payments |
| E8 | Decline, then retry succeeds | Failed +1 and Approved +1 | Approved +1 only | ⏭ Not run – needs sandbox payments |
| E9 | Refund that stays pending | Refunds tab: Pending +1; Success rate unchanged | – | ⏭ Not run – needs sandbox payments |

---

## 7. Known issues

| ID | Issue | Status | Rows |
|---|---|---|---|
| DEV-01 | Smart retries missing | Open | A7 |
| DEV-02 | Confirmed success rate missing | Open | A6 |
| DEV-03 | No Org / Merchant / Profile switcher | Open | G2 |
| DEV-04 | Opens on Intents | Open | G1 |
| DEV-05 | Daily points only | Open | G4 |
| DEV-06 | Success + Failure rate ≠ 100 % | **Fixed** | A9, I5, R4, D4 |
| DEV-07 | Status filter dropped silently | Open | A70 |
| DEV-08 | No Merchant split / filter | Open | A64, A68 |
| DEV-09 | Error-reason share and grouping | Open | A50 |
| DEV-10 | No note under dispute rates | **Fixed** | D6 |
| DEV-11 | Generic error toast | Open | G9 |
| DEV-12 | Intents loads filter values from the Attempts source (code only, nothing to test on screen) | Open | – |
| DEV-13 | *No error reason* group on success measures | Partly fixed | A63 |
| DEV-14 | No Mixpanel events | Open | G10 |
| DEV-15 | Undocumented code safeguard on amount rows (code only, nothing to test on screen) | Open | – |
| DEV-16 | Filter list hides values with 0 records | Open | A19 |
| DEV-17 | No Reset; Clear filters hard to find | Open | G5 |
| DEV-18 | Charts show only top 5 groups | Open | A46, A47, R10, D10 |
| DEV-19 | Table always sorted by volume | Open | A43 |
| DEV-20 | No 3rd split level | Open | A66 |
| DEV-21 | Card for the rate's count missing | Open | A9, D4 |
| DEV-22 | 3DS failure rate wording | **Closed** (measure removed) | – |
| DEV-23 | Can't clear a split from Break down by | Open | G6 |
| DEV-24 | **New:** Average ticket removed | Open | A5 |
| DEV-25 | **New:** Explorer always shows org-wide data, whatever merchant is selected (1,906 attempts = legacy Organization view; legacy Merchant view = 384) | Open | G2, A13 |
| DEV-26 | **New:** Error reasons ≠ legacy *Top 5 Error Reasons* (different field). Worldpay WPG: legacy "external authentication failure 7" vs Explorer "No error reason 7"; Nuvei: 4 messages vs "No error reason 9" | Open | A50 |
| DEV-27 | **New:** Trend line bridges days with no data (e.g. Nov 10–11, 14–15, 28–29) instead of a gap | Open | A35 |
| DEV-28 | **New:** Extra day on Mix chart – range Nov 8 – Dec 7, x-axis starts Nov 07 | Open | A37 |
| DEV-29 | **New:** Split table stays on page 2 when Show changes, top rows hidden | Open | A42 |
| DEV-30 | **New:** Query not kept in URL, view can't be shared or bookmarked | Open | G8 |
| DEV-31 | **New:** Raw values in splits (`wallet`, `pay_later`, `bank_transfer`); legacy shows Wallet, Pay Later, Bank Transfer | Open | A52 |
| DEV-32 | **New:** Groups with 0 this period listed (Worldpay, Loonio, Trustly, Revolv3; Status *Capture Initiated* 0) | Open | A43, A1 |
| DEV-33 | **New, legacy only:** changing *View data for* on legacy Payments resets the date to *This month* | Open | – |

**7 Dec run (integ):** Open – DEV-01, 02, 03, 04, 07, 08, 14, 17, 18, 19, 21, 23, 24 · Fixed – DEV-06 · Not verifiable there – DEV-05, 09 (see DEV-26), 10 (no disputes), 11, 13, 16, 20.

---

## 8. Expected differences vs legacy (not bugs)

| ID | Difference | Why |
|---|---|---|
| C1 | "Total Amount Disputed" is now "Amount won" | Legacy number was always won disputes only |
| C2 | Refund amounts differ for non-USD | Legacy converted to USD |
| C4 | JPY / KRW amounts 100× legacy | Legacy divided every currency by 100 |
| C5 | Rates show 1 decimal, counts not shortened | Formatting choice |
| C6 | "Current Week S.R" → "Change" | Compares with the previous period of the same length |
| C7 | Error-reason % differ | Explorer % is of all attempts |
| C8 | Breakdown shows at most 12 groups | Design limit (Trend / Mix top 5 is not accepted, DEV-18) |
| C9 | 2 split levels instead of 3-level custom tabs; no saved tabs | Design limit unless DEV-20 ships |
| C10 | A value missing from a filter dropdown | Only values with records in the range are listed = 0 records, not unsupported (DEV-16) |
| C11 | Payment success rates differ | New rule: Approved ÷ (Approved + Failed). Legacy: Charged ÷ all attempts |
| C12 | Successful attempts > legacy Success Payments | Authorized (not captured) now counts as approved |
| C13 | Refund success rate differs when refunds are pending | Pending refunds are left out |

If legacy also switches to the new rule (Q2), C11–C13 must match legacy (=).

---

## 9. Open questions

| # | Question | Who |
|---|---|---|
| Q1 | Final bucket for statuses marked † (Voided, Cancelled, Expired, Capture Failed, Void Failed) | Product |
| Q2 | Will the legacy pages use the new rule too? | Dev |
| Q3 | Processed amount counts Charged only, but Successful attempts now includes Authorized – intended? | Product |
| Q4 | Was removing Average ticket intended? | Product |
| Q5 | Insights pages also change – separate test pass | Product / QA |

---

## 10. Dev notes (attach when raising a bug)

Code location and suggested fix for each known issue. Severity: **High** = blocks retiring the legacy page · **Medium** = should ship with GA · **Low** = polish.

| ID | Sev | Problem | Where | Fix |
|---|---|---|---|---|
| DEV-01 | High | **Present in legacy, missing in Explorer (neither Intents nor Attempts).** Legacy Payments page section **Smart Retries** with cards *Smart Retries made*, *Successful Smart Retries*, *Smart Retries Savings* (backend metrics `total_smart_retries`, `successful_smart_retries`, `smart_retried_amount` on the payment-intent endpoint). Explorer never requests these metrics and offers no measure for them. The backend serves them only on the intent endpoint, which the **Intents** source already calls, so that is where the fix goes. | `ExplorerTypes.res` (`measure`, `metric`), `ExplorerCatalog.res` `sourceConfig(#intent)` + `getMeasureFormula`, `ExplorerSelection.res` `countMetrics`, `ExplorerData.res` `getRowCounts`, `ExplorerDescriptions.res` | Add measures *Smart retries*, *Successful smart retries*, *Smart retry savings* to the intent source, request the three metrics alongside `payment_intent_count`, read the fields per row. Backend supports date filter only; disable split/filters for these measures like the legacy note did. |
| DEV-02 | Medium | **Present in legacy, missing in Explorer.** Legacy Payments card **Confirmed Success Rate** (backend `connector_success_rate` = charged ÷ attempts where `connector IS NOT NULL`) has no Explorer measure and cannot be reproduced with filters. | `ExplorerCatalog.res` `sourceConfig(#attempt)`, `ExplorerSelection.res` `countMetrics`, `ExplorerData.res` | Request `connector_success_rate` with the attempt count metric and expose it as measure *Confirmed success rate* (card-only, no split), or compute charged ÷ attempts where `connector` is non-empty by adding `connector` to the fixed group-by. |
| DEV-03 | High | No Org / Merchant / Profile view switcher and no platform aggregated-data banner. Org and platform users cannot narrow the entity on this page. | `ExplorerPage.res` | Render `OMPSwitchHelper.OMPViews` (views from `OMPSwitchUtils.analyticsViewList`, `onChange=updateAnalytcisEntity`) next to the heading and `HSAnalyticsUtils.PlatformAggregatedDataBanner` above the query bar, as `PaymentAnalytics.res` lines 254–263 do. |
| DEV-04 | High | Payments domain opens on **Intents**; legacy Payments Analytics was attempt-level, so first-visit numbers do not match and nothing says why. | `ExplorerUtils.res` `getDefaultSource`, `ExplorerHelper.res` `SourceTabs` | Default `#payments` to `#attempt` for launch, **or** keep Intents and add a one-line callout under the source tabs: "Numbers from the old Payments Analytics page are per attempt → Attempts". Also set the page subtitle to name the replaced pages. |
| DEV-05 | Medium | Trend and Mix always use `G_ONEDAY` UTC buckets. Presets 30 min / 1 h / 2 h / Today give one point. Legacy used 15-min buckets under 6 h, hourly under 1 day (`DynamicChart.getGranularity`). | `ExplorerSelection.res` `getCountRequestBody`, `ExplorerUtils.res` `getWindowDays` / `getRowDay` / `getDailyKey`, `ExplorerChartsUtils.res` `getDayLabel`, `ExplorerDescriptions.res` `viewNote` | Pick granularity from the range the same way, build bucket keys from the full `time_bucket` timestamp, and label axis/notes "hourly in UTC" accordingly. |
| DEV-06 *(Fixed)* | Medium | Attempt **Failure rate** denominator excludes authentication-failed and awaiting-action attempts; attempt **Success rate** divides by all attempts. Shown side by side they do not reconcile. | `ExplorerCatalog.res` `getMeasureFormula` (`(#failure_rate, #intent \| #attempt) => Rate(Failed, EligibleRecords)` vs `(#success_rate, #attempt) => Rate(Success, AllRecords)`), `ExplorerDescriptions.res` `measureDefinition`, `ExplorerSummaryUtils.res` `isExcludedFromRate` | Use one denominator for both attempt rates. `AllRecords` keeps parity with legacy SR; `EligibleRecords` matches the intent treatment. Update the two definitions and the "excluded from" footnote. |
| DEV-07 | Low | Changing Show to a rate/amount silently removes an active Status filter. | `ExplorerSelection.res` `getMeasureUpdate` | Keep the chip disabled with tooltip "Not applicable to rates/amounts", or toast when a filter is dropped. |
| DEV-08 | Medium | `merchant_id` dimension (listed by `payments/info` and `payment_intents/info`) is not offered; Org users cannot split or filter by merchant. | `ExplorerTypes.res` `dimension`, `ExplorerCatalog.res` `sourceConfig` dims for `#attempt` and `#intent`, `ExplorerDescriptions.res` `dimensionLabel` / `dimensionDescription` | Add `#merchant_id` ("Merchant"). `getOfferedDimensions` already hides it when the backend does not list it. |
| DEV-09 | Medium | **Error reasons per connector: share basis and grouping.** (a) *Share* column is ÷ all attempts in range; legacy % was ÷ that connector's failures, so a connector's top reasons summed to ~100 %. (b) Legacy showed **one row per connector** with its top 5 error reasons nested inside the cell, so each connector's failure profile was readable at a glance. Explorer flattens *split by Connector then by Error reason* into one row per (connector, reason) pair, sorted by volume across the whole table, so the connector name repeats on every row and one connector's reasons are scattered across pages. | `ExplorerViewsEntity.res` `getGroupRows` / `getGroupHeading`, `ExplorerViews.res` line 50, `ExplorerViewsHelper.res` `ViewTable` | (1) When the measure is *Failed …* add or switch the share basis to the first-level group ("Share of this connector's failed attempts"). (2) For two-level splits, group rows by the first dimension: a parent row per connector with its totals, child rows for the second dimension sorted within the parent, collapsible, top 5 shown with "+N more". This mirrors the legacy view and applies to any pair, e.g. Connector › Payment method type. |
| DEV-10 *(Fixed)* | Low | **Dispute win / loss rate: no note that open disputes are left out.** Rates are won (or lost) ÷ (won + lost); challenged and accepted disputes are not counted. Payments and Refunds show a grey note under the outcome bar for such exclusions; Disputes never does, so 20 won of 100 disputes shows 66.7 %, not 20 %, with no explanation. | `ExplorerSummaryUtils.res` `isExcludedFromRate` | Show the note for dispute rates too: "Challenged and open disputes are not counted in the win rate." |
| DEV-11 | Low | Fetch errors collapse to "Failed to fetch explorer data"; server message is lost. | `Explorer.res` `getExplorerData` catch, `ExplorerHooks.res` | Pass `Exn.message` through to `PageLoaderWrapper.Error`. |
| DEV-12 | Low | Intents source fetches filter values from the attempt filters endpoint (`filters/payments` v1). Works for currency/profile but is the wrong table. | `ExplorerHooks.res` `useFetchFilterValues` | Use the v2 `filters/payments` route when `source == #intent`. |
| DEV-13 | Low | "Not recorded" group appears for `error_reason` / `refund_error_message` even when Show is a success or volume measure (successful records have no error). | `ExplorerData.res` `buildDataset` or `ExplorerViews.res` | Hide the empty-value group for error dimensions unless the measure is Failed / Failure rate. |
| DEV-14 | Medium | **Present in legacy, missing in Explorer: Mixpanel events.** The whole Explorer section fires **no** Mixpanel events (0 calls to `MixpanelHook.useSendEvent` under `src/screens/Analytics/Explorer/`). Legacy fired, per page: `analytics_payments_date_filter`, `analytics_payments_date_filter_opened` (`PaymentAnalytics.res` lines 149, 201), and `analytics_refunds_…` / `analytics_disputes_…` equivalents via `Analytics.res` lines 622, 636. The `_date_filter` event fires on every page load and date change and is used to count **active analytics users** (code comment, `PaymentAnalytics.res` line 197), so once legacy pages are retired that usage metric drops to zero. | `ExplorerPage.res`, `Explorer.res`, `ExplorerQueryBar.res`, `ExplorerViews.res`, `ExplorerHelper.res` | (1) **Parity:** fire `analytics_explorer_date_filter` on load/date change and `analytics_explorer_date_filter_opened` on picker open (pass `~events` to `HSAnalyticsUtils.initialFixedFilterFields` as legacy does), with the domain in the event name or properties so payments/refunds/disputes usage stays separable. (2) **New interactions:** page opened, domain tab change, source tab change (Intents/Attempts), Show/measure change, flow change, split change, filter add/remove, Clear filters, view change (Trend/Breakdown/Mix/Table), table row drill, preset pick, currency change. Agree final names with product before build. QA check: browser Network tab, filter on the Mixpanel endpoint, perform each action, confirm one event per action. |
| DEV-15 | Low | Hidden invariant: amount rows arrive with `status = null` and only merge correctly because status can never be a split for amount measures. | `ExplorerData.res` `buildDataset`, `ExplorerUtils.res` `getSplitDimensions` | Add a comment next to both so a future "allow status split" change does not double-count. |
| DEV-16 | Low | Filter value dropdowns (Status, Connector, Payment method, …) list only values with records in the range, so a status with 0 records disappears and the user cannot tell "0" from "not available". Legacy had the same data source but always showed the Authorised Uncaptured card, so 0 was visible. | `ExplorerHooks.res` `useFetchFilterValues`, `ExplorerQueryBar.res` | Either (a) for enum dimensions (`status`, `refund_status`, `dispute_stage`, `authentication_type`) show the full known list from `ExplorerCatalog` and let the result read 0, or (b) show an inline hint in the dropdown: "Only values with records in the selected range are listed". |
| DEV-17 | Low | **UI request.** *Clear filters* exists only as an XSmall secondary button at the end of the `where …` row, and only once a filter chip is set, so users do not discover it. It also clears only filter chips; measure, flow, `split by` / `then by` and currency stay, so there is no one-click way back to the default query. | `ExplorerQueryBar.res` lines 177–186, `ExplorerSelection.res` `getClearFiltersUpdate` | Add a persistent **Clear filters** / **Reset query** control in the query bar header (right of the `Show … split by …` sentence). *Clear filters* removes chips (existing `getClearFiltersUpdate`); *Reset* also resets `measure`, `flow`, `split`, `currency` and `from` to the source defaults. Disable rather than hide when nothing is set. |
| DEV-18 | Medium | **Present in legacy, reduced in Explorer.** Legacy Trends chart plotted a line for **every** group (the `cardinality` field it sent is not a field of the Hyperswitch metrics request and the TOP_5/TOP_10 selector was disabled via `~cardinality=[]`). Explorer Trend and Mix plot only the 5 largest groups by volume (`topGroupCount = 5`) and Breakdown 12 (`maxBreakdownGroups = 12`); smaller connectors / payment methods vanish from the chart with only a footnote. | `ExplorerUtils.res` lines 18–20, `ExplorerData.res` `buildDataset` lines 256–257, `ExplorerChartsUtils.res` line 282, `ExplorerDescriptions.res` `viewNote` | Add a group-count control on Trend/Mix (Top 5 / Top 10 / All, default Top 5, persisted in URL like `explore.top`), or plot all groups and rely on legend click-to-hide. Keep the Breakdown cap but surface "+N more" that expands. |
| DEV-19 | Medium | **Table sort.** Explorer Table rows are always ordered by volume (*Attempts* / *Payments* / *Refunds* / *Disputes*) descending, whatever Show is, and no column header is sortable. With Show = *Successful attempts* or *Processed amount* the measure column is visibly out of order. Legacy: no column was sortable either, and its `defaultSort="total_volume"` points at a field that does not exist on the rows, so legacy order was just the backend response order. Not a parity loss, but users expect the measure column to drive the order. | `ExplorerData.res` `buildDataset` line 237 (`toSorted` on `current.total`), `ExplorerViewsHelper.res` `ViewTable` (`defaultSort` key `""`), `ExplorerViewsEntity.res` header infos (no `~showSort`) | (1) Default sort: by the **selected measure** for count and amount measures; by **volume** for rate measures, so a group with 2 attempts at 100 % does not top the list (state this in the view note). (2) Pass `~showSort=true` on every numeric column (measure, volume, share, change) so users can re-sort. Make sure each header `key` (`value`, `volume`, `share`, `change`) exists as a numeric field on the row, since `LoadedTable.sortArray` sorts on the flattened row JSON. Keep the top-5 / top-12 selection for charts by volume. |
| DEV-20 | Medium | **Present in legacy, reduced in Explorer.** Legacy tabs (`DynamicTabs`, `maxSelection=3` in `Analytics.res` line 839, used by Payments, Refunds and Disputes) let users build custom tabs of up to **3** dimensions and keep several tabs open to switch between. Explorer allows only **2** split levels (`ExplorerSelection.res` line 39 `slice(0, 2)`) and holds a single split, so a user who relied on e.g. Connector + Card network + Auth type, or on hopping between saved tabs, loses that. | `ExplorerSelection.res` `selectionFromFilters` / split update (lines 39, 222), `ExplorerQueryBar.res` | (1) Allow a third level (`… then by [dim]`) for Table view at least; charts can keep 2. (2) Optionally a "Saved views" / recent-splits chip row above the views so users can switch between combos without re-picking. If neither ships, state the 2-level limit in release notes (C9). |
| DEV-21 | Medium | **Metric cards omit the numerator of the selected rate.** Cards are the selected measure plus the first 3 of a fixed list *Success rate, Volume, Successful, Failed*. For any measure outside that list, *Failed* never fits. With Show = **Failure rate** the cards are Failure rate, Success rate, Attempts, Successful attempts, so the count that drives the rate (Failed attempts) is missing and the user cannot sanity-check it without switching Show. Same for *Not completed rate* (no not-completed count), *Loss rate* (no Disputes lost card). Found in QA (N3). | `ExplorerMetricCardsUtils.res` `metricCardMeasures` | Pick context cards from the selected measure's formula instead of a fixed list: always include its **numerator** and **denominator** counts, then fill remaining slots with Success rate / Volume. E.g. Failure rate → Failed, Attempts, Success rate; Loss rate → Disputes lost, Disputes won, Disputes. Keep the existing rule that rates are dropped when a Status filter is active. |
| DEV-22 *(Closed – measure removed)* | Low | **3DS failure rate counts only `authentication_failed`.** Abandoned challenges (`authentication_pending`) and post-3DS declines (`failure`) are not counted, so the rate can read 0.0 % while most 3DS attempts did not succeed (QA: 0.0 % with 26 of 253 successful). Users will read "failed authentication" as "did not pass 3DS". Needs product decision, not a code bug. | `ExplorerCatalog.res` `attemptStatusOutcomes`, `ExplorerDescriptions.res` `measureDefinition` | Product picks one: (a) reword to "Share of 3DS attempts with status authentication_failed"; (b) also count `authentication_pending` as failed; (c) add a separate *3DS abandoned rate*. |
| DEV-23 | Low | **No way to clear a split from "Break down by".** Clicking a suggestion sets `split by` (or replaces `then by` if one exists). The row has no *Clear* / *Reset* control, *Clear filters* only removes filter chips, and the only undo is to re-open the `split by` dropdown and click the selected value again, which users will not discover. Found in QA (N12). | `ExplorerViewsHelper.res` `SplitSuggestions`, `ExplorerQueryBar.res` split pickers | Add a *Clear split* link at the end of the Break down by row when a split is set, and an ✕ on the `split by` / `then by` pickers. Or cover it with the *Reset query* control proposed in DEV-17. |
