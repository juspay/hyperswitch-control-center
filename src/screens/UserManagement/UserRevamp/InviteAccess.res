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
