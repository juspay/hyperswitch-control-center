import { test, expect } from "../../support/test";
import type { Page, BrowserContext } from "@playwright/test";
import { HomePage } from "../../support/pages/homepage/HomePage";
import { VaultProcessor } from "../../support/pages/connector/VaultProcessor";
import { PaymentConnector } from "../../support/pages/connector/PaymentConnector";
import { generateUniqueEmail } from "../../support/helper";
import {
  signupUser,
  loginUI,
  fillConnectorFields,
  assertConnectorEditPersists,
} from "../../support/commands";
import { vaultProcessorConfig } from "../../support/fixtures/vaultProcessorConfig";

const PLAYWRIGHT_PASSWORD = process.env.PLAYWRIGHT_PASSWORD || "Playwright00#";

async function signupAndLogin(page: Page, _context: BrowserContext) {
  const email = generateUniqueEmail();
  await signupUser(email, PLAYWRIGHT_PASSWORD);
  await loginUI(page, email, PLAYWRIGHT_PASSWORD);
}

async function gotoVault(page: Page): Promise<boolean> {
  const homePage = new HomePage(page);
  await homePage.connectors.click();
  await homePage.vaultConnectors.click();
  await page.waitForLoadState("networkidle");
  return true;
}

test.describe("Vault Processor", () => {
  test.beforeEach(async ({ page, context }) => {
    await signupAndLogin(page, context);
    await gotoVault(page);
  });

  test("should expose 'Request a Processor' CTA and typeable search", async ({
    page,
  }) => {
    const vaultProcessor = new VaultProcessor(page);
    await expect(page).toHaveURL(/.*dashboard\/vault-processor/);
    await expect(vaultProcessor.requestProcessorButton).toBeVisible({
      timeout: 10000,
    });
    const search = vaultProcessor.searchProcessorPlaceholder;
    await expect(search).toBeVisible({ timeout: 10000 });
    await search.fill("stripe");
    await expect(search).toHaveValue("stripe");
  });
});

test.describe("All Vault Processors", () => {
  let email: string;

  const vaultProcessors = Object.entries(vaultProcessorConfig);
  test.beforeEach(async ({ page, context: _context }) => {
    email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    await loginUI(page, email, PLAYWRIGHT_PASSWORD);
  });

  for (const [key, processor] of vaultProcessors) {
    test(`should setup and verify ${key} vault processor`, async ({ page }) => {
      const homePage = new HomePage(page);
      const vaultProcessor = new VaultProcessor(page);

      await homePage.connectors.click();
      await gotoVault(page);
      await expect(page).toHaveURL(/.*dashboard\/vault-processor/);

      const connectButton = vaultProcessor.connectButtonFor(processor.label);
      await expect(connectButton).toBeVisible();
      await connectButton.click();

      await fillConnectorFields(page, processor.fields);

      const saveButton = vaultProcessor.saveOrConnectOrProceedButton;
      await saveButton.click();
      await page.waitForLoadState("networkidle");
      await vaultProcessor.doneButton.click();
      const connectorLabel =
        processor.fields.overrides["Enter Connector label"] || processor.label;
      await expect(page.getByText(connectorLabel, { exact: true })).toBeVisible(
        { timeout: 10000 },
      );
    });
  }
});

test.describe("Vault Processor management", () => {
  const label = "vgs_configured";

  async function submitVgs(page: Page) {
    await gotoVault(page);
    await new VaultProcessor(page).connectButtonFor("vgs").click();
    await fillConnectorFields(page, {
      ...vaultProcessorConfig.vgs.fields,
      overrides: { "Enter Connector label": label },
    });
    await page.getByRole("button", { name: "Connect and Proceed" }).click();
  }

  test.beforeEach(async ({ page, context }) => {
    await signupAndLogin(page, context);
    await submitVgs(page);
    await new VaultProcessor(page).doneButton.click();
  });

  test("should edit vault processor credentials and label", async ({
    page,
  }) => {
    await assertConnectorEditPersists(
      page,
      () => gotoVault(page),
      label,
      "vgs_updated",
      true,
      ["key1", "api_secret"],
    );
  });

  test("should reject duplicate vault processor label", async ({ page }) => {
    await submitVgs(page);
    await expect(
      new PaymentConnector(page).connectorLabelExistsToast,
    ).toBeVisible({ timeout: 15000 });
  });
});
