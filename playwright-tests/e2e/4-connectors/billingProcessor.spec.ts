import { test, expect } from "../../support/test";
import type { Page } from "@playwright/test";
import { HomePage } from "../../support/pages/homepage/HomePage";
import { BillingProcessor } from "../../support/pages/connector/BillingProcessor";
import { PaymentConnector } from "../../support/pages/connector/PaymentConnector";
import { generateUniqueEmail } from "../../support/helper";
import {
  signupUser,
  loginUI,
  assertConnectorEditPersists,
} from "../../support/commands";

const PLAYWRIGHT_PASSWORD = process.env.PLAYWRIGHT_PASSWORD || "Playwright00#";

async function signupAndLogin(page: Page) {
  const email = generateUniqueEmail();
  await signupUser(email, PLAYWRIGHT_PASSWORD);
  await loginUI(page, email, PLAYWRIGHT_PASSWORD);
}

async function gotoBilling(page: Page): Promise<boolean> {
  const homePage = new HomePage(page);
  await homePage.connectors.click();
  await homePage.billingConnectors.click();
  await page.waitForLoadState("networkidle");
  return true;
}

test.describe("Billing Processor", () => {
  test.beforeEach(async ({ page }) => {
    await signupAndLogin(page);
    await gotoBilling(page);
  });

  test("should expose 'Request a Processor' CTA and typeable search", async ({
    page,
  }) => {
    const billingProcessor = new BillingProcessor(page);
    await expect(billingProcessor.requestProcessorButton).toBeVisible({
      timeout: 10000,
    });
    const search = billingProcessor.searchProcessorPlaceholder;
    await expect(search).toBeVisible({ timeout: 10000 });
    await search.fill("stripe");
    await expect(search).toHaveValue("stripe");
  });

  test("should configure Chargebee connector", async ({ page }) => {
    const billingProcessor = new BillingProcessor(page);
    const connectButton = billingProcessor.connectNowOrConnectButton;
    await connectButton.click();

    const chargebeeOption = page.locator('[data-testid*="chargebee"]').first();
    await chargebeeOption.click();

    await page
      .getByRole("textbox", { name: "Enter Chargebee API Key" })
      .fill("test_key");
    await page
      .getByRole("textbox", { name: "Enter chargebee site" })
      .fill("test_key");
    await page
      .getByRole("textbox", { name: "Enter Webhook URL Username" })
      .fill("test_key");
    await page
      .getByRole("textbox", { name: "Enter Webhook URL Password" })
      .fill("test_key");

    await billingProcessor.connectAndProceedButton.click();
    await page.getByRole("button", { name: "Done" }).click();

    //await expect(billingProcessor.successToast).toBeVisible({ timeout: 10000 });

    await expect(
      page
        .locator("div")
        .filter({ hasText: /^chargebee_default$/ })
        .first(),
    ).toBeVisible();
  });
});

test.describe("Billing Processor management", () => {
  async function fillChargebee(page: Page) {
    for (const name of [
      "Enter Chargebee API Key",
      "Enter chargebee site",
      "Enter Webhook URL Username",
      "Enter Webhook URL Password",
    ]) {
      await page.getByRole("textbox", { name }).fill("test_key");
    }
  }

  test.beforeEach(async ({ page }) => {
    await signupAndLogin(page);
    await page.goto("/dashboard/billing-processor/new?name=chargebee");
    await fillChargebee(page);
    await new BillingProcessor(page).connectAndProceedButton.click();
    await page.getByRole("button", { name: "Done" }).click();
  });

  test("should edit billing processor credentials and label", async ({
    page,
  }) => {
    await assertConnectorEditPersists(
      page,
      () => gotoBilling(page),
      "chargebee_default",
      "chargebee_updated",
    );
  });

  test("should reject duplicate billing processor label", async ({ page }) => {
    await page.goto("/dashboard/billing-processor/new?name=chargebee");
    await fillChargebee(page);
    await page.getByRole("button", { name: "Connect and Proceed" }).click();
    await page.getByRole("button", { name: "Proceed", exact: true }).click();
    await expect(
      new PaymentConnector(page).connectorLabelExistsToast,
    ).toBeVisible({ timeout: 15000 });
  });
});
