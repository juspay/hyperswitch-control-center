module TermsAndCondition = {
  @react.component
  let make = () => {
    <AddDataAttributes attributes=[("data-testid", "tc-text")]>
      <div id="tc-text" className="text-center text-sm text-gray-300">
        {"By continuing, you agree to our "->React.string}
        <a
          className="underline cursor-pointer"
          href="https://hyperswitch.io/terms-of-services"
          target="__blank">
          {"Terms of Service"->React.string}
        </a>
        {" & "->React.string}
        <a
          className="underline cursor-pointer"
          href="https://hyperswitch.io/privacy-policy"
          target="__blank">
          {"Privacy Policy"->React.string}
        </a>
      </div>
    </AddDataAttributes>
  }
}

module PageFooterSection = {
  @react.component
  let make = () => {
    <div
      className="justify-center text-base flex flex-col md:flex-row md:gap-3 items-center py-5 md:py-7">
      <AddDataAttributes attributes=[("data-testid", "footer")]>
        <div id="footer" className="flex items-center gap-2">
          {"An open-source initiative by "->React.string}
          <a href="https://juspay.in/" target="__blank">
            <img alt="juspay-logo" src={`/icons/juspay-logo-dark.svg`} className="h-3" />
          </a>
        </div>
      </AddDataAttributes>
    </div>
  }
}

module Header = {
  @react.component
  let make = (~authType, ~setAuthType, ~email) => {
    open CommonAuthTypes
    open LogicUtils
    let {globalUIConfig: {font: {textColor}}} = React.useContext(ThemeProvider.themeContext)
    let {isSignUpAllowed} = AuthModuleHooks.useAuthMethods()
    let form = ReactFinalForm.useForm()
    let {email: isMagicLinkEnabled, signupDisabled, authV2} =
      HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
    let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")

    let headerStyle = switch authType {
    | MagicLinkEmailSent
    | MagicLinkFallbackEmailSent
    | ForgetPasswordEmailSent
    | ForgetPassword
    | ResendVerifyEmailSent => "flex flex-col justify-center items-center"
    | _ => "flex flex-col"
    }

    let cardHeaderText = switch authType {
    | LoginWithPassword | LoginWithEmail =>
      authV2 && authId->isNonEmptyString
        ? authId->AuthUtils.getWorkspaceSignInText
        : "Hey there, Welcome back!"
    | MagicLinkFallback => "Verify your email"
    | SignUP => "Welcome to Hyperswitch"
    | MagicLinkEmailSent
    | MagicLinkFallbackEmailSent
    | ForgetPasswordEmailSent
    | ResendVerifyEmailSent => "Please check your inbox"
    | ResetPassword => "Reset Password"
    | ForgetPassword => "Forgot Password?"
    | ResendVerifyEmail => "Resend Verify Email"
    | _ => ""
    }

    let getNoteUI = info => {
      <div className="flex-col items-center justify-center">
        <div> {info->React.string} </div>
        <div className="w-full flex justify-center text-center font-bold">
          {email->React.string}
        </div>
      </div>
    }

    let getHeaderLink = (~prefix, ~authType, ~path, ~suffix) => {
      <div className="flex text-sm items-center gap-2">
        <div className="text-grey-650"> {prefix->React.string} </div>
        <AddDataAttributes attributes=[("data-testid", "card-subtitle")]>
          <div
            onClick={_ => {
              form.resetFieldState("email")
              form.reset(JSON.Encode.object(Dict.make())->Nullable.make)
              setAuthType(_ => authType)
              GlobalVars.appendDashboardPath(~url=path)->RescriptReactRouter.push
            }}
            id="card-subtitle"
            className={`font-semibold ${textColor.primaryNormal} cursor-pointer`}>
            {suffix->React.string}
          </div>
        </AddDataAttributes>
      </div>
    }

    let showInfoIcon = switch authType {
    | MagicLinkEmailSent
    | MagicLinkFallbackEmailSent
    | ForgetPassword
    | ForgetPasswordEmailSent
    | ResendVerifyEmailSent
    | ResendVerifyEmail => true
    | _ => false
    }
    let (signUpAllowed, _) = isSignUpAllowed()
    <div className={`${headerStyle} gap-2 h-fit mb-7 w-96`}>
      <RenderIf condition={showInfoIcon}>
        <div className="flex justify-center my-5">
          {switch authType {
          | MagicLinkEmailSent
          | MagicLinkFallbackEmailSent
          | ForgetPasswordEmailSent
          | ResendVerifyEmailSent =>
            <img alt="mail" className="w-48" src={`/assets/mail.svg`} />
          | ForgetPassword =>
            <img alt="password" className="w-24" src={`/assets/key-password.svg`} />
          | _ => React.null
          }}
        </div>
      </RenderIf>
      <AddDataAttributes attributes=[("data-testid", "card-header")]>
        <h1 id="card-header" className="font-semibold text-xl md:text-2xl">
          {cardHeaderText->React.string}
        </h1>
      </AddDataAttributes>
      {switch authType {
      | LoginWithPassword | LoginWithEmail =>
        signupDisabled
          ? <div className="flex text-sm items-center gap-2">
              <div className="text-grey-650"> {"New to Hyperswitch?"->React.string} </div>
              <ToolTipBinding
                side=Right
                size=Sm
                maxWidth="240px"
                content={"Sign ups are currently disabled. Please reach out to support.global@juspay.io for access."->React.string}>
                <div
                  className={`${Typography.body.md.semibold} ${textColor.primaryNormal} opacity-50 cursor-not-allowed`}>
                  {"Sign up"->React.string}
                </div>
              </ToolTipBinding>
            </div>
          : <RenderIf condition={signUpAllowed}>
              {getHeaderLink(
                ~prefix="New to Hyperswitch?",
                ~authType=SignUP,
                ~path="/register",
                ~suffix="Sign up",
              )}
            </RenderIf>

      | SignUP =>
        getHeaderLink(
          ~prefix="Already using Hyperswitch?",
          ~authType=isMagicLinkEnabled ? LoginWithEmail : LoginWithPassword,
          ~path=`/login?auth_id=${authId}`,
          ~suffix="Sign in",
        )
      | ForgetPassword =>
        <div className="text-md text-center text-grey-650 w-full max-w-md">
          {"Enter your email address associated with your account, and we'll send you a link to reset your password."->React.string}
        </div>
      | MagicLinkFallback =>
        <div className="text-sm text-grey-650">
          {"We'll send a sign in link to your email to continue."->React.string}
        </div>
      | MagicLinkEmailSent | MagicLinkFallbackEmailSent =>
        "A magic link has been sent to "->getNoteUI
      | ForgetPasswordEmailSent => "A reset password link has been sent to "->getNoteUI
      | ResendVerifyEmailSent => "A verify email link has been sent to "->getNoteUI
      | _ => React.null
      }}
    </div>
  }
}
