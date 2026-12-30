open HyperSwitchEntryUtils
open Typography
open CommonAuthTypes

let useNote = (authType, setAuthType) => {
  let {globalUIConfig: {font: {textColor}}} = React.useContext(ThemeProvider.themeContext)
  let authId = getSessionData(~key="auth_id")

  let {isMagicLinkEnabled, isPasswordEnabled} = AuthModuleHooks.useAuthMethods()
  let {passwordDisabled} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  let getFooterLinkComponent = (~btnText, ~authType, ~path) => {
    <div
      onClick={_ => {
        setAuthType(_ => authType)
        GlobalVars.appendDashboardPath(~url=path)->RescriptReactRouter.push
      }}
      className={`${body.md.regular} text-center ${textColor.primaryNormal} cursor-pointer hover:underline underline-offset-2`}>
      {btnText->React.string}
    </div>
  }

  <div className="w-96 empty:hidden">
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
        <p className={`${body.sm.regular} text-nd_gray-500`}>
          {(
            passwordDisabled
              ? "We'll email you a magic link. No password needed."
              : "We'll email you a magic link. No password needed. You can set one up later."
          )->React.string}
        </p>
      </RenderIf>
    | ForgetPassword
    | MagicLinkFallback =>
      <div className="w-full flex justify-center">
        <div
          onClick={_ => AuthUtils.goBackFromAuthStep(~authType, ~setAuthType)}
          className={`${body.md.regular} text-center text-primary hover:underline underline-offset-2 cursor-pointer w-fit`}>
          {"Cancel"->React.string}
        </div>
      </div>
    | _ => React.null
    }}
  </div>
}
