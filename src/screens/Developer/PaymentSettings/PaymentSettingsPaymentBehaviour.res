open PaymentSettingsTypes
open PaymentSettingsHelper
open PaymentSettingsUtils
open Typography
module CollectDetails = {
  @react.component
  let make = (~title, ~subTitle, ~options: array<options>) => {
    open LogicUtils
    open FormRenderer
    let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
      ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
    )
    let defaultOption = {
      name: "",
      key: "",
    }
    let valuesDict = formState.values->getDictFromJsonObject
    let initValue = options->Array.some(option => valuesDict->getBool(option.key, false))
    let form = ReactFinalForm.useForm()

    let onClick = key => {
      options->Array.forEach(option => {
        form.change(option.key, (option.key === key)->JSON.Encode.bool)
      })
    }
    let handleToggle = newValue => {
      if newValue {
        let value = options->Array.some(option => valuesDict->getBool(option.key, false))
        let firstOption = options->getValueFromArray(0, defaultOption)
        if !value {
          if firstOption.key->isNonEmptyString {
            form.change(firstOption.key, true->JSON.Encode.bool)
          }
        }
      } else {
        options->Array.forEach(option => form.change(option.key, false->JSON.Encode.bool))
      }
    }

    <DesktopRow itemWrapperClass="mx-1">
      <div className="w-full py-8">
        <div className="flex justify-between items-center">
          <div className="flex-1 ">
            <p className={`${body.lg.semibold} text-nd_gray-700`}> {title->React.string} </p>
            <p className={`${body.md.medium} text-nd_gray-400 pt-2`}> {subTitle->React.string} </p>
          </div>
          <SwitchAdapter
            isSelected={initValue}
            setIsSelected={handleToggle}
            isDisabled=false
            boolCustomClass="rounded-lg"
            toggleEnableColor="bg-nd_primary_blue-450"
          />
        </div>
        <RenderIf condition={initValue}>
          <div className="mt-4">
            {options
            ->Array.mapWithIndex((option, index) =>
              <div
                key={index->Int.toString}
                className="flex gap-2 items-center cursor-pointer"
                onClick={_ => onClick(option.key)}>
                <RadioIconAdapter
                  isSelected={valuesDict->getBool(option.key, false)}
                  fill="text-nd_primary_blue-450"
                />
                <div className={`${body.md.medium} text-nd_gray-700`}>
                  {option.name->LogicUtils.snakeToTitle->React.string}
                </div>
              </div>
            )
            ->React.array}
          </div>
        </RenderIf>
      </div>
    </DesktopRow>
  }
}

module AutoRetries = {
  @react.component
  let make = () => {
    open FormRenderer
    open LogicUtils
    let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
      ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
    )
    let errorClass = "text-sm leading-4 font-medium text-start ml-1 mt-2"
    let isAutoRetryEnabledFormVal =
      formState.values->getDictFromJsonObject->getBool("is_auto_retries_enabled", false)
    <>
      <DesktopRow itemWrapperClass="mx-1">
        <FieldRenderer
          labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
          fieldWrapperClass="w-full flex justify-between items-center py-8"
          field={makeFieldInfo(
            ~name="is_auto_retries_enabled",
            ~label="Auto Retries",
            ~customInput=InputFields.switchInput(
              ~isDisabled=false,
              ~boolCustomClass="rounded-lg",
              ~toggleBorder="border-nd_primary_blue-450",
              ~toggleEnableColor="bg-nd_primary_blue-450",
            ),
            ~description="Automatically re-attempts a failed payment using the same payment method details. Our system will continue retrying the transaction on a defined routed list until it is successful or all attempts have been exhausted.",
          )}
        />
      </DesktopRow>
      <RenderIf condition={isAutoRetryEnabledFormVal}>
        <FieldRenderer
          field={maxAutoRetries}
          errorClass
          labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
          fieldWrapperClass="pb-8 "
        />
      </RenderIf>
    </>
  }
}

module ClickToPaySection = {
  @react.component
  let make = () => {
    open FormRenderer
    open LogicUtils

    let {userHasAccess} = GroupACLHooks.useUserGroupACLHook()
    let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
      ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
    )
    let connectorListAtom = ConnectorListInterface.useFilteredConnectorList(
      ~retainInList=AuthenticationProcessor,
    )
    let featureFlagDetails = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
    let connectorView = userHasAccess(~groupAccess=ConnectorsView) === Access
    let isClickToPayEnabled =
      formState.values->getDictFromJsonObject->getBool("is_click_to_pay_enabled", false)
    let dropDownOptions = connectorListAtom->Array.map((item): SelectBox.dropdownOption => {
      {
        label: `${item.connector_label} - ${item.id}`,
        value: item.id,
      }
    })
    <>
      <RenderIf condition={featureFlagDetails.clickToPay && connectorView}>
        <DesktopRow itemWrapperClass="mx-1">
          <div>
            <FieldRenderer
              labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
              fieldWrapperClass="w-full flex justify-between items-center pt-8 pb-8"
              field={makeFieldInfo(
                ~name="is_click_to_pay_enabled",
                ~label="Click to Pay",
                ~customInput=InputFields.switchInput(
                  ~isDisabled=false,
                  ~boolCustomClass="rounded-lg",
                  ~toggleBorder="border-nd_primary_blue-450",
                  ~toggleEnableColor="bg-nd_primary_blue-450",
                ),
                ~description="Click to Pay is a secure, seamless digital payment solution that lets customers checkout quickly using saved cards without entering details",
                ~toolTipPosition=Right,
              )}
            />
          </div>
        </DesktopRow>
        <RenderIf condition={isClickToPayEnabled}>
          <DesktopRow itemWrapperClass="mx-1">
            <div>
              <FormRenderer.FieldRenderer
                labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
                fieldWrapperClass="pb-4"
                field={FormRenderer.makeFieldInfo(
                  ~label="Click to Pay - Connector ID",
                  ~name="authentication_product_ids.click_to_pay",
                  ~placeholder="",
                  ~customInput=InputFields.selectInput(
                    ~options=dropDownOptions,
                    ~buttonText="Select Click to Pay - Connector ID",
                    ~deselectDisable=true,
                  ),
                )}
              />
            </div>
          </DesktopRow>
        </RenderIf>
      </RenderIf>
    </>
  }
}

module ReturnUrl = {
  @react.component
  let make = () => {
    open FormRenderer
    <div className="ml-1 mt-4">
      <FieldRenderer
        field={returnUrl}
        errorClass={HSwitchUtils.errorClass}
        labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
        fieldWrapperClass="max-w-xl pt-8 border-nd_gray-200"
      />
    </div>
  }
}

module PaymentResponseHashKeyInput = {
  @react.component
  let make = () => {
    open LogicUtils
    open FormRenderer
    let form = ReactFinalForm.useForm()
    let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
      ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
    )
    let hashKey = formState.values->getDictFromJsonObject->getString(paymentResponseHashKeyName, "")
    let rightIcon =
      hashKey->isNonEmptyString
        ? Some(
            <HelperComponents.CopyTextCustomComp displayValue=Some("") copyValue=Some(hashKey) />,
          )
        : None

    let onGenerateClick = _ =>
      form.change(
        paymentResponseHashKeyName,
        generateSecureRandomAlphanumericString(
          ~length=generatedPaymentResponseHashKeyLength,
        )->JSON.Encode.string,
      )

    let hashKeyInputWithGenerate = (~input, ~placeholder) =>
      <div className="flex items-center gap-3">
        <div className="flex-1">
          {InputFields.textInput(~autoComplete="off", ~customStyle="rounded-xl", ~rightIcon?)(
            ~input,
            ~placeholder,
          )}
        </div>
        <Button text="Generate" buttonType=Secondary onClick=onGenerateClick />
      </div>

    <div className="flex flex-col gap-2">
      <FieldRenderer
        field={makeFieldInfo(
          ~label="Hash key",
          ~name=paymentResponseHashKeyName,
          ~placeholder=`Enter at least ${minPaymentResponseHashKeyLength->Int.toString} characters`,
          ~customInput=hashKeyInputWithGenerate,
        )}
        labelClass={`!${body.md.semibold} !text-nd_gray-700`}
        errorClass={HSwitchUtils.errorClass}
        fieldWrapperClass="w-full flex flex-col"
      />
      <RenderIf condition={hashKey->isNonEmptyString}>
        <div className={`flex justify-between gap-4 ${body.sm.medium} text-nd_gray-400`}>
          <p>
            {"Copy this key now. You won't be able to see it again after saving."->React.string}
          </p>
          <p className="shrink-0">
            {`${hashKey->String.length->Int.toString} characters`->React.string}
          </p>
        </div>
      </RenderIf>
    </div>
  }
}

module PaymentResponseHashKey = {
  @react.component
  let make = () => {
    open LogicUtils
    let form = ReactFinalForm.useForm()
    let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
      ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
    )
    let businessProfileRecoilVal = Recoil.useRecoilValueFromAtom(
      HyperswitchAtom.businessProfileFromIdAtomInterface,
    )
    let (showModal, setShowModal) = React.useState(_ => false)
    let (valueBeforeEdit, setValueBeforeEdit) = React.useState(_ => "")
    let keyPrefix = businessProfileRecoilVal.payment_response_hash_key->Option.getOr("")

    let hashKey = formState.values->getDictFromJsonObject->getString(paymentResponseHashKeyName, "")

    let hasPendingKey = !showModal && hashKey->isNonEmptyString && hashKey !== keyPrefix
    let displayPrefix = hasPendingKey ? hashKey->String.slice(~start=0, ~end=4) : keyPrefix

    let onChangeKeyClick = _ => {
      setValueBeforeEdit(_ => hashKey)
      form.change(paymentResponseHashKeyName, ""->JSON.Encode.string)
      setShowModal(_ => true)
    }

    let restoreValueBeforeEdit = () =>
      form.change(paymentResponseHashKeyName, valueBeforeEdit->JSON.Encode.string)

    let onCancelClick = _ => {
      restoreValueBeforeEdit()
      setShowModal(_ => false)
    }

    <div className="ml-1 mt-4 pt-8 pb-8 max-w-xl flex flex-col gap-4">
      <div className="flex flex-col gap-1">
        <p className={`${body.lg.semibold} text-nd_gray-700`}>
          {"Payment Response Hash Key"->React.string}
        </p>
        <p className={`${body.md.medium} text-nd_gray-400`}>
          {"Signs redirects to your return URL and outgoing webhooks (HMAC-SHA512)."->React.string}
        </p>
      </div>
      <div className="flex flex-col gap-2">
        <div className="flex items-center gap-3">
          <div
            className={`flex-1 px-3 py-2 rounded-xl border border-nd_gray-200 bg-nd_gray-50 text-nd_gray-500 ${code.md.regular}`}>
            {(
              displayPrefix->isNonEmptyString
                ? `${displayPrefix}••••••••••••••••`
                : "Not set"
            )->React.string}
          </div>
          <Button
            text={displayPrefix->isNonEmptyString ? "Change key" : "Set key"}
            buttonType=Secondary
            onClick=onChangeKeyClick
          />
        </div>
        <RenderIf condition=hasPendingKey>
          <AlertV2Binding
            alertType=Primary
            slot={{
              slot: <Icon name="nd-toast-info" size=20 className="text-nd_primary_blue-450" />,
            }}
            description="New key not applied yet. Click Update to save it."
          />
        </RenderIf>
      </div>
      <RenderIf condition=showModal>
        <Modal
          showModal
          setShowModal
          onCloseClickCustomFun=restoreValueBeforeEdit
          modalHeading="Change payment response hash key"
          modalClass="w-full max-w-xl mx-auto my-auto"
          childClass="p-6">
          <div className="flex flex-col gap-6">
            <AlertV2Binding
              alertType=Warning
              description="Redirects to your return URL and outgoing webhooks are signed with the new key as soon as you click Update on the page. Update the key on your server too, or signature checks will fail."
            />
            <PaymentResponseHashKeyInput />
            <div className="flex justify-end gap-3">
              <Button text="Cancel" buttonType=Secondary onClick=onCancelClick />
              <Button
                text="Save"
                buttonType=Primary
                buttonState={hashKey->String.length < minPaymentResponseHashKeyLength
                  ? Disabled
                  : Normal}
                onClick={_ => setShowModal(_ => false)}
              />
            </div>
          </div>
        </Modal>
      </RenderIf>
    </div>
  }
}

module MerchantCategoryCode = {
  @react.component
  let make = () => {
    open FormRenderer

    let merchantCodeWithNameArray = React.useMemo(() => {
      try {
        Window.getMerchantCategoryCodeWithName()
      } catch {
      | Exn.Error(e) =>
        let _ = Exn.message(e)->Option.getOr("Error fetching merchant category codes")
        []
      }
    }, [])

    let errorClass = "text-sm leading-4 font-medium text-start ml-1"

    <DesktopRow itemWrapperClass="mx-1">
      <FieldRenderer
        field={merchantCodeWithNameArray->DeveloperUtils.merchantCategoryCode}
        errorClass
        labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
        fieldWrapperClass="max-w-xl py-8"
      />
    </DesktopRow>
  }
}
module SplitTransactions = {
  @react.component
  let make = () => {
    open FormRenderer

    let customSplitTransactionInput = (
      ~input: ReactFinalForm.fieldRenderPropsInput,
      ~placeholder as _,
    ) => {
      let currentValue = switch input.value->JSON.Classify.classify {
      | String(str) => str === "enable"
      | _ => false
      }

      let handleChange = newValue => {
        let valueToSet = newValue ? "enable" : "skip"
        input.onChange(valueToSet->Identity.anyTypeToReactEvent)
      }

      <SwitchAdapter
        isSelected={currentValue}
        setIsSelected={handleChange}
        isDisabled=false
        boolCustomClass="rounded-lg"
        toggleEnableColor="bg-nd_primary_blue-450"
      />
    }

    <DesktopRow itemWrapperClass="mx-1">
      <FieldRenderer
        labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
        fieldWrapperClass="w-full flex justify-between items-center py-8"
        field={makeFieldInfo(
          ~name="split_txns_enabled",
          ~label="Split Transactions",
          ~customInput=customSplitTransactionInput,
        )}
      />
    </DesktopRow>
  }
}

module AccountUpdaterSection = {
  @react.component
  let make = () => {
    open FormRenderer

    <DesktopRow wrapperClass="!flex-col" itemWrapperClass="mx-1">
      <div className="w-full flex justify-between items-center pt-8">
        <p className={`${body.lg.semibold} text-nd_gray-700`}>
          {"Account Updater"->React.string}
        </p>
        <SwitchAdapter
          isSelected=false
          setIsSelected={_ => ()}
          isDisabled=true
          boolCustomClass="rounded-lg"
          toggleBorder="border-nd_primary_blue-450"
          toggleEnableColor="bg-nd_primary_blue-450"
        />
      </div>
      <div className={`${body.md.medium} ml-1 text-nd_gray-400 pb-8 flex flex-col gap-3`}>
        <div>
          {"Account Updater keeps stored cards current by fetching the latest card details from the network when a card is reissued, expired or replaced, so recurring payments do not fail. Supported on "->React.string}
          <span className={`${body.md.semibold} text-nd_gray-600`}> {"Visa"->React.string} </span>
          {" and "->React.string}
          <span className={`${body.md.semibold} text-nd_gray-600`}>
            {"Mastercard"->React.string}
          </span>
          {". To enable this feature for your merchant account, please reach out to us at "->React.string}
          <a
            href=GlobalVars.supportMailtoUrl
            className="text-primary hover:cursor-pointer hover:underline">
            {GlobalVars.supportEmail->React.string}
          </a>
          {"."->React.string}
        </div>
        <div className="flex items-center gap-1">
          <GatewayIcon gateway="VISA" className="h-5" />
          <GatewayIcon gateway="MASTERCARD" className="h-5" />
        </div>
      </div>
    </DesktopRow>
  }
}

@react.component
let make = () => {
  open FormRenderer

  let featureFlagDetails = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let showToast = ToastAdapter.useShowToast()
  let {version} = React.useContext(UserInfoProvider.defaultContext).getCommonSessionDetails()

  let businessProfileRecoilVal = Recoil.useRecoilValueFromAtom(
    HyperswitchAtom.businessProfileFromIdAtomInterface,
  )
  let updateBusinessProfile = BusinessProfileHook.useUpdateBusinessProfile(~version)

  let mixpanelEvent = MixpanelHook.useSendEvent()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Success)

  let onSubmit = async (values, _) => {
    try {
      setScreenState(_ => PageLoaderWrapper.Loading)
      let _ = await updateBusinessProfile(~body=values, ~shouldTransform=true)
      mixpanelEvent(~eventName="payment_settings_payment_behaviour")
      showToast(~message=`Details updated`, ~toastType=ToastState.ToastSuccess)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | _ => {
        setScreenState(_ => PageLoaderWrapper.Success)
        showToast(~message=`Failed to update`, ~toastType=ToastState.ToastError)
      }
    }
    Nullable.null
  }

  <PageLoaderWrapper screenState>
    <Form
      initialValues={businessProfileRecoilVal->Identity.genericTypeToJson}
      onSubmit
      validate={values => {
        validateMerchantAccountFormV2(
          ~values,
          ~isLiveMode=featureFlagDetails.isLiveMode,
          ~businessProfileRecoilVal,
        )
      }}>
      <RenderIfVersion visibleForVersion=V1>
        <CollectDetails
          title="Collect billing details from wallets"
          subTitle="Enable automatic collection of billing information when customers connect their wallets"
          options=[
            {
              name: "only if required by connector",
              key: "collect_billing_details_from_wallet_connector",
            },
            {
              name: "always",
              key: "always_collect_billing_details_from_wallet_connector",
            },
          ]
        />
        <hr />
        <CollectDetails
          title="Collect shipping details from wallets"
          subTitle="Enable automatic collection of shipping information when customers connect their wallets"
          options=[
            {
              name: "only if required by connector",
              key: "collect_shipping_details_from_wallet_connector",
            },
            {
              name: "always",
              key: "always_collect_shipping_details_from_wallet_connector",
            },
          ]
        />
        <hr />
        <AutoRetries />
        <hr />
        <DesktopRow itemWrapperClass="mx-1">
          <FieldRenderer
            labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
            fieldWrapperClass="w-full flex justify-between items-center border-nd_gray-200 py-8"
            field={makeFieldInfo(
              ~name="is_manual_retry_enabled",
              ~label="Manual Retries",
              ~customInput=InputFields.switchInput(
                ~isDisabled=false,
                ~boolCustomClass="rounded-lg",
                ~toggleBorder="border-nd_primary_blue-450",
                ~toggleEnableColor="bg-nd_primary_blue-450",
              ),
              ~description="Allows you to manually re-attempt a failed payment using its original payment ID. You can retry with the same payment method details or provide a different payment method for the new attempt.",
            )}
          />
        </DesktopRow>
        <hr />
        <DesktopRow itemWrapperClass="mx-1">
          <FieldRenderer
            labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
            fieldWrapperClass="w-full flex justify-between items-center border-nd_gray-200 py-8"
            field={makeFieldInfo(
              ~name="always_request_extended_authorization",
              ~label="Extended Authorization",
              ~customInput=InputFields.switchInput(
                ~isDisabled=false,
                ~boolCustomClass="rounded-lg",
                ~toggleBorder="border-nd_primary_blue-450",
                ~toggleEnableColor="bg-nd_primary_blue-450",
              ),
              ~description="This will enable extended authorization for all payments through connectors and payment methods that support it",
              ~toolTipPosition=Right,
            )}
          />
        </DesktopRow>
        <hr />
        <DesktopRow itemWrapperClass="mx-1">
          <FieldRenderer
            labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
            fieldWrapperClass="w-full flex justify-between items-center border-nd_gray-200 py-8"
            field={makeFieldInfo(
              ~name="always_enable_overcapture",
              ~label="Always Enable Overcapture",
              ~customInput=InputFields.switchInput(
                ~isDisabled=false,
                ~boolCustomClass="rounded-lg",
                ~toggleBorder="border-nd_primary_blue-450",
                ~toggleEnableColor="bg-nd_primary_blue-450",
              ),
              ~description="Allow capturing more than the originally authorized amount within connector limits",
              ~toolTipPosition=Right,
            )}
          />
        </DesktopRow>
        <hr />
      </RenderIfVersion>
      <RenderIfVersion visibleForVersion=V2>
        <CollectDetails
          title="Collect billing details from wallets"
          subTitle="Enable automatic collection of billing information when customers connect their wallets"
          options=[
            {
              name: "only if required by connector",
              key: "collect_billing_details_from_wallet_connector_if_required",
            },
            {
              name: "always",
              key: "always_collect_billing_details_from_wallet_connector",
            },
          ]
        />
        <hr />
        <CollectDetails
          title="Collect shipping details from wallets"
          subTitle="Enable automatic collection of shipping information when customers connect their wallets"
          options=[
            {
              name: "only if required by connector",
              key: "collect_shipping_details_from_wallet_connector_if_required",
            },
            {
              name: "always",
              key: "always_collect_shipping_details_from_wallet_connector",
            },
          ]
        />
        <hr />
        <SplitTransactions />
        <hr />
      </RenderIfVersion>
      <DesktopRow itemWrapperClass="mx-1">
        <FieldRenderer
          labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
          fieldWrapperClass="w-full flex justify-between items-center py-8"
          field={makeFieldInfo(
            ~name="is_connector_agnostic_mit_enabled",
            ~label="Connector Agnostic",
            ~customInput=InputFields.switchInput(
              ~isDisabled=false,
              ~boolCustomClass="rounded-lg",
              ~toggleBorder="border-nd_primary_blue-450",
              ~toggleEnableColor="bg-nd_primary_blue-450",
            ),
          )}
        />
      </DesktopRow>
      <hr />
      <DesktopRow wrapperClass="!flex-col" itemWrapperClass="mx-1">
        <FieldRenderer
          labelClass={`!${body.lg.semibold} !text-nd-gray-700`}
          fieldWrapperClass="w-full flex justify-between items-center border-nd_gray-200 pt-8"
          field={makeFieldInfo(
            ~name="is_network_tokenization_enabled",
            ~label="Network Tokenization",
            ~customInput=InputFields.switchInput(
              ~isDisabled=!featureFlagDetails.networkTokenization,
              ~boolCustomClass="rounded-lg",
              ~toggleBorder="border-nd_primary_blue-450",
              ~toggleEnableColor="bg-nd_primary_blue-450",
            ),
          )}
        />
        <div className={`${body.md.medium} ml-1 text-nd_gray-400 pb-8`}>
          {`${"Network Tokenization enables secure card storage and seamless future transactions, with Juspay as the Token Requestor-Token Service Provider (TR-TSP)."}${featureFlagDetails.networkTokenization
              ? ""
              : " To enable this feature for your merchant account, please reach out to us at "}`->React.string}
          <RenderIf condition={!featureFlagDetails.networkTokenization}>
            <a
              href=GlobalVars.supportMailtoUrl
              className="text-primary hover:cursor-pointer hover:underline">
              {GlobalVars.supportEmail->React.string}
            </a>
          </RenderIf>
        </div>
      </DesktopRow>
      <hr />
      <AccountUpdaterSection />
      <hr />
      <RenderIf condition={featureFlagDetails.debitRouting}>
        <MerchantCategoryCode />
        <hr />
      </RenderIf>
      <ClickToPaySection />
      <hr />
      <PaymentResponseHashKey />
      <hr />
      <ReturnUrl />
      <DesktopRow wrapperClass="mt-8">
        <div className="flex justify-end mt-4 w-full">
          <SubmitButton text="Update" buttonType=Button.Primary buttonSize=Button.Medium />
        </div>
      </DesktopRow>
    </Form>
  </PageLoaderWrapper>
}
