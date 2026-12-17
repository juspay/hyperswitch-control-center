module AuthCardLayout = {
  @react.component
  let make = (~children, ~logoVariant, ~iconUrl, ~childrenStyle="") => {
    open FramerMotion.Motion
    let {branding} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

    <HSwitchUtils.BackgroundImageWrapper customPageCss="overflow-y-auto">
      <div className="min-h-full w-full flex flex-col items-center px-4">
        <div className="flex-1 w-full flex flex-col items-center justify-center py-12">
          <div className="w-full mobile:w-30-rem flex flex-col items-center gap-10">
            <Div layoutId="logo">
              <HyperSwitchLogo logoHeight="h-6" logoVariant iconUrl />
            </Div>
            <div className="w-full flex flex-col gap-6">
              <Div
                layoutId="form"
                className={`bg-white w-full text-black border border-nd_gray-150 shadow-sm rounded-2xl p-10 ${childrenStyle}`}>
                children
              </Div>
              <RenderIf condition={!branding}>
                <CommonAuth.TermsAndCondition
                  textClass={`${Typography.body.sm.regular} text-nd_gray-500`}
                />
              </RenderIf>
            </div>
          </div>
        </div>
        <RenderIf condition={!branding}>
          <CommonAuth.PageFooterSection
            textClass={`${Typography.body.sm.regular} text-nd_gray-500`}
            logoSrc="/icons/juspay-logo-light.svg"
          />
        </RenderIf>
      </div>
    </HSwitchUtils.BackgroundImageWrapper>
  }
}

module LogoutPrompt = {
  @react.component
  let make = () => {
    let handleLogout = APIUtils.useHandleLogout()
    let {newAuthDesign} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
    let textColor = newAuthDesign ? "text-nd_gray-500" : "text-grey-200"

    <div className={`${textColor} flex justify-center gap-2`}>
      {"Log in with a different account?"->React.string}
      <p
        className="underline cursor-pointer underline-offset-2 hover:text-blue-700"
        onClick={_ => {
          HyperSwitchEntryUtils.removeSessionData(~key=TwoFaUtils.totpQrIssuedSessionKey)
          handleLogout()->ignore
        }}>
        {"Click here to log out."->React.string}
      </p>
    </div>
  }
}

module AuthScreenCard = {
  @react.component
  let make = (~children) => {
    let {newAuthDesign} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
    let (logoVariant, iconUrl) = AuthModuleHooks.useAuthLogo()

    newAuthDesign
      ? <AuthCardLayout logoVariant iconUrl childrenStyle="flex flex-col gap-6">
          children
          <div className={Typography.body.md.regular}>
            <LogoutPrompt />
          </div>
        </AuthCardLayout>
      : <HSwitchUtils.BackgroundImageWrapper>
          <div className="h-full w-full flex flex-col gap-4 items-center justify-center p-6">
            <div className="bg-white w-30-rem rounded-2xl p-8 flex flex-col gap-6"> children </div>
            <LogoutPrompt />
          </div>
        </HSwitchUtils.BackgroundImageWrapper>
  }
}
