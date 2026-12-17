open LogicUtils
open AlertRulesTypes

let ruleStatusFromString = status =>
  switch status {
  | "active" => Active
  | "inactive" => Inactive
  | _ => UnknownRuleStatus
  }

let datasourceFromString = datasource =>
  switch datasource {
  | "grafana_cloudwatch" => GrafanaCloudwatch
  | "grafana_loki" => GrafanaLoki
  | _ => UnknownDatasource
  }

let getRuleStatusLabelColor = (status: ruleStatus): TableUtils.labelColor =>
  switch status {
  | Active => LabelGreen
  | Inactive | UnknownRuleStatus => LabelGray
  }

let itemToObjMapper = (dict): alertRule => {
  let alertsConfiguration = dict->getDictfromDict("alerts_configuration")
  let query = alertsConfiguration->getDictfromDict("query")
  {
    id: dict->getString("id", ""),
    name: dict->getString("name", ""),
    status: dict->getString("status", "")->ruleStatusFromString,
    datasource: query->getString("datasource", "")->datasourceFromString,
    region: query->getString("region", ""),
    intervalSeconds: alertsConfiguration->getInt("interval_seconds", 0),
    nextRunAt: dict->getString("next_run_at", ""),
    lastModifiedAt: dict->getString("last_modified_at", ""),
  }
}

let responseToAlertRuleDetail = json => json->getDictFromJsonObject->itemToObjMapper

let alertRulesResponseMapper = json =>
  json->getDictFromJsonObject->getJsonObjectFromDict("rules")->getArrayDataFromJson(itemToObjMapper)
