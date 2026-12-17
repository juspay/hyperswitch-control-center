module TermsAndCondition = {
  @react.component
  let make = (~textClass="text-sm text-gray-300") => {
    <AddDataAttributes attributes=[("data-testid", "tc-text")]>
      <div id="tc-text" className={`text-center ${textClass}`}>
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
  let make = (~textClass="text-base", ~logoSrc="/icons/juspay-logo-dark.svg") => {
    <div
      className={`justify-center ${textClass} flex flex-col md:flex-row md:gap-3 items-center py-5 md:py-7`}>
      <AddDataAttributes attributes=[("data-testid", "footer")]>
        <div id="footer" className="flex items-center gap-2">
          {"An open-source initiative by "->React.string}
          <a href="https://juspay.in/" target="__blank">
            <img alt="juspay-logo" src=logoSrc className="h-3" />
          </a>
        </div>
      </AddDataAttributes>
    </div>
  }
}

module EmailSentHeader = {
  @react.component
  let make = (~authType: CommonAuthTypes.authFlow, ~setAuthType, ~email) => {
    let sentInfo = switch authType {
    | ForgetPasswordEmailSent => "A reset password link has been sent to"
    | ResendVerifyEmailSent => "A verify email link has been sent to"
    | _ => "A magic link has been sent to"
    }

    <div className="flex flex-col gap-6 w-full">
      <div
        className={`${Typography.body.md.semibold} text-primary flex items-center gap-1.5 cursor-pointer w-fit`}
        onClick={_ => AuthUtils.goBackFromAuthStep(~authType, ~setAuthType)}>
        <Icon name="nd-arrow-left" size=14 />
        {"Go Back"->React.string}
      </div>
      <div className="flex flex-col gap-2">
        <AddDataAttributes attributes=[("data-testid", "card-header")]>
          <h1 id="card-header" className={`${Typography.heading.md.semibold} text-nd_gray-800`}>
            {"Please check your inbox"->React.string}
          </h1>
        </AddDataAttributes>
        <p className={`${Typography.body.md.regular} text-nd_gray-500 break-words`}>
          {`${sentInfo} `->React.string}
          <span className={`${Typography.body.md.semibold} text-nd_gray-700`}>
            {email->React.string}
          </span>
        </p>
      </div>
      <div className="flex justify-center py-12">
        <img alt="mail" className="w-16" src={`/assets/mail.svg`} />
      </div>
    </div>
  }
}

module Header = {
  @react.component
  let make = (~authType, ~setAuthType, ~email) => {
    open CommonAuthTypes
    let {globalUIConfig: {font: {textColor}}} = React.useContext(ThemeProvider.themeContext)
    let {isSignUpAllowed} = AuthModuleHooks.useAuthMethods()
    let form = ReactFinalForm.useForm()
    let {email: isMagicLinkEnabled, signupDisabled} =
      HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
    let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")
    let workspaceSignInText = AuthModuleHooks.useWorkspaceSignInText()

    let headerStyle = switch authType {
    | ForgetPassword => "flex flex-col justify-center items-center"
    | _ => "flex flex-col"
    }

    let cardHeaderText = switch authType {
    | LoginWithPassword | LoginWithEmail =>
      workspaceSignInText->Option.getOr("Hey there, welcome back!")
    | MagicLinkFallback => "Verify your email"
    | SignUP => "Welcome to Hyperswitch"
    | ResetPassword => "Reset Password"
    | ForgetPassword => "Forgot Password?"
    | ResendVerifyEmail => "Resend Verify Email"
    | _ => ""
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
    | ForgetPassword
    | ResendVerifyEmail => true
    | _ => false
    }
    let (signUpAllowed, _) = isSignUpAllowed()
    switch authType {
    | MagicLinkEmailSent
    | MagicLinkFallbackEmailSent
    | ForgetPasswordEmailSent
    | ResendVerifyEmailSent =>
      <EmailSentHeader authType setAuthType email />
    | _ =>
      <div className={`${headerStyle} gap-2 h-fit w-96`}>
        <RenderIf condition={showInfoIcon}>
          <div className="flex justify-center my-5">
            {switch authType {
            | ResendVerifyEmail => <img alt="mail" className="w-48" src={`/assets/mail.svg`} />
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
        | _ => React.null
        }}
      </div>
    }
  }
}
