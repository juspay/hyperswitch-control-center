module RoleSearch = {
  @module("./InviteRoleSearch.js") @react.component
  external make: (~children: React.element) => React.element = "RoleSearch"
}

let p1MediumTextClass = HSwitchUtils.getTextClass((P1, Medium))
let p2MediumTextClass = HSwitchUtils.getTextClass((P2, Medium))
let p3MediumTextClass = HSwitchUtils.getTextClass((P3, Medium))
let p3RegularTextClass = HSwitchUtils.getTextClass((P3, Regular))

module RoleAccessOverview = {
  @react.component
  let make = (~roleDict, ~role, ~roleName) => {
    open LogicUtils
    let permissions =
      roleDict
      ->getDictfromDict(role)
      ->getJsonObjectFromDict("parent_groups")
      ->getArrayDataFromJson(UserUtils.itemToObjMapperForDetailedRoleInfo)
    <div
      role="region"
      ariaLabel="Role permissions"
      className="divide-y border rounded-xl overflow-hidden">
      <div className="flex justify-between gap-4 bg-nd_gray-50 text-nd_gray-600 text-xs p-4">
        <span> {"Module Permission"->React.string} </span>
        <span> {roleName->snakeToTitle->React.string} </span>
      </div>
      {permissions
      ->Array.filter(item => item.scopes->Array.length > 0)
      ->Array.map(item => {
        let edit = item.scopes->Array.includes("write")
        let view = item.scopes->Array.includes("read")
        <div key=item.parentGroup className="flex justify-between items-start gap-3 p-4">
          <div className="min-w-0">
            <p className=p2MediumTextClass> {item.parentGroup->React.string} </p>
            <p className={`${p3RegularTextClass} text-nd_gray-500 break-words`}>
              {item.description->React.string}
            </p>
          </div>
          <span
            className="flex gap-1 items-center shrink-0 rounded-full border bg-nd_gray-50 px-2 py-1 text-xs">
            <Icon name={edit ? "pencil-outlined" : "eye-outlined"} size=12 />
            {(edit ? view ? "View & Edit" : "Edit" : "View")->React.string}
          </span>
        </div>
      })
      ->React.array}
    </div>
  }
}

module Branch = {
  @react.component
  let make = (~children) =>
    <div className="relative pl-6">
      <div
        ariaHidden=true
        className="absolute left-3 -top-4 bottom-6 w-3 border-l border-b border-dashed border-nd_gray-300"
      />
      children
    </div>
}

module NoteComponent = {
  @react.component
  let make = () => {
    let {getCommonSessionDetails, getResolvedUserInfo} = React.useContext(
      UserInfoProvider.defaultContext,
    )
    let {userEntity} = getResolvedUserInfo()
    let {orgId, merchantId, profileId} = getCommonSessionDetails()

    // TODO : Change id to name once backend starts sending name in userinfo
    let descriptionBasedOnEntity = switch userEntity {
    | #Tenant
    | #Organization =>
      `You can only invite people for ${orgId} here. To invite users to another organization, please switch the organization.`
    | #Merchant =>
      `You can only invite people for ${merchantId} here. To invite users to another merchant, please switch the merchant.`
    | #Profile =>
      `You can only invite people for ${profileId} here. To invite users to another profile, please switch the profile.`
    }

    <div className="flex gap-2 items-start justify-start">
      <Icon name="info-vacant" size=18 customIconColor="!text-gray-400" />
      <span className={`${p3RegularTextClass} text-gray-500`}>
        {descriptionBasedOnEntity->React.string}
      </span>
    </div>
  }
}

@react.component
let make = () => {
  open APIUtils
  open LogicUtils
  open UserUtils
  open UserManagementHelper

  let getURL = useGetURL()
  let fetchDetails = useGetMethod()
  let (roleDict, setRoleDict) = React.useState(_ => Dict.make())
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let roleTypeValue =
    ReactFinalForm.useField(`role_id`).input.value->getStringFromJson("")->getNonEmptyString
  let (roleNameValue, setRoleNameValue) = React.useState(_ => "")
  let (options, setOptions) = React.useState(_ => []->SelectBox.makeOptions)
  let (dropDownLoaderState, setDropDownLoaderState) = React.useState(_ =>
    DropdownWithLoading.Success
  )

  let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
    ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
  )

  let form = ReactFinalForm.useForm()
  let {userEntity} = React.useContext(UserInfoProvider.defaultContext).getResolvedUserInfo()
  let levels = InviteAccess.levels(userEntity)
  let values = formState.values->getDictFromJsonObject
  let level = values->getString("access_level", "")
  let merchant = values->getString("merchant_value", "")
  let profile = values->getString("profile_value", "")
  let profiles = Recoil.useRecoilValueFromAtom(HyperswitchAtom.profileListAtom)
  let {merchantId, profileId} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getCommonSessionDetails()
  React.useEffect(() => {
    if (
      merchant != "" &&
      merchant == merchantId &&
      profile == "" &&
      profiles->Array.length == 1 &&
      profiles->Array.some(p => p.id == profileId)
    ) {
      form.change("profile_value", JSON.Encode.string(profileId))
    }
    None
  }, (merchant, merchantId, profile, profileId, profiles))
  let ready =
    levels->Array.includes(level) &&
    InviteAccess.ready(level, merchant, profile) &&
    (level == "Organization" || merchant == merchantId) &&
    (level != "Profile" || profile == profileId)
  let accessField = FormRenderer.makeFieldInfo(
    ~label="Level of access",
    ~name="access_level",
    ~isRequired=true,
    ~customInput=(~input, ~placeholder) =>
      InputFields.selectInput(
        ~options=levels->Array.map((value): SelectBox.dropdownOption => {
          let (icon, description) = switch value {
          | "Organization" => ("organization-entity", "Full access to all merchants and profiles")
          | "Merchant" => ("merchant-entity", "Access to a specific merchant and its profiles")
          | _ => ("profile-entity", "Access to a specific profile only")
          }
          {
            label: value,
            value,
            labelDescription: description,
            icon: CustomIcon(
              <div className="invite-level-icon p-1 rounded-md border">
                <Icon name=icon size=20 />
              </div>,
            ),
          }
        }),
        ~buttonText="Select an access level",
        ~disableSelect=levels->Array.length == 1,
        ~deselectDisable=true,
        ~fullLength=true,
        ~dropdownCustomWidth="!w-full",
      )(
        ~input={
          ...input,
          onChange: event => {
            form.change("role_id", JSON.Encode.null)
            input.onChange(event)
          },
        },
        ~placeholder,
      ),
  )

  let getMemberAccessBasedOnRole = async active => {
    try {
      setScreenState(_ => PageLoaderWrapper.Loading)
      let url = getURL(
        ~entityName=V1(USER_MANAGEMENT),
        ~userRoleTypes=ROLE_ID,
        ~id=roleTypeValue,
        ~methodType=Get,
      )
      let res = await fetchDetails(url)
      if active.contents {
        setRoleNameValue(_ => res->getDictFromJsonObject->getString("role_name", ""))
        setRoleDict(prevDict => {
          prevDict->Dict.set(roleTypeValue->Option.getOr(""), res)
          prevDict
        })

        setScreenState(_ => PageLoaderWrapper.Success)
      }
    } catch {
    | Exn.Error(e) => {
        let err = Exn.message(e)->Option.getOr("Failed to Fetch!")
        if active.contents {
          setScreenState(_ => PageLoaderWrapper.Error(err))
        }
      }
    }
  }

  React.useEffect(() => {
    let active = ref(true)
    if roleTypeValue->Option.isSome {
      getMemberAccessBasedOnRole(active)->ignore
    }
    Some(() => active.contents = false)
  }, [roleTypeValue])

  let loadRoles = async active => {
    try {
      setDropDownLoaderState(_ => DropdownWithLoading.Loading)

      let roleEntity = level->String.toLowerCase

      let url = getURL(
        ~entityName=V1(USERS),
        ~userType=#LIST_ROLES_FOR_INVITE,
        ~methodType=Get,
        ~queryParameters=Some(`entity_type=${roleEntity}`),
      )
      let result = await fetchDetails(url)
      if active.contents {
        setOptions(_ =>
          result
          ->makeSelectBoxOptions
          ->Array.map(option => {...option, SelectBox.label: option.label->snakeToTitle})
        )
        if result->getArrayFromJson([])->Array.length > 0 {
          setDropDownLoaderState(_ => DropdownWithLoading.Success)
        } else {
          setDropDownLoaderState(_ => DropdownWithLoading.NoData)
        }
      }
    } catch {
    | _ =>
      if active.contents {
        setDropDownLoaderState(_ => DropdownWithLoading.NoData)
      }
    }
  }

  React.useEffect(() => {
    let active = ref(true)
    setOptions(_ => [])
    if ready {
      loadRoles(active)->ignore
    }
    Some(() => active.contents = false)
  }, (level, ready, merchant, profile))

  let roleField = FormRenderer.makeFieldInfo(
    ~label="Role",
    ~name="role_id",
    ~isRequired=true,
    ~customInput=InputFields.selectInput(
      ~options,
      ~buttonText=switch dropDownLoaderState {
      | Loading => "Loading roles..."
      | NoData => "No roles available"
      | Success => "Select a role"
      },
      ~disableSelect=dropDownLoaderState != DropdownWithLoading.Success,
      ~deselectDisable=true,
      ~fullLength=true,
      ~fixedDropDownDirection=TopRight,
      ~dropdownCustomWidth="!w-full",
    ),
  )

  <div className="invite-form flex flex-col flex-1">
    <style>
      {`
      [role="menuitem"]:has(.invite-level-icon) [data-element="select-item-sublabel"] {
        padding-left: 38px;
      }
      .invite-form [aria-haspopup="menu"]:disabled,
      .invite-form [aria-haspopup="menu"][data-disabled] {
        background: #f5f7fa !important;
        color: #949cac !important;
        opacity: 1 !important;
      }
      .invite-form [aria-haspopup="menu"]:disabled * { color: inherit !important; }
    `->React.string}
    </style>
    <div
      className="grid grid-cols-1 sm:grid-cols-3 lg:grid-cols-6 xl:gap-6 items-start p-6 border-b shrink-0">
      <div className="col-span-1 sm:col-span-2 lg:col-span-5 w-full">
        <FormRenderer.FieldRenderer field=inviteEmail labelClass="font-semibold" />
      </div>
      <div className="col-span-1 sm:col-span-1 lg:col-span-1 w-full p-1 sm:pt-10">
        <FormRenderer.SubmitButton
          text={"Send Invite"}
          loadingText="Loading..."
          buttonSize={Small}
          customSubmitButtonStyle="!h-10"
        />
      </div>
    </div>
    <div className="relative grid grid-cols-1 lg:grid-cols-6 gap-6 flex-1 min-h-[32rem]">
      <div className="col-span-1 lg:col-span-3 lg:border-r p-6 flex flex-col gap-4">
        <h2 className=p1MediumTextClass> {"Access Details"->React.string} </h2>
        <FormRenderer.FieldRenderer field=accessField labelClass="font-semibold" />
        {level == ""
          ? React.null
          : <>
              <h3 className=p2MediumTextClass> {"Area of access"->React.string} </h3>
              <OrganisationSelection />
            </>}
        {level == "Merchant" || level == "Profile"
          ? <Branch>
              <MerchantSelection />
            </Branch>
          : React.null}
        {level == "Profile"
          ? <div className="ml-6">
              <Branch>
                <ProfileSelection hasMerchant={merchant != ""} />
              </Branch>
            </div>
          : React.null}
        {ready
          ? <>
              <h3 className=p2MediumTextClass> {"Assign Role"->React.string} </h3>
              <RoleSearch>
                <FormRenderer.FieldRenderer field=roleField labelClass="font-semibold" />
              </RoleSearch>
              {userEntity == #Profile
                ? React.null
                : <p className=p3RegularTextClass>
                    {"Want to create a custom role? "->React.string}
                    <a
                      className="text-blue-600 hover:underline"
                      href={GlobalVars.appendDashboardPath(~url="/users/create-custom-role")}
                      target="_blank"
                      rel="noopener noreferrer">
                      {"Create role"->React.string}
                    </a>
                  </p>}
            </>
          : React.null}
        <NoteComponent />
      </div>
      <div
        className="col-span-1 lg:col-span-3 p-6 flex flex-col gap-4 lg:absolute lg:inset-y-0 lg:right-0 lg:w-1/2 lg:min-h-0">
        {switch roleTypeValue {
        | Some(role) =>
          <>
            <p className={`${p1MediumTextClass} !font-semibold py-2 break-words`}>
              {"Role Preview"->React.string}
            </p>
            <div className="lg:min-h-0 lg:flex-1 lg:overflow-y-auto">
              <PageLoaderWrapper screenState>
                <RoleAccessOverview roleDict role roleName=roleNameValue />
              </PageLoaderWrapper>
            </div>
          </>
        | None =>
          <>
            <p className={`${p1MediumTextClass} !font-semibold`}>
              {"Role Preview"->React.string}
            </p>
            <p className={`${p3RegularTextClass} text-gray-400`}>
              {"Choose a role to preview its permissions"->React.string}
            </p>
          </>
        }}
      </div>
    </div>
  </div>
}
