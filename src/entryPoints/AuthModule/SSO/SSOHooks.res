open HyperSwitchEntryUtils

let useWorkspaceSignInText = () => {
  open LogicUtils
  let {authV2} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let authId = getSessionData(~key="auth_id")

  authV2 ? authId->getNonEmptyString->Option.map(AuthUtils.getWorkspaceSignInText) : None
}

let useConnectAccountUrl = () => {
  open APIUtils
  open LogicUtils
  let getURL = useGetURL()
  let {authV2} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  () => {
    let authId = getSessionData(~key="auth_id")
    let themeId = getThemeIdfromStore()->Option.getOr("")
    let domain = HSLocalStorage.getDomainfromStore()->Option.getOr("")
    if authV2 {
      getURL(
        ~entityName=V1(USERS),
        ~userType=#CONNECT_ACCOUNT_V2,
        ~methodType=Post,
        ~queryParameters=Some(
          authId->isNonEmptyString
            ? `auth_owner_name=${authId->encodeURIComponent}&theme_id=${themeId}`
            : `theme_id=${themeId}`,
        ),
      )
    } else {
      getURL(
        ~entityName=V1(USERS),
        ~userType=#CONNECT_ACCOUNT,
        ~methodType=Post,
        ~queryParameters=Some(`auth_id=${authId}&domain=${domain}&theme_id=${themeId}`),
      )
    }
  }
}

let useSsoAuthUrl = () => {
  open APIUtils
  let getURL = useGetURL()
  let {authV2} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  id =>
    if authV2 {
      let authId = getSessionData(~key="auth_id")
      getURL(
        ~entityName=V1(USERS),
        ~userType=#GET_SSO_AUTH_URL_V2,
        ~methodType=Get,
        ~queryParameters=Some(`sso_type=${id}&auth_owner_name=${authId->encodeURIComponent}`),
      )
    } else {
      getURL(
        ~entityName=V1(USERS),
        ~userType=#GET_SSO_AUTH_URL,
        ~methodType=Get,
        ~queryParameters=Some(`id=${id}`),
      )
    }
}

let useSsoSignInUrl = () => {
  open APIUtils
  let getURL = useGetURL()
  let {authV2} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  getURL(
    ~entityName=V1(USERS),
    ~userType=authV2 ? #SIGN_IN_WITH_SSO_V2 : #SIGN_IN_WITH_SSO,
    ~methodType=Post,
  )
}

let useAuthSelectRequest = () => {
  open APIUtils
  open LogicUtils
  let getURL = useGetURL()
  let {authV2} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  (method: SSOTypes.authMethodResponseType) =>
    if authV2 {
      (
        getURL(~entityName=V1(USERS), ~userType=#AUTH_SELECT_V2, ~methodType=Post),
        method->SSOUtils.getAuthSelectV2Body(~authId=getSessionData(~key="auth_id")),
      )
    } else {
      let body = Dict.make()
      body->setOptionString("id", method.id)
      (
        getURL(~entityName=V1(USERS), ~userType=#AUTH_SELECT, ~methodType=Post),
        body->JSON.Encode.object,
      )
    }
}
