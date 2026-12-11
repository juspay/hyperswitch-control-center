open HyperSwitchEntryUtils

type fetchAuthMethods = unit => promise<unit>
type checkAuthMethodExists = array<SSOTypes.authMethodTypes> => bool
type getAuthMethod = SSOTypes.authMethodTypes => option<array<SSOTypes.authMethodResponseType>>
type isMagicLinkEnabled = unit => bool
type isPasswordEnabled = unit => bool
type isSignUpAllowed = unit => (bool, SSOTypes.authMethodTypes)

type authMethodProps = {
  checkAuthMethodExists: checkAuthMethodExists,
  getAuthMethod: SSOTypes.authMethodTypes => option<array<SSOTypes.authMethodResponseType>>,
  fetchAuthMethods: fetchAuthMethods,
  isPasswordEnabled: isPasswordEnabled,
  isMagicLinkEnabled: isMagicLinkEnabled,
  isSignUpAllowed: isSignUpAllowed,
}
let useAuthMethods = (): authMethodProps => {
  open APIUtils
  open LogicUtils

  let getURL = useGetURL()
  let featureFlagValues = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let fetchDetails = useGetMethod(~showErrorToast=false)

  let {authMethods, setAuthMethods} = React.useContext(AuthInfoProvider.authStatusContext)
  let {passwordDisabled} = featureFlagValues

  let fetchAuthMethodsV1 = async () => {
    try {
      let authId = getSessionData(~key="auth_id")
      let authListUrl = getURL(
        ~entityName=V1(USERS),
        ~userType=#GET_AUTH_LIST,
        ~methodType=Get,
        ~queryParameters=Some(`auth_id=${authId}`),
      )

      let json = await fetchDetails(`${authListUrl}`)
      let arrayFromJson = json->getArrayFromJson([])
      let methods = if arrayFromJson->Array.length === 0 {
        AuthUtils.defaultListOfAuth
      } else {
        let typedvalue = arrayFromJson->SSOUtils.getAuthVariants
        typedvalue->Array.sort((item1, item2) => {
          if item1.auth_method.\"type" == PASSWORD {
            -1.
          } else if item2.auth_method.\"type" == PASSWORD {
            1.
          } else {
            0.
          }
        })
        typedvalue
      }
      let allowedMethods = methods->SSOUtils.removePasswordMethods(~passwordDisabled)
      setAuthMethods(_ =>
        allowedMethods->isEmptyArray
          ? AuthUtils.defaultListOfAuth->SSOUtils.removePasswordMethods(~passwordDisabled)
          : allowedMethods
      )
    } catch {
    | Exn.Error(_) =>
      setAuthMethods(_ =>
        AuthUtils.defaultListOfAuth->SSOUtils.removePasswordMethods(~passwordDisabled)
      )
    }
  }

  let fetchAuthMethodsV2 = async () => {
    let authId = getSessionData(~key="auth_id")
    let defaultMethods =
      AuthUtils.defaultListOfAuth->SSOUtils.removePasswordMethods(~passwordDisabled=true)
    if authId->isEmptyString {
      setAuthMethods(_ => defaultMethods)
    } else {
      try {
        let authConfigUrl = getURL(
          ~entityName=V1(USERS),
          ~userType=#GET_AUTH_CONFIG_BY_NAME,
          ~methodType=Get,
          ~id=Some(authId),
        )
        let json = await fetchDetails(authConfigUrl)
        let methods =
          json
          ->getDictFromJsonObject
          ->getJsonObjectFromDict("auth_methods")
          ->getArrayDataFromJson(dict =>
            dict->SSOUtils.getTypedValueFromAuthConfig(~ownerName=authId)
          )
          ->Array.keepSome
        setAuthMethods(_ => methods)
      } catch {
      | Exn.Error(e) => {
          removeSessionData(~key="auth_id")
          setAuthMethods(_ => defaultMethods)
          Exn.raiseError(e->Exn.message->Option.getOr("Failed to fetch auth methods"))
        }
      }
    }
  }

  let fetchAuthMethods = React.useCallback(async () => {
    if featureFlagValues.authV2 {
      await fetchAuthMethodsV2()
    } else {
      await fetchAuthMethodsV1()
    }
  }, [featureFlagValues.authV2, passwordDisabled])

  let checkAuthMethodExists = React.useCallback(methods => {
    authMethods->Array.some(v => {
      let authMethod = v.auth_method.\"type"
      methods->Array.includes(authMethod)
    })
  }, [authMethods])

  let getAuthMethod = React.useCallback(authMethod => {
    let value = authMethods->Array.filter(v => {
      let method = v.auth_method.\"type"
      authMethod == method
    })
    value->getNonEmptyArray
  }, [authMethods])

  let isMagicLinkEnabled = React.useCallback(() => {
    let method: SSOTypes.authMethodTypes = MAGIC_LINK
    featureFlagValues.email && getAuthMethod(method)->Option.isSome
  }, [authMethods])

  let isPasswordEnabled = React.useCallback(() => {
    let method: SSOTypes.authMethodTypes = PASSWORD
    featureFlagValues.email && getAuthMethod(method)->Option.isSome
  }, [authMethods])

  let isSignUpAllowed = React.useCallback(() => {
    open SSOTypes
    let magicLinkmethod = getAuthMethod(MAGIC_LINK)
    let passwordmethod = getAuthMethod(PASSWORD)
    let emailFeatureFlagEnable = featureFlagValues.email

    let isSingUpAllowedinMagicLink = switch magicLinkmethod {
    | Some(magicLinkData) =>
      magicLinkData->Array.some(v => v.allow_signup && emailFeatureFlagEnable)
    | None => emailFeatureFlagEnable
    }

    let isSingUpAllowedinPassword = switch passwordmethod {
    | Some(passwordData) => passwordData->Array.some(v => v.allow_signup)
    | None => !emailFeatureFlagEnable && !passwordDisabled
    }

    let isLiveMode = featureFlagValues.isLiveMode

    if isLiveMode {
      // Singup not allowed in Prod
      (false, INVALID)
    } else if isSingUpAllowedinMagicLink {
      // Singup is allowed if email feature flag and allow_signup in the magicLink method is true
      (true, MAGIC_LINK)
    } else if isSingUpAllowedinPassword {
      // Singup is allowed if email feature flag and allow_signup in the password method is true
      (true, PASSWORD)
    } else {
      (false, INVALID)
    }
  }, [authMethods])

  {
    fetchAuthMethods,
    checkAuthMethodExists,
    getAuthMethod,
    isMagicLinkEnabled,
    isPasswordEnabled,
    isSignUpAllowed,
  }
}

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

let useNote = (authType, setAuthType) => {
  open CommonAuthTypes
  let {globalUIConfig: {font: {textColor}}} = React.useContext(ThemeProvider.themeContext)
  let authId = getSessionData(~key="auth_id")

  let {isMagicLinkEnabled, isPasswordEnabled} = useAuthMethods()
  let {passwordDisabled} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  let getFooterLinkComponent = (~btnText, ~authType, ~path) => {
    <div
      onClick={_ => {
        setAuthType(_ => authType)
        GlobalVars.appendDashboardPath(~url=path)->RescriptReactRouter.push
      }}
      className={`text-sm text-center ${textColor.primaryNormal} cursor-pointer hover:underline underline-offset-2`}>
      {btnText->React.string}
    </div>
  }

  let onCancelClick = (~path) => {
    GlobalVars.appendDashboardPath(~url=path)->RescriptReactRouter.push
  }

  <div className="w-96">
    {switch authType {
    | LoginWithEmail =>
      <RenderIf condition={isPasswordEnabled() && isMagicLinkEnabled()}>
        {getFooterLinkComponent(
          ~btnText="sign in using password",
          ~authType=LoginWithPassword,
          ~path=`/login?auth_id=${authId}`,
        )}
      </RenderIf>
    | LoginWithPassword =>
      <RenderIf condition={isMagicLinkEnabled()}>
        {getFooterLinkComponent(
          ~btnText="sign in with an email",
          ~authType=LoginWithEmail,
          ~path=`/login?auth_id=${authId}`,
        )}
      </RenderIf>
    | SignUP =>
      <RenderIf condition={isMagicLinkEnabled()}>
        <p className="text-center text-sm">
          {(
            passwordDisabled
              ? "We'll be emailing you a magic link for a password-free experience."
              : "We'll be emailing you a magic link for a password-free experience, you can always choose to setup a password later."
          )->React.string}
        </p>
      </RenderIf>
    | ForgetPassword
    | MagicLinkFallback
    | MagicLinkEmailSent
    | MagicLinkFallbackEmailSent
    | ForgetPasswordEmailSent
    | ResendVerifyEmailSent =>
      <div className="w-full flex justify-center">
        <div
          onClick={_ =>
            switch authType {
            | MagicLinkFallback | MagicLinkFallbackEmailSent => setAuthType(_ => LoginWithPassword)
            | _ =>
              let backState = switch authType {
              | ForgetPasswordEmailSent => ForgetPassword
              | ResendVerifyEmailSent => ResendVerifyEmail
              | ForgetPassword | MagicLinkEmailSent | _ => LoginWithEmail
              }
              let backUrl = switch authType {
              | ForgetPasswordEmailSent => "/forget-password"
              | ResendVerifyEmailSent => "/resend-mail"
              | ForgetPassword | MagicLinkEmailSent | _ => `/login?auth_id=${authId}`
              }
              setAuthType(_ => backState)
              onCancelClick(~path=backUrl)
            }}
          className={`text-sm text-center ${textColor.primaryNormal} hover:underline underline-offset-2 cursor-pointer w-fit`}>
          {"Cancel"->React.string}
        </div>
      </div>
    | _ => React.null
    }}
  </div>
}
