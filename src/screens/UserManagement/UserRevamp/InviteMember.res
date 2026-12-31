@react.component
let make = (~isInviteUserFlow=true, ~setNewRoleSelected=_ => ()) => {
  open APIUtils
  open LogicUtils

  let getURL = useGetURL()
  let updateDetails = useUpdateMethod()
  let showToast = ToastAdapter.useShowToast()
  let mixpanelEvent = MixpanelHook.useSendEvent()
  let {email} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let (isInvitingUsers, setIsInvitingUsers) = React.useState(_ => false)
  let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")
  let {getCommonSessionDetails, getResolvedUserInfo} = React.useContext(
    UserInfoProvider.defaultContext,
  )
  let {userEntity} = getResolvedUserInfo()
  let {orgId, merchantId, profileId} = getCommonSessionDetails()

  let merchants = Recoil.useRecoilValueFromAtom(HyperswitchAtom.merchantListAtom)
  let profiles = Recoil.useRecoilValueFromAtom(HyperswitchAtom.profileListAtom)
  let fixedMerchant =
    userEntity == #Merchant ||
    userEntity == #Profile ||
    merchants->Array.filter(m => m.version == Some(V1))->Array.length == 1
  let fixedProfile = userEntity == #Profile || profiles->Array.length == 1

  let (inviteDraft, setInviteDraft) = Recoil.useRecoilState(HyperswitchAtom.inviteDraftAtom)
  let (draft, _) = React.useState(_ => inviteDraft)
  React.useEffect(() => {
    setInviteDraft(_ => Dict.make())
    None
  }, [])

  let invitationFormInitialValues = React.useMemo(() => {
    let defaultValues = [
      ("org_value", orgId->JSON.Encode.string),
      ("merchant_value", (fixedMerchant ? merchantId : "")->JSON.Encode.string),
      ("profile_value", (fixedMerchant && fixedProfile ? profileId : "")->JSON.Encode.string),
      ("access_level", (userEntity == #Profile ? "Profile" : "")->JSON.Encode.string),
    ]
    defaultValues->Array.concat(draft->Dict.toArray)->getJsonFromArrayOfJson
  }, (userEntity, orgId, merchantId, profileId, fixedMerchant, fixedProfile))

  let sendBulkInvites = async values => {
    let url = getURL(
      ~entityName=V1(USERS),
      ~userType=#INVITE_MULTIPLE,
      ~methodType=Post,
      ~queryParameters=Some(`auth_id=${authId}`),
    )

    if !email {
      setIsInvitingUsers(_ => true)
    }
    let formValuesDict = values->getDictFromJsonObject
    let role = formValuesDict->getString("role_id", "")
    let emailList = formValuesDict->getStrArray("email_list")

    let body =
      emailList
      ->Array.map(ele =>
        [
          ("email", ele->String.toLowerCase->JSON.Encode.string),
          ("name", ele->getNameFromEmail->JSON.Encode.string),
          ("role_id", role->JSON.Encode.string),
        ]->getJsonFromArrayOfJson
      )
      ->JSON.Encode.array

    let response = await updateDetails(url, body, Post)
    let decodedResponse = response->getArrayFromJson([])

    if !email {
      let invitedUserData =
        decodedResponse
        ->Array.mapWithIndex((ele, index) => {
          let responseDict = ele->getDictFromJsonObject
          if (
            responseDict->getOptionString("error")->Option.isNone &&
              responseDict->getString("password", "")->String.length > 0
          ) {
            let passwordFromResponse = responseDict->getString("password", "")
            [
              ("email", emailList->getValueFromArray(index, "")->JSON.Encode.string),
              ("password", passwordFromResponse->JSON.Encode.string),
            ]->getJsonFromArrayOfJson
          } else {
            JSON.Encode.null
          }
        })
        ->Array.filter(ele => ele !== JSON.Encode.null)

      setIsInvitingUsers(_ => false)

      if invitedUserData->Array.length > 0 {
        DownloadUtils.download(
          ~fileName=`invited-users.txt`,
          ~content=invitedUserData->JSON.Encode.array->JSON.stringifyWithIndent(3),
          ~fileType="application/json",
        )
      }
    }

    let (message, toastType) = if (
      decodedResponse->Array.every(ele =>
        ele->getDictFromJsonObject->getOptionString("error")->Option.isSome
      )
    ) {
      (
        "Error sending emails or creating users. Please check if the user already exists and try again.",
        ToastState.ToastError,
      )
    } else if (
      decodedResponse->Array.some(ele => {
        let error = ele->getDictFromJsonObject->getOptionString("error")
        error->Option.isSome && error->Option.getExn->String.includes("account already exists")
      })
    ) {
      ("Some users already exist. Please check the details and try again.", ToastState.ToastWarning)
    } else {
      (
        email
          ? `Invite(s) sent successfully via Email`
          : `The user accounts have been successfully created. The file with their credentials has been downloaded.`,
        ToastState.ToastSuccess,
      )
    }

    showToast(~message, ~toastType)

    RescriptReactRouter.push(GlobalVars.appendDashboardPath(~url="/users"))
    Nullable.null
  }

  let onSubmit = (values, _) => {
    mixpanelEvent(~eventName="send_invite", ~metadata=values)
    sendBulkInvites(values)
  }

  <div className="flex flex-col gap-4 min-h-[85vh]">
    <PageUtils.PageHeading title="Invite New Users" />
    <BreadCrumbNavigation
      path=[{title: "Team management", link: "/users"}] currentPageTitle="Invite new users"
    />
    <Form
      formClass="flex-1 bg-white relative flex flex-col border rounded-md"
      key={`invite-user-management-${orgId}-${(userEntity :> string)}`}
      keepDirtyOnReinitialize=true
      initialValues={invitationFormInitialValues}
      validate={values =>
        values->UserUtils.validateForm(~fieldsToValidate=["email_list", "role_id"])}
      onSubmit>
      <NewUserInvitationForm />
    </Form>
    <RenderIf condition={!email}>
      <LoaderModal
        showModal={isInvitingUsers} setShowModal={setIsInvitingUsers} text="Inviting Users"
      />
    </RenderIf>
  </div>
}
