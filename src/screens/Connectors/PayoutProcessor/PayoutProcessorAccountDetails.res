@react.component
let make = (~setCurrentStep, ~setInitialValues, ~initialValues, ~isUpdateFlow) => {
  open ConnectorUtils
  open LogicUtils
  open ConnectorAccountDetailsHelper
  let showToast = ToastAdapter.useShowToast()
  let mixpanelEvent = MixpanelHook.useSendEvent()
  let connector = UrlUtils.useGetFilterDictFromUrl("")->getString("name", "")
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let featureFlagDetails = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  let connectorTypeFromName =
    connector->getConnectorNameTypeFromString(~connectorType=PayoutProcessor)
  let {profileId} = React.useContext(UserInfoProvider.defaultContext).getCommonSessionDetails()

  let businessProfileRecoilVal =
    HyperswitchAtom.businessProfileFromIdAtomInterface->Recoil.useRecoilValueFromAtom

  let connectorDetails = React.useMemo(() => {
    try {
      if connector->isNonEmptyString {
        let dict = Window.getPayoutConnectorConfig(connector)
        setScreenState(_ => Success)
        dict
      } else {
        Dict.make()->JSON.Encode.object
      }
    } catch {
    | Exn.Error(e) => {
        Js.log2("FAILED TO LOAD CONNECTOR CONFIG", e)
        let err = Exn.message(e)->Option.getOr("Something went wrong")
        setScreenState(_ => PageLoaderWrapper.Error(err))
        Dict.make()->JSON.Encode.object
      }
    }
  }, [connector])

  let {
    bodyType,
    connectorAccountFields,
    connectorMetaDataFields,
    connectorWebHookDetails,
    connectorLabelDetailField,
    connectorAdditionalMerchantData,
  } = getConnectorFields(connectorDetails)

  let (showModal, setShowModal) = React.useState(_ => false)

  let profileName = businessProfileRecoilVal.profile_name
  let isDummyConnector =
    connectorTypeFromName->checkIsDummyConnector(featureFlagDetails.testProcessors)
  let updatedInitialVal = React.useMemo(() => {
    getConnectorFormInitialValues(
      ~initialValues,
      ~connector,
      ~profileId,
      ~profileName,
      ~isUpdateFlow,
      ~isDummyConnector,
    )
  }, (initialValues, connector, profileId, profileName, isUpdateFlow, isDummyConnector))

  let onSubmit = async (values, _) => {
    open ConnectorTypes
    let eventName = isUpdateFlow ? "processor_step1_onUpdate" : "processor_step1"
    mixpanelEvent(~eventName)
    try {
      let body = generateInitialValuesDict(
        ~values,
        ~connector,
        ~bodyType,
        ~isLiveMode={featureFlagDetails.isLiveMode},
        ~connectorType=ConnectorTypes.PayoutProcessor,
      )
      setInitialValues(_ => body)
      setCurrentStep(_ => PaymentMethods)
    } catch {
    | Exn.Error(e) =>
      switch Exn.message(e) {
      | Some(message) => {
          let errMsg = message->parseIntoMyData
          if errMsg.code->Option.getOr("")->String.includes("HE_01") {
            showToast(
              ~message="This configuration already exists for the connector. Please try with a different country or label under advanced settings.",
              ~toastType=ToastState.ToastError,
            )
            setCurrentStep(_ => IntegFields)
            setScreenState(_ => Success)
          } else {
            showToast(
              ~message="Failed to Save the Configuration!",
              ~toastType=ToastState.ToastError,
            )
            setScreenState(_ => Error(message))
          }
        }

      | None => setScreenState(_ => Error("Failed to Fetch!"))
      }
    }
    Nullable.null
  }

  let validateMandatoryField = values => {
    let errors = Dict.make()
    let valuesFlattenJson = values->JsonFlattenUtils.flattenObject(true)
    let profileId = valuesFlattenJson->getString("profile_id", "")
    if profileId->String.length === 0 {
      Dict.set(errors, "Profile Id", `Please select your business profile`->JSON.Encode.string)
    }

    validateConnectorRequiredFields(
      connectorTypeFromName,
      valuesFlattenJson,
      connectorAccountFields,
      connectorMetaDataFields,
      connectorWebHookDetails,
      connectorLabelDetailField,
      errors->JSON.Encode.object,
    )
  }

  let buttonText = isUpdateFlow ? "Proceed" : "Connect and Proceed"
  let handleShowModal = () => {
    setShowModal(_ => true)
  }

  <PageLoaderWrapper screenState>
    <Form
      initialValues={updatedInitialVal}
      onSubmit
      validate={validateMandatoryField}
      formClass="flex flex-col ">
      <ConnectorHeaderWrapper
        connector
        connectorType={PayoutProcessor}
        headerButton={<AddDataAttributes attributes=[("data-testid", "connector-submit-button")]>
          <FormRenderer.SubmitButton loadingText="Processing..." text=buttonText />
        </AddDataAttributes>}
        handleShowModal>
        <div className="flex flex-col gap-2 p-2 md:px-10">
          <ConnectorAccountDetailsHelper.BusinessProfileRender
            isUpdateFlow selectedConnector={connector}
          />
        </div>
        <div className={`flex flex-col gap-2 p-2 md:px-10`}>
          <div className="grid grid-cols-2 flex-1">
            <ConnectorAccountDetailsHelper.ConnectorConfigurationFields
              connector={connector->getConnectorNameTypeFromString(~connectorType=PayoutProcessor)}
              connectorAccountFields
              selectedConnector={connector
              ->getConnectorNameTypeFromString(~connectorType=PayoutProcessor)
              ->getConnectorInfo}
              connectorMetaDataFields
              connectorWebHookDetails
              connectorLabelDetailField
              connectorAdditionalMerchantData
            />
          </div>
          <IntegrationHelp.Render connector setShowModal showModal />
        </div>
      </ConnectorHeaderWrapper>
    </Form>
  </PageLoaderWrapper>
}
