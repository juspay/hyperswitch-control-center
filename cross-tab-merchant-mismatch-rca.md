# Cross-tab merchant mismatch

## What's the issue

The login token is stored in `localStorage`, which every tab shares. This is intentional, so users stay signed in after closing and reopening a tab. The token decides which org, merchant and profile the backend serves.

The merchant shown in the UI is kept in each tab's memory.

When tab B switches to M2, the shared token becomes M2. Tab A is never told. It still shows M1, but its requests now go out as M2.

What the user sees in tab A:

- M2 data shown under the M1 label.
- Opening a record fails with `400 UR_33 "User switching to same profile"`, and the page bounces to Home.
- "Session Expired" toast, and every tab is signed out.
- Selecting M1 again does nothing, because the tab thinks it is already on M1. Only a refresh fixes the tab.

This is a frontend bug. The backend serves whatever the token says, and UR_33 is a correct response. No access to an unauthorised merchant is involved.

## Affected areas

**Users**

| User | Affected |
|---|---|
| Internal users | Yes (Switch merchant modal) |
| Org level users | Yes (merchant dropdown, org sidebar, opening another merchant's record, deep links) |
| Users in more than one org | Yes (org switch) |
| Merchant level users | Partly (profile switch) |
| Profile level users in a single org | No |

**Pages**

- Any list or search page: wrong merchant's data under the current label.
- Payment, refund, dispute, payout and recovery detail pages: these switch merchant automatically on open, which moves the token for every tab. A mismatch shows up as a UR_33 bounce.
- Any page: a 401 caused by the mismatch shows "Session Expired" and signs out all tabs.

## Reproduce steps

**Wrong data and bounce to Home**

1. Sign in as a user with access to M1 and M2.
2. Tab A: switch to M1 and open Payments.
3. Tab B: open the dashboard, switch to M2, and copy an M2 payment ID.
4. Tab A: search for that payment ID.
   - **Bug:** the M2 payment shows in a list labelled M1.
5. Click the payment.
   - **Bug:** `400 UR_33` comes back and the page goes to Home.

**Session Expired**

1. Tab A on M1, tab B switches to M2.
2. In tab A, open another page.
   - **Bug:** a "Session Expired" toast appears and every tab is signed out.

**Expected:** each tab's merchant label, data and actions always match.

## Changes needed in FE

| # | Change | Where |
|---|---|---|
| 1 | Listen for changes to the `USER_INFO` token. When it changes in another tab, reload onto the current module's list page (for example `/dashboard/payments`). When it is cleared (logout), go to login. | `UserInfoProvider.res` |
| 2 | When a tab becomes visible again, reload if the token changed while it was in the background. | `UserInfoProvider.res` |
| 3 | On a 401, if the token the request was sent with is no longer the stored token, reload instead of signing out. This must go into **both** handlers together. Guarding only one makes `/user/signout` go out with the new token, which signs the user out on every device. | `AuthHooks.res`, `APIUtils.res` |
| 4 | Before sending a request, if the stored token differs from this tab's token, don't send. Reload instead. This stops an action from landing on the wrong merchant in the moment before the reload. | `AuthHooks.res`, `AuthInfoProvider.res` |

Notes:

- Reload to the list page, not in place. A detail page reloaded in place would switch the merchant back and undo the other tab's switch.
- For change 4, the tab's own token must be updated in the same step that saves the new token (`setAuthStatus`). Otherwise the tab that is switching would reload itself.
- Skip embedded sessions. They use their own storage (`EMBEDDABLE_INFO`).
- An existing storage listener (`LocalStorage.useStorageValue`) only watches the old `login` and `switchToken` keys, so it never fires on a switch.

## Solutions (to be decided)

**A. All tabs follow the latest switch (recommended)**

A switch in one tab reloads every other tab onto the new merchant. This uses changes 1 to 4 above.

- **Pros**
  - Frontend only.
  - One fix covers org, merchant and profile switches, deep links, and detail pages.
  - Fixes all symptoms.
  - Users still stay signed in after reopening a tab.
- **Cons**
  - Other tabs lose unsaved forms and go back to their list page.
  - You can't work on two merchants side by side in two tabs.

**B. Each tab keeps its own merchant**

Each tab stores its own token in `sessionStorage`.

- **Pros**
  - Tabs stay independent, so two merchants can be open side by side.
- **Cons**
  - Breaks "stay signed in after reopening a tab", which is why `localStorage` was chosen.
  - With cookie login (`force_cookies`) the cookie is shared across tabs, so this also needs backend changes.
  - Much bigger change.

**Optional backend hardening (either option)**

Reject a request whose `X-Merchant-Id` or `X-Profile-Id` doesn't match the token, with a distinct error code instead of 401. Not needed for the fix.

**Needs product sign-off:** with option A, switching merchant (or opening another merchant's record) in one tab moves all tabs to that merchant. Refresh already behaves this way today.

## Other info

**Code references**

| Behaviour | Where |
|---|---|
| Token read from `localStorage` on every request | `src/hooks/AuthHooks.res` |
| Selected merchant held in tab memory | `src/entryPoints/AuthModule/UserInfo/UserInfoProvider.res` |
| Switch skipped when the ID matches the tab's memory | `src/screens/OrchestrationHooks/OMPSwitchHooks.res` |
| Payment link built from the tab's merchant plus the row's profile | `src/screens/Transaction/Order/OrderEntity.res` |
| Detail pages switch merchant on open | `ShowOrder.res`, `ShowRefund.res`, `ShowDisputes.res`, `ShowPayout.res`, `ShowRevenueRecovery.res` |
| UR_33 redirects to Home | `src/APIUtils/APIUtils.res` (400 handler) |
| 401 shows "Session Expired" and signs out | `src/APIUtils/APIUtils.res` (401 handler), `src/hooks/AuthHooks.res` |
| Signout invalidates all of the user's tokens | backend `crates/router/src/utils/user.rs` (`end_user_sessions`) |

**Open points**

- `/dashboard/v2/...` tabs reload to `/dashboard/v2/`. Check that this lands somewhere sensible.
- Every request must go through the shared request helpers. A page that calls the network directly would skip changes 3 and 4.

## Test scenarios

- Run the reproduce steps. Tab A should already be on M2 before the search, and the payment should open with no error.
- Tab A on an M1 payment detail page, tab B switches to M2. Tab A lands on the M2 payments list, and tab B stays on M2.
- Org admin: tab A on M1, open an M2 payment in tab B. Tab A follows to M2.
- Switch back and forth several times across both tabs. The label and data always match.
- A list is loading in tab A when tab B switches. No sign-out, including on a second device.
- Real session expiry still signs the user out.
- Log out in tab B. Tab A goes to login.
- Profile switch (merchant level user) and org switch (user in two orgs). Tab A follows.
- Switch to the merchant you're already on. Nothing reloads, and there's no loop.
- Refresh tab A with no switch. Tab B doesn't reload.
- Tab A in the background for a long time, then tab B switches. Tab A shows the new merchant when you return to it.
- Tab A with an unsaved form, tab B switches. The form is lost. Confirm with product.
- Tab A on a `/dashboard/v2/...` page, tab B switches. Check where tab A lands.
- Tab A on the login or 2FA screen, or an embedded session. Not affected.
- Cookie login (`force_cookies`): repeat the main scenarios.
