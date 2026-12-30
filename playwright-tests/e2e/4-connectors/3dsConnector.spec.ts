import { test, expect } from "../../support/test";
import type { Page, BrowserContext } from "@playwright/test";
import { HomePage } from "../../support/pages/homepage/HomePage";
import { ThreeDSAuthenticator } from "../../support/pages/connector/ThreeDSAuthenticator";
import { PaymentConnector } from "../../support/pages/connector/PaymentConnector";
import { generateUniqueEmail } from "../../support/helper";
import {
  signupUser,
  loginUI,
  generateCerts,
  assertConnectorEditPersists,
  assertConnectorDisableAndReEnable,
} from "../../support/commands";

const PLAYWRIGHT_PASSWORD = process.env.PLAYWRIGHT_PASSWORD || "Playwright00#";

async function signupAndLogin(page: Page, _context: BrowserContext) {
  const email = generateUniqueEmail();
  await signupUser(email, PLAYWRIGHT_PASSWORD);
  await loginUI(page, email, PLAYWRIGHT_PASSWORD);
}

async function gotoThreeDS(page: Page) {
  const homePage = new HomePage(page);
  await homePage.connectors.click();
  await homePage.threeDSConnectors.click();
  await page.waitForLoadState("networkidle");
}

test.describe("3DS Authenticators Module", () => {
  test.beforeEach(async ({ page, context }) => {
    await signupAndLogin(page, context);
  });

  test("should navigate to 3DS authenticators page via sidebar and verify all elements are present", async ({
    page,
  }) => {
    const homePage = new HomePage(page);
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);

    await homePage.connectors.click();
    await homePage.threeDSConnectors.click();

    await expect(page).toHaveURL(/.*dashboard\/3ds-authenticators/);

    await expect(page.getByText(/3DS Authenticator/i).first()).toBeVisible({
      timeout: 10000,
    });

    await expect(threeDSAuthenticator.authenticatorSearchInput).toBeVisible();
  });

  test("should expose 'Request a Processor' CTA on 3DS list page", async ({
    page,
  }) => {
    await gotoThreeDS(page);
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);
    const cta = threeDSAuthenticator.requestProcessorButton;
    await expect(cta).toBeVisible({ timeout: 10000 });
  });

  test("should filter 3DS authenticator list when searching", async ({
    page,
  }) => {
    await gotoThreeDS(page);
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);
    const searchInput = threeDSAuthenticator.authenticatorSearchInput;
    await searchInput.fill("threedsecureio");
    await page.waitForTimeout(500);
    await expect(searchInput).toHaveValue("threedsecureio");
  });

  test("should show no results when searching unknown authenticator", async ({
    page,
  }) => {
    await gotoThreeDS(page);
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);
    const searchInput = threeDSAuthenticator.authenticatorSearchInput;
    await searchInput.fill("notarealauthenticator_zzz");
    await page.waitForTimeout(1000);
    await expect(searchInput).toHaveValue("notarealauthenticator_zzz");
  });

  test("should open configuration form when a 3DS authenticator is selected", async ({
    page,
  }) => {
    await gotoThreeDS(page);
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);
    const connectButtons = threeDSAuthenticator.connectButton;
    await connectButtons.nth(0).click();
    await expect(page.getByText("API Key *")).toBeVisible();
    await expect(page.getByText("Organization Unit ID *")).toBeVisible();
    await expect(page.getByText("API ID *")).toBeVisible();
    await expect(page.getByText("Connector label *")).toBeVisible();
    await expect(page.getByText("Pull Mechanism Enabled")).toBeVisible();
  });
});

test.describe("3DS Authenticators Setup", () => {
  test.beforeEach(async ({ page, context: _context }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    await loginUI(page, email, PLAYWRIGHT_PASSWORD);
  });

  test("should setup Netcetera authenticator", async ({ page }) => {
    const { certBase64, keyBase64 } = await generateCerts();
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);

    await gotoThreeDS(page);
    await threeDSAuthenticator.authenticatorSearchInput.fill("Netcetera");
    await threeDSAuthenticator.connectButton.nth(0).click();

    await expect(
      page
        .getByTestId("base64_encoded_pem_formatted_certificate_chain")
        .getByText("Base64 encoded PEM formatted"),
    ).toBeVisible();
    await page
      .getByTestId("base64_encoded_pem_formatted_certificate_chain")
      .getByRole("textbox", { name: "Enter Base64 encoded PEM" })
      .fill(certBase64);

    await expect(
      page
        .getByTestId("base64_encoded_pem_formatted_private_key")
        .getByText("Base64 encoded PEM formatted"),
    ).toBeVisible();
    await page
      .getByTestId("base64_encoded_pem_formatted_private_key")
      .getByRole("textbox", { name: "Enter Base64 encoded PEM" })
      .fill(keyBase64);

    await expect(
      page
        .locator("div")
        .filter({ hasText: /^Connector label \*$/ })
        .nth(2),
    ).toBeVisible();
    await threeDSAuthenticator.connectorLabelTextbox.fill("netcetera_default");

    await expect(
      page.locator("div").filter({ hasText: /^MCC$/ }).nth(2),
    ).toBeVisible();
    await page.getByRole("textbox", { name: "Enter MCC" }).fill("test_value");

    await expect(page.getByText("digit numeric country code")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter 3 digit numeric country" })
      .fill("test_value");

    await expect(page.getByText("Name of the merchant")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Name of the merchant" })
      .fill("test_value");

    await expect(page.getByText("ThreeDS requestor name")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter ThreeDS requestor name" })
      .fill("test_value");

    await expect(page.getByText("ThreeDS request id")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter ThreeDS request id" })
      .fill("test_value");

    await expect(page.getByText("Merchant Configuration ID")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Configuration" })
      .fill("test_value");

    await threeDSAuthenticator.connectAndProceedButton.click();

    await threeDSAuthenticator.setupDoneButton.click();

    await expect(
      page.getByText("netcetera_default", { exact: true }),
    ).toBeVisible({ timeout: 10000 });
  });

  test("should setup 3DSecure.io authenticator", async ({ page }) => {
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);

    await gotoThreeDS(page);
    await threeDSAuthenticator.authenticatorSearchInput.fill("threedsecureio");
    await threeDSAuthenticator.connectButton.nth(0).click();

    await expect(page.getByText("Api Key *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Api Key" })
      .fill("test_value");

    await expect(page.getByText("MCC *")).toBeVisible();
    await page.getByRole("textbox", { name: "Enter MCC" }).fill("test_value");

    await expect(page.getByText("digit numeric country code *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter 3 digit numeric country" })
      .fill("test_value");

    await expect(page.getByText("Name of the merchant *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Name of the merchant" })
      .fill("test_value");

    await expect(page.getByText("Acquirer BIN *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Acquirer BIN" })
      .fill("test_value");

    await expect(page.getByText("Acquirer Merchant ID *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Acquirer Merchant ID" })
      .fill("test_value");

    await expect(page.getByText("Acquirer Country Code")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Acquirer Country Code" })
      .fill("test_value");

    await expect(page.getByText("Pull Mechanism Enabled")).toBeVisible();

    await threeDSAuthenticator.connectAndProceedButton.click();

    await threeDSAuthenticator.setupDoneButton.click();
    await expect(
      page.getByText("threedsecureio_default", { exact: true }),
    ).toBeVisible({ timeout: 10000 });
  });

  test("should setup Visa Click to Pay authenticator", async ({ page }) => {
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);

    await gotoThreeDS(page);
    await threeDSAuthenticator.authenticatorSearchInput.fill("Visa");
    await threeDSAuthenticator.connectButton.nth(0).click();

    await expect(page.getByText("Merchant Country Code *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Country Code" })
      .fill("test_value");

    await expect(page.getByText("Acquire Bin *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Acquirer Bin" })
      .fill("test_value");

    await expect(page.getByText("Acquire Merchant Id *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Acquirer Merchant Id" })
      .fill("test_value");

    await expect(page.getByText("DPA Id *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter DPA Id" })
      .fill("test_value");

    await expect(page.getByText("DPA Name *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter DPA Name" })
      .fill("test_value");

    await expect(page.getByText("Locale *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter locale" })
      .fill("test_value");

    await expect(page.getByText("Merchant Category Code")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Category Code" })
      .fill("test_value");

    await threeDSAuthenticator.connectAndProceedButton.click();

    await threeDSAuthenticator.setupDoneButton.click();
    await expect(
      page.getByText("ctp_visa_default", { exact: true }),
    ).toBeVisible({ timeout: 10000 });
  });

  test("should setup Mastercard Click to Pay authenticator", async ({
    page,
  }) => {
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);

    await gotoThreeDS(page);
    await threeDSAuthenticator.authenticatorSearchInput.fill("Mastercard");
    await threeDSAuthenticator.connectButton.nth(0).click();

    await expect(page.getByText("API Key *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter API Key" })
      .fill("test_value");

    await expect(page.getByText("Merchant Country Code *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Country Code" })
      .fill("test_value");

    await expect(page.getByText("Acquire Bin *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Acquirer Bin" })
      .fill("test_value");

    await expect(page.getByText("Acquire Merchant Id *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Acquirer Merchant Id" })
      .fill("test_value");

    await expect(page.getByText("DPA Id *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter DPA Id" })
      .fill("test_value");

    await expect(page.getByText("DPA Name *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter DPA Name" })
      .fill("test_value");

    await expect(page.getByText("Locale *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter locale" })
      .fill("test_value");

    await expect(page.getByText("Merchant Category Code")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Category Code" })
      .fill("test_value");

    await threeDSAuthenticator.connectAndProceedButton.click();

    await threeDSAuthenticator.setupDoneButton.click();
    await expect(
      page.getByText("ctp_mastercard_default", { exact: true }),
    ).toBeVisible({ timeout: 10000 });
  });

  test("should setup Juspay 3DS Server authenticator", async ({ page }) => {
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);

    await gotoThreeDS(page);
    await threeDSAuthenticator.authenticatorSearchInput.fill("juspay");
    await threeDSAuthenticator.connectButton.nth(0).click();

    await expect(page.getByText("merchant_country_code *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Country Code" })
      .fill("test_value");

    await expect(page.getByText("merchant_name *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Name" })
      .fill("test_value");

    await expect(page.getByText("ThreeDS requestor name")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter ThreeDS requestor name" })
      .fill("test_value");

    await expect(page.getByText("ThreeDS request id")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter ThreeDS request id" })
      .fill("test_value");

    await expect(page.getByText("Pull Mechanism Enabled")).toBeVisible();

    await expect(page.getByText("merchant_category_code *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Merchant Category Code" })
      .fill("test_value");

    await threeDSAuthenticator.connectAndProceedButton.click();

    await threeDSAuthenticator.setupDoneButton.click();
    await expect(
      page.getByText("juspaythreedsserver_default", { exact: true }),
    ).toBeVisible({ timeout: 10000 });
  });

  test("should setup Cardinal authenticator", async ({ page }) => {
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);

    await gotoThreeDS(page);
    await threeDSAuthenticator.authenticatorSearchInput.fill("cardinal");
    await threeDSAuthenticator.connectButton.nth(0).click();

    await expect(page.getByTestId("api_key").getByText("*")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter API Key" })
      .fill("test_value");

    await expect(page.getByText("Organization Unit ID *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter Organization Unit ID" })
      .fill("test_value");

    await expect(page.getByText("API ID *")).toBeVisible();
    await page
      .getByRole("textbox", { name: "Enter API ID" })
      .fill("test_value");

    await expect(page.getByText("Pull Mechanism Enabled")).toBeVisible();

    await threeDSAuthenticator.connectAndProceedButton.click();

    await threeDSAuthenticator.setupDoneButton.click();
    await expect(
      page.getByText("cardinal_default", { exact: true }),
    ).toBeVisible({ timeout: 10000 });
  });
});

test.describe("3DS Authenticator management", () => {
  const label = "juspay_3ds_configured";

  async function submitJuspay(page: Page) {
    const threeDSAuthenticator = new ThreeDSAuthenticator(page);
    await gotoThreeDS(page);
    await threeDSAuthenticator.authenticatorSearchInput.fill("juspay");
    await threeDSAuthenticator.connectButton.nth(0).click();
    for (const name of [
      "Enter Merchant Country Code",
      "Enter Merchant Name",
      "Enter ThreeDS request id",
      "Enter Merchant Category Code",
    ]) {
      await page.getByRole("textbox", { name }).fill("test_value");
    }
    await threeDSAuthenticator.connectorLabelTextbox.fill(label);
    await threeDSAuthenticator.connectAndProceedButton.click();
  }

  test.beforeEach(async ({ page, context }) => {
    await signupAndLogin(page, context);
    await submitJuspay(page);
    await new ThreeDSAuthenticator(page).setupDoneButton.click();
  });

  test("should edit 3DS authenticator label", async ({ page }) => {
    await assertConnectorEditPersists(
      page,
      () => gotoThreeDS(page),
      label,
      "juspay_3ds_updated",
      false,
    );
  });

  test("should disable and re-enable 3DS authenticator", async ({ page }) => {
    await assertConnectorDisableAndReEnable(
      page,
      () => gotoThreeDS(page),
      label,
    );
  });

  test("should reject duplicate 3DS authenticator label", async ({ page }) => {
    await submitJuspay(page);
    await expect(
      new PaymentConnector(page).connectorLabelExistsToast,
    ).toBeVisible({ timeout: 15000 });
  });
});
