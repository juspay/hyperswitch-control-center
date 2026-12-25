open APIUtils
open AlertRulesUtils

let useAlertRulesList = () => {
  let getURL = useGetURL()
  let fetchDetails = useGetMethod(~showErrorToast=false)

  async () => {
    try {
      let url = getURL(~entityName=V1(ALERTS), ~methodType=Get, ~alertsType=#ALERT_RULES_LIST)
      let response = await fetchDetails(url)
      response->alertRulesResponseMapper
    } catch {
    | Exn.Error(e) => Exn.raiseError(Exn.message(e)->Option.getOr("Failed to fetch alert rules"))
    }
  }
}

let useAlertRuleDetails = () => {
  let getURL = useGetURL()
  let fetchDetails = useGetMethod(~showErrorToast=false)

  async (~id) => {
    try {
      let url = getURL(
        ~entityName=V1(ALERTS),
        ~methodType=Get,
        ~alertsType=#ALERT_RULE_DETAILS,
        ~id=Some(id),
      )
      let response = await fetchDetails(url)
      response->responseToAlertRuleDetail
    } catch {
    | Exn.Error(e) => Exn.raiseError(Exn.message(e)->Option.getOr("Failed to fetch alert rule"))
    }
  }
}

let useCreateAlertRule = () => {
  let getURL = useGetURL()
  let updateDetails = useUpdateMethod(~showErrorToast=false)

  async (~body) => {
    try {
      let url = getURL(~entityName=V1(ALERTS), ~methodType=Post, ~alertsType=#ALERT_RULE_CREATE)
      let _ = await updateDetails(url, body, Post)
    } catch {
    | Exn.Error(e) =>
      Exn.raiseError(Exn.message(e)->Option.getOr("Failed to create the alert rule"))
    }
  }
}
