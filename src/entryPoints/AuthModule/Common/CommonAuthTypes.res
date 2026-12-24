type commonAuthInfo = {
  token: option<string>,
  merchantId: string,
  name: string,
  email: string,
  userRole: string,
}

type authorization = NoAccess | Access
type logoVariant = Icon | Text | IconWithText | IconWithURL
type authFlow =
  | LoginWithPassword
  | LoginWithEmail
  | MagicLinkFallback
  | SignUP
  | EmailVerify
  | MagicLinkVerify
  | ForgetPassword
  | ForgetPasswordEmailSent
  | ResendVerifyEmailSent
  | MagicLinkEmailSent
  | MagicLinkFallbackEmailSent
  | ResetPassword
  | ResendVerifyEmail
  | LiveMode
  | ActivateFromEmail

type data = {code: string, message: string, type_: string}
type subCode =
  | HE_02
  | IR_48
  | IR_47
  | UR_00
  | UR_01
  | UR_03
  | UR_05
  | UR_16
  | UR_29
  | UR_33
  | UR_38
  | UR_40
  | UR_41
  | UR_42
  | UR_48
  | UR_49
  | UR_06
  | UR_35
  | UR_37
  | UR_39
  | UR_59
  | UR_67
  | UR_70
  | FE_429

type modeType = TestButtonMode | LiveButtonMode
