@react.component
let make = (~setSelectedAuthId) => {
  open FramerMotion.Motion
  open CommonAuthTypes
  open AuthProviderTypes
  open APIUtils

  let getAuthSelectRequest = AuthModuleHooks.useAuthSelectRequest()

  let {setAuthStatus, authMethods} = React.useContext(AuthInfoProvider.authStatusContext)
  let {fetchAuthMethods} = AuthModuleHooks.useAuthMethods()
  let updateDetails = useUpdateMethod()
  let {isPasswordEnabled, isMagicLinkEnabled} = AuthModuleHooks.useAuthMethods()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Success)
  let featureFlagValues = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let (logoVariant, iconUrl) = switch Window.env.urlThemeConfig.logoUrl {
  | Some(url) => (IconWithURL, Some(url))
  | _ => (IconWithText, None)
  }

  let getAuthMethods = async () => {
    try {
      setScreenState(_ => Loading)
      let _ = await fetchAuthMethods()
      setScreenState(_ => Success)
    } catch {
    | _ => setScreenState(_ => Success)
    }
  }

  let handleTerminateSSO = async (method: SSOTypes.authMethodResponseType) => {
    open AuthUtils
    try {
      let (terminateURL, body) = getAuthSelectRequest(method)
      let response = await updateDetails(terminateURL, body, Post)
      setSelectedAuthId(_ => method.id)
      setAuthStatus(PreLogin(getPreLoginInfo(response)))
    } catch {
    | _ => setAuthStatus(LoggedOut)
    }
  }

  React.useEffect(() => {
    getAuthMethods()->ignore
    None
  }, [])

  let renderComponentForAuthTypes = (method: SSOTypes.authMethodResponseType) => {
    let authMethodType = method.auth_method.\"type"
    let authMethodName = method.auth_method.name

    switch (authMethodType, authMethodName) {
    | (PASSWORD, #Password) =>
      <Button
        text="Continue with Password"
        buttonType={Primary}
        buttonSize={Large}
        customButtonStyle="!w-full"
        onClick={_ => handleTerminateSSO(method)->ignore}
      />
    | (OPEN_ID_CONNECT, #Okta | #Google | #Github | #Microsoft_Entra_Id) =>
      <Button
        text={`Login with ${authMethodName->SSOUtils.getAuthNameDisplayText}`}
        leftIcon={authMethodName->SSOUtils.getSsoButtonIcon}
        buttonType=Secondary
        buttonSize={Large}
        customButtonStyle="!w-full"
        onClick={_ => handleTerminateSSO(method)->ignore}
      />
    | (MAGIC_LINK, #Magic_Link) =>
      <RenderIf condition={isMagicLinkEnabled() && !isPasswordEnabled()}>
        <Button
          text="Continue with Magic Link"
          buttonType={Primary}
          buttonSize={Large}
          customButtonStyle="!w-full"
          onClick={_ => handleTerminateSSO(method)->ignore}
        />
      </RenderIf>
    | (_, _) => React.null
    }
  }

  let authMethodsList =
    authMethods
    ->Array.mapWithIndex((authMethod, index) =>
      <React.Fragment key={index->Int.toString}>
        {authMethod->renderComponentForAuthTypes}
        <RenderIf
          condition={authMethods->SSOUtils.checkToRenderOr(index, featureFlagValues.email) &&
            index != authMethods->Array.length - 1}>
          {PreLoginUtils.divider}
        </RenderIf>
      </React.Fragment>
    )
    ->React.array

  <PageLoaderWrapper screenState>
    <RenderIf condition={featureFlagValues.newAuthDesign}>
      <CommonAuthHelper.AuthCardLayout logoVariant iconUrl childrenStyle="flex flex-col gap-4">
        authMethodsList
      </CommonAuthHelper.AuthCardLayout>
    </RenderIf>
    <RenderIf condition={!featureFlagValues.newAuthDesign}>
      <HSwitchUtils.BackgroundImageWrapper
        customPageCss="flex flex-col items-center  overflow-scroll ">
        <div
          className="h-full flex flex-col items-center justify-between text-nd_gray-0 w-full mobile:w-30-rem">
          <div className="flex flex-col items-center gap-6 flex-1 mt-32 w-30-rem">
            <Div layoutId="form" className="bg-white w-full text-black mobile:border rounded-lg">
              <div className="px-7 py-6">
                <Div layoutId="logo">
                  <HyperSwitchLogo logoHeight="h-6" logoVariant iconUrl />
                </Div>
              </div>
              <Div layoutId="border" className="border-b w-full" />
              <div className="flex flex-col gap-4 p-7"> authMethodsList </div>
            </Div>
          </div>
        </div>
      </HSwitchUtils.BackgroundImageWrapper>
    </RenderIf>
  </PageLoaderWrapper>
}
