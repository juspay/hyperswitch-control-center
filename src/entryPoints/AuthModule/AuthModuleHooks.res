open HyperSwitchEntryUtils
open CommonAuthTypes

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

let useAuthLogo = () => {
  let {logoURL} = React.useContext(ThemeProvider.themeContext)
  switch logoURL {
  | Some(url) => (IconWithURL, Some(url))
  | None => (IconWithText, None)
  }
}
