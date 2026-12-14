open LogicUtils
open PaymentLinkThemeConfiguratorTypes
open PaymentLinkThemeConfiguratorUtils

module PreviewModeToggle = {
  @react.component
  let make = (~selectedPreviewMode, ~setSelectedPreviewMode) => {
    let previewModes = [Mobile, Web]

    <div
      className="flex items-center gap-1 rounded-xl border border-nd_gray-100 bg-nd_gray-50 p-1 shadow-sm">
      {previewModes
      ->Array.map(mode => {
        let meta = mode->previewModeMeta
        let isActive = selectedPreviewMode == mode
        let buttonClass = isActive
          ? "!bg-white !text-nd_gray-800 !border !border-nd_gray-100 shadow-sm"
          : "!bg-transparent !text-nd_gray-400 !border !border-transparent hover:!text-nd_gray-600"

        <Button
          key={meta.key}
          ariaLabel={meta.label}
          leftIcon={CustomIcon(<Icon name={meta.icon} size=14 />)}
          showTooltip=true
          tooltipText={meta.label}
          toolTipPosition=Top
          buttonSize=XSmall
          allowButtonTextMinWidth=false
          showBorder=false
          customPaddingClass="p-0"
          customRoundedClass="rounded-md"
          customButtonStyle={`!h-8 !w-8 transition-colors ${buttonClass}`}
          onClick={_ => setSelectedPreviewMode(_ => mode)}
        />
      })
      ->React.array}
    </div>
  }
}

module PreviewContent = {
  @react.component
  let make = (~previewState, ~previewMode) => {
    open Typography
    let config = previewContentConfig(previewMode)

    switch previewState {
    | PreviewLoading =>
      <div className="flex items-center justify-center h-full w-full">
        <div className="text-center">
          <div className="animate-pulse space-y-4 w-full">
            <div className="h-32 bg-nd_gray-200 rounded w-full" />
            <div className="h-4 bg-nd_gray-200 rounded w-1/2 mx-auto" />
            <div className="h-4 bg-nd_gray-200 rounded w-2/3 mx-auto" />
            <div className="h-4 bg-nd_gray-200 rounded w-3/4 mx-auto" />
          </div>
          <div className={`text-nd_gray-500 mt-4 ${body.md.medium}`}>
            {"Generating preview..."->React.string}
          </div>
        </div>
      </div>
    | PreviewError(error) =>
      <div className="flex items-center justify-center h-full w-full">
        <div className="text-center">
          <div className="text-nd_red-500 mb-4">
            <Icon name="cross-icon" size=24 />
          </div>
          <div className={`text-nd_red-600 mb-2 ${body.md.medium}`}>
            {"Preview Generation Failed"->React.string}
          </div>
          <div className={`text-nd_gray-500 max-w-md ${body.md.medium}`}>
            {error->React.string}
          </div>
        </div>
      </div>
    | PreviewSuccess(html) =>
      <div className="h-full flex-1 overflow-hidden rounded-lg bg-white relative">
        <iframe
          className="w-full h-full border-0"
          style={ReactDOM.Style.make(
            ~transform={`scale(${config.iframeScale})`},
            ~transformOrigin="top left",
            ~width=config.iframeWidth,
            ~height=config.iframeHeight,
            (),
          )}
          srcDoc=html
          sandbox="allow-scripts allow-same-origin"
          title="Payment Link Preview"
        />
      </div>
    }
  }
}

module PaymentLinkPreviewFrame = {
  @react.component
  let make = (~previewState, ~previewMode) => {
    switch previewMode {
    | Mobile =>
      <MobilePreviewFrame>
        <div className="rounded-lg w-full h-590-px flex flex-col bg-white">
          <PreviewContent previewState previewMode />
        </div>
      </MobilePreviewFrame>
    | Web =>
      <WebPreviewFrame>
        <div className="w-full h-full flex flex-col bg-white">
          <PreviewContent previewState previewMode />
        </div>
      </WebPreviewFrame>
    }
  }
}

module ConfiguratorForm = {
  @react.component
  let make = (~initialFormValues, ~selectedStyleId) => {
    open Typography
    open FormRenderer
    open PaymentLinkThemeConfiguratorHelper
    let configuratorScrollbarCss = `
      .configurator-scrollbar {
        scrollbar-width: thin;
        scrollbar-color: #CACFD8 transparent;
      }

      .configurator-scrollbar::-webkit-scrollbar {
        display: block;
        overflow: scroll;
        height: 4px;
        width: 3px;
      }

      .configurator-scrollbar::-webkit-scrollbar-thumb {
        background-color: #CACFD8;
        border-radius: 2px;
      }

      .configurator-scrollbar::-webkit-scrollbar-track {
        display: none;
      }
    `

    let showToast = ToastAdapter.useShowToast()
    let (initialValues, setInitialValues) = React.useState(_ => initialFormValues)
    let (previewState, setPreviewState) = React.useState(_ => PreviewLoading)
    let (selectedPreviewMode, setSelectedPreviewMode) = React.useState(_ => Mobile)
    let {paymentResult, initialValuesForCheckoutForm} = React.useContext(SDKProvider.defaultContext)

    let isOffSession = Option.equal(
      initialValuesForCheckoutForm.setup_future_usage,
      Some((OffSession :> string)),
      (a, b) => a == b,
    )

    let merchantDetailsTypedValue = Recoil.useRecoilValueFromAtom(
      HyperswitchAtom.merchantDetailsValueAtom,
    )
    let businessProfileRecoilVal = Recoil.useRecoilValueFromAtom(
      HyperswitchAtom.businessProfileFromIdAtomInterface,
    )
    let updateBusinessProfile = BusinessProfileHook.useUpdateBusinessProfile()

    let savedThemeConfigJson = React.useMemo(
      () =>
        businessProfileRecoilVal.payment_link_config->getStyleConfigJsonString(
          ~styleId=selectedStyleId,
        ),
      (businessProfileRecoilVal.payment_link_config, selectedStyleId),
    )

    let generatePreview = (~values) => {
      let publishableKey = merchantDetailsTypedValue.publishable_key
      try {
        setPreviewState(_ => PreviewLoading)
        let paymentLinkConfig =
          businessProfileRecoilVal.payment_link_config->Option.getOr(
            BusinessProfileInterfaceUtils.paymentLinkConfigMapper(Dict.make()),
          )
        let (styleSdkRules, stylePlRules) = getStyleSpecificRulesFromProfile(
          ~paymentLinkConfig,
          ~selectedStyleId,
        )

        let configs = generateWasmPayload(
          ~paymentDetails=paymentResult,
          ~publishableKey,
          ~formValues=values,
          ~styleSdkRules,
          ~stylePlRules,
        )

        let validationResult = Window.validatePaymentLinkConfig(
          JSON.stringify(configs->Identity.genericTypeToJson),
        )
        switch validationResult->safeParseOpt {
        | Some(validationJson) =>
          let validationDict = validationJson->getDictFromJsonObject
          let isValid = validationDict->getBool("valid", false)
          let errors = validationDict->getArrayFromDict("errors", [])

          if !isValid {
            let errorMessages =
              errors->Array.map(error => error->getStringFromJson("Unknown validation error"))

            let combinedErrors = errorMessages->Array.joinWith(", ")
            setPreviewState(_ => PreviewError(`Validation failed: ${combinedErrors}`))
          } else {
            let response = Window.generatePaymentLinkPreview(
              JSON.stringify(configs->Identity.genericTypeToJson),
            )
            setPreviewState(_ => PreviewSuccess(response))
          }
        | None => setPreviewState(_ => PreviewError("Invalid preview validation response"))
        }
      } catch {
      | Exn.Error(e) => {
          let errorMessage = Exn.message(e)->Option.getOr("WASM function failed")
          setPreviewState(_ => PreviewError(errorMessage))
        }
      }
    }

    let debouncedGeneratePreview = ReactDebounce.useDebounced(
      values => generatePreview(~values),
      ~wait=400,
    )

    React.useEffect(() => {
      setInitialValues(_ => initialFormValues)
      debouncedGeneratePreview(initialFormValues)
      None
    }, [initialFormValues])

    let handleAutoPreview = values => {
      debouncedGeneratePreview(values)
      Nullable.null
    }

    let handleSave = async (values, _) => {
      try {
        let body = constructBusinessProfileBodyFromJson(
          ~json=values,
          ~paymentLinkConfig=businessProfileRecoilVal.payment_link_config,
          ~styleID=selectedStyleId,
        )
        let dict = [("payment_link_config", body->Identity.genericTypeToJson)]->Dict.fromArray
        let _ = await updateBusinessProfile(~body=dict->JSON.Encode.object)
        showToast(
          ~toastType=ToastSuccess,
          ~message="Configuration Saved Successfully!",
          ~autoClose=true,
        )
      } catch {
      | Exn.Error(e) =>
        let errorMessage = Exn.message(e)->Option.getOr("Failed to save payment link configuration")
        showToast(~toastType=ToastError, ~message=errorMessage, ~autoClose=true)
      }

      Nullable.null
    }

    let cssAccordionItems: array<
      AccordionAdapter.accordion,
    > = cssAccordionDefinitions->Array.map(accordionDefinition => {
      let accordion: AccordionAdapter.accordion = {
        title: accordionDefinition.title,
        renderContent: (~currentAccordionState as _, ~closeAccordionFn as _) => {
          <div className="flex flex-col gap-3 p-3">
            {accordionDefinition.fields
            ->Array.map(fieldDefinition => {
              let fieldName = fieldDefinition->cssFieldName
              switch fieldDefinition.inputType {
              | CssColor => {
                  let field = makeCssColorField(~label=fieldDefinition.label, ~name=fieldName)
                  <FieldRenderer key=fieldName field fieldWrapperClass="!w-full" />
                }
              | CssText => {
                  let field = makeCssDimensionField(
                    ~label=fieldDefinition.label,
                    ~name=fieldName,
                    ~placeholder=fieldDefinition.placeholder,
                  )
                  <FieldRenderer key=fieldName field fieldWrapperClass="!w-full" />
                }
              | CssPxNumber => {
                  let field = makeCssPxNumberField(
                    ~label=fieldDefinition.label,
                    ~name=fieldName,
                    ~placeholder=fieldDefinition.placeholder,
                  )
                  <FieldRenderer key=fieldName field fieldWrapperClass="!w-full" />
                }
              | CssFontWeight => {
                  let field = makeCssFontWeightField(~label=fieldDefinition.label, ~name=fieldName)
                  <FieldRenderer key=fieldName field fieldWrapperClass="!w-full" />
                }
              }
            })
            ->React.array}
          </div>
        },
        renderContentOnTop: None,
      }
      accordion
    })

    <RenderIf condition={selectedStyleId->isNonEmptyString}>
      <div className="grid grid-cols-1 lg:grid-cols-[1fr_2fr] gap-8 w-full bg-white rounded-lg">
        <div className="flex flex-col">
          <div className="flex items-center justify-between h-10 mb-3">
            <div className={`text-nd_gray-700 ${body.xl.semibold}`}>
              {"Payment Link Settings"->React.string}
            </div>
            {savedThemeConfigJson->mapOptionOrDefault(React.null, json =>
              <Button
                text="Copy Theme Config JSON"
                leftIcon={CustomIcon(<Icon name="nd-copy" className="cursor-pointer" />)}
                buttonType=Secondary
                buttonSize=Small
                onClick={_ => {
                  Clipboard.writeText(json)
                  showToast(~message="Copied to Clipboard!", ~toastType=ToastSuccess)
                }}
              />
            )}
          </div>
          <Form formClass="space-y-4" initialValues onSubmit=handleSave>
            <HelperComponents.AutoSubmitter
              autoApply=true
              submit={(values, _) => handleAutoPreview(values)}
              submitInputOnEnter=true
              submitWhenPristine=true
            />
            <style> {React.string(configuratorScrollbarCss)} </style>
            <div
              className="rounded-lg border border-nd_gray-150 p-4 h-650-px overflow-y-scroll overflow-x-hidden configurator-scrollbar !m-0">
              <Tabs
                tabs=[
                  {
                    Tabs.title: "Payment Link Settings",
                    renderContent: () =>
                      <div className="flex flex-col gap-3 pt-2">
                        <FieldRenderer field={makeLogoField()} fieldWrapperClass="!w-full" />
                        <FieldRenderer field={makeSellerNameField()} fieldWrapperClass="!w-full" />
                        <FieldRenderer
                          field={makeMerchantDescriptionField()} fieldWrapperClass="!w-full"
                        />
                        <FieldRenderer
                          field={makePaymentButtonTextField()} fieldWrapperClass="!w-full"
                        />
                        <RenderIf condition={isOffSession}>
                          <FieldRenderer
                            field={makeCustomMessageForCardTermsField()} fieldWrapperClass="!w-full"
                          />
                          <FieldRenderer
                            field={makeShowCardTermsField()} fieldWrapperClass="!w-full"
                          />
                        </RenderIf>
                        <FieldRenderer
                          field={makeHideCardNicknameField()}
                          fieldWrapperClass="!w-full flex items-center justify-between py-2"
                          labelPadding="py-0"
                        />
                        <FieldRenderer
                          field={makeDisplaySdkOnlyField()}
                          fieldWrapperClass="!w-full flex items-center justify-between py-2"
                          labelPadding="py-0"
                        />
                        <FieldRenderer
                          field={makeBrandingVisibilityField()}
                          fieldWrapperClass="!w-full flex items-center justify-between py-2"
                          labelPadding="py-0"
                        />
                        <FieldRenderer
                          field={makeThemeField(
                            ~defaultValue=initialValues
                            ->getDictFromJsonObject
                            ->getThemeValueOrDefault,
                          )}
                          fieldWrapperClass="!w-full"
                        />
                        <FieldRenderer
                          field={makeBackgroundColorField(
                            ~defaultValue=initialValues
                            ->getDictFromJsonObject
                            ->getString("background_colour", ""),
                          )}
                          fieldWrapperClass="!w-full"
                        />
                        <FieldRenderer
                          field={makePaymentButtonColorField(
                            ~defaultValue=initialValues
                            ->getDictFromJsonObject
                            ->getString("payment_button_colour", ""),
                          )}
                          fieldWrapperClass="!w-full"
                        />
                        <FieldRenderer
                          field={makePaymentButtonTextColorField(
                            ~defaultValue=initialValues
                            ->getDictFromJsonObject
                            ->getString("payment_button_text_colour", ""),
                          )}
                          fieldWrapperClass="!w-full"
                        />
                        <FieldRenderer
                          field={makeColorIconCardCvcErrorField(
                            ~defaultValue=initialValues
                            ->getDictFromJsonObject
                            ->getString("color_icon_card_cvc_error", ""),
                          )}
                          fieldWrapperClass="!w-full"
                        />
                        <FieldRenderer
                          field={makeDetailsLayoutField()} fieldWrapperClass="!w-full"
                        />
                        <FieldRenderer field={makeSdkLayoutField()} fieldWrapperClass="!w-full" />
                      </div>,
                  },
                  {
                    Tabs.title: "Advanced CSS",
                    renderContent: () =>
                      <div className="flex flex-col gap-3 pt-4">
                        <AccordionAdapter
                          accordion=cssAccordionItems
                          initialExpandedArray=[]
                          accordionTopContainerCss="border border-nd_gray-150 rounded-lg !overflow-visible"
                          accordionBottomContainerCss="p-3"
                          contentExpandCss="p-3 !overflow-visible"
                          gapClass="space-y-3"
                          titleStyle={`${body.md.semibold} text-nd_gray-800`}
                        />
                      </div>,
                  },
                ]
                initialIndex=0
              />
            </div>
            <div className="flex justify-between pt-4">
              <SubmitButton
                text="Save Payment Link Theme" buttonType={Primary} buttonSize={Medium}
              />
            </div>
          </Form>
        </div>
        <div className="sticky top-4">
          <div className="flex items-center justify-between h-10 mb-3">
            <div className={`text-nd_gray-700 ${body.xl.semibold}`}>
              {"Theme Preview"->React.string}
            </div>
            <PreviewModeToggle selectedPreviewMode setSelectedPreviewMode />
          </div>
          <div className="bg-nd_gray-25 rounded-lg border border-nd_gray-150 h-650-px">
            <PaymentLinkPreviewFrame previewState previewMode=selectedPreviewMode />
          </div>
        </div>
      </div>
    </RenderIf>
  }
}

// Trigger only — modal lives outside the dropdown (transformed ancestor breaks position:fixed).
module CreateNewStyleIDButton = {
  @react.component
  let make = (~setShowModal) => {
    open Typography
    let {userHasAccess} = GroupACLHooks.useUserGroupACLHook()
    let customStyle = "text-primary bg-white dark:bg-nd_gray-800 hover:bg-nd_gray-50 text-nowrap w-full"

    <ACLDiv
      authorization={userHasAccess(~groupAccess=OperationsManage)}
      noAccessDescription="You do not have the required permissions for this action. Please contact your admin."
      onClick={_ => setShowModal(_ => true)}
      className="cursor-pointer w-full"
      showTooltip=true>
      {<>
        <hr />
        <div className={`flex items-center gap-2 px-3.5 py-3 ${body.md.medium} ${customStyle}`}>
          <Icon name="nd-plus" size=15 />
          {`Create new`->React.string}
        </div>
      </>}
    </ACLDiv>
  }
}

module CreateNewStyleID = {
  @react.component
  let make = (~setSelectedStyleId, ~showModal, ~setShowModal) => {
    open FormRenderer
    open Typography
    let showToast = ToastAdapter.useShowToast()
    let businessProfileRecoilVal = Recoil.useRecoilValueFromAtom(
      HyperswitchAtom.businessProfileFromIdAtomInterface,
    )
    let updateBusinessProfile = BusinessProfileHook.useUpdateBusinessProfile()

    let styleIdField = makeFieldInfo(
      ~label="Payment Link Style ID",
      ~name="payment_link_config_id",
      ~customInput=(~input, ~placeholder as _) =>
        InputFields.textInput()(
          ~input={
            ...input,
            onChange: event =>
              event
              ->getValueFromInputChange
              ->String.trimStart
              ->Identity.stringToFormReactEvent
              ->input.onChange,
          },
          ~placeholder="Eg: my_payment_link_style_id",
        ),
      ~isRequired=true,
    )

    let createNewStyleID = async (values, _) => {
      try {
        let valuesDict = values->getDictFromJsonObject
        let styleId = valuesDict->getString("payment_link_config_id", "")->String.trim
        setShowModal(_ => false)
        let config = businessProfileRecoilVal.payment_link_config
        let body = constructBusinessProfileBody(~paymentLinkConfig=config, ~styleID=styleId)
        let dict = [("payment_link_config", body->Identity.genericTypeToJson)]->Dict.fromArray
        let _ = await updateBusinessProfile(~body=dict->JSON.Encode.object)
        styleId->isNonEmptyString ? setSelectedStyleId(_ => styleId) : ()
        showToast(
          ~toastType=ToastSuccess,
          ~message="Payment Link Style ID Created Successfully!",
          ~autoClose=true,
        )
      } catch {
      | Exn.Error(_) =>
        showToast(
          ~toastType=ToastError,
          ~message="Failed to create new Payment Link Style ID. Please try again.",
          ~autoClose=true,
        )
      }
      Nullable.null
    }

    let modalBody = {
      <>
        <div className="pt-3 m-3 flex justify-between">
          <CardUtils.CardHeader
            heading="Create a new Payment Link Style ID"
            subHeading=""
            customSubHeadingStyle="w-full !max-w-none pr-10"
            customHeadingStyle="text-black"
          />
          <div className="h-fit" onClick={_ => setShowModal(_ => false)}>
            <Icon name="modal-close-icon" className="cursor-pointer" size=30 />
          </div>
        </div>
        <hr />
        <Form
          key="new-payment-link-config-id-creation"
          onSubmit=createNewStyleID
          initialValues={JSON.Encode.object(Dict.make())}
          validate=validateStyleIdForm>
          <div className="flex flex-col h-full w-full">
            <div className="py-10">
              <DesktopRow>
                <FieldRenderer
                  fieldWrapperClass="w-full"
                  field=styleIdField
                  showErrorOnChange=true
                  errorClass=ProdVerifyModalUtils.errorClass
                  labelClass={`!text-black !-ml-[0.5px] ${body.md.medium}`}
                />
              </DesktopRow>
            </div>
            <hr className="mt-4" />
            <div className="flex justify-end w-full p-3">
              <SubmitButton text="Create Payment Link Style ID" buttonSize=Small />
            </div>
          </div>
        </Form>
      </>
    }

    <Modal
      showModal
      closeOnOutsideClick=true
      setShowModal
      childClass="p-0"
      borderBottom=true
      zIndexClass="z-above-blend-menu"
      modalClass="w-full max-w-xl mx-auto my-auto dark:!bg-jp-gray-lightgray_background">
      modalBody
    </Modal>
  }
}

module StyleIdSelection = {
  @react.component
  let make = (~selectedStyleId, ~setSelectedStyleId) => {
    open Typography
    let (showCreateModal, setShowCreateModal) = React.useState(() => false)
    let businessProfileRecoilVal = Recoil.useRecoilValueFromAtom(
      HyperswitchAtom.businessProfileFromIdAtomInterface,
    )
    let defaultOption: SelectBox.dropdownOption = {
      label: defaultStyleId,
      value: defaultStyleId,
    }

    let availableStyles = React.useMemo(() => {
      switch businessProfileRecoilVal.payment_link_config {
      | Some(paymentLinkConfig) => {
          let stylesDict =
            paymentLinkConfig.business_specific_configs->Option.getOr(JSON.Encode.null)
          let styles = getDictFromJsonObject(stylesDict)->Dict.keysToArray

          let stylesList = styles->Array.map(styleId => {
            let dropdownOption: SelectBox.dropdownOption = {
              label: styleId,
              value: styleId,
            }
            dropdownOption
          })

          stylesList->isEmptyArray ? [defaultOption] : stylesList
        }
      | None => [defaultOption]
      }
    }, [businessProfileRecoilVal.payment_link_config])

    React.useEffect(() => {
      let isValid =
        selectedStyleId->isNonEmptyString &&
          availableStyles->Array.some(opt => opt.value == selectedStyleId)

      if !isValid {
        let hasDefault = availableStyles->Array.some(opt => opt.value == defaultStyleId)
        let autoSelect = hasDefault
          ? defaultStyleId
          : (availableStyles->getValueFromArray(0, defaultOption)).value

        if autoSelect->isNonEmptyString && autoSelect != selectedStyleId {
          setSelectedStyleId(_ => autoSelect)
        }
      }

      None
    }, (availableStyles, selectedStyleId))

    let input: ReactFinalForm.fieldRenderPropsInput = {
      name: "styleId",
      onBlur: _ => (),
      onChange: ev => {
        let value = ev->Identity.formReactEventToString
        setSelectedStyleId(_ => value)
      },
      onFocus: _ => (),
      value: selectedStyleId->JSON.Encode.string,
      checked: true,
    }

    let customScrollStyle = "max-h-72 overflow-scroll px-1 pt-1"
    let dropdownContainerStyle = "rounded-md border border-1 max-w-18-rem"

    <div>
      <div className={`text-nd_gray-700 py-2 ${body.md.medium}`}>
        {"Select Payment Link Style ID"->React.string}
      </div>
      <SelectBoxAdapter.BaseDropdown
        allowMultiSelect=false
        buttonText="Select Payment Link Style ID"
        input
        deselectDisable=true
        options={availableStyles}
        hideMultiSelectButtons=true
        marginTop="mt-12"
        searchable=true
        searchInputPlaceHolder="Search Payment Link Style ID"
        buttonType=SecondaryFilled
        customButtonStyle="!w-40"
        customDropdownOuterClass="!border-none"
        customScrollStyle
        dropdownContainerStyle
        bottomComponent={<CreateNewStyleIDButton setShowModal=setShowCreateModal />}
      />
      <CreateNewStyleID
        setSelectedStyleId showModal=showCreateModal setShowModal=setShowCreateModal
      />
    </div>
  }
}

@react.component
let make = () => {
  let (selectedStyleId, setSelectedStyleId) = React.useState(() => "")
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let businessProfileRecoilVal = Recoil.useRecoilValueFromAtom(
    HyperswitchAtom.businessProfileFromIdAtomInterface,
  )

  let initPaymentLinkWasm = async () => {
    try {
      setScreenState(_ => PageLoaderWrapper.Loading)
      let _ = await Window.paymentLinkWasmInit()
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | Exn.Error(e) =>
      let errorMessage = Exn.message(e)->Option.getOr("Failed to initialize payment link preview")
      setScreenState(_ => PageLoaderWrapper.Error(errorMessage))
    | _ => setScreenState(_ => PageLoaderWrapper.Error("Failed to initialize payment link preview"))
    }
  }

  React.useEffect(() => {
    initPaymentLinkWasm()->ignore
    None
  }, [])

  let selectedStyleConfigs = React.useMemo(() => {
    open BusinessProfileInterfaceUtils
    let paymentLinkConfig =
      businessProfileRecoilVal.payment_link_config->Option.getOr(
        paymentLinkConfigMapper(Dict.make()),
      )

    let businessSpecificConfigsDict =
      paymentLinkConfig.business_specific_configs->mapOptionOrDefault(Dict.make(), json =>
        json->getDictFromJsonObject
      )
    let styleConfig = businessSpecificConfigsDict->getJsonFromDict(selectedStyleId)
    flattenCssRulesIntoFormValues(~formValues=styleConfig)
  }, (selectedStyleId, businessProfileRecoilVal.payment_link_config))

  <PageLoaderWrapper screenState>
    <div className="flex flex-col gap-8 relative">
      <StyleIdSelection selectedStyleId setSelectedStyleId />
      <div>
        <RenderIf condition={selectedStyleId->isNonEmptyString}>
          <ConfiguratorForm
            key={selectedStyleId} initialFormValues={selectedStyleConfigs} selectedStyleId
          />
        </RenderIf>
        <RenderIf condition={selectedStyleId->isEmptyString}>
          <NoDataFound
            customCssClass="my-6"
            message="Please select a Payment Link Style ID to Configure and Preview"
            renderType=Painting
          />
        </RenderIf>
      </div>
    </div>
  </PageLoaderWrapper>
}
