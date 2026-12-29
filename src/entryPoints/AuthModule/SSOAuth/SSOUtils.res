open SSOTypes
open LogicUtils

let authMethodsNameToVariantMapper = value => {
  switch value->String.toLowerCase {
  | "password" => #Password
  | "magic_link" => #Magic_Link
  | "okta" => #Okta
  | "google" => #Google
  | "github" => #Github
  | "microsoft_entra_id" => #Microsoft_Entra_Id
  | _ => #Password
  }
}
let authMethodsTypeToVariantMapper = value => {
  switch value->String.toLowerCase {
  | "password" => PASSWORD
  | "magic_link" => MAGIC_LINK
  | "open_id_connect" => OPEN_ID_CONNECT
  | _ => PASSWORD
  }
}

let getTypedValueFromResponse: Dict.t<JSON.t> => SSOTypes.authMethodResponseType = dict => {
  let authMethodsDict = dict->getDictfromDict("auth_method")
  {
    id: dict->getOptionString("id"),
    auth_id: dict->getString("auth_id", ""),
    auth_method: {
      \"type": authMethodsDict->getString("type", "")->authMethodsTypeToVariantMapper,
      name: {
        let name = authMethodsDict->getOptionString("name")
        switch name {
        | Some(value) => value->authMethodsNameToVariantMapper
        | None => authMethodsDict->getString("type", "")->authMethodsNameToVariantMapper
        }
      },
    },
    allow_signup: dict->getBool("allow_signup", false),
  }
}

let getAuthVariants = auth_methods => {
  auth_methods->Array.map(item => {
    let dictFromJson = item->getDictFromJsonObject
    dictFromJson->getTypedValueFromResponse
  })
}

let authConfigTypeMapper = (value): option<authConfigTypes> => {
  switch value {
  | "sso" => Some(#sso)
  | "magic_link" => Some(#magic_link)
  | _ => None
  }
}

let getTypedValueFromAuthConfig = (dict, ~ownerName): option<authMethodResponseType> => {
  let methodDetails = switch dict->getString("type", "")->authConfigTypeMapper {
  | Some(#sso) =>
    dict
    ->getOptionString("value")
    ->Option.map(ssoType => (
      Some(ssoType),
      {\"type": OPEN_ID_CONNECT, name: ssoType->authMethodsNameToVariantMapper},
    ))
  | Some(#magic_link) => Some((None, {\"type": MAGIC_LINK, name: #Magic_Link}))
  | None => None
  }
  methodDetails->Option.map(((id, auth_method)) => {
    id,
    auth_id: ownerName,
    auth_method,
    allow_signup: false,
  })
}

let isSsoRedirectProvider = provider =>
  switch provider->authMethodsNameToVariantMapper {
  | #Okta | #Google | #Microsoft_Entra_Id => true
  | _ => false
  }

let getAuthNameDisplayText = (name: authNameTypes) =>
  switch name {
  | #Microsoft_Entra_Id => "Microsoft Entra ID"
  | _ => (name :> string)
  }

let getSsoButtonIcon = (name: authNameTypes): Button.iconType =>
  switch name {
  | #Google | #Okta | #Microsoft_Entra_Id =>
    CustomIcon(
      <img
        alt={name->getAuthNameDisplayText}
        src={`/assets/sso/${(name :> string)}.svg`}
        className="w-4 h-4"
      />,
    )
  | _ => NoIcon
  }

let getAuthSelectV2Body = (method: authMethodResponseType, ~authId) => {
  let authType = switch (method.auth_method.\"type", method.id) {
  | (OPEN_ID_CONNECT, Some(ssoType)) => [
      ("type", (#sso: authConfigTypes :> string)->JSON.Encode.string),
      ("value", ssoType->JSON.Encode.string),
    ]
  | _ => [("type", (#magic_link: authConfigTypes :> string)->JSON.Encode.string)]
  }
  let body = [("auth_type", authType->getJsonFromArrayOfJson)]->Dict.fromArray
  body->setOptionString("auth_owner_name", authId->getNonEmptyString)
  body->JSON.Encode.object
}

let isValidWorkspaceName = name => %re("/^[a-z0-9._-]{1,64}$/")->RegExp.test(name)

let getWorkspaceNameFromValues = values => {
  values
  ->getDictFromJsonObject
  ->getString(CommonInputFields.workspaceFieldName, "")
  ->String.trim
  ->String.toLowerCase
}

let validateWorkspaceForm = values => {
  let errors = Dict.make()
  let name = values->getWorkspaceNameFromValues
  if name->isEmptyString {
    errors->Dict.set(
      CommonInputFields.workspaceFieldName,
      "Please enter your Workspace"->JSON.Encode.string,
    )
  } else if !(name->isValidWorkspaceName) {
    errors->Dict.set(
      CommonInputFields.workspaceFieldName,
      "Please enter valid Workspace"->JSON.Encode.string,
    )
  }
  errors->JSON.Encode.object
}

let removePasswordMethods = (methods: array<authMethodResponseType>, ~passwordDisabled) =>
  passwordDisabled
    ? methods->Array.filter(method => method.auth_method.\"type" != PASSWORD)
    : methods

let ssoDefaultValue = (values: AuthProviderTypes.preLoginType): AuthProviderTypes.preLoginType => {
  {
    token: values.token,
    token_type: "sso",
    email_token: values.email_token,
  }
}

/*
 Note: This is to show "OR" between the buttons in AuthSelect page 
 Theres a special case where we are not rendering component in case of magic link as login with password handles both 
*/

/* Determines whether a specific auth method should be rendered in the UI. */
let shouldRenderMethod = (
  currentValue: authMethodResponseType,
  authMethods: array<authMethodResponseType>,
  emailFeatureFlagEnabled: bool,
) => {
  switch currentValue.auth_method.\"type" {
  | MAGIC_LINK =>
    emailFeatureFlagEnabled &&
    !(authMethods->Array.some(value => value.auth_method.\"type" == PASSWORD))
  | _ => true
  }
}

/* This check ensures OR is rendered only when there is another visible auth option ahead. */
let checkToRenderOr = (
  authMethods: array<authMethodResponseType>,
  index: int,
  emailFeatureFlagEnabled: bool,
) => {
  authMethods[index]->Option.mapOr(false, currentValue => {
    if !shouldRenderMethod(currentValue, authMethods, emailFeatureFlagEnabled) {
      false
    } else {
      authMethods
      ->Array.sliceToEnd(~start=index + 1)
      ->Array.some(value => shouldRenderMethod(value, authMethods, emailFeatureFlagEnabled))
    }
  })
}
