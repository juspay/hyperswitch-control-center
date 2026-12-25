open Typography

module AuthCardLayout = {
  @react.component
  let make = (~children, ~logoVariant, ~iconUrl, ~childrenStyle="", ~belowCard=React.null) => {
    open FramerMotion.Motion
    let {branding} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

    <HSwitchUtils.BackgroundImageWrapper customPageCss="overflow-y-auto">
      <div className="min-h-full w-full flex flex-col items-center px-4">
        <div className="flex-1 w-full flex flex-col items-center justify-center py-12">
          <div className="w-full mobile:w-30-rem flex flex-col items-center gap-8">
            <Div layoutId="logo">
              <HyperSwitchLogo
                logoHeight={logoVariant == CommonAuthTypes.IconWithURL ? "h-10" : "h-6"}
                logoVariant
                iconUrl
              />
            </Div>
            <div className="w-full flex flex-col gap-6">
              <Div
                layoutId="form"
                className={`bg-white w-full text-black border border-nd_gray-150 shadow-sm rounded-2xl p-10 ${childrenStyle}`}>
                children
              </Div>
              belowCard
              <RenderIf condition={!branding}>
                <CommonAuth.TermsAndCondition textClass={`${body.sm.regular} text-nd_gray-500`} />
              </RenderIf>
            </div>
          </div>
        </div>
        <RenderIf condition={!branding}>
          <CommonAuth.PageFooterSection
            textClass={`${body.sm.regular} text-nd_gray-500`} logoSrc="/icons/juspay-logo-light.svg"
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
    let textClass = newAuthDesign ? `${body.md.regular} text-nd_gray-500` : "text-grey-200"

    <div className={`${textClass} flex justify-center gap-2`}>
      {"Log in with a different account?"->React.string}
      <p
        className="underline cursor-pointer underline-offset-2 hover:text-blue-700"
        onClick={_ => handleLogout()->ignore}>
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

    <>
      <RenderIf condition={newAuthDesign}>
        <AuthCardLayout logoVariant iconUrl childrenStyle="flex flex-col gap-6">
          children
          <LogoutPrompt />
        </AuthCardLayout>
      </RenderIf>
      <RenderIf condition={!newAuthDesign}>
        <HSwitchUtils.BackgroundImageWrapper>
          <div className="h-full w-full flex flex-col gap-4 items-center justify-center p-6">
            <div className="bg-white w-30-rem rounded-2xl p-8 flex flex-col gap-6"> children </div>
            <LogoutPrompt />
          </div>
        </HSwitchUtils.BackgroundImageWrapper>
      </RenderIf>
    </>
  }
}
