module SSOFromRedirect = {
  @react.component
  let make = (~localSSOState) => {
    open SSOTypes
    open APIUtils
    let updateDetails = useUpdateMethod()
    let getURL = useGetURL()
    let {authV2} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

    let {setAuthStatus} = React.useContext(AuthInfoProvider.authStatusContext)

    let signInWithSSO = async () => {
      open AuthUtils
      try {
        let body = switch localSSOState {
        | SSO_FROM_REDIRECT(#Okta(data)) => data->Identity.genericTypeToJson
        | _ => Dict.make()->JSON.Encode.object
        }
        let ssoUrl = getURL(
          ~entityName=V1(USERS),
          ~userType=authV2 ? #SIGN_IN_WITH_SSO_V2 : #SIGN_IN_WITH_SSO,
          ~methodType=Post,
        )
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
      <div className="h-full w-full flex justify-center items-center text-white opacity-90">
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
  let {authV2} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  let oktaMethod = () => {
    open LogicUtils
    let dict = url.search->getDictFromUrlSearchParams
    let okta = {
      code: dict->Dict.get("code")->Option.map(decodeURIComponent),
      state: dict->Dict.get("state")->Option.map(decodeURIComponent),
    }
    setLocalSSOState(_ => SSO_FROM_REDIRECT(#Okta(okta)))
  }

  React.useEffect(() => {
    switch (url.path, auth_id) {
    | (list{"redirect", "oidc", "okta"}, _) => oktaMethod()
    | (list{"redirect", "oidc", "google" | "microsoft_entra_id"}, _) if authV2 => oktaMethod()
    | (_, Some(str)) =>
      if authV2 {
        let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")
        Window.Location.replace(SSOUtils.getSsoAuthUrlV2(~ssoType=str, ~authId))
      } else {
        Window.Location.replace(`${Window.env.apiBaseUrl}/user/auth/url?id=${str}`)
      }
    | _ => ()
    }
    None
  }, [path])

  switch localSSOState {
  | SSO_FROM_REDIRECT(_) => <SSOFromRedirect localSSOState />
  | LOADING => <PageLoaderWrapper.ScreenLoader sectionHeight="h-screen" />
  }
}
