import type { Page } from "@playwright/test";
import { test, expect } from "../../support/test";
import { SignInPage } from "../../support/pages/auth/SignInPage";
import { SignUpPage } from "../../support/pages/auth/SignUpPage";
import { ResetPasswordPage } from "../../support/pages/auth/ResetPasswordPage";
import { HomePage } from "../../support/pages/homepage/HomePage";
import { generateUniqueEmail, getInvalidEmails } from "../../support/helper";
import {
  signupUser,
  loginUI,
  visitSignupPage,
  redirectFromMailInbox,
  signinFromMailInbox,
  setFeatureFlags,
  mockAuthMethods,
  requestForgotPasswordAPI,
} from "../../support/commands";
import { authenticator } from "otplib";

const PLAYWRIGHT_PASSWORD = process.env.PLAYWRIGHT_PASSWORD || "Playwright00#";

test.describe.serial("Sign up", () => {
  test("should verify all components on the sign-up page", async ({ page }) => {
    const signupPage = new SignUpPage(page);
    const signinPage = new SignInPage(page);

    await visitSignupPage(page);

    await expect(signupPage.headerText).toContainText("Welcome to Hyperswitch");
    await expect(signupPage.signInLink).toContainText("Sign in");
    await expect(signupPage.emailInput).toHaveAttribute(
      "placeholder",
      "Enter your Email",
    );
    await expect(signupPage.signUpButton).toContainText(
      "Get started, for free!",
    );
    await expect(signupPage.signUpButton).toBeVisible();
    await expect(signupPage.footerText).toBeVisible();
    await expect(signinPage.tcText).toBeVisible();
  });

  test("should display an error message for an invalid email", async ({
    page,
  }) => {
    const signupPage = new SignUpPage(page);
    const _signinPage = new SignInPage(page);

    const invalidEmails = getInvalidEmails();

    await visitSignupPage(page);

    for (const invalidEmail of invalidEmails) {
      await signupPage.emailInput.clear();
      await signupPage.emailInput.fill(invalidEmail);
      await signupPage.emailInput.blur();

      await expect(signupPage.invalidInputError).toBeVisible();
      await expect(signupPage.invalidInputError).toContainText(
        "Please enter valid Email ID",
      );
      await expect(signupPage.signUpButton).toBeVisible();

      await signupPage.emailInput.clear();
      await signupPage.emailInput.fill("test@example.com");
      await expect(signupPage.invalidInputError).not.toBeVisible();
    }
  });

  test("should show success message page after using magic link", async ({
    page,
  }) => {
    const signupPage = new SignUpPage(page);
    const _signinPage = new SignInPage(page);
    const email = generateUniqueEmail();

    await visitSignupPage(page);
    await signupPage.emailInput.fill(email);
    await signupPage.signUpButton.click();

    await expect(signupPage.headerText).toContainText(
      "Please check your inbox",
      { timeout: 10000 },
    );
    await expect(signupPage.headerText.locator("+ div")).toContainText(
      "A magic link has been sent to",
    );
    await expect(signupPage.headerText.locator("+ div")).toContainText(email);
    await expect(signupPage.footerText).toBeVisible();
    await expect(signupPage.footerText).toContainText("Cancel");
  });

  test(
    "should be able to sign up using magic link and verify password masking while signup",
    { tag: "@mail" },
    async ({ page }) => {
      const email = generateUniqueEmail();
      const password = PLAYWRIGHT_PASSWORD;

      const signinPage = new SignInPage(page);
      const signupPage = new SignUpPage(page);
      const resetPasswordPage = new ResetPasswordPage(page);

      await visitSignupPage(page);
      await signupPage.emailInput.fill(email);
      await signupPage.signUpButton.click();
      await page.waitForLoadState("networkidle");

      await redirectFromMailInbox(page, email);
      await signinPage.skip2FAButton.click();

      await expect(resetPasswordPage.createPassword).toHaveAttribute(
        "type",
        "password",
      );
      await resetPasswordPage.createPassword.fill(password);
      await expect(resetPasswordPage.confirmPassword).toHaveAttribute(
        "type",
        "password",
      );
      await resetPasswordPage.confirmPassword.fill(password);

      await resetPasswordPage.eyeIcon.nth(0).click();
      await expect(resetPasswordPage.createPassword).toHaveAttribute(
        "type",
        "text",
      );
      await expect(resetPasswordPage.createPassword).toHaveValue(password);

      await resetPasswordPage.eyeIcon.nth(1).click();
      await expect(resetPasswordPage.confirmPassword).toHaveAttribute(
        "type",
        "text",
      );
      await expect(resetPasswordPage.confirmPassword).toHaveValue(password);

      await resetPasswordPage.confirmButton.click();

      await signinPage.emailInput.fill(email);
      await signinPage.passwordInput.fill(password);
      await signinPage.signinButton.click();
      await expect(signinPage.headerText2FA).toContainText(
        "Enable Two Factor Authentication",
      );
      await signinPage.skip2FAButton.click();

      await expect(page).toHaveURL(/.*dashboard\/home/);
    },
  );

  test("should navigate back to the login page when the `cancel` button in signup page is clicked", async ({
    page,
  }) => {
    const signupPage = new SignUpPage(page);
    const signinPage = new SignInPage(page);

    await visitSignupPage(page);
    await signinPage.signUpLink.click();
    await signupPage.emailInput.fill("test@example.com");
    await signupPage.signUpButton.click();

    await signupPage.footerText.click();
    await expect(page).toHaveURL(/.*login/);
  });
});

test.describe.serial("Sign in", () => {
  test("should verify all components on the signin page", async ({ page }) => {
    const signinPage = new SignInPage(page);
    const _signupPage = new SignUpPage(page);

    await page.goto("/");

    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.signUpLink).toContainText("Sign up");
    await expect(signinPage.emailInput).toBeVisible();
    await expect(signinPage.emailInput).toHaveAttribute(
      "placeholder",
      "Enter your Email",
    );
    await expect(signinPage.passwordInput).toBeVisible();
    await expect(signinPage.passwordInput).toHaveAttribute(
      "placeholder",
      "Enter your Password",
    );
    await expect(signinPage.forgetPasswordLink).toBeVisible();
    await expect(signinPage.forgetPasswordLink).toContainText(
      "Forgot Password?",
    );
    await expect(signinPage.signinButton).toBeVisible();
    await expect(signinPage.emailSigninLink).toBeVisible();
    await expect(signinPage.emailSigninLink).toContainText(
      "sign in with an email",
    );
    await expect(signinPage.tcText).toBeAttached();
    await expect(signinPage.footerText).toBeAttached();
  });

  test("should return to login page when clicked on 'Sign in'", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);
    const signupPage = new SignUpPage(page);

    await page.goto("/");
    await signinPage.signUpLink.click();
    await expect(page).toHaveURL(/.*register/);

    await expect(signupPage.headerText).toContainText("Welcome to Hyperswitch");
    await signupPage.signInLink.click();

    await expect(page).toHaveURL(/.*login/);
    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
  });

  test("should successfully login in with valid credentials", async ({
    page,
    context: _context,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    await loginUI(page, email, PLAYWRIGHT_PASSWORD);
    await expect(page).toHaveURL(/.*dashboard\/home/);
  });

  test("should persist session and remain logged in after page reload", async ({
    page,
    context: _context,
  }) => {
    const _homePage = new HomePage(page);
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    await loginUI(page, email, PLAYWRIGHT_PASSWORD);
    await expect(page).toHaveURL(/.*dashboard\/home/);

    await page.reload();
    await expect(page).toHaveURL(/.*dashboard\/home/);
    await expect(page.getByRole("button", { name: email })).toBeVisible();
  });

  test("should redirect to login when session is expired or cleared", async ({
    page,
    context: _context,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    await loginUI(page, email, PLAYWRIGHT_PASSWORD);
    await expect(page).toHaveURL(/.*dashboard\/home/);

    await page.evaluate(() => {
      window.localStorage.removeItem("USER_INFO");
    });

    await page.reload();
    await page.goto("/dashboard/home");
    await expect(page).toHaveURL(/.*login/);
  });

  test("should display an error message with invalid credentials", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.emailInput.fill("abc@gmail.com");
    await signinPage.passwordInput.fill("aAbcd?");
    await signinPage.signinButton.click();

    await expect(signinPage.invalidCredsToast).toBeVisible();
  });

  test("should display a rate limit message when signin returns 429", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.emailInput.fill(generateUniqueEmail());
    await signinPage.passwordInput.fill("aAbcd?");

    for (let attempt = 0; attempt < 5; attempt++) {
      const signinResponse = page.waitForResponse("**/user/v2/signin*");
      await signinPage.passwordInput.press("Enter");
      await signinResponse;
    }

    await expect(
      page.getByText(
        "Account locked after too many failed sign in attempts. Please try again later",
      ),
    ).toBeVisible();
  });

  test(
    "should successfully login using magic link for registered user",
    { tag: "@mail" },
    async ({ page, context: _context }) => {
      // Magic-link flow chains signup, mail inbox redirect, password reset, then
      // a second mail inbox round-trip. Each hop is independently slow on CI.
      test.setTimeout(90000);
      const email = generateUniqueEmail();
      const password = PLAYWRIGHT_PASSWORD;

      const signinPage = new SignInPage(page);
      const signupPage = new SignUpPage(page);
      const resetPasswordPage = new ResetPasswordPage(page);

      await visitSignupPage(page);
      await signupPage.emailInput.fill(email);
      await signupPage.signUpButton.click();
      await expect(signupPage.headerText).toContainText(
        "Please check your inbox",
      );

      await redirectFromMailInbox(page, email);
      await signinPage.skip2FAButton.click();

      await resetPasswordPage.createPassword.fill(password);
      await resetPasswordPage.confirmPassword.fill(password);
      await resetPasswordPage.confirmButton.click();

      await signinPage.emailSigninLink.click();
      await signinPage.emailInput.fill(email);
      await signinPage.signinButton.click();

      await signinFromMailInbox(page);
      await signinPage.skip2FAButton.click();

      await expect(page).toHaveURL(/.*dashboard\/home/, { timeout: 30000 });
    },
  );

  test("should display only email field when 'sign in with an email' is clicked", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.goto("/");

    await expect(signinPage.passwordField).toBeAttached();
    await expect(signinPage.forgetPasswordLink).toBeAttached();

    await signinPage.emailSigninLink.click();

    await expect(signinPage.passwordField).not.toBeAttached();
    await expect(signinPage.forgetPasswordLink).not.toBeAttached();
  });

  test("should verify components displayed in 2FA setup page", async ({
    page,
    context: _context,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.emailInput.fill(email);
    await signinPage.passwordInput.fill(PLAYWRIGHT_PASSWORD);
    await signinPage.signinButton.click();

    await expect(signinPage.headerText2FA).toContainText(
      "Enable Two Factor Authentication",
    );

    await expect(signinPage.instructions2FA).toContainText(
      "Follow these steps to configure 2FA:",
    );
    await expect(signinPage.instructions2FA).toContainText(
      "Scan the QR code with your authenticator app",
    );
    await expect(signinPage.instructions2FA).toContainText(
      "Enter the 6-digit code shown in your app below",
    );

    await expect(signinPage.otpBoxHeader).toContainText(
      "Then, Enter a 6-digit code generated by your authenticator.",
    );
    await expect(signinPage.otpBox2FA.locator("> input")).toHaveCount(6);

    await expect(signinPage.skip2FAButton).toBeVisible();
    await expect(signinPage.enable2FA).toBeVisible();
    await expect(signinPage.enable2FA).toBeDisabled();
    await expect(signinPage.enable2FA).toContainText("Enter Code");
    await expect(signinPage.footerText2FA).toBeVisible();
    await expect(signinPage.footerText2FA).toContainText(
      "Log in with a different account?",
    );
    await expect(signinPage.footerText2FA).toContainText(
      "Click here to log out.",
    );
  });

  test("should display error message with invalid TOTP in 2FA page", async ({
    page,
    context: _context,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    const signinPage = new SignInPage(page);
    const otp = "123456";

    await page.goto("/");
    await signinPage.emailInput.fill(email);
    await signinPage.passwordInput.fill(PLAYWRIGHT_PASSWORD);
    await signinPage.signinButton.click();

    await expect(signinPage.headerText2FA).toContainText(
      "Enable Two Factor Authentication",
    );

    await signinPage.fillOTP(otp);
    await signinPage.enable2FA.click();

    await expect(signinPage.incorrectCodeError).toBeVisible();
  });

  test("should navigate to homepage when 2FA is skipped", async ({
    page,
    context: _context,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.emailInput.fill(email);
    await signinPage.passwordInput.fill(PLAYWRIGHT_PASSWORD);
    await signinPage.signinButton.click();

    await expect(signinPage.headerText2FA).toContainText(
      "Enable Two Factor Authentication",
    );

    await signinPage.skip2FAButton.click();

    await expect(page).toHaveURL(/.*dashboard\/home/);
  });

  test("should navigate to signin page when 'Click here to log out.' is clicked in 2FA page", async ({
    page,
    context: _context,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.emailInput.fill(email);
    await signinPage.passwordInput.fill(PLAYWRIGHT_PASSWORD);
    await signinPage.signinButton.click();

    await expect(signinPage.headerText2FA).toContainText(
      "Enable Two Factor Authentication",
    );

    await signinPage.logoutLink2FA.click();

    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
  });
});

test.describe("Forgot password", () => {
  test("should verify all components in forgot password page", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.forgetPasswordLink.click();
    await expect(page).toHaveURL(/.*dashboard\/forget-password/);
    await expect(signinPage.forgetPasswordHeader).toContainText(
      "Forgot Password?",
    );

    await expect(signinPage.emailInput).toBeVisible();
    await expect(signinPage.emailInput).toHaveAttribute(
      "placeholder",
      "Enter your Email",
    );

    await expect(signinPage.resetPasswordButton).toBeVisible();
    await expect(signinPage.resetPasswordButton).toBeDisabled();
    await expect(signinPage.cancelForgetPassword).toBeVisible();
    await expect(signinPage.cancelForgetPassword).toContainText("Cancel");
  });

  test("should not reveal whether email is registered when unregistered email is used", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.forgetPasswordLink.click();
    await signinPage.emailInput.fill("abcde@gmail.com");
    await signinPage.resetPasswordButton.click();

    await expect(signinPage.forgotPasswordSentToast).toBeVisible();
    await expect(signinPage.forgotPasswordSentToast).toContainText(
      "Please check your registered e-mail",
    );
    await expect(signinPage.forgetPasswordHeader).toContainText(
      "Please check your inbox",
    );
    await expect(signinPage.resetLinkSentContainer).toContainText(
      "A reset password link has been sent to abcde@gmail.com",
    );
    await expect(signinPage.forgotPasswordFailedToast).toHaveCount(0);
  });

  test("should display success message when registered email is used", async ({
    page,
    context: _context,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    const signinPage = new SignInPage(page);

    await page.goto("/");
    await signinPage.forgetPasswordLink.click();
    await signinPage.emailInput.fill(email);
    await signinPage.resetPasswordButton.click();

    await expect(signinPage.forgotPasswordSentToast).toBeVisible();
    await expect(signinPage.forgotPasswordSentToast).toContainText(
      "Please check your registered e-mail",
    );
    await expect(signinPage.forgetPasswordHeader).toContainText(
      "Please check your inbox",
    );
    await expect(signinPage.resetLinkSentContainer).toContainText(
      "A reset password link has been sent to",
    );
    await expect(signinPage.forgotPasswordCancelContainer).toContainText(
      "Cancel",
    );
  });

  test(
    "should reset password through mail and login successfully",
    { tag: "@mail" },
    async ({ page, context: _context }) => {
      const email = generateUniqueEmail();
      const newPassword = "Test@1234567";

      const signinPage = new SignInPage(page);
      const resetPasswordPage = new ResetPasswordPage(page);

      await signupUser(email, PLAYWRIGHT_PASSWORD);

      await page.goto("/");
      await signinPage.forgetPasswordLink.click();
      await signinPage.emailInput.fill(email);
      await signinPage.resetPasswordButton.click();
      await redirectFromMailInbox(
        page,
        email,
        "Get back to Hyperswitch - Reset Your Password Now!",
      );

      await signinPage.skip2FAButton.click();
      await expect(
        page.getByRole("heading", { name: "Reset password" }),
      ).toBeVisible();
      await resetPasswordPage.newPasswordField.fill(newPassword);
      await resetPasswordPage.confirmPasswordField.fill(newPassword);
      await resetPasswordPage.confirmButton.click();
      await expect(page).toHaveURL(/.*login/);
      await expect(signinPage.passwordChangedToast).toContainText(
        "Password Changed Successfully",
      );

      await signinPage.emailInput.fill(email);
      await signinPage.passwordInput.fill(newPassword);
      await signinPage.signinButton.click();
      await signinPage.skip2FAButton.click();
      await expect(page).toHaveURL(/.*dashboard\/home/);
    },
  );

  test(
    "should display validation error for invalid password or mismatched confirmation on reset",
    { tag: "@mail" },
    async ({ page, context: _context }) => {
      const email = generateUniqueEmail();
      const signinPage = new SignInPage(page);
      const resetPasswordPage = new ResetPasswordPage(page);

      const elevenCharacterPassword = "Valid@12345";
      const twelveCharacterPassword = "Valid@123456";

      const weakPasswords = [
        { password: "password123!", expectedError: /uppercase/ },
        { password: "PASSWORD123!", expectedError: /lowercase/ },
        { password: "Password!@#>", expectedError: /numeric/ },
        { password: "Password1234", expectedError: /special/ },
      ];

      await signupUser(email, PLAYWRIGHT_PASSWORD);

      await page.goto("/");
      await signinPage.forgetPasswordLink.click();
      await signinPage.emailInput.fill(email);
      await signinPage.resetPasswordButton.click();
      await redirectFromMailInbox(
        page,
        email,
        "Get back to Hyperswitch - Reset Your Password Now!",
      );

      await signinPage.skip2FAButton.click();

      await resetPasswordPage.newPasswordField.fill(elevenCharacterPassword);
      await resetPasswordPage.newPasswordField.blur();
      await expect(
        resetPasswordPage.minimumPasswordLengthRequirement,
      ).toBeVisible();
      await expect(
        resetPasswordPage.minimumPasswordLengthCheckIcon,
      ).not.toBeAttached();
      await resetPasswordPage.confirmPasswordField.fill(
        elevenCharacterPassword,
      );

      await expect(resetPasswordPage.weakPasswordError).toContainText(
        "Password must be at least 12 characters long.",
      );
      await resetPasswordPage.confirmButton.click();
      await expect(resetPasswordPage.confirmButton).toBeDisabled();

      await resetPasswordPage.newPasswordField.fill(twelveCharacterPassword);
      await resetPasswordPage.confirmPasswordField.fill(
        twelveCharacterPassword,
      );

      await expect(resetPasswordPage.weakPasswordError).not.toBeVisible();
      await expect(resetPasswordPage.confirmButton).toBeEnabled();

      await resetPasswordPage.newPasswordField.fill(elevenCharacterPassword);
      await expect(
        resetPasswordPage.minimumPasswordLengthCheckIcon,
      ).not.toBeAttached();
      await resetPasswordPage.newPasswordField.blur();
      await resetPasswordPage.confirmPasswordField.fill(
        elevenCharacterPassword,
      );
      await resetPasswordPage.confirmPasswordField.blur();

      await expect(resetPasswordPage.weakPasswordError).toContainText(
        "Password must be at least 12 characters long.",
      );
      await expect(resetPasswordPage.confirmButton).toBeDisabled();

      for (const { password, expectedError } of weakPasswords) {
        await resetPasswordPage.newPasswordField.fill(password);
        await resetPasswordPage.newPasswordField.blur();
        await resetPasswordPage.confirmPasswordField.fill(password);
        await resetPasswordPage.confirmPasswordField.blur();
        await expect(resetPasswordPage.weakPasswordError).toContainText(
          expectedError,
        );
      }
    },
  );
});

test.describe("TOTP flows", () => {
  test("should successfully setup 2FA while signup", async ({
    page,
    context: _context,
  }) => {
    let totpSecret = "";
    const email = generateUniqueEmail();

    await signupUser(email, PLAYWRIGHT_PASSWORD);

    await page.goto("/");
    const signinPage = new SignInPage(page);

    await signinPage.emailInput.fill(email);
    await signinPage.passwordInput.fill(PLAYWRIGHT_PASSWORD);

    await page.route("**/2fa/totp/begin", async (route) => {
      const response = await route.fetch();
      const body = await response.json();
      totpSecret = body.secret.secret;
      await route.fulfill({ response });
    });

    const responsePromise = page.waitForResponse("**/2fa/totp/begin");
    await signinPage.signinButton.click();
    await responsePromise;

    await expect(signinPage.qrCode2FA).toBeVisible();

    // TOTP codes are valid for a 30s window. If the current window is about
    // to close, fill + network latency can push the submit into the next
    // window and the server rejects the code. Wait for a fresh window when
    // we're near the boundary.
    if (authenticator.timeRemaining() < 5) {
      await page.waitForTimeout((authenticator.timeRemaining() + 1) * 1000);
    }
    const token = authenticator.generate(totpSecret);

    await signinPage.fillOTP(token);

    await signinPage.enable2FA.click();

    await expect(signinPage.downloadRecoveryCodes).toBeVisible({
      timeout: 10000,
    });
    await signinPage.downloadRecoveryCodes.click();

    await expect(page).toHaveURL(/.*dashboard\/home/);
  });

  test("should successfully signin using 2FA", async ({
    page,
    context: _context,
  }) => {
    let totpSecret = "";
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);

    const signinPage = new SignInPage(page);
    const homePage = new HomePage(page);

    await page.goto("/");
    await signinPage.emailInput.fill(email);
    await signinPage.passwordInput.fill(PLAYWRIGHT_PASSWORD);

    await page.route("**/2fa/totp/begin", async (route) => {
      const response = await route.fetch();
      const body = await response.json();
      totpSecret = body.secret?.secret || "";
      await route.fulfill({ response });
    });

    const responsePromise = page.waitForResponse("**/2fa/totp/begin");
    await signinPage.signinButton.click();
    await responsePromise;

    await expect(signinPage.qrCode2FA).toBeVisible();

    const token = authenticator.generate(totpSecret);

    await signinPage.fillOTP(token);

    await signinPage.enable2FA.click();

    await expect(signinPage.recoveryCodesText).toBeVisible();

    await signinPage.downloadRecoveryCodes.click();

    await homePage.userAccount.click();
    await homePage.signOut.click();

    await signinPage.emailInput.fill(email);
    await signinPage.passwordInput.fill(PLAYWRIGHT_PASSWORD);
    await signinPage.signinButton.click();

    await page.waitForLoadState("networkidle");
    await page.waitForTimeout(500);

    // When user has 2FA already setup, they're shown verification page
    await expect(signinPage.otpBox2FA).toBeVisible();

    await signinPage.fillOTP(token);

    await signinPage.verifyOTPButton.click();

    await expect(page).toHaveURL(/.*dashboard\/home/);
  });
});

test.describe("Branding flag", () => {
  test("should show T&C and footer links on auth pages when branding flag is OFF", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.route("**/dashboard/config/feature*", async (route) => {
      const response = await route.fetch();
      const json = await response.json();
      if (json && json.features) {
        json.features.branding = false;
      }
      await route.fulfill({ response, json });
    });

    await page.goto("/login");

    await expect(signinPage.tcText).toBeVisible();
    await expect(signinPage.footerText).toBeVisible();
  });

  test("should hide T&C and footer links on auth pages when branding flag is ON", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.route("**/dashboard/config/feature*", async (route) => {
      const response = await route.fetch();
      const json = await response.json();
      if (json && json.features) {
        json.features.branding = true;
      }
      await route.fulfill({ response, json });
    });

    await page.goto("/login");

    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.tcText).not.toBeAttached();
    await expect(signinPage.footerText).not.toBeAttached();
  });
});

test.describe("Email flag behavior", () => {
  test("should display Forgot Password link on login page when email flag is ON", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.route("**/dashboard/config/feature*", async (route) => {
      const response = await route.fetch();
      const json = await response.json();
      if (json && json.features) {
        json.features.email = true;
      }
      await route.fulfill({ response, json });
    });

    await page.goto("/login");

    await expect(signinPage.forgetPasswordLink).toBeVisible();
    await expect(signinPage.forgetPasswordLink).toContainText(
      "Forgot Password?",
    );
    await expect(signinPage.emailSigninLink).toBeVisible();
    await expect(signinPage.emailSigninLink).toContainText(
      "sign in with an email",
    );
  });

  test("should not display Forgot Password link on login page when email flag is OFF", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);

    await page.route("**/dashboard/config/feature*", async (route) => {
      const response = await route.fetch();
      const json = await response.json();
      if (json && json.features) {
        json.features.email = false;
      }
      await route.fulfill({ response, json });
    });

    await page.goto("/login");

    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.forgetPasswordLink).not.toBeVisible();
    await expect(signinPage.emailSigninLink).not.toBeVisible();
  });
});

test.describe("Maintenance mode and Down time", () => {
  test("should display maintenance page instead of auth flow when downTime flag is ON", async ({
    page,
  }) => {
    await page.route("**/dashboard/config/feature*", async (route) => {
      const response = await route.fetch();
      const json = await response.json();
      if (json && json.features) {
        json.features.down_time = true;
      }
      await route.fulfill({ response, json });
    });

    await page.goto("/");

    await expect(
      page.getByText("Hyperswitch Control Center is under maintenance", {
        exact: true,
      }),
    ).toBeVisible();
    await expect(
      page.getByText(
        "Hyperswitch Control Center is under maintenance will be back in an hour",
      ),
    ).toBeVisible();
    await expect(page.getByText("Hey there, Welcome back!")).not.toBeVisible();
  });

  test("should display maintenance alert banner in homepage when maintenance_alert is set", async ({
    page,
    context: _context,
  }) => {
    const maintenanceAlert =
      "Scheduled maintenance window time from 01:30 AM to 06:00 AM IST on 21st Jun";

    await page.route("**/dashboard/config/feature*", async (route) => {
      const response = await route.fetch();
      const json = await response.json();
      if (json && json.features) {
        json.features.maintenance_alert = maintenanceAlert;
      }
      await route.fulfill({ response, json });
    });

    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    await loginUI(page, email, PLAYWRIGHT_PASSWORD);

    await expect(page.getByRole("alert")).toContainText(maintenanceAlert);
  });
});

test.describe("Forgot password disabled flag", () => {
  test("should show Forgot Password link and page when forgot_password_disabled is OFF", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      forgot_password_disabled: false,
    });

    await page.goto("/");

    await expect(signinPage.forgetPasswordLink).toBeVisible();
    await signinPage.forgetPasswordLink.click();
    await expect(page).toHaveURL(/.*dashboard\/forget-password/);
    await expect(signinPage.forgetPasswordHeader).toContainText(
      "Forgot Password?",
    );
    await expect(signinPage.resetPasswordButton).toBeVisible();
  });

  test("should hide Forgot Password link on login page when forgot_password_disabled is ON", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      forgot_password_disabled: true,
    });

    await page.goto("/");

    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.passwordInput).toBeVisible();
    await expect(signinPage.forgetPasswordLink).not.toBeAttached();
    await expect(signinPage.emailSigninLink).toContainText(
      "sign in with an email",
    );
  });

  test("should redirect /forget-password to login when forgot_password_disabled is ON", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      forgot_password_disabled: true,
    });

    await page.goto("/dashboard/forget-password");

    await expect(page).toHaveURL(/.*dashboard\/login/);
    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.resetPasswordButton).not.toBeAttached();
  });

  test("should redirect /forget-password to login when forgot_password_disabled is ON and email is OFF", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: false,
      forgot_password_disabled: true,
    });

    await page.goto("/dashboard/forget-password");

    await expect(page).toHaveURL(/.*dashboard\/login/);
    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.resetPasswordButton).not.toBeAttached();
  });

  test(
    "should still open the reset password link from mail when forgot_password_disabled is ON",
    { tag: "@mail" },
    async ({ page, context: _context }) => {
      const email = generateUniqueEmail();
      const newPassword = "Test@1234567";
      const signinPage = new SignInPage(page);
      const resetPasswordPage = new ResetPasswordPage(page);

      await signupUser(email, PLAYWRIGHT_PASSWORD);
      await requestForgotPasswordAPI(email);
      await setFeatureFlags(page, {
        email: true,
        forgot_password_disabled: true,
      });

      await redirectFromMailInbox(
        page,
        email,
        "Get back to Hyperswitch - Reset Your Password Now!",
      );

      await signinPage.skip2FAButton.click();
      await expect(
        page.getByRole("heading", { name: "Reset password" }),
      ).toBeVisible();
      await resetPasswordPage.newPasswordField.fill(newPassword);
      await resetPasswordPage.confirmPasswordField.fill(newPassword);
      await resetPasswordPage.confirmButton.click();
      await expect(page).toHaveURL(/.*login/);
      await expect(signinPage.passwordChangedToast).toContainText(
        "Password Changed Successfully",
      );
    },
  );
});

test.describe("Sign in magic link fallback flag", () => {
  const signinErrorRoute = /\/user\/v2\/signin(\?|$)/;
  const connectAccountRoute = /\/user\/connect_account(\?|$)/;

  const mockSigninLocked = async (page: Page) => {
    await page.route(signinErrorRoute, async (route) => {
      await route.fulfill({
        status: 429,
        contentType: "application/json",
        body: JSON.stringify({
          error: {
            code: "UR_67",
            message:
              "Account locked after too many failed sign in attempts. Please try again later",
            type: "invalid_request",
          },
        }),
      });
    });
  };

  test("should show Incorrect email or password toast on wrong password when signin_magic_link_fallback is OFF", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: false,
    });

    await page.goto("/");
    await signinPage.login(email, "WrongPassword00#");

    await expect(signinPage.invalidCredsToast).toBeVisible();
    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.passwordInput).toBeVisible();
    await expect(signinPage.magicLinkFallbackSubtext).not.toBeAttached();
  });

  test("should show account locked toast when signin_magic_link_fallback is OFF and backend returns UR_67", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: false,
    });
    await mockSigninLocked(page);

    await page.goto("/");
    await signinPage.login(generateUniqueEmail(), "WrongPassword00#");

    await expect(signinPage.accountLockedToast).toBeVisible();
    await expect(signinPage.passwordInput).toBeVisible();
    await expect(signinPage.magicLinkFallbackSubtext).not.toBeAttached();
  });

  test("should switch to Verify your email on wrong password when signin_magic_link_fallback is ON", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: true,
    });

    let connectAccountCalls = 0;
    page.on("request", (req) => {
      if (connectAccountRoute.test(req.url())) connectAccountCalls += 1;
    });

    await page.goto("/");
    await signinPage.login(email, "WrongPassword00#");

    await expect(signinPage.headerText).toContainText("Verify your email");
    await expect(signinPage.magicLinkFallbackSubtext).toBeVisible();
    await expect(signinPage.emailInput).toHaveValue(email);
    await expect(signinPage.passwordInput).not.toBeAttached();
    await expect(signinPage.signinButton).toContainText("Continue");
    await expect(signinPage.emailSigninLink).toHaveText("Cancel");
    await expect(signinPage.invalidCredsToast).not.toBeAttached();
    expect(connectAccountCalls).toBe(0);
  });

  test("should send a magic link from Verify your email when signin_magic_link_fallback is ON", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: true,
    });

    await page.goto("/");
    await signinPage.login(email, "WrongPassword00#");
    await expect(signinPage.headerText).toContainText("Verify your email");

    const connectAccount = page.waitForRequest(connectAccountRoute);
    await signinPage.signinButton.click();
    const request = await connectAccount;

    expect(request.postDataJSON()).toMatchObject({ email });
    await expect(signinPage.headerText).toContainText(
      "Please check your inbox",
    );
    await expect(signinPage.resetLinkSentContainer).toContainText(
      `A magic link has been sent to ${email}`,
    );
    await expect(signinPage.emailSigninLink).toHaveText("Cancel");
  });

  test("should not reveal an unknown email on Verify your email when signin_magic_link_fallback is ON", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: true,
    });
    await page.route(connectAccountRoute, async (route) => {
      await route.fulfill({
        status: 401,
        contentType: "application/json",
        body: JSON.stringify({
          error: {
            code: "UR_01",
            message: "Incorrect email or password",
            type: "invalid_request",
          },
        }),
      });
    });

    await page.goto("/");
    await signinPage.login(email, "WrongPassword00#");
    await expect(signinPage.headerText).toContainText("Verify your email");

    await signinPage.signinButton.click();

    await expect(signinPage.headerText).toContainText(
      "Please check your inbox",
    );
    await expect(signinPage.invalidCredsToast).not.toBeAttached();
  });

  test("should switch to Verify your email instead of locked toast when signin_magic_link_fallback is ON and backend returns UR_67", async ({
    page,
  }) => {
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: true,
    });
    await mockSigninLocked(page);

    await page.goto("/");
    await signinPage.login(generateUniqueEmail(), "WrongPassword00#");

    await expect(signinPage.headerText).toContainText("Verify your email");
    await expect(signinPage.accountLockedToast).not.toBeAttached();
  });

  test("should return to the password form on Cancel when signin_magic_link_fallback is ON", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: true,
    });

    await page.goto("/");
    await signinPage.login(email, "WrongPassword00#");
    await expect(signinPage.headerText).toContainText("Verify your email");

    await signinPage.emailSigninLink.getByText("Cancel").click();

    await expect(signinPage.headerText).toContainText(
      "Hey there, Welcome back!",
    );
    await expect(signinPage.passwordInput).toBeVisible();
    await expect(signinPage.magicLinkFallbackSubtext).not.toBeAttached();
  });

  test("should not fall back when signin_magic_link_fallback is ON but magic link is not an auth method", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: true,
    });
    await mockAuthMethods(page, ["password"]);

    await page.goto("/");
    await signinPage.login(email, "WrongPassword00#");

    await expect(signinPage.invalidCredsToast).toBeVisible();
    await expect(signinPage.passwordInput).toBeVisible();
    await expect(signinPage.magicLinkFallbackSubtext).not.toBeAttached();
  });

  test("should not fall back when signin_magic_link_fallback is ON but email is OFF", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: false,
      signin_magic_link_fallback: true,
    });

    await page.goto("/");
    await signinPage.login(email, "WrongPassword00#");

    await expect(signinPage.invalidCredsToast).toBeVisible();
    await expect(signinPage.passwordInput).toBeVisible();
    await expect(signinPage.magicLinkFallbackSubtext).not.toBeAttached();
  });

  test("should sign in normally with the correct password when signin_magic_link_fallback is ON", async ({
    page,
  }) => {
    const email = generateUniqueEmail();
    await signupUser(email, PLAYWRIGHT_PASSWORD);
    const signinPage = new SignInPage(page);
    await setFeatureFlags(page, {
      email: true,
      signin_magic_link_fallback: true,
    });

    await page.goto("/");
    await signinPage.login(email, PLAYWRIGHT_PASSWORD);

    await expect(signinPage.headerText2FA).toContainText(
      "Enable Two Factor Authentication",
    );
  });
});
