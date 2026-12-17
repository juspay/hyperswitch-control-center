@react.component
let make = (~setAuthStatus, ~setIsLoginStep) => {
  open CommonAuthTypes
  let url = RescriptReactRouter.useUrl()
  let (_mode, setMode) = React.useState(_ => TestButtonMode)
  let {
    isMagicLinkEnabled,
    checkAuthMethodExists,
    isPasswordEnabled,
  } = AuthModuleHooks.useAuthMethods()
  let {isLiveMode} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let pageViewEvent = MixpanelHook.usePageView()
  let featureFlagDetails = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let authInitState =
    featureFlagDetails.passwordDisabled || (isMagicLinkEnabled() && !isPasswordEnabled())
      ? LoginWithEmail
      : LoginWithPassword

  let (authType, setAuthType) = React.useState(_ => authInitState)

  React.useEffect(() => {
    if isLiveMode {
      setMode(_ => LiveButtonMode)
    } else {
      setMode(_ => TestButtonMode)
    }

    switch url.path {
    //redirection url check for email
    | list{"user", "verify_email"} => setAuthType(_ => EmailVerify)
    | list{"user", "set_password"} =>
      checkAuthMethodExists([PASSWORD]) ? setAuthType(_ => ResetPassword) : ()
    | list{"user", "accept_invite_from_email"} => setAuthType(_ => ActivateFromEmail)
    | _ =>
      //redirection url for dashboard
      switch url.path->HSwitchUtils.urlPath {
      | list{"login"} =>
        setAuthType(_ =>
          featureFlagDetails.passwordDisabled || isMagicLinkEnabled()
            ? LoginWithEmail
            : LoginWithPassword
        )
      | list{"forget-password"} =>
        if featureFlagDetails.forgotPasswordDisabled || featureFlagDetails.passwordDisabled {
          AuthUtils.redirectToLogin()
        } else if checkAuthMethodExists([PASSWORD]) {
          setAuthType(_ => ForgetPassword)
        }
      | list{"register"} => !isLiveMode ? setAuthType(_ => SignUP) : AuthUtils.redirectToLogin()
      | _ => ()
      }
    }
    None
  }, [url.path])

  React.useEffect(() => {
    setAuthType(_ => authType)
    setIsLoginStep(_ =>
      switch authType {
      | LoginWithPassword | LoginWithEmail => true
      | _ => false
      }
    )
    None
  }, [authType])

  React.useEffect(() => {
    let path = url.path->List.toArray->Array.joinWith("/")
    if featureFlagDetails.mixpanel {
      pageViewEvent(~path)->ignore
    }

    None
  }, (featureFlagDetails.mixpanel, authType))

  <SignInForm setAuthStatus authType setAuthType />
}
