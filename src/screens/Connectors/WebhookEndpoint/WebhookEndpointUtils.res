open WebhookEndpointTypes

let maskedTokenMarker = "****"

let isMaskedUrl = url => url->String.includes(maskedTokenMarker)

let shouldShowSecureWebhookUrlPopup = (connectorName, ~connectorType=ConnectorTypes.Processor) => {
  let connectorNameType =
    connectorName->ConnectorUtils.getConnectorNameTypeFromString(~connectorType)
  connectorNameType != Processors(SANTANDER)
}

let getEndpointState = (connectorInfo: ConnectorTypes.connectorPayload) =>
  switch connectorInfo.secure_webhook_url {
  | Some(url) if !(url->isMaskedUrl) => AwaitingMaskedUrl
  | Some(current) => Secure({current, previous: connectorInfo.retiring_webhook_url})
  | None => NoSecureUrl
  }

let getPopupDescription = source => {
  let copyNow = "Copy or download this URL now, as you won't be able to view it in full later. Add it in your processor's webhook settings."
  switch source {
  | Created | Generated => copyNow
  | Rotated => `${copyNow} Your current URL keeps working until you revoke it.`
  | Cloned =>
    `${copyNow} If you've already added the original connector's webhook URL there, you can skip this step.`
  }
}

let getPreconditionErrorMessage = (webhookTokenType: APIUtilsTypes.webhookTokenType) =>
  switch webhookTokenType {
  | #GENERATE => "This connector already has a secure URL. Use Rotate URL to create a new one."
  | #ROTATE | #REVOKE | #NONE => "This connector doesn't have a secure URL yet."
  }
