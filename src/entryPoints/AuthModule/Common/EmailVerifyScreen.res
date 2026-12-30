@react.component
let make = (~errorMessage, ~onClick, ~transitionMessage) => {
  let {newAuthDesign} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let textColor = newAuthDesign ? "text-nd_gray-700" : "text-white"

  if errorMessage->String.length !== 0 {
    <CommonAuthError onClick />
  } else {
    <HSwitchUtils.BackgroundImageWrapper customPageCss="font-semibold md:text-3xl p-16">
      <div className={`h-full w-full flex justify-center items-center ${textColor} opacity-90`}>
        {transitionMessage->React.string}
      </div>
    </HSwitchUtils.BackgroundImageWrapper>
  }
}
