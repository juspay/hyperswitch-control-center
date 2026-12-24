type authMethodTypes = PASSWORD | MAGIC_LINK | OPEN_ID_CONNECT | INVALID

type authConfigTypes = [#sso | #magic_link]

type authNameTypes = [#Magic_Link | #Password | #Okta | #Google | #Github | #Microsoft_Entra_Id]

type okta = {
  code: option<string>,
  state: option<string>,
}

type redirectmethods = [#Okta(okta) | #Google | #Github]
type ssoflowType = SSO_FROM_REDIRECT(redirectmethods) | LOADING

type authMethodType = {
  \"type": authMethodTypes,
  name: authNameTypes,
}

type authMethodResponseType = {
  id: option<string>,
  auth_id: string,
  auth_method: authMethodType,
  allow_signup: bool,
}
