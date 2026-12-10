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

  let removePasswordMethods = (methods: array<SSOTypes.authMethodResponseType>) =>
    featureFlagValues.passwordDisabled
      ? methods->Array.filter(method => method.auth_method.\"type" != PASSWORD)
      : methods

  let fetchAuthMethodsV1 = async () => {
    try {
      let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")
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
      setAuthMethods(_ => methods->removePasswordMethods)
    } catch {
    | Exn.Error(_) => setAuthMethods(_ => AuthUtils.defaultListOfAuth->removePasswordMethods)
    }
  }

  let fetchAuthMethodsV2 = async () => {
    let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")
    if authId->isEmptyString {
      setAuthMethods(_ => AuthUtils.defaultListOfAuthV2)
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
          ->getArrayFromDict("auth_methods", [])
          ->SSOUtils.getAuthVariantsFromConfig(~ownerName=authId)
        setAuthMethods(_ => methods)
      } catch {
      | Exn.Error(e) => {
          HyperSwitchEntryUtils.removeAuthIdFromSession()
          setAuthMethods(_ => AuthUtils.defaultListOfAuthV2)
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
  }, [featureFlagValues.authV2, featureFlagValues.passwordDisabled])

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
    | None => !emailFeatureFlagEnable && !featureFlagValues.passwordDisabled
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

let useNote = (authType, setAuthType) => {
  open CommonAuthTypes
  let {globalUIConfig: {font: {textColor}}} = React.useContext(ThemeProvider.themeContext)
  let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")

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
