let getMerchantSelectBoxOption = (dropdownList: array<OMPSwitchTypes.ompListTypes>) =>
  dropdownList->Array.map((item): SelectBox.dropdownOption => {label: item.name, value: item.id})

let validateEmptyValue = (key, errors) => {
  switch key {
  | "emailList" => Dict.set(errors, "email", "Please enter Invite mails"->JSON.Encode.string)
  | "roleType" => Dict.set(errors, "roleType", "Please enter a role"->JSON.Encode.string)
  | _ => Dict.set(errors, key, `Please enter a ${key->LogicUtils.snakeToTitle}`->JSON.Encode.string)
  }
}

let validateForm = (values, ~fieldsToValidate: array<string>) => {
  let errors = Dict.make()
  open LogicUtils
  let valuesDict = values->getDictFromJsonObject

  fieldsToValidate->Array.forEach(key => {
    let value = valuesDict->getJsonObjectFromDict(key)

    switch value {
    | Array(listOfEmails) =>
      if listOfEmails->Array.length === 0 {
        key->validateEmptyValue(errors)
      } else {
        listOfEmails->Array.forEach(ele => {
          if ele->JSON.Decode.string->Option.getOr("")->HSwitchUtils.isValidEmail {
            errors->Dict.set("email", "Please enter a valid email"->JSON.Encode.string)
          }
        })
        if listOfEmails->Array.length > 10 {
          errors->Dict.set("Invite limit exceeded", "Max 10 at a time."->JSON.Encode.string)
        }
        ()
      }
    | String(roleType) =>
      if roleType->LogicUtils.isEmptyString {
        key->validateEmptyValue(errors)
      }
    | _ => key->validateEmptyValue(errors)
    }
  })

  errors->JSON.Encode.object
}

let itemToObjMapperForDetailedRoleInfo: Dict.t<
  JSON.t,
> => UserManagementTypes.detailedUserModuleType = dict => {
  open LogicUtils
  let sortedScopes = getStrArrayFromDict(dict, "scopes", [])->Array.toSorted((item, _) =>
    switch item {
    | "read" => -1.
    | "write" => 1.
    | _ => 0.
    }
  )
  {
    parentGroup: getString(dict, "name", ""),
    description: getString(dict, "description", ""),
    scopes: sortedScopes,
  }
}

let getNameAndIdFromDict: (Dict.t<JSON.t>, string) => UserManagementTypes.orgObjectType = (
  dict,
  default,
) => {
  open LogicUtils
  dict->isEmptyDict
    ? {
        name: default,
        value: default,
        id: None,
      }
    : {
        name: dict->getString("name", ""),
        value: dict->getString("id", ""),
        id: dict->getOptionString("id"),
      }
}

let itemToObjMapper: Dict.t<JSON.t> => UserManagementTypes.userDetailstype = dict => {
  open LogicUtils
  {
    roleId: dict->getString("role_id", ""),
    roleName: dict->getString("role_name", ""),
    org: dict->getDictfromDict("org")->getNameAndIdFromDict("all_orgs"),
    merchant: dict->getDictfromDict("merchant")->getNameAndIdFromDict("all_merchants"),
    profile: dict->getDictfromDict("profile")->getNameAndIdFromDict("all_profiles"),
    status: dict->getString("status", ""),
    entityType: dict->getString("entity_type", ""),
  }
}

let valueToType = json => json->LogicUtils.getArrayDataFromJson(itemToObjMapper)

let groupByMerchants: array<UserManagementTypes.userDetailstype> => Dict.t<
  array<UserManagementTypes.userDetailstype>,
> = typedValue => {
  let dict = Dict.make()

  typedValue->Array.forEach(item => {
    switch dict->Dict.get(item.merchant.value) {
    | Some(value) => dict->Dict.set(item.merchant.value, [item, ...value])
    | None => dict->Dict.set(item.merchant.value, [item])
    }
  })

  dict
}

let getLabelForStatus = value => {
  switch value {
  | "InvitationSent" => (
      UserManagementTypes.InviteSent,
      "text-orange-950 bg-orange-950 bg-opacity-20",
    )
  | "Active" => (UserManagementTypes.Active, "text-green-700 bg-green-700 bg-opacity-20")
  | _ => (UserManagementTypes.None, "text-grey-700 opacity-50")
  }
}

let makeSelectBoxOptions = result => {
  open LogicUtils

  result
  ->getObjectArrayFromJson
  ->Array.map(objectvalue => {
    let value: SelectBox.dropdownOption = {
      label: objectvalue->getString("role_name", ""),
      value: objectvalue->getString("role_id", ""),
    }
    value
  })
}

let getVersion = (product: ProductTypes.productTypes) => {
  switch product {
  | Orchestration(V1)
  | DynamicRouting
  | CostObservability
  | Recon(V1) =>
    UserInfoTypes.V1
  | _ => UserInfoTypes.V2
  }
}
