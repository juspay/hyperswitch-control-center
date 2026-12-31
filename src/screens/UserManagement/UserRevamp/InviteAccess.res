let levels = entity =>
  switch entity {
  | #Tenant | #Organization => ["Organization", "Merchant", "Profile"]
  | #Merchant => ["Merchant", "Profile"]
  | #Profile => ["Profile"]
  }

let ready = (level, merchant, profile) =>
  switch level {
  | "Organization" => true
  | "Merchant" => merchant != ""
  | "Profile" => merchant != "" && profile != ""
  | _ => false
  }

// Switching merchant or profile remounts the dashboard, so the invite form is kept until it mounts again
let getDraft = (values: JSON.t, ~field, ~value) => {
  let entries = values->LogicUtils.getDictFromJsonObject->Dict.toArray->Dict.fromArray
  entries->Dict.set(field, value->JSON.Encode.string)
  entries->Dict.delete("role_id")
  if field == "merchant_value" {
    entries->Dict.delete("profile_value")
  }
  entries
}
