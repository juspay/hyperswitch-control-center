let defaultAuthInfo: CommonAuthTypes.commonAuthInfo = {
  token: None,
  merchantId: "",
  name: "",
  email: "",
  userRole: "",
}

let useCommonAuthInfo = () => {
  let {authStatus} = React.useContext(AuthInfoProvider.authStatusContext)
  let {merchantId} = React.useContext(UserInfoProvider.defaultContext).getCommonSessionDetails()
  let {name, email, roleId} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getResolvedUserInfo()

  let authInfo: option<CommonAuthTypes.commonAuthInfo> = switch authStatus {
  | LoggedIn(info) =>
    switch info {
    | Auth({token}) =>
      Some({
        token,
        merchantId,
        name,
        email,
        userRole: roleId,
      })
    }
  | _ => None
  }
  authInfo
}
