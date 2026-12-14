open LogicUtils
open PaymentLinkThemeConfiguratorUtils
open Typography

module CreateNewProductionConfigIdContent = {
  @react.component
  let make = (~existingConfigIds, ~onCreate, ~onSelectExisting, ~onClose) => {
    let (configId, setConfigId) = React.useState(_ => "")
    let (error, setError) = React.useState(_ => "")

    let trimmedId = configId->String.trim
    let conflictingId =
      error->isNonEmptyString && existingConfigIds->Array.includes(trimmedId)
        ? Some(trimmedId)
        : None

    let input: ReactFinalForm.fieldRenderPropsInput = {
      name: "new_payment_link_config_id",
      onBlur: _ => (),
      onChange: ev => {
        let value = ev->getValueFromInputChange
        setError(_ => "")
        setConfigId(_ => value->String.trimStart)
      },
      onFocus: _ => (),
      value: configId->JSON.Encode.string,
      checked: true,
    }

    let handleContinue = () => {
      let validationError = validateNewProductionConfigId(~configId, ~existingIds=existingConfigIds)
      if validationError->isNonEmptyString {
        setError(_ => validationError)
      } else {
        onCreate(trimmedId)
        onClose()
      }
    }

    <>
      <div className="flex flex-col gap-2 px-6 py-10">
        <div className={`text-nd_gray-700 ${body.md.medium}`}>
          {"Payment Link Style ID"->React.string}
        </div>
        <TextInputAdapter
          input placeholder="Eg: my_payment_link_style_id" shouldSubmitForm=false autoFocus=true
        />
        <RenderIf condition={error->isNonEmptyString}>
          <div className=errorTextClass> {error->React.string} </div>
        </RenderIf>
        {conflictingId->mapOptionOrDefault(React.null, id =>
          <div className="mt-1">
            <Button
              text={`Update "${id}" instead`}
              buttonType=SecondaryFilled
              buttonSize=Small
              onClick={_ => {
                onSelectExisting(id)
                onClose()
              }}
            />
          </div>
        )}
      </div>
      <hr className="mt-4" />
      <div className="flex justify-end w-full p-3">
        <Button
          text="Continue"
          buttonType=Primary
          buttonSize=Small
          buttonState={trimmedId->isEmptyString ? Disabled : Normal}
          onClick={_ => handleContinue()}
        />
      </div>
    </>
  }
}

module CreateNewProductionConfigIdModal = {
  @react.component
  let make = (~showModal, ~setShowModal, ~existingConfigIds, ~onCreate, ~onSelectExisting) => {
    let onClose = () => setShowModal(_ => false)

    <Modal
      showModal
      closeOnOutsideClick=true
      setShowModal
      childClass="p-0"
      borderBottom=true
      zIndexClass="z-above-blend-menu"
      modalClass="w-full max-w-xl mx-auto my-auto dark:!bg-jp-gray-lightgray_background">
      <div className="pt-3 m-3 flex justify-between">
        <CardUtils.CardHeader
          heading="Create a new Payment Link Style ID"
          subHeading=""
          customSubHeadingStyle="w-full !max-w-none pr-10"
          customHeadingStyle="text-nd_gray-700"
        />
        <div className="h-fit" onClick={_ => onClose()}>
          <Icon name="modal-close-icon" className="cursor-pointer" size=30 />
        </div>
      </div>
      <hr />
      <CreateNewProductionConfigIdContent existingConfigIds onCreate onSelectExisting onClose />
    </Modal>
  }
}

@react.component
let make = () => {
  open PaymentLinkThemeConfiguratorHelper
  let showToast = ToastAdapter.useShowToast()
  let {userHasAccess} = GroupACLHooks.useUserGroupACLHook()
  let {profileId} = React.useContext(UserInfoProvider.defaultContext).getCommonSessionDetails()
  let businessProfileRecoilVal = Recoil.useRecoilValueFromAtom(
    HyperswitchAtom.businessProfileFromIdAtomInterface,
  )
  let fetchBusinessProfileFromId = BusinessProfileHook.useFetchBusinessProfileFromId()
  let updateBusinessProfile = BusinessProfileHook.useUpdateBusinessProfile()

  let (selectedConfigId, setSelectedConfigId) = React.useState(_ => "")
  let (pendingNewConfigId, setPendingNewConfigId) = React.useState(_ => "")
  let (showCreateModal, setShowCreateModal) = React.useState(_ => false)
  let (jsonText, setJsonText) = React.useState(_ => "")
  let (isSubmitting, setIsSubmitting) = React.useState(_ => false)

  let existingConfigIds = React.useMemo(
    () => businessProfileRecoilVal.payment_link_config->getExistingStyleIds,
    [businessProfileRecoilVal.payment_link_config],
  )

  let currentConfigText = React.useMemo(
    () =>
      businessProfileRecoilVal.payment_link_config->getStyleConfigJsonString(
        ~styleId=selectedConfigId,
      ),
    (businessProfileRecoilVal.payment_link_config, selectedConfigId),
  )

  let hasNoConfigIds = existingConfigIds->isEmptyArray && pendingNewConfigId->isEmptyString

  let configIdDescription = hasNoConfigIds
    ? "Create a new Payment Link Style ID as no ID exists for this profile yet."
    : "Select an existing Payment Link Style ID to update, or create a new one."

  let dropdownOptions =
    pendingNewConfigId
    ->getNonEmptyString
    ->Option.filter(id => !(existingConfigIds->Array.includes(id)))
    ->mapOptionOrDefault([], id => [{SelectBox.label: `${id} (new)`, value: id}])
    ->Array.concat(existingConfigIds->Array.map(id => {SelectBox.label: id, value: id}))

  let configIdInput: ReactFinalForm.fieldRenderPropsInput = {
    name: "payment_link_config_id",
    onBlur: _ => (),
    onChange: ev => {
      let id = ev->Identity.formReactEventToString
      if id != pendingNewConfigId {
        setPendingNewConfigId(_ => "")
      }
      setSelectedConfigId(_ => id)
    },
    onFocus: _ => (),
    value: selectedConfigId->JSON.Encode.string,
    checked: true,
  }

  let (pastedConfig, jsonError) = switch jsonText->safeParseOpt {
  | Some(json) if json->JSON.Decode.object->Option.isSome => (Some(json), "")
  | Some(_) => (None, "Pasted config must be a JSON object")
  | None if jsonText->String.trim->isEmptyString => (None, "")
  | None => (None, "Invalid JSON — please check the pasted config")
  }

  let canApplyToProduction = selectedConfigId->isNonEmptyString && pastedConfig->Option.isSome

  let handleSubmit = async () => {
    switch pastedConfig {
    | Some(styleConfigJson) =>
      setIsSubmitting(_ => true)
      try {
        let rawProfile = await fetchBusinessProfileFromId(~profileId=Some(profileId))
        let body =
          [
            (
              "payment_link_config",
              rawProfile->getPaymentLinkConfigWithStyle(
                ~styleId=selectedConfigId,
                ~styleConfigJson,
              ),
            ),
          ]->getJsonFromArrayOfJson
        let _ = await updateBusinessProfile(~body)
        showToast(
          ~toastType=ToastSuccess,
          ~message=`Payment Link Style "${selectedConfigId}" applied to production!`,
          ~autoClose=true,
        )
        setPendingNewConfigId(_ => "")
        setJsonText(_ => "")
      } catch {
      | _ =>
        showToast(
          ~toastType=ToastError,
          ~message="Failed to apply Payment Link Style to production",
          ~autoClose=true,
        )
      }
      setIsSubmitting(_ => false)
    | None => ()
    }
  }

  <div className="flex flex-col gap-6">
    <ApplyThemeFromSandboxSteps />
    <div>
      <div className="p-6 bg-white border border-nd_br_gray-200 rounded-lg flex flex-col gap-4">
        <p className={`text-nd_gray-800 ${body.lg.semibold}`}>
          {"Payment Link Style ID"->React.string}
        </p>
        <p className={`text-nd_gray-600 ${body.md.regular}`}>
          {configIdDescription->React.string}
        </p>
        <div className="max-w-md">
          <RenderIf condition=hasNoConfigIds>
            <div className="flex">
              <ACLButton
                text="Create new Payment Link Style ID"
                leftIcon={CustomIcon(<Icon name="nd-plus" size=15 className="text-white" />)}
                buttonType=Primary
                buttonSize=Small
                authorization={userHasAccess(~groupAccess=OperationsManage)}
                onClick={_ => setShowCreateModal(_ => true)}
              />
            </div>
          </RenderIf>
          <RenderIf condition={!hasNoConfigIds}>
            <SelectBoxAdapter.BaseDropdown
              allowMultiSelect=false
              buttonText="Select Payment Link Style ID"
              input=configIdInput
              deselectDisable=true
              options=dropdownOptions
              hideMultiSelectButtons=true
              marginTop="mt-12"
              searchable=true
              searchInputPlaceHolder="Search Payment Link Style ID"
              buttonType=SecondaryFilled
              customButtonStyle="!w-full"
              customDropdownOuterClass="!border-none"
              customScrollStyle="max-h-72 overflow-scroll px-1 pt-1"
              bottomComponent={<PaymentLinkThemeConfiguratorTool.CreateNewStyleIDButton
                setShowModal=setShowCreateModal
              />}
            />
          </RenderIf>
        </div>
        <RenderIf condition={selectedConfigId->isNonEmptyString}>
          <div className="flex flex-col gap-4 pt-4 border-t border-nd_br_gray-200">
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
              <div className="flex flex-col">
                <div
                  className={`flex items-center justify-between h-10 text-nd_gray-700 ${body.md.medium}`}>
                  {"Current Theme Config JSON (Read-only)"->React.string}
                  {currentConfigText->mapOptionOrDefault(React.null, value =>
                    <Clipboard.Copy data=value toolTipPosition=Top outerPadding="p-0" />
                  )}
                </div>
                {switch currentConfigText {
                | Some(value) => <ThemeConfigJsonEditor value readOnly=true />
                | None => <NoExistingThemeConfig />
                }}
              </div>
              <div>
                <div className={`flex items-center h-10 text-nd_gray-700 ${body.md.medium}`}>
                  {"New Theme Config JSON (To be applied)"->React.string}
                </div>
                <ThemeConfigJsonEditor value=jsonText onChange={value => setJsonText(_ => value)} />
                <RenderIf condition={jsonError->isNonEmptyString}>
                  <div className={`${errorTextClass} mt-1`}> {jsonError->React.string} </div>
                </RenderIf>
              </div>
            </div>
            <RenderIf condition={currentConfigText->Option.isSome}>
              <AlertV2Binding
                alertType=Warning
                description={`Applying this configuration will replace the existing configuration for Style ID "${selectedConfigId}".`}
              />
            </RenderIf>
            <div className="flex justify-end">
              <ACLButton
                text="Apply to Production"
                buttonType=Primary
                buttonSize=Medium
                authorization={userHasAccess(~groupAccess=OperationsManage)}
                buttonState={isSubmitting ? Loading : canApplyToProduction ? Normal : Disabled}
                onClick={_ => handleSubmit()->ignore}
              />
            </div>
          </div>
        </RenderIf>
      </div>
      <CreateNewProductionConfigIdModal
        showModal=showCreateModal
        setShowModal=setShowCreateModal
        existingConfigIds
        onCreate={id => {
          setPendingNewConfigId(_ => id)
          setSelectedConfigId(_ => id)
        }}
        onSelectExisting={id => {
          setPendingNewConfigId(_ => "")
          setSelectedConfigId(_ => id)
        }}
      />
    </div>
  </div>
}
