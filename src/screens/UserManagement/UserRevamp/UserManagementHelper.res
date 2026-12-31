open UserUtils

module OrganisationSelection = {
  @react.component
  let make = () => {
    let showToast = ToastAdapter.useShowToast()
    let internalSwitch = OMPSwitchHooks.useInternalSwitch()
    let orgList = Recoil.useRecoilValueFromAtom(HyperswitchAtom.orgListAtom)
    let {userEntity} = React.useContext(UserInfoProvider.defaultContext).getResolvedUserInfo()
    let form = ReactFinalForm.useForm()
    let disableSelect = switch userEntity {
    | #Tenant | #Organization | #Merchant | #Profile => true
    }

    let handleOnChange = async (event, input: ReactFinalForm.fieldRenderPropsInput) => {
      try {
        let _ = await internalSwitch(~expectedOrgId=Some(event->Identity.formReactEventToString))
        form.change("role_id", JSON.Encode.null)
        input.onChange(event)
      } catch {
      | _ => showToast(~message="Something went wrong. Please try again", ~toastType=ToastError)
      }
    }

    let field = FormRenderer.makeFieldInfo(
      ~label="Organization",
      ~name="org_value",
      ~customInput=(~input, ~placeholder as _) =>
        InputFields.selectInput(
          ~options=getMerchantSelectBoxOption(orgList),
          ~deselectDisable=true,
          ~buttonText="Select an organization",
          ~fullLength=true,
          ~customButtonStyle="!rounded-lg",
          ~dropdownCustomWidth="!w-full",
          ~textStyle="!text-gray-500 truncate",
          ~disableSelect,
        )(
          ~input={
            ...input,
            onChange: event => handleOnChange(event, input)->ignore,
          },
          ~placeholder="Select an organization",
        ),
      ~isRequired=true,
    )
    <FormRenderer.FieldRenderer field labelClass="font-semibold" />
  }
}

module MerchantSelection = {
  @react.component
  let make = () => {
    let showToast = ToastAdapter.useShowToast()
    let internalSwitch = OMPSwitchHooks.useInternalSwitch()
    let setInviteDraft = Recoil.useSetRecoilState(HyperswitchAtom.inviteDraftAtom)
    let merchList = Recoil.useRecoilValueFromAtom(HyperswitchAtom.merchantListAtom)
    let {userEntity} = React.useContext(UserInfoProvider.defaultContext).getResolvedUserInfo()
    let (showSwitchingMerchant, setShowSwitchingMerchant) = React.useState(_ => false)
    let form = ReactFinalForm.useForm()
    let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
      ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
    )
    let {merchantId} = React.useContext(UserInfoProvider.defaultContext).getCommonSessionDetails()
    let disableSelect = switch userEntity {
    | #Merchant | #Profile => true
    | #Tenant | #Organization => false
    }

    let merchantList = merchList->Array.filter(merchant => merchant.version == Some(V1))
    let disableSelect = disableSelect || merchantList->Array.length <= 1

    let handleOnChange = async (event, input: ReactFinalForm.fieldRenderPropsInput) => {
      try {
        let selectedMerchantValue = event->Identity.formReactEventToString
        if selectedMerchantValue != input.value->LogicUtils.getStringFromJson("") {
          form.change("role_id", JSON.Encode.null)
        }
        if selectedMerchantValue != merchantId {
          setInviteDraft(_ =>
            InviteAccess.getDraft(
              formState.values,
              ~field="merchant_value",
              ~value=selectedMerchantValue,
            )
          )
          setShowSwitchingMerchant(_ => true)
          let _ = await internalSwitch(~expectedMerchantId=Some(selectedMerchantValue))
          form.change("profile_value", JSON.Encode.null)
          setShowSwitchingMerchant(_ => false)
        }
        input.onChange(event)
      } catch {
      | _ =>
        setInviteDraft(_ => Dict.make())
        setShowSwitchingMerchant(_ => false)
        showToast(~message="Something went wrong. Please try again", ~toastType=ToastError)
      }
    }

    let field = FormRenderer.makeFieldInfo(
      ~label="Merchant account",
      ~name="merchant_value",
      ~isRequired=true,
      ~customInput=(~input, ~placeholder as _) =>
        InputFields.selectInput(
          ~options=getMerchantSelectBoxOption(merchantList),
          ~deselectDisable=true,
          ~buttonText="Select merchant account",
          ~fullLength=true,
          ~customButtonStyle="!rounded-lg",
          ~dropdownCustomWidth="!w-full",
          ~textStyle="!text-gray-500",
          ~disableSelect,
          ~ellipsisOnly=true,
          ~maxButtonWidth="max-w-200 xl:max-w-xs",
        )(
          ~input={
            ...input,
            onChange: event => handleOnChange(event, input)->ignore,
          },
          ~placeholder="Select a merchant",
        ),
    )

    <>
      <FormRenderer.FieldRenderer field labelClass="font-semibold" />
      <LoaderModal
        showModal={showSwitchingMerchant}
        setShowModal={setShowSwitchingMerchant}
        text="Switching merchant..."
      />
    </>
  }
}

module ProfileSelection = {
  @react.component
  let make = (~hasMerchant) => {
    let showToast = ToastAdapter.useShowToast()
    let internalSwitch = OMPSwitchHooks.useInternalSwitch()
    let setInviteDraft = Recoil.useSetRecoilState(HyperswitchAtom.inviteDraftAtom)
    let profileList = Recoil.useRecoilValueFromAtom(HyperswitchAtom.profileListAtom)
    let {userEntity} = React.useContext(UserInfoProvider.defaultContext).getResolvedUserInfo()
    let form = ReactFinalForm.useForm()
    let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
      ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
    )
    let {profileId} = React.useContext(UserInfoProvider.defaultContext).getCommonSessionDetails()
    let (showSwitchingProfile, setShowSwitchingProfile) = React.useState(_ => false)

    let disableSelect = !hasMerchant || userEntity == #Profile || profileList->Array.length <= 1

    let handleOnChange = async (event, input: ReactFinalForm.fieldRenderPropsInput) => {
      try {
        let selectedProfileValue = event->Identity.formReactEventToString

        if selectedProfileValue != input.value->LogicUtils.getStringFromJson("") {
          form.change("role_id", JSON.Encode.null)
        }
        if selectedProfileValue != profileId {
          setInviteDraft(_ =>
            InviteAccess.getDraft(
              formState.values,
              ~field="profile_value",
              ~value=selectedProfileValue,
            )
          )
          setShowSwitchingProfile(_ => true)
          let _ = await internalSwitch(~expectedProfileId=Some(selectedProfileValue))
          setShowSwitchingProfile(_ => false)
        }
        input.onChange(event)
      } catch {
      | _ =>
        setInviteDraft(_ => Dict.make())
        setShowSwitchingProfile(_ => false)
        showToast(~message="Something went wrong. Please try again", ~toastType=ToastError)
      }
    }

    let field = FormRenderer.makeFieldInfo(
      ~label="Profile account",
      ~name="profile_value",
      ~isRequired=true,
      ~customInput=(~input, ~placeholder as _) =>
        InputFields.selectInput(
          ~options=getMerchantSelectBoxOption(profileList),
          ~deselectDisable=true,
          ~buttonText="Select profile account",
          ~fullLength=true,
          ~customButtonStyle="!rounded-lg",
          ~dropdownCustomWidth="!w-full",
          ~textStyle="!text-gray-500",
          ~disableSelect,
          ~ellipsisOnly=true,
          ~maxButtonWidth="max-w-200 xl:max-w-xs",
        )(
          ~input={
            ...input,
            onChange: event => handleOnChange(event, input)->ignore,
          },
          ~placeholder="Select a profile",
        ),
    )

    <>
      <FormRenderer.FieldRenderer field labelClass="font-semibold" />
      <LoaderModal
        showModal={showSwitchingProfile}
        setShowModal={setShowSwitchingProfile}
        text="Switching profile..."
      />
    </>
  }
}

let inviteEmail = FormRenderer.makeFieldInfo(
  ~label="Email Addresses",
  ~name="email_list",
  ~customInput=(~input, ~placeholder as _) => {
    let showPlaceHolder = input.value->LogicUtils.getArrayFromJson([])->Array.length === 0
    <PillInput
      roundedPills=true
      name="email_list"
      initialItems={input.value->LogicUtils.getStrArrayFromJson}
      placeholder={showPlaceHolder ? "Eg: abc.sa@wise.com" : ""}
      singleLine=true
    />
  },
  ~isRequired=true,
)
module SwitchMerchantForUserAction = {
  @react.component
  let make = (~userInfoValue: UserManagementTypes.userDetailstype) => {
    let showToast = ToastAdapter.useShowToast()
    let {setActiveProductValue} = React.useContext(ProductSelectionProvider.defaultContext)
    let internalSwitch = OMPSwitchHooks.useInternalSwitch(~setActiveProductValue)

    let onSwitchForUserAction = async () => {
      try {
        let _ = await internalSwitch(
          ~expectedOrgId=userInfoValue.org.id,
          ~expectedMerchantId=userInfoValue.merchant.id,
          ~expectedProfileId=userInfoValue.profile.id,
        )
      } catch {
      | _ => showToast(~message="Failed to perform operation!", ~toastType=ToastError)
      }
    }

    <Button
      text="Switch to update"
      customButtonStyle="!p-2"
      buttonType={PrimaryOutline}
      onClick={_ => onSwitchForUserAction()->ignore}
    />
  }
}

let buildOmpViewDropdownOptions = (
  dropdownList: array<UserManagementTypes.usersOmpViewType>,
  getNameForId,
) => {
  let options: array<SelectBox.dropdownOption> = dropdownList->Array.map((
    item
  ): SelectBox.dropdownOption => {
    switch item.entity {
    | #Default => {
        label: `${item.label}`,
        value: `${(item.entity :> string)}`,
        labelDescription: `(${(item.entity :> string)})`,
        description: `${item.label}`,
      }
    | _ => {
        label: `${item.entity->getNameForId}`,
        value: `${(item.entity :> string)}`,
        labelDescription: `(${(item.entity :> string)})`,
        description: `${item.entity->getNameForId}`,
      }
    }
  })
  options
}

module UserOmpView = {
  @react.component
  let make = (
    ~views: array<UserManagementTypes.usersOmpViewType>,
    ~selectedEntity: UserManagementTypes.userModuleTypes,
    ~onChange,
    ~customLabel="View data for:",
    ~showEntityType=false,
  ) => {
    let (_, getNameForId) = OMPSwitchHooks.useOMPData()

    let input: ReactFinalForm.fieldRenderPropsInput = {
      name: "name",
      onBlur: _ => (),
      onChange: ev => {
        let value = ev->Identity.formReactEventToString
        let selection = switch value {
        | "Default" => #Default
        | _ => value->UserInfoUtils.entityMapper
        }
        onChange(selection)->ignore
      },
      onFocus: _ => (),
      value: (selectedEntity :> string)->JSON.Encode.string,
      checked: true,
    }

    let options = views->buildOmpViewDropdownOptions(getNameForId)

    let displayName = switch selectedEntity {
    | #Default => "All"
    | _ => {
        let entityName = selectedEntity->getNameForId
        if showEntityType {
          let selectedView = views->Array.find(view => view.entity === selectedEntity)
          switch selectedView {
          | Some(view) => `${view.label} (${entityName})`
          | None => entityName
          }
        } else {
          entityName
        }
      }
    }

    <OMPSwitchHelper.OMPViewsComp input options displayName customLabel />
  }
}
