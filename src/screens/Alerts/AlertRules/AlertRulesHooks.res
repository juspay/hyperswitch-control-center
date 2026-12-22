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
