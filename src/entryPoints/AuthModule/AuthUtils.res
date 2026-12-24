let userInfoStorageKey = "USER_INFO"

let getAuthInfo = json => {
  open LogicUtils
  open AuthProviderTypes
  let dict = json->JsonFlattenUtils.flattenObject(false)
  let totpInfo = {
    token: getString(dict, "token", "")->getNonEmptyString,
  }
  totpInfo
}
let storeEmailTokenTmp = emailToken => {
  LocalStorage.setItem("email_token", emailToken)
}

let getEmailTmpToken = () => {
  LocalStorage.getItem("email_token")->Nullable.toOption
}

let getEmailTokenValue = email_token => {
  switch email_token {
  | Some(str) => {
      str->storeEmailTokenTmp
      email_token
    }
  | None => getEmailTmpToken()
  }
}

let getPreLoginInfo = (~email_token=None, json) => {
  open LogicUtils
  let dict = json->JsonFlattenUtils.flattenObject(false)
  let preLoginInfo: AuthProviderTypes.preLoginType = {
    token: dict->getString("token", "")->getNonEmptyString,
    token_type: dict->getString("token_type", ""),
    email_token: getEmailTokenValue(email_token),
  }
  preLoginInfo
}

let setDetailsToLocalStorage = (json, key) => {
  LocalStorage.setItem(key, json->JSON.stringifyAny->Option.getOr(""))
}

let getPreLoginDetailsFromLocalStorage = () => {
  open LogicUtils
  let json = LocalStorage.getItem("PRE_LOGIN_INFO")->getValFromNullableValue("")->safeParse
  json->getPreLoginInfo
}

let getUserInfoDetailsFromLocalStorage = () => {
  open LogicUtils
  let json = LocalStorage.getItem(userInfoStorageKey)->getValFromNullableValue("")->safeParse
  json->getAuthInfo
}

let defaultListOfAuth: array<SSOTypes.authMethodResponseType> = [
  {
    id: None,
    auth_id: "defaultpasswordAuthId",
    auth_method: {
      \"type": PASSWORD,
      name: #Password,
    },
    allow_signup: true,
  },
  {
    id: None,
    auth_id: "defaultmagicLinkId",
    auth_method: {
      \"type": MAGIC_LINK,
      name: #Magic_Link,
    },
    allow_signup: true,
  },
]

let getWorkspaceSignInText = authId => `Sign in to ${authId->LogicUtils.capitalizeString}`

let workspaceNotFoundText = "Workspace not found"

let redirectToLogin = () => {
  open HyperSwitchEntryUtils
  open GlobalVars
  open LogicUtils

  let params = [
    ("auth_id", getSessionData(~key="auth_id")->getNonEmptyString),
    ("theme_id", HyperSwitchEntryUtils.getThemeIdfromStore()),
    ("domain", HSLocalStorage.getDomainfromStore()),
  ]

  let queryString =
    params
    ->Array.filterMap(((key, value)) =>
      switch value {
      | Some(value) if value->isNonEmptyString => Some(`${key}=${value}`)
      | _ => None
      }
    )
    ->Array.joinWith("&")

  let urlToRedirect = if queryString->isNonEmptyString {
    `/login?${queryString}`
  } else {
    "/login"
  }

  RescriptReactRouter.replace(appendDashboardPath(~url=urlToRedirect))
}

let goBackFromAuthStep = (~authType: CommonAuthTypes.authFlow, ~setAuthType) => {
  open CommonAuthTypes
  let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")
  switch authType {
  | MagicLinkFallback | MagicLinkFallbackEmailSent => setAuthType(_ => LoginWithPassword)
  | _ =>
    let backState = switch authType {
    | ForgetPasswordEmailSent => ForgetPassword
    | ResendVerifyEmailSent => ResendVerifyEmail
    | _ => LoginWithEmail
    }
    let backUrl = switch authType {
    | ForgetPasswordEmailSent => "/forget-password"
    | ResendVerifyEmailSent => "/resend-mail"
    | _ => `/login?auth_id=${authId}`
    }
    setAuthType(_ => backState)
    GlobalVars.appendDashboardPath(~url=backUrl)->RescriptReactRouter.push
  }
}
