import { test, expect } from "../../support/test";
import type { Page } from "@playwright/test";
import { HomePage } from "../../support/pages/homepage/HomePage";
import { PayoutConnector } from "../../support/pages/connector/PayoutConnector";
import { PaymentConnector } from "../../support/pages/connector/PaymentConnector";
import { generateUniqueEmail } from "../../support/helper";
import {
  signupUser,
  loginUI,
  assertConnectorFieldLabels,
  fillConnectorFields,
  assertPaymentMethodTypes,
  generateCerts,
  assertConnectorEditPersists,
  assertConnectorDisableAndReEnable,
} from "../../support/commands";
import { payoutConnectorConfig } from "../../support/fixtures/payoutConnectorConfig";

const PLAYWRIGHT_PASSWORD = process.env.PLAYWRIGHT_PASSWORD || "Playwright00#";

test.describe("Payout Connector", () => {
  let email: string;

  const payoutConnectors = Object.entries(payoutConnectorConfig);
  test.beforeEach(async ({ page, context: _context }) => {
    email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    await loginUI(page, email, PLAYWRIGHT_PASSWORD);
  });

  for (const [key, connector] of payoutConnectors) {
    test(`should setup and verify ${key} payout connector`, async ({
      page,
    }) => {
      const payoutConnector = new PayoutConnector(page);
      const homePage = new HomePage(page);

      await homePage.connectors.click();
      await homePage.payoutConnectors.click();

      await expect(payoutConnector.pageHeading).toContainText(
        "Payout Processors",
      );
      await expect(payoutConnector.pageHeading).toBeVisible();

      await payoutConnector.connectorSearchInput.fill(connector.label);
      await page
        .getByTestId(key)
        .getByRole("button", { name: "Connect" })
        .click();

      await assertConnectorFieldLabels(page, connector.fields.fieldLabels);
      if (key === "santander") {
        const { certBase64, keyBase64 } = await generateCerts();
        await fillConnectorFields(page, {
          ...connector.fields,
          overrides: {
            ...connector.fields.overrides,
            "Enter Certificate": certBase64,
            "Enter Certificate Key": keyBase64,
          },
        });
      } else {
        await fillConnectorFields(page, connector.fields);
      }

      await payoutConnector.connectAndProceedButton.click();

      await assertPaymentMethodTypes(page, connector.paymentSections);

      await payoutConnector.pmtProceedButton.click();
      await payoutConnector.connectorSetupDone.click();

      await expect(page).toHaveURL(/.*dashboard\/payoutconnectors/);
      const connectorLabelOverride =
        connector.fields.overrides["Enter Connector label"];
      if (connectorLabelOverride) {
        await expect(page.getByText(connectorLabelOverride)).toBeVisible();
      }
    });
  }
});

test.describe("Payout Connector management", () => {
  const label = "adyen_payout_configured";

  async function gotoList(page: Page) {
    const homePage = new HomePage(page);
    await homePage.connectors.click();
    await homePage.payoutConnectors.click();
  }

  async function submitAdyen(page: Page) {
    const payoutConnector = new PayoutConnector(page);
    const { fields } = payoutConnectorConfig.adyen;
    await gotoList(page);
    await payoutConnector.connectorSearchInput.fill("adyen");
    await page
      .getByTestId("adyen")
      .getByRole("button", { name: "Connect" })
      .click();
    await fillConnectorFields(page, {
      ...fields,
      overrides: { ...fields.overrides, "Enter Connector label": label },
    });
    await payoutConnector.connectAndProceedButton.click();
    await payoutConnector.pmtProceedButton.click();
  }

  test.beforeEach(async ({ page }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    await loginUI(page, email, PLAYWRIGHT_PASSWORD);
    await submitAdyen(page);
    await new PayoutConnector(page).connectorSetupDone.click();
  });

  test("should edit payout connector credentials and label", async ({
    page,
  }) => {
    await assertConnectorEditPersists(
      page,
      () => gotoList(page),
      label,
      "adyen_payout_updated",
      true,
      ["key1", "api_secret"],
    );
  });

  test("should disable and re-enable payout connector", async ({ page }) => {
    await assertConnectorDisableAndReEnable(page, () => gotoList(page), label);
  });

  test("should reject duplicate payout connector label", async ({ page }) => {
    await submitAdyen(page);
    await expect(
      new PaymentConnector(page).connectorLabelExistsToast,
    ).toBeVisible({ timeout: 15000 });
  });
});
