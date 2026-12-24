module SSOFromRedirect = {
  @react.component
  let make = (~localSSOState) => {
    open SSOTypes
    open APIUtils
    let updateDetails = useUpdateMethod()
    let ssoUrl = AuthModuleHooks.useSsoSignInUrl()

    let {setAuthStatus} = React.useContext(AuthInfoProvider.authStatusContext)
    let {newAuthDesign} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
    let textColor = newAuthDesign ? "text-nd_gray-700" : "text-white"

    let signInWithSSO = async () => {
      open AuthUtils
      try {
        let body = switch localSSOState {
        | SSO_FROM_REDIRECT(#Okta(data)) => data->Identity.genericTypeToJson
        | _ => Dict.make()->JSON.Encode.object
        }
        let response = await updateDetails(ssoUrl, body, Post)
        setAuthStatus(PreLogin(getPreLoginInfo(response)))
      } catch {
      | _ => setAuthStatus(LoggedOut)
      }
    }

    React.useEffect(() => {
      signInWithSSO()->ignore
      None
    }, [])

    <HSwitchUtils.BackgroundImageWrapper customPageCss="font-semibold md:text-3xl p-16">
      <div className={`h-full w-full flex justify-center items-center ${textColor} opacity-90`}>
        {"You will be redirected to the dashboard..."->React.string}
      </div>
    </HSwitchUtils.BackgroundImageWrapper>
  }
}

@react.component
let make = (~auth_id: option<string>) => {
  open SSOTypes
  let url = RescriptReactRouter.useUrl()
  let path = url.path->List.toArray->Array.joinWith("/")
  let (localSSOState, setLocalSSOState) = React.useState(_ => LOADING)
  let getSsoAuthUrl = AuthModuleHooks.useSsoAuthUrl()

  let handleOidcRedirect = () => {
    open LogicUtils
    let dict = url.search->getDictFromUrlSearchParams
    let getParam = key => dict->Dict.get(key)->Option.map(decodeURIComponent)
    let okta = {
      code: getParam("code"),
      state: getParam("state"),
    }
    setLocalSSOState(_ => SSO_FROM_REDIRECT(#Okta(okta)))
  }

  React.useEffect(() => {
    switch (url.path, auth_id) {
    | (list{"redirect", "oidc", provider}, _) if provider->SSOUtils.isSsoRedirectProvider =>
      handleOidcRedirect()
    | (_, Some(str)) => Window.Location.replace(getSsoAuthUrl(str))
    | _ => ()
    }
    None
  }, [path])

  switch localSSOState {
  | SSO_FROM_REDIRECT(_) => <SSOFromRedirect localSSOState />
  | LOADING => <PageLoaderWrapper.ScreenLoader sectionHeight="h-screen" />
  }
}
