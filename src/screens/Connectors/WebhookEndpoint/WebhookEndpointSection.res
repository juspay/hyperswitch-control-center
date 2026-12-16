@react.component
let make = (
  ~connectorInfo: ConnectorTypes.connectorPayload,
  ~legacyUrl,
  ~isUpdateFlow,
  ~connectorType=ConnectorTypes.Processor,
  ~getConnectorDetails=None,
) => {
  open APIUtils
  open LogicUtils
  open Typography
  open WebhookEndpointTypes
  open WebhookEndpointUtils
  open WebhookEndpointHelper

  let getURL = useGetURL()
  let updateDetails = useUpdateMethod()
  let fetchDetails = useGetMethod(~showErrorToast=false)
  let showToast = ToastAdapter.useShowToast()
  let showPopUp = PopUpState.useShowPopUp()
  let mixpanelEvent = MixpanelHook.useSendEvent()
  let {userHasAccess} = GroupACLHooks.useUserGroupACLHook()

  let (endpointState, setEndpointState) = React.useState(_ => connectorInfo->getEndpointState)
  let (revealedUrl, setRevealedUrl) = React.useState(_ => None)
  let (isLoading, setIsLoading) = React.useState(_ => false)

  let mcaId = connectorInfo.merchant_connector_id

  let fetchMaskedUrls = async () => {
    try {
      let url = getURL(~entityName=V1(CONNECTOR), ~methodType=Get, ~id=Some(mcaId))
      let response = await fetchDetails(url)
      let latestInfo = ConnectorInterface.mapDictToTypedConnectorPayload(
        ConnectorInterface.connectorInterfaceV1,
        response->getDictFromJsonObject,
      )
      setEndpointState(_ => latestInfo->getEndpointState)
    } catch {
    | _ => ()
    }
  }

  React.useEffect(() => {
    let latestState = connectorInfo->getEndpointState
    setEndpointState(_ => latestState)
    switch (latestState, connectorInfo.secure_webhook_url) {
    | (AwaitingMaskedUrl, Some(url)) =>
      if connectorInfo.connector_name->shouldShowSecureWebhookUrlPopup(~connectorType) {
        setRevealedUrl(_ => Some({url, source: Created}))
      }
      fetchMaskedUrls()->ignore
    | _ => ()
    }
    None
  }, (connectorInfo.secure_webhook_url, connectorInfo.retiring_webhook_url))

  let refetchConnectorDetails = async () => {
    try {
      switch getConnectorDetails {
      | Some(fetchConnector) => await fetchConnector()
      | None => ()
      }
    } catch {
    | _ => ()
    }
  }

  let callWebhookTokenApi = async (
    webhookTokenType: APIUtilsTypes.webhookTokenType,
    ~eventName,
    ~onSuccess,
  ) => {
    mixpanelEvent(~eventName)
    setIsLoading(_ => true)
    try {
      let url = getURL(
        ~entityName=V1(CONNECTOR_WEBHOOK_TOKEN),
        ~methodType=Post,
        ~id=Some(mcaId),
        ~webhookTokenType,
      )
      let response = await updateDetails(url, Dict.make()->JSON.Encode.object, Post)
      onSuccess(response->getDictFromJsonObject)
    } catch {
    | Exn.Error(e) =>
      switch e->getErrorCodeFromExn {
      | "IR_16" =>
        showToast(~message=webhookTokenType->getPreconditionErrorMessage, ~toastType=ToastError)
      | "" =>
        showToast(
          ~message="Could not complete the request. Check your connection and refresh the page before trying again.",
          ~toastType=ToastError,
        )
      | _ => ()
      }
    }
    await refetchConnectorDetails()
    setIsLoading(_ => false)
  }

  let generateUrl = () =>
    callWebhookTokenApi(
      #GENERATE,
      ~eventName=`processor_webhook_url_generate_${connectorInfo.connector_name}`,
      ~onSuccess=dict => {
        setEndpointState(_ => AwaitingMaskedUrl)
        if connectorInfo.connector_name->shouldShowSecureWebhookUrlPopup(~connectorType) {
          setRevealedUrl(_ => Some({url: dict->getString("webhook_url", ""), source: Generated}))
        }
      },
    )->ignore

  let rotateUrl = () =>
    callWebhookTokenApi(
      #ROTATE,
      ~eventName=`processor_webhook_url_rotate_${connectorInfo.connector_name}`,
      ~onSuccess=dict => {
        if connectorInfo.connector_name->shouldShowSecureWebhookUrlPopup(~connectorType) {
          setRevealedUrl(_ => Some({url: dict->getString("webhook_url", ""), source: Rotated}))
        }
      },
    )->ignore

  let revokeUrl = current =>
    callWebhookTokenApi(
      #REVOKE,
      ~eventName=`processor_webhook_url_revoke_${connectorInfo.connector_name}`,
      ~onSuccess=dict => {
        setEndpointState(_ => Secure({current, previous: None}))
        if dict->getBool("revoked", false) {
          showToast(~message="Previous URL revoked.", ~toastType=ToastSuccess)
        } else {
          showToast(~message="There was no previous URL to revoke.", ~toastType=ToastInfo)
        }
      },
    )->ignore

  let closeUrlPopup = source => {
    setRevealedUrl(_ => None)
    if source === Rotated {
      showToast(
        ~message="New URL created. It takes over once your processor starts using it.",
        ~toastType=ToastSuccess,
        ~toastDuration=5000,
      )
    }
  }

  let confirmRotate = (~previous) => {
    let takeoverText = "We'll create a new URL for you to add in your processor's dashboard. It takes over once your processor starts using it."
    let description =
      previous->Option.isSome
        ? `${takeoverText} Your previous URL will then stop working.`
        : takeoverText
    showPopUp({
      popUpType: (Warning, WithIcon),
      heading: "Rotate webhook URL?",
      description: description->React.string,
      handleConfirm: {text: "Rotate URL", onClick: _ => rotateUrl()},
      handleCancel: {text: "Cancel"},
    })
  }

  let confirmRevoke = (~current, ~previous) =>
    showPopUp({
      popUpType: (Warning, WithIcon),
      heading: "Revoke previous URL?",
      description: <div className="flex flex-col gap-2">
        <span className="break-all font-semibold"> {previous->React.string} </span>
        <span>
          {"Are you sure you want to revoke this URL? Webhooks sent to it will be rejected. This can't be undone."->React.string}
        </span>
      </div>,
      handleConfirm: {text: "Revoke URL", onClick: _ => revokeUrl(current)},
      handleCancel: {text: "Cancel"},
    })

  let actionButton = (~text, ~buttonType: Button.buttonType, ~onClick) =>
    <ACLButton
      text
      authorization={userHasAccess(~groupAccess=ConnectorsManage)}
      buttonType
      buttonSize=Small
      buttonState={isLoading ? Disabled : Normal}
      customButtonStyle="!w-fit"
      onClick={_ => onClick()}
    />

  <div className="flex flex-col gap-3">
    {switch endpointState {
    | NoSecureUrl =>
      <>
        <HelperComponents.CopyTextCustomComp
          displayValue={Some(legacyUrl)}
          customTextCss="text-base text-grey-700 opacity-70 break-all font-semibold"
        />
        <RenderIf condition=isUpdateFlow>
          <div
            className="flex flex-col md:flex-row md:items-center justify-between gap-4 rounded-lg border border-nd_primary_blue-450 bg-nd_primary_blue-25 p-4">
            <div className="flex items-start gap-2">
              <Icon name="nd-toast-info" size=20 className="shrink-0 text-nd_primary_blue-450" />
              <div className="flex flex-col gap-1">
                <p className={`${body.md.semibold} text-nd_gray-700`}>
                  {"Create a secure webhook URL for this connector."->React.string}
                </p>
                <p className={`${body.md.regular} text-nd_gray-500`}>
                  {"Your existing URL keeps working."->React.string}
                </p>
              </div>
            </div>
            {actionButton(~text="Generate secure URL", ~buttonType=Primary, ~onClick=generateUrl)}
          </div>
        </RenderIf>
      </>
    | AwaitingMaskedUrl =>
      <p className={`${body.md.regular} text-nd_gray-500`}>
        {"Secure URL created. Reopen this connector to see it."->React.string}
      </p>
    | Secure({current, previous}) =>
      <>
        {switch previous {
        | Some(previous) =>
          <>
            <UrlText label="Current" url=current />
            <UrlText label="Previous" url=previous />
          </>
        | None => <UrlText url=current />
        }}
        <RenderIf condition=isUpdateFlow>
          <div className="flex flex-wrap gap-3">
            {actionButton(~text="Rotate URL", ~buttonType=Primary, ~onClick=() =>
              confirmRotate(~previous)
            )}
            {switch previous {
            | Some(previous) =>
              actionButton(~text="Revoke previous URL", ~buttonType=Secondary, ~onClick=() =>
                confirmRevoke(~current, ~previous)
              )
            | None => React.null
            }}
          </div>
        </RenderIf>
      </>
    }}
    {revealedUrl->mapOptionOrDefault(React.null, ({url, source}) =>
      <WebhookUrlModal
        url source connectorLabel=connectorInfo.connector_label onClose={_ => closeUrlPopup(source)}
      />
    )}
  </div>
}
