@react.component
let make = (~connector, ~closeAccordionFn, ~update, ~onCloseClickCustomFun) => {
  open GPayFlowTypes
  open ConnectorUtils
  open LogicUtils
  open GPayFlowHelper
  open GPayFlowUtils

  let (googlePayIntegrationType, setGooglePayIntegrationType) = React.useState(_ =>
    #payment_gateway
  )
  let (googlePayIntegrationStep, setGooglePayIntegrationStep) = React.useState(_ => Landing)
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Success)
  let formState: ReactFinalForm.formState = ReactFinalForm.useFormState(
    ReactFinalForm.useFormSubscription(["values"])->Nullable.make,
  )
  let integrationType = React.useMemo(() => {
    let connectorWalletDict =
      formState.values
      ->getDictFromJsonObject
      ->getDictfromDict("connector_wallets_details")
    let googlePayDict = connectorWalletDict->getDictfromDict("google_pay")
    if (
      (connector->getConnectorNameTypeFromString == Processors(TESOURO) ||
      connector->getConnectorNameTypeFromString == Processors(FISERVCOMMERCEHUB) ||
      connector->getConnectorNameTypeFromString == Processors(MONERIS) ||
      connector->getConnectorNameTypeFromString == Processors(WORLDPAYRAFT)) &&
        googlePayDict->Dict.keysToArray->Array.length <= 0
    ) {
      "DIRECT"
    } else {
      connectorWalletDict->getIntegrationTypeFromConnectorWalletDetailsGooglePay
    }
  }, [])

  let googlePayFields = React.useMemo(() => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      if connector->isNonEmptyString {
        let dict =
          Window.getConnectorConfig(connector)
          ->getDictFromJsonObject
          ->getDictfromDict("connector_wallets_details")
          ->getArrayFromDict("google_pay", [])
        setScreenState(_ => PageLoaderWrapper.Success)

        dict
      } else {
        setScreenState(_ => PageLoaderWrapper.Success)
        []
      }
    } catch {
    | Exn.Error(e) => {
        setScreenState(_ => PageLoaderWrapper.Error("Failed to load connector configuration"))
        Js.log2("FAILED TO LOAD CONNECTOR CONFIG", e)
        []
      }
    }
  }, [connector])

  let isPayViaSingleUseTokenSupported = React.useMemo(() => {
    connector->isNonEmptyString &&
      Window.getConnectorConfig(connector)
      ->getDictFromJsonObject
      ->isPayViaSingleUseTokenInDecryptFlow(~paymentMethodType=#google_pay)
  }, [connector])

  let setIntegrationType = () => {
    if connector->isNonEmptyString {
      setGooglePayIntegrationType(_ => integrationType->getGooglePayIntegrationTypeFromName)
    }
  }

  React.useEffect(() => {
    setIntegrationType()
    None
  }, [connector])

  let closeModal = () => {
    onCloseClickCustomFun()
    closeAccordionFn()
  }

  <PageLoaderWrapper
    screenState={screenState}
    customLoader={<div className="mt-60 flex flex-col justify-center items-center">
      <div className="animate-spin mb-1">
        <Icon name="spinner" size=20 />
      </div>
    </div>}
    sectionHeight="!h-screen">
    {switch googlePayIntegrationStep {
    | Landing =>
      <Landing
        googlePayIntegrationType
        closeModal
        setGooglePayIntegrationStep
        setGooglePayIntegrationType
        connector
        update
        closeAccordionFn
        isPayViaSingleUseTokenSupported
      />
    | Configure =>
      switch googlePayIntegrationType {
      | #payment_gateway =>
        <GPayPaymentGatewayFlow
          googlePayFields googlePayIntegrationType closeModal connector closeAccordionFn update
        />
      | #direct
      | #internal_gateway =>
        <GPayDirectFlow
          googlePayFields
          googlePayIntegrationType
          setGooglePayIntegrationType
          closeModal
          connector
          closeAccordionFn
          update
        />
      | #predecrypt =>
        <CommonConnectorHelper.PreDecryptedTokenConfirm
          description="Enable Google Pay by securely decrypting the Google Pay payment token on your end."
          onCancel=closeModal
          onProceed={() => {
            let _ = update(predecryptMetadata)
            closeAccordionFn()
          }}>
          <PayViaSingleUseTokenField connector fieldWrapperClass="flex flex-col" />
        </CommonConnectorHelper.PreDecryptedTokenConfirm>
      }
    }}
  </PageLoaderWrapper>
}
