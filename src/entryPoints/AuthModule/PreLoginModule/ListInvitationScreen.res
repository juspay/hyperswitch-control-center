@react.component
let make = () => {
  open APIUtils
  open LogicUtils
  open PreLoginTypes
  open HSwitchUtils
  open CommonAuthTypes

  let getURL = useGetURL()
  let fetchDetails = useGetMethod()
  let updateDetails = useUpdateMethod()
  let textHeadingClass = getTextClass((H2, Optional))
  let textSubHeadingClass = getTextClass((P1, Regular))
  let {newAuthDesign} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {setAuthStatus} = React.useContext(AuthInfoProvider.authStatusContext)
  let (acceptedInvites, setAcceptedInvites) = React.useState(_ => [])
  let (pendindInvites, setPendingInvites) = React.useState(_ => [])
  let (logoVariant, iconUrl) = switch Window.env.urlThemeConfig.logoUrl {
  | Some(url) => (IconWithURL, Some(url))
  | _ => (IconWithText, None)
  }

  let getListOfMerchantIds = async () => {
    try {
      let url = getURL(~entityName=V1(USERS), ~userType=#LIST_INVITATION, ~methodType=Get)
      let listOfMerchants = await fetchDetails(url)
      setPendingInvites(_ =>
        listOfMerchants->getArrayDataFromJson(PreLoginUtils.itemToObjectMapper)
      )
    } catch {
    | _ => setAuthStatus(LoggedOut)
    }
  }

  React.useEffect(() => {
    getListOfMerchantIds()->ignore
    None
  }, [])
  let acceptInviteOnClick = ele => setAcceptedInvites(_ => [...acceptedInvites, ele])
  let acceptAllOnClick = () => setAcceptedInvites(_ => pendindInvites)

  let checkIfInvitationAccepted = (entityId, entityType: UserInfoTypes.entity) => {
    acceptedInvites->Array.find(value =>
      value.entityId === entityId && value.entityType === entityType
    )
  }

  let onClickLoginToDashboard = async () => {
    open AuthUtils
    try {
      let url = getURL(
        ~entityName=V1(USERS),
        ~userType=#ACCEPT_INVITATION_PRE_LOGIN,
        ~methodType=Post,
      )

      let body =
        acceptedInvites
        ->Array.map(value => {
          let acceptedinvite: acceptInviteRequest = {
            entity_id: value.entityId,
            entity_type: (value.entityType :> string)->String.toLowerCase,
          }

          acceptedinvite
        })
        ->Identity.genericTypeToJson

      let res = await updateDetails(url, body, Post)
      setAuthStatus(PreLogin(getPreLoginInfo(res)))
    } catch {
    | _ => setAcceptedInvites(_ => [])
    }
  }

  let handleLogout = useHandleLogout()
  let (authLogoVariant, authIconUrl) = AuthModuleHooks.useAuthLogo()

  let pendingCount = pendindInvites->Array.length
  let allInvitesAccepted =
    pendindInvites->Array.every(ele =>
      checkIfInvitationAccepted(ele.entityId, ele.entityType)->Option.isSome
    )
  let invitesSubtitle =
    pendingCount > 0
      ? `You have ${pendingCount->Int.toString} pending ${pendingCount == 1
            ? "invitation."
            : "invitations."}`
      : "Please accept your pending invitations."

  <>
    <RenderIf condition={newAuthDesign}>
      <CommonAuthHelper.AuthCardLayout
        logoVariant=authLogoVariant iconUrl=authIconUrl childrenStyle="flex flex-col gap-6">
        <div className="flex flex-col gap-2">
          <h1 className={Typography.heading.lg.semibold}>
            {"Welcome to Hyperswitch"->React.string}
          </h1>
          <p className={`${Typography.body.md.regular} text-nd_gray-500`}>
            {invitesSubtitle->React.string}
          </p>
        </div>
        <RenderIf condition={pendingCount > 0}>
          <div className="flex flex-col gap-2">
            <div className="flex items-center justify-between gap-4">
              <p
                className={`${Typography.body.xs.semibold} uppercase tracking-wide text-nd_gray-500`}>
                {"Invitations"->React.string}
              </p>
              <RenderIf condition={pendingCount > 1 && !allInvitesAccepted}>
                <p
                  className={`${Typography.body.sm.semibold} text-primary cursor-pointer hover:underline underline-offset-2 shrink-0`}
                  onClick={_ => acceptAllOnClick()}>
                  {"Accept all"->React.string}
                </p>
              </RenderIf>
            </div>
            <div
              className="border border-nd_gray-150 rounded-xl max-h-80 overflow-y-auto show-scrollbar">
              {pendindInvites
              ->Array.mapWithIndex((ele, index) =>
                <ListInvitationHelper.InvitationRow
                  key={index->string_of_int}
                  invite=ele
                  isAccepted={checkIfInvitationAccepted(
                    ele.entityId,
                    ele.entityType,
                  )->Option.isSome}
                  onAccept={() => acceptInviteOnClick(ele)}
                />
              )
              ->React.array}
            </div>
          </div>
        </RenderIf>
        <div className="flex flex-col gap-3">
          <Button
            text="Continue to dashboard"
            buttonType={Primary}
            buttonSize={Large}
            customButtonStyle="!w-full"
            onClick={_ => onClickLoginToDashboard()->ignore}
            buttonState={acceptedInvites->Array.length > 0 ? Normal : Disabled}
          />
          <RenderIf condition={acceptedInvites->Array.length == 0}>
            <p className={`${Typography.body.sm.regular} text-nd_gray-500 text-center`}>
              {"Accept at least one invitation to continue."->React.string}
            </p>
          </RenderIf>
        </div>
        <div className="border-t border-nd_gray-150 pt-5 flex justify-center">
          <div
            className={`${Typography.body.md.medium} flex items-center gap-2 text-nd_gray-600 cursor-pointer hover:text-nd_gray-800`}
            onClick={_ => handleLogout()->ignore}>
            <Icon name="nd-arrow-left" size=14 />
            {"Use a different account"->React.string}
          </div>
        </div>
      </CommonAuthHelper.AuthCardLayout>
    </RenderIf>
    <RenderIf condition={!newAuthDesign}>
      <BackgroundImageWrapper>
        <div className="h-full w-full flex flex-col gap-4 items-center justify-center p-6">
          <div className="bg-white h-35-rem w-200 rounded-2xl">
            <div className="p-6 border-b-2">
              <HyperSwitchLogo logoHeight="h-6" logoVariant iconUrl />
            </div>
            <div className="p-6 flex flex-col gap-2">
              <p className={`${textHeadingClass} text-grey-900`}>
                {"Hey there, welcome to Hyperswitch!"->React.string}
              </p>
              <p className=textSubHeadingClass>
                {"Please accept your pending invitations"->React.string}
              </p>
            </div>
            <div className="h-[50%] overflow-auto show-scrollbar flex flex-col gap-10 p-8">
              {pendindInvites
              ->Array.mapWithIndex((ele, index) => {
                <div
                  key={index->string_of_int}
                  className="border-1 flex items-center justify-between rounded-xl">
                  <div className="flex items-center gap-5">
                    <Icon size=40 name="group-users" />
                    <div>
                      {`You've been invited to the Hyperswitch dashboard by `->React.string}
                      <span className="font-bold"> {{ele.entityId}->React.string} </span>
                      {` as `->React.string}
                      <span className="font-bold"> {{ele.roleId}->React.string} </span>
                    </div>
                  </div>
                  {switch checkIfInvitationAccepted(ele.entityId, ele.entityType) {
                  | Some(_) =>
                    <div className="flex items-center gap-1 text-green-accepted_green_800">
                      <Icon name="green-tick-without-background" />
                      {"Accepted"->React.string}
                    </div>
                  | None =>
                    <Button
                      text="Accept"
                      buttonType={PrimaryOutline}
                      customButtonStyle="!p-2"
                      onClick={_ => acceptInviteOnClick(ele)}
                    />
                  }}
                </div>
              })
              ->React.array}
            </div>
            <div className="w-full flex items-center justify-center mt-4">
              <Button
                text="Login to Dashboard"
                buttonType={Primary}
                onClick={_ => onClickLoginToDashboard()->ignore}
                buttonState={acceptedInvites->Array.length > 0 ? Normal : Disabled}
              />
            </div>
          </div>
          <CommonAuthHelper.LogoutPrompt />
        </div>
      </BackgroundImageWrapper>
    </RenderIf>
  </>
}
