open PaymentSettingsTypes
open LogicUtils

let paymentResponseHashKeyName = "payment_response_hash_key"
let minPaymentResponseHashKeyLength = 32
let maxPaymentResponseHashKeyLength = 255
let generatedPaymentResponseHashKeyLength = 64
let paymentResponseHashKeyPrefixLength = 4

let isValidPaymentResponseHashKey = key => {
  let keyLength = key->String.length
  keyLength >= minPaymentResponseHashKeyLength && keyLength <= maxPaymentResponseHashKeyLength
}

let maskPaymentResponseHashKey = key =>
  key->isNonEmptyString
    ? `${key->String.slice(
          ~start=0,
          ~end=paymentResponseHashKeyPrefixLength,
        )}••••••••`
    : "Not set"

let vaultStatusFromString = str =>
  switch str {
  | "enable" => Some(Enable)
  | "skip" => Some(Skip)
  | _ => None
  }

let isVaultEnabled = status =>
  switch status {
  | Enable => true
  | Skip => false
  }

let vaultStatusStringFromBool = str => {
  let variant = str ? Enable : Skip
  switch variant {
  | Enable => "enable"
  | Skip => "skip"
  }
}

let parseBusinessProfileForPaymentBehaviour = (
  profileRecord: BusinessProfileInterfaceTypes.commonProfileEntity,
) => {
  let {
    profile_name,
    webhook_details,
    return_url,
    collect_shipping_details_from_wallet_connector,
    collect_billing_details_from_wallet_connector,
    always_collect_billing_details_from_wallet_connector,
    always_collect_shipping_details_from_wallet_connector,
    is_auto_retries_enabled,
    max_auto_retries_enabled,
    is_connector_agnostic_mit_enabled,
    is_click_to_pay_enabled,
    authentication_product_ids,
    always_request_extended_authorization,
    is_network_tokenization_enabled,
    is_manual_retry_enabled,
    always_enable_overcapture,
  } = profileRecord
  let webhookDict = Dict.make()

  let profileInfo = [("profile_name", profile_name->JSON.Encode.string)]->Dict.fromArray
  profileInfo->setDictNull("return_url", return_url)
  profileInfo->setOptionBool(
    "collect_shipping_details_from_wallet_connector",
    collect_shipping_details_from_wallet_connector,
  )
  webhookDict->setDictNull("webhook_url", webhook_details.webhook_url)
  profileInfo->setOptionDict("webhook_details", Some(webhookDict))
  profileInfo->setOptionBool(
    "collect_billing_details_from_wallet_connector",
    collect_billing_details_from_wallet_connector,
  )
  profileInfo->setOptionBool(
    "always_collect_billing_details_from_wallet_connector",
    always_collect_billing_details_from_wallet_connector,
  )
  profileInfo->setOptionBool(
    "always_collect_shipping_details_from_wallet_connector",
    always_collect_shipping_details_from_wallet_connector,
  )

  profileInfo->setOptionBool("is_auto_retries_enabled", is_auto_retries_enabled)
  profileInfo->setOptionInt("max_auto_retries_enabled", max_auto_retries_enabled)

  profileInfo->setOptionBool("is_connector_agnostic_mit_enabled", is_connector_agnostic_mit_enabled)
  profileInfo->setOptionBool("is_click_to_pay_enabled", is_click_to_pay_enabled)
  profileInfo->setOptionJson("authentication_product_ids", authentication_product_ids)
  profileInfo->setOptionBool(
    "always_request_extended_authorization",
    always_request_extended_authorization,
  )
  profileInfo->setOptionBool("is_network_tokenization_enabled", is_network_tokenization_enabled)
  profileInfo->setOptionBool("is_manual_retry_enabled", is_manual_retry_enabled)
  profileInfo->setOptionBool("always_enable_overcapture", always_enable_overcapture)

  profileInfo
}

let validateEmptyArray = (key, errors, arrayValue) => {
  switch (key: validationFieldsV2) {
  | AuthenticationConnectors(_) =>
    let authConnectorErrorDict = errors->getDictfromDict("authentication_connector_details")

    if arrayValue->Array.length === 0 {
      Dict.set(
        authConnectorErrorDict,
        "authentication_connectors",
        "Please select authentication connector"->JSON.Encode.string,
      )
      Dict.set(
        errors,
        "authentication_connector_details",
        authConnectorErrorDict->JSON.Encode.object,
      )
    }
  | _ => ()
  }
}
let validateCustom = (key, errors, value, isLiveMode) => {
  switch key {
  | WebhookDetails =>
    let regexUrl = isLiveMode
      ? RegExp.test(%re("/^https:\/\//i"), value) || value->String.includes("localhost")
      : RegExp.test(%re("/^(http|https):\/\//i"), value)

    let webhookErrorDict = errors->getDictfromDict("webhook_details")
    if !regexUrl {
      errors->Dict.set("webhook_details", JSON.Encode.null)
      Dict.set(
        webhookErrorDict,
        "webhook_url",
        "Please Enter Valid Webhook URL"->JSON.Encode.string,
      )
      Dict.set(errors, "webhook_details", webhookErrorDict->JSON.Encode.object)
    }

  | ReturnUrl => {
      let regexUrl = isLiveMode
        ? RegExp.test(%re("/^https:\/\//i"), value) || value->String.includes("localhost")
        : RegExp.test(%re("/^(http|https):\/\//i"), value)
      if !regexUrl {
        Dict.set(errors, "return_url", "Please Enter Valid Return URL"->JSON.Encode.string)
      }
    }

  | ThreeDsRequestorUrl => {
      let regexUrl = isLiveMode
        ? RegExp.test(%re("/^https:\/\//i"), value) || value->String.includes("localhost")
        : RegExp.test(%re("/^(http|https):\/\//i"), value)
      let authConnectorDetailsErrorDict =
        errors->getDictfromDict("authentication_connector_details")
      if !regexUrl {
        errors->Dict.set("authentication_connector_details", JSON.Encode.null)
        Dict.set(
          authConnectorDetailsErrorDict,
          "three_ds_requestor_url",
          "Please Enter Valid Threeds URL"->JSON.Encode.string,
        )
        Dict.set(
          errors,
          "authentication_connector_details",
          authConnectorDetailsErrorDict->JSON.Encode.object,
        )
      }
    }
  | ThreeDsRequestorAppUrl =>
    let httpUrlValid = isLiveMode
      ? RegExp.test(%re("/^https:\/\//i"), value) || value->String.includes("localhost")
      : RegExp.test(%re("/^(http|https):\/\//i"), value)

    let deepLinkValid = RegExp.test(%re("/^[a-zA-Z][a-zA-Z0-9]*:\/\//i"), value)
    if !(httpUrlValid || deepLinkValid) {
      let authConnectorDetailsErrorDict =
        errors->getDictfromDict("authentication_connector_details")
      errors->Dict.set("authentication_connector_details", JSON.Encode.null)
      Dict.set(
        authConnectorDetailsErrorDict,
        "three_ds_requestor_app_url",
        "Please enter a valid URL or Mobile Deeplink"->JSON.Encode.string,
      )
      Dict.set(
        errors,
        "authentication_connector_details",
        authConnectorDetailsErrorDict->JSON.Encode.object,
      )
    }

  | _ => ()
  }
}

let validationFieldsReverseMapperV2 = value => {
  switch value {
  | "webhook_details" => WebhookDetails
  | "return_url" => ReturnUrl
  | "is_auto_retries_enabled" => AutoRetry
  | "authentication_connector_details" => AuthenticationConnectorDetails
  | "is_external_vault_enabled" => VaultProcessorDetails
  | "max_auto_retries_enabled" => MaxAutoRetries
  | "payment_response_hash_key" => PaymentResponseHashKey
  | _ => UnknownValidateFields(value)
  }
}

let validateMerchantAccountFormV2 = (
  ~values: JSON.t,
  ~isLiveMode,
  ~businessProfileRecoilVal: BusinessProfileInterfaceTypes.commonProfileEntity,
) => {
  let errors = Dict.make()

  let valuesDict = values->getDictFromJsonObject
  let valuesDictArray = valuesDict->Dict.keysToArray

  valuesDictArray->Array.forEach(key => {
    switch key->validationFieldsReverseMapperV2 {
    | MaxAutoRetries => {
        let isAutoRetryEnabled = getBool(valuesDict, "is_auto_retries_enabled", false)
        let value = getFloat(valuesDict, key, 0.0)
        if isAutoRetryEnabled && !RegExp.test(%re("/^(?:[1-5])$/"), value->Float.toString) {
          Dict.set(errors, key, "Please enter an integer value from 1 to 5"->JSON.Encode.string)
        }
      }
    | WebhookDetails => {
        let value =
          valuesDict
          ->getDictfromDict("webhook_details")
          ->getString("webhook_url", "")
          ->getNonEmptyString
        switch value {
        | Some(str) => key->validationFieldsReverseMapperV2->validateCustom(errors, str, isLiveMode)
        | _ => ()
        }
      }
    | AuthenticationConnectorDetails => {
        let authConnectorDetailsDict = businessProfileRecoilVal.authentication_connector_details
        let initiallyConnectedAuthConnectorsLength =
          authConnectorDetailsDict->Option.mapOr(0, val =>
            val.authentication_connectors->Option.mapOr(0, arr => arr->Array.length)
          )

        let authenticationConnectorDetailsDict =
          valuesDict->getDictfromDict("authentication_connector_details")
        let threedsArray =
          authenticationConnectorDetailsDict
          ->getArrayFromDict("authentication_connectors", [])
          ->getNonEmptyArray
        let threeDsArrayVal = threedsArray->Option.mapOr([], arr => arr)
        let threedsUrl =
          authenticationConnectorDetailsDict
          ->getString("three_ds_requestor_url", "")
          ->getNonEmptyString
        let threedsAppUrl =
          authenticationConnectorDetailsDict
          ->getString("three_ds_requestor_app_url", "")
          ->getNonEmptyString

        if initiallyConnectedAuthConnectorsLength > 0 {
          let url = authenticationConnectorDetailsDict->getString("three_ds_requestor_url", "")
          AuthenticationConnectors(threeDsArrayVal)->validateEmptyArray(errors, threeDsArrayVal)
          ThreeDsRequestorUrl->validateCustom(errors, url, isLiveMode)
        }
        switch threedsArray {
        | Some(valArr) => {
            let url = authenticationConnectorDetailsDict->getString("three_ds_requestor_url", "")
            AuthenticationConnectors(valArr)->validateEmptyArray(errors, valArr)
            ThreeDsRequestorUrl->validateCustom(errors, url, isLiveMode)
          }
        | _ => ()
        }
        switch threedsUrl {
        | Some(str) => {
            let arr =
              authenticationConnectorDetailsDict->getArrayFromDict("authentication_connectors", [])
            AuthenticationConnectors(arr)->validateEmptyArray(errors, arr)
            ThreeDsRequestorUrl->validateCustom(errors, str, isLiveMode)
          }
        | _ => ()
        }
        switch threedsAppUrl {
        | Some(str) => {
            let arr =
              authenticationConnectorDetailsDict->getArrayFromDict("authentication_connectors", [])
            AuthenticationConnectors(arr)->validateEmptyArray(errors, arr)
            ThreeDsRequestorAppUrl->validateCustom(errors, str, isLiveMode)
          }
        | _ => ()
        }
      }
    | VaultProcessorDetails => {
        let isExternalVaultEnabled =
          getString(valuesDict, "is_external_vault_enabled", "")
          ->vaultStatusFromString
          ->Option.map(isVaultEnabled)
          ->Option.getOr(false)
        let vaultProcessorDetailsDict =
          valuesDict->getDictfromDict("external_vault_connector_details")
        let vaultConnectorId =
          vaultProcessorDetailsDict
          ->getString("vault_connector_id", "")
          ->getNonEmptyString
        if isExternalVaultEnabled && vaultConnectorId == None {
          Dict.set(
            errors,
            "vault_connector_id",
            "Please select a vault connector"->JSON.Encode.string,
          )
        }
      }
    | SurchargeConnectorDetails => {
        let surchargeConnectorDetailsDict =
          valuesDict->getDictfromDict("surcharge_connector_details")
        let surchargeConnectorId =
          surchargeConnectorDetailsDict
          ->getString("surcharge_connector_id", "")
          ->getNonEmptyString
        if surchargeConnectorId == None {
          Dict.set(
            errors,
            "surcharge_connector_id",
            "Please select a surcharge connector"->JSON.Encode.string,
          )
        }
      }
    | PaymentResponseHashKey => {
        let hashKey = getString(valuesDict, key, "")
        let savedPrefix = businessProfileRecoilVal.payment_response_hash_key->Option.getOr("")
        if hashKey !== savedPrefix && !isValidPaymentResponseHashKey(hashKey) {
          Dict.set(
            errors,
            key,
            `Must be at least ${minPaymentResponseHashKeyLength->Int.toString} characters`->JSON.Encode.string,
          )
        }
      }
    | _ => {
        let value = getString(valuesDict, key, "")->getNonEmptyString
        switch value {
        | Some(str) => key->validationFieldsReverseMapperV2->validateCustom(errors, str, isLiveMode)
        | _ => ()
        }
      }
    }
  })

  errors->JSON.Encode.object
}

let parseBusinessProfileForThreeDS = (
  profileRecord: BusinessProfileInterfaceTypesV1.profileEntity_v1,
) => {
  let {
    authentication_connector_details,
    force_3ds_challenge,
    is_debit_routing_enabled,
  } = profileRecord

  let threeDsInfo = Dict.make()
  let authConnectorDetails = Dict.make()
  switch authentication_connector_details {
  | Some(val) =>
    authConnectorDetails->setOptionArray("authentication_connectors", val.authentication_connectors)
    authConnectorDetails->setOptionString("three_ds_requestor_url", val.three_ds_requestor_url)
    authConnectorDetails->setOptionString(
      "three_ds_requestor_app_url",
      val.three_ds_requestor_app_url,
    )
  | None => ()
  }

  threeDsInfo->setOptionBool("force_3ds_challenge", force_3ds_challenge)
  threeDsInfo->setOptionBool("is_debit_routing_enabled", is_debit_routing_enabled)

  threeDsInfo->setOptionDict(
    "authentication_connector_details",
    !(authConnectorDetails->isEmptyDict) ? Some(authConnectorDetails) : None,
  )
  threeDsInfo
}

let isAuthConnectorArrayEmpty = values => {
  values
  ->getDictFromJsonObject
  ->getDictfromDict("authentication_connector_details")
  ->getArrayFromDict("authentication_connectors", [])
  ->Array.length === 0
}

let getCustomHeadersPayload = valuesDict => {
  let customHeaderDict = Dict.make()
  let outGoingWebHookCustomHttpHeaders = Dict.make()
  let formValues = valuesDict->getDictfromDict("outgoing_webhook_custom_http_headers")

  let _ =
    valuesDict
    ->getDictfromDict("outgoing_webhook_custom_http_headers")
    ->Dict.keysToArray
    ->Array.forEach(val => {
      outGoingWebHookCustomHttpHeaders->setOptionString(
        val,
        formValues->getString(val, "")->getNonEmptyString,
      )
    })
  customHeaderDict->setOptionDict(
    "outgoing_webhook_custom_http_headers",
    Some(outGoingWebHookCustomHttpHeaders),
  )
  customHeaderDict
}
let removeEmptyValues = (~dict, ~key) => {
  let finalDict = Dict.make()
  let formValues = dict->getDictfromDict(key)
  let _ =
    dict
    ->getDictfromDict(key)
    ->Dict.keysToArray
    ->Array.forEach(val => {
      finalDict->setOptionString(val, formValues->getString(val, "")->getNonEmptyString)
    })
  finalDict
}
let getMetadataKeyValuePayload = valuesDict => {
  let customHeaderDict = Dict.make()
  let customMetadataVal = Dict.make()
  let formValues = valuesDict->getDictfromDict("metadata")

  let _ =
    valuesDict
    ->getDictfromDict("metadata")
    ->Dict.keysToArray
    ->Array.forEach(val => {
      customMetadataVal->setOptionString(val, formValues->getString(val, "")->getNonEmptyString)
    })
  customHeaderDict->setOptionDict("metadata", Some(customMetadataVal))
  customHeaderDict
}
