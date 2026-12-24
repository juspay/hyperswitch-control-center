module AuthHeaderWrapper = {
  @react.component
  let make = (~children, ~childrenStyle="") => {
    open FramerMotion.Motion

    let {branding, newAuthDesign, isLiveMode} =
      HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
    let (logoVariant, iconUrl) = AuthModuleHooks.useAuthLogo()
    let url = RescriptReactRouter.useUrl()
    let isLoginPage = switch url.path->HSwitchUtils.urlPath {
    | list{"login"} => true
    | _ => false
    }

    let selfHostingMessage = (~textClass) =>
      <RenderIf condition={isLoginPage && !isLiveMode}>
        <div className={`text-center ${textClass}`}>
          {"For learning and experimentation, "->React.string}
          <a
            href="https://docs.hyperswitch.io/#try-hyperswitch-deployment-quickly"
            className="underline cursor-pointer">
            {"run Hyperswitch locally"->React.string}
          </a>
          {"."->React.string}
        </div>
      </RenderIf>

    <>
      <RenderIf condition={newAuthDesign}>
        <CommonAuthHelper.AuthCardLayout
          logoVariant
          iconUrl
          childrenStyle
          belowCard={selfHostingMessage(
            ~textClass=`${Typography.body.sm.regular} text-nd_gray-500`,
          )}>
          children
        </CommonAuthHelper.AuthCardLayout>
      </RenderIf>
      <RenderIf condition={!newAuthDesign}>
        <HSwitchUtils.BackgroundImageWrapper
          customPageCss="flex flex-col items-center justify-center overflow-scroll">
          <div
            className="h-full flex flex-col items-center justify-between text-nd_gray-0 w-full mobile:w-30-rem">
            <div className="flex flex-col items-center gap-6 flex-1 mt-4 mobile:my-20">
              <Div layoutId="form" className="bg-white w-full text-black mobile:border rounded-lg">
                <div className="px-7 py-6">
                  <Div layoutId="logo">
                    <HyperSwitchLogo logoHeight="h-6" logoVariant iconUrl />
                  </Div>
                </div>
                <Div layoutId="border" className="border-b w-full" />
                <div className={`p-7 ${childrenStyle}`}> {children} </div>
              </Div>
              {selfHostingMessage(~textClass="text-sm text-gray-300")}
            </div>
            <RenderIf condition={!branding}>
              <div className="flex flex-col items-center">
                <Div
                  layoutId="footer-links"
                  className="justify-center text-sm mobile:text-base flex flex-col mobile:flex-row mobile:gap-3 items-center w-full max-w-xl text-center">
                  <CommonAuth.TermsAndCondition />
                </Div>
                <CommonAuth.PageFooterSection />
              </div>
            </RenderIf>
          </div>
        </HSwitchUtils.BackgroundImageWrapper>
      </RenderIf>
    </>
  }
}

@react.component
let make = (~children) => {
  open APIUtils
  open AuthUtils
  open LogicUtils
  open APIUtilsTypes
  let getURL = useGetURL()

  let url = RescriptReactRouter.useUrl()
  let updateDetails = useUpdateMethod()
  let {fetchAuthMethods, checkAuthMethodExists} = AuthModuleHooks.useAuthMethods()
  let {authStatus, setAuthStatus, authMethods, setAuthStateToLogout} = React.useContext(
    AuthInfoProvider.authStatusContext,
  )
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Success)
  let {authV2, isLiveMode, newAuthDesign} =
    HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {globalUIConfig: {font: {textColor}}} = React.useContext(ThemeProvider.themeContext)
  let workspaceSignInText = AuthModuleHooks.useWorkspaceSignInText()
  let isWorkspaceLogin = workspaceSignInText->Option.isSome
  let (isLoginStep, setIsLoginStep) = React.useState(_ => true)

  let getAuthDetails = () => {
    let preLoginInfo = getPreLoginDetailsFromLocalStorage()
    let loggedInInfo = getUserInfoDetailsFromLocalStorage()

    if preLoginInfo.token->Option.isSome && preLoginInfo.token_type->isNonEmptyString {
      setAuthStatus(PreLogin(preLoginInfo))
    } else if loggedInInfo.token->Option.isSome {
      setAuthStatus(LoggedIn(Auth(loggedInInfo)))
    } else {
      CommonAuthUtils.handleSwitchUserQueryParam(~url)
      setAuthStatus(LoggedOut)
    }
  }

  let getDetailsFromEmail = async () => {
    open CommonAuthUtils
    try {
      let tokenFromUrl = url.search->getDictFromUrlSearchParams->Dict.get("token")
      let url = getURL(~entityName=V1(USERS), ~userType=#FROM_EMAIL, ~methodType=Post)
      switch tokenFromUrl {
      | Some(token) => {
          Window.History.replaceState(Nullable.null, "", Window.Location.pathName)
          let response = await updateDetails(url, token->generateBodyForEmailRedirection, Post)
          setAuthStatus(PreLogin(AuthUtils.getPreLoginInfo(response, ~email_token=Some(token))))
        }
      | None => setAuthStatus(LoggedOut)
      }
    } catch {
    | _ => {
        setAuthStatus(LoggedOut)
        setScreenState(_ => Success)
      }
    }
  }

  let handleRedirectFromSSO = () => {
    let info = getPreLoginDetailsFromLocalStorage()->SSOUtils.ssoDefaultValue
    setAuthStatus(PreLogin(info))
  }

  let handleOIDCAuthorize = () => {
    let queryString = url.search
    if queryString->isEmptyString {
      setScreenState(_ => PageLoaderWrapper.Error("Missing authorization parameters."))
    } else {
      let apiUrl = getURL(~entityName=V1(OIDC_AUTHORIZE), ~methodType=Get)
      Window.Location.replace(`${apiUrl}?${queryString}`)
    }
  }

  let getSsoAuthUrl = AuthModuleHooks.useSsoAuthUrl()

  let handleLoginWithSso = id => {
    switch id {
    | Some(method_id) => Window.Location.replace(getSsoAuthUrl(method_id))
    | _ => ()
    }
  }

  React.useEffect(() => {
    switch url.path {
    //redirection urls from email
    | list{"user", "login"}
    | list{"user", "verify_email"}
    | list{"user", "set_password"}
    | list{"user", "accept_invite_from_email"} =>
      getDetailsFromEmail()->ignore
    //redirection url from sso
    | list{"redirect", "oidc", ..._} => handleRedirectFromSSO()
    //redirection url from oidc authorize
    | list{"oauth2", "authorize"} => handleOIDCAuthorize()
    | list{"register"} => setAuthStateToLogout()
    | _ => getAuthDetails()
    }
    None
  }, [])

  let getAuthMethods = async () => {
    try {
      setScreenState(_ => Loading)
      let _ = await fetchAuthMethods()
      setScreenState(_ => Success)
    } catch {
    | _ => {
        redirectToLogin()
        setScreenState(_ => Success)
      }
    }
  }

  React.useEffect(() => {
    if authStatus === LoggedOut {
      getAuthMethods()->ignore
      AuthUtils.redirectToLogin()
    }
    None
  }, [authStatus])

  let renderComponentForAuthTypes = (method: SSOTypes.authMethodResponseType) => {
    let authMethodType = method.auth_method.\"type"
    let authMethodName = method.auth_method.name
    switch (authMethodType, authMethodName) {
    | (OPEN_ID_CONNECT, #Okta | #Google | #Github | #Microsoft_Entra_Id) =>
      <Button
        text={`Continue with ${authMethodName->SSOUtils.getAuthNameDisplayText}`}
        leftIcon={authMethodName->SSOUtils.getSsoButtonIcon}
        buttonType=Secondary
        customButtonStyle="!w-full"
        onClick={_ => handleLoginWithSso(method.id)}
      />
    | (_, _) => React.null
    }
  }

  <div className="font-inter-style">
    {switch authStatus {
    | LoggedOut =>
      <PageLoaderWrapper screenState sectionHeight="h-screen">
        <AuthHeaderWrapper childrenStyle="flex flex-col gap-4">
          <RenderIf condition={isWorkspaceLogin && !checkAuthMethodExists([PASSWORD, MAGIC_LINK])}>
            <p className={Typography.heading.lg.semibold}>
              {workspaceSignInText->Option.getOr("")->React.string}
            </p>
          </RenderIf>
          <RenderIf condition={checkAuthMethodExists([PASSWORD, MAGIC_LINK])}>
            <TwoFaAuthScreen setAuthStatus setIsLoginStep />
          </RenderIf>
          <RenderIf condition={checkAuthMethodExists([OPEN_ID_CONNECT])}>
            <RenderIf condition={checkAuthMethodExists([PASSWORD, MAGIC_LINK])}>
              {PreLoginUtils.divider}
            </RenderIf>
            {authMethods
            ->Array.mapWithIndex((authMethod, index) =>
              <React.Fragment key={index->Int.toString}>
                {authMethod->renderComponentForAuthTypes}
              </React.Fragment>
            )
            ->React.array}
          </RenderIf>
          <RenderIf condition={authV2 && !isWorkspaceLogin && isLoginStep}>
            <WorkspaceLogin />
          </RenderIf>
          <RenderIf condition={isWorkspaceLogin && isLoginStep}>
            <WorkspaceLogin.UseDifferentWorkspace />
          </RenderIf>
          <RenderIf
            condition={!isLiveMode &&
            isLoginStep &&
            switch url.path->HSwitchUtils.urlPath {
            | list{"login"} => true
            | _ => false
            }}>
            <div
              className={newAuthDesign
                ? `${Typography.body.md.regular} text-center text-nd_gray-500`
                : "text-sm text-center text-grey-650"}>
              {"Evaluating Hyperswitch for your business? "->React.string}
              <a
                href="https://hyperswitch.io/contact-us?country=us"
                className={`font-semibold ${textColor.primaryNormal} hover:underline`}>
                {"Talk to our team"->React.string}
              </a>
            </div>
          </RenderIf>
        </AuthHeaderWrapper>
      </PageLoaderWrapper>
    | PreLogin(_) => <DecisionScreen />
    | LoggedIn(_token) => children
    | CheckingAuthStatus => <PageLoaderWrapper.ScreenLoader sectionHeight="h-screen" />
    }}
  </div>
}
