import { test, expect } from "../../support/test";
import type { Page, BrowserContext, Locator, Route } from "@playwright/test";
import * as fs from "fs";
import { HomePage } from "../../support/pages/homepage/HomePage";
import { PaymentConnector } from "../../support/pages/connector/PaymentConnector";
import { generateUniqueEmail } from "../../support/helper";
import {
  signupUser,
  loginUI,
  createStripeConnectorAPI,
  createBusinessProfileAPI,
  ompLineage,
  fillConnectorFields,
  editConnectorFromPreview,
  setFeatureFlags,
} from "../../support/commands";
import { connectorConfig } from "../../support/fixtures/payinConnectorConfig";

const PLAYWRIGHT_PASSWORD = process.env.PLAYWRIGHT_PASSWORD || "Playwright00#";
const LABEL = "stripe_webhook";

const TOKENS = {
  first: "1a2b3c4d-0000-4000-8000-000000000001",
  second: "9f8e7d6c-0000-4000-8000-000000000002",
};

const urlFor = (token: string) =>
  `https://api.example.com/webhooks/token/${token}/stripe/merchant_1/mca_1`;
const masked = (token: string) => urlFor(`${token.slice(0, 4)}****`);

class WebhookTokenBackend {
  active: string | null = null;
  candidate: string | null = null;
  retiring: string | null = null;
  connectorName: string | null = null;
  calls: string[] = [];

  adoptCandidate() {
    this.retiring = this.active;
    this.active = this.candidate;
    this.candidate = null;
  }

  async install(page: Page) {
    await page.route(
      /\/account\/[^/]+\/connectors(\/[^/?]+)?(\/webhook-token\/\w+)?(\?.*)?$/,
      (route) => this.handle(route),
    );
  }

  private async handle(route: Route) {
    const request = route.request();
    const path = new URL(request.url()).pathname;
    const action = path.match(/\/webhook-token\/(\w+)$/)?.[1];
    if (action) {
      this.calls.push(action);
      return this.handleTokenCall(route, action);
    }

    const isCreate = request.method() === "POST" && /\/connectors$/.test(path);
    const response = await route.fetch();
    const json = await response.json().catch(() => null);
    if (!response.ok() || !json || Array.isArray(json)) {
      return route.fulfill({ response });
    }

    delete json.secure_webhook_url;
    delete json.retiring_webhook_url;
    if (this.connectorName) json.connector_name = this.connectorName;
    if (isCreate) this.active = TOKENS.first;
    if (this.active) {
      json.secure_webhook_url = isCreate
        ? urlFor(this.active)
        : masked(this.active);
    }
    if (this.retiring) json.retiring_webhook_url = masked(this.retiring);
    return route.fulfill({ response, json });
  }

  private handleTokenCall(route: Route, action: string) {
    const precondition = () =>
      route.fulfill({
        status: 400,
        json: {
          error: { type: "invalid_request", code: "IR_16", message: "No" },
        },
      });

    if (action === "generate") {
      if (this.active) return precondition();
      this.active = TOKENS.first;
      return route.fulfill({ json: { webhook_url: urlFor(this.active) } });
    }
    if (!this.active) return precondition();
    if (action === "rotate") {
      this.candidate = TOKENS.second;
      return route.fulfill({ json: { webhook_url: urlFor(this.candidate) } });
    }
    const revoked = this.retiring !== null;
    this.retiring = null;
    return route.fulfill({ json: { revoked } });
  }
}

async function signupAndLogin(page: Page): Promise<void> {
  const email = generateUniqueEmail();
  await signupUser(email, PLAYWRIGHT_PASSWORD);
  await loginUI(page, email, PLAYWRIGHT_PASSWORD);
}

async function gotoConnectorList(page: Page): Promise<void> {
  const homePage = new HomePage(page);
  await homePage.connectors.click();
  await homePage.paymentProcessors.click();
  await page.waitForLoadState("networkidle");
}

async function openExistingStripeConnector(
  page: Page,
  context: BrowserContext,
): Promise<void> {
  const { merchantId } = await ompLineage(page);
  await createStripeConnectorAPI(
    merchantId,
    LABEL,
    context.request,
    undefined,
    page,
  );
  await page.reload();
  await page.waitForLoadState("networkidle");
  await gotoConnectorList(page);
  await page.getByText(LABEL).first().click();
  await expect(page.getByText("Webhook Endpoint")).toBeVisible();
}

async function createConnectorFromUI(page: Page, name: string): Promise<void> {
  const paymentConnector = new PaymentConnector(page);
  await gotoConnectorList(page);
  await paymentConnector.connectorSearchInput.fill(name);
  await page
    .getByTestId(name)
    .getByRole("button", { name: "Connect" })
    .first()
    .click();
}

const urlPopup = (page: Page): Locator =>
  page.locator('[data-component="modal:Secure Webhook URL"]');
const confirmPopup = (page: Page): Locator =>
  page.locator('[data-component^="popUpConfirm"]');
const button = (page: Page | Locator, name: string): Locator =>
  page.getByRole("button", { name, exact: true });

async function closeUrlPopup(
  page: Page,
  url: string,
  connectorLabel: string,
): Promise<void> {
  const popup = urlPopup(page);
  await expect(popup).toBeVisible({ timeout: 10000 });
  await expect(popup.getByText(url, { exact: true })).toBeVisible();

  const [download] = await Promise.all([
    page.waitForEvent("download"),
    popup.getByRole("button", { name: "Download the URL" }).click(),
  ]);
  expect(download.suggestedFilename()).toBe(
    `${connectorLabel}_webhook_url.txt`,
  );
  expect(fs.readFileSync(await download.path(), "utf8")).toBe(url);

  await popup.locator('[data-icon="modal-close-icon"]').click();
  await expect(popup).not.toBeAttached();
  await expect(page.getByText(url, { exact: true })).not.toBeAttached();
}

test.describe("Secure webhook URL", () => {
  let backend: WebhookTokenBackend;

  test.beforeEach(async ({ page }) => {
    test.setTimeout(90000);
    backend = new WebhookTokenBackend();
    await setFeatureFlags(
      page,
      { dev_secure_webhook_url: true, connector_clone: true },
      { connector_clone: { paymentProcessors: ["zift"] } },
    );
    await backend.install(page);
    await signupAndLogin(page);
  });

  test("should show the full URL once after creating a connector", async ({
    page,
  }) => {
    const paymentConnector = new PaymentConnector(page);
    await createConnectorFromUI(page, "stripe");
    await paymentConnector.apiKeyInput.fill("test_value");
    await paymentConnector.connectAndProceedButton.click();
    await paymentConnector.pmtProceedButton.click();

    await closeUrlPopup(page, urlFor(TOKENS.first), "stripe_default");
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
    await expect(button(page, "Rotate URL")).not.toBeAttached();
    await expect(button(page, "Generate secure URL")).not.toBeAttached();
  });

  test("should show the full URL after PaySafe's extra metadata step", async ({
    page,
  }) => {
    const paymentConnector = new PaymentConnector(page);
    await createConnectorFromUI(page, "paysafe");
    await page
      .getByRole("textbox", { name: "Enter Username" })
      .fill("test_value");
    await page
      .getByRole("textbox", { name: "Enter Password" })
      .fill("test_value");
    await paymentConnector.connectAndProceedButton.click();
    await paymentConnector.pmtProceedButton.click();
    await expect(page.getByText("PAY SAFE CARD")).toBeVisible();
    await page
      .locator("div")
      .filter({ hasText: /^Encrypt$/ })
      .first()
      .click();
    await page
      .getByRole("textbox", { name: "Enter encrypt value" })
      .fill("test_value");
    await paymentConnector.pmtProceedButton.nth(1).click();
    await paymentConnector.pmtProceedButton.click();

    await closeUrlPopup(page, urlFor(TOKENS.first), "paysafe_default");
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
  });

  test("should generate a URL for an existing connector", async ({
    page,
    context,
  }) => {
    await openExistingStripeConnector(page, context);
    await expect(page.getByText("Webhook Endpointhttp")).toBeVisible();
    await expect(page.getByText(/\/webhooks\/[^/]+\/stripe$/)).toBeVisible();

    await button(page, "Generate secure URL").click();
    await closeUrlPopup(page, urlFor(TOKENS.first), LABEL);

    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
    await expect(button(page, "Rotate URL")).toBeVisible();
    await expect(button(page, "Generate secure URL")).not.toBeAttached();
    expect(backend.calls).toEqual(["generate"]);
  });

  test("should rotate, switch to the new URL and revoke the previous one", async ({
    page,
    context,
  }) => {
    const note =
      "New URL created. It takes over once your processor starts using it.";
    backend.active = TOKENS.first;
    await openExistingStripeConnector(page, context);

    await button(page, "Rotate URL").click();
    await expect(page.getByText("Rotate webhook URL?")).toBeVisible();
    await button(page, "Cancel").click();
    await expect(page.getByText("Rotate webhook URL?")).not.toBeAttached();
    expect(backend.calls).toEqual([]);

    await button(page, "Rotate URL").click();
    await button(confirmPopup(page), "Rotate URL").click();
    await closeUrlPopup(page, urlFor(TOKENS.second), LABEL);
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
    await expect(page.getByText(note)).toBeVisible();
    await expect(button(page, "Revoke previous URL")).not.toBeAttached();

    backend.adoptCandidate();
    await page.reload();
    await expect(page.getByText(masked(TOKENS.second))).toBeVisible();
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
    await expect(page.getByText(note)).not.toBeAttached();

    await button(page, "Revoke previous URL").click();
    await expect(page.getByText("Revoke previous URL?")).toBeVisible();
    await expect(page.getByText(masked(TOKENS.first))).toHaveCount(2);
    await button(page, "Revoke URL").click();

    await expect(page.getByText("Previous URL revoked.")).toBeVisible();
    await expect(page.getByText(masked(TOKENS.first))).not.toBeAttached();
    await expect(page.getByText(masked(TOKENS.second))).toBeVisible();
    await expect(button(page, "Revoke previous URL")).not.toBeAttached();
    expect(backend.calls).toEqual(["rotate", "revoke"]);
  });

  test("should recover when the URL changed in another session", async ({
    page,
    context,
  }) => {
    await openExistingStripeConnector(page, context);

    backend.active = TOKENS.first;
    await button(page, "Generate secure URL").click();
    await expect(
      page.getByText(
        "This connector already has a secure URL. Use Rotate URL to create a new one.",
      ),
    ).toBeVisible();
    await expect(urlPopup(page)).not.toBeAttached();
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();

    backend.retiring = TOKENS.second;
    await page.reload();
    await button(page, "Revoke previous URL").click();
    backend.retiring = null;
    await button(page, "Revoke URL").click();
    await expect(
      page.getByText("There was no previous URL to revoke."),
    ).toBeVisible();
    await expect(button(page, "Revoke previous URL")).not.toBeAttached();
  });

  test("should not reopen the popup after editing credentials", async ({
    page,
    context,
  }) => {
    backend.active = TOKENS.first;
    await openExistingStripeConnector(page, context);

    await editConnectorFromPreview(page, { apiKey: "sk_test_rotated_key" });

    await expect(urlPopup(page)).not.toBeAttached();
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
  });

  test("should show the cloned connector's URL", async ({ page, context }) => {
    const paymentConnector = new PaymentConnector(page);
    const { merchantId } = await ompLineage(page);
    await createBusinessProfileAPI(
      merchantId,
      "clone_destination",
      context.request,
      page,
    );
    await page.route("**/user/clone_connector", (route) =>
      route.fulfill({
        json: {
          connector_label: "zift_cloned",
          secure_webhook_url: urlFor(TOKENS.second),
        },
      }),
    );

    await createConnectorFromUI(page, "zift");
    await fillConnectorFields(page, connectorConfig.zift.fields);
    await paymentConnector.connectAndProceedButton.click();
    await paymentConnector.pmtProceedButton.click();
    await closeUrlPopup(page, urlFor(TOKENS.first), "zift_default");
    await paymentConnector.connectorSetupDone.click();

    await page.getByTestId("zift_default").click();
    await paymentConnector.cloneConnectorButton.click();
    await paymentConnector.cloneDestinationProfileButton.click();
    await page
      .getByRole("menuitem", { name: "clone_destination", exact: true })
      .click();
    await paymentConnector.cloneConnectorLabelInput.fill("zift_cloned");
    await paymentConnector.cloneConnectorSubmitButton.click();

    await closeUrlPopup(page, urlFor(TOKENS.second), "zift_cloned");
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
  });

  test("should show secure URLs for Santander payments without the URL popup", async ({
    page,
    context,
  }) => {
    backend.active = TOKENS.first;
    backend.connectorName = "santander";
    await openExistingStripeConnector(page, context);

    await expect(page.getByText("Webhook Endpointhttp")).toBeVisible();
    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
    await expect(button(page, "Rotate URL")).toBeVisible();
    await expect(urlPopup(page)).not.toBeAttached();
  });

  test("should disable the actions for a view-only user", async ({
    page,
    context,
  }) => {
    backend.active = TOKENS.first;
    await openExistingStripeConnector(page, context);
    await expect(button(page, "Rotate URL")).toBeEnabled();

    await page.route("**/user/role/v2", async (route) => {
      const response = await route.fetch();
      const body = (await response.text()).replace(
        /"connectors_manage",|,"connectors_manage"/,
        "",
      );
      await route.fulfill({ response, body });
    });
    await page.reload();

    await expect(page.getByText(masked(TOKENS.first))).toBeVisible();
    await expect(button(page, "Rotate URL")).toBeDisabled();
  });
});

test("should keep today's webhook row when the flag is off", async ({
  page,
  context,
}) => {
  test.setTimeout(90000);
  const backend = new WebhookTokenBackend();
  backend.active = TOKENS.first;
  await setFeatureFlags(page, { dev_secure_webhook_url: false });
  await backend.install(page);
  await signupAndLogin(page);
  await openExistingStripeConnector(page, context);

  await expect(page.getByText("Webhook Endpointhttp")).toBeVisible();
  await expect(page.getByText(/\/webhooks\/[^/]+\/stripe$/)).toBeVisible();
  await expect(page.getByText(masked(TOKENS.first))).not.toBeAttached();
  await expect(button(page, "Rotate URL")).not.toBeAttached();
});
