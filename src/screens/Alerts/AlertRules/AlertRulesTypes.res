type ruleStatus =
  | @as("active") Active
  | @as("inactive") Inactive
  | @as("unknown") UnknownRuleStatus

type datasource =
  | @as("grafana_cloudwatch") GrafanaCloudwatch
  | @as("grafana_loki") GrafanaLoki
  | @as("unknown") UnknownDatasource

type alertRule = {
  id: string,
  name: string,
  status: ruleStatus,
  datasource: datasource,
  region: string,
  intervalSeconds: int,
  nextRunAt: string,
  lastModifiedAt: string,
}

type colType =
  | RuleId
  | RuleName
  | RuleStatus
  | Datasource
  | Region
  | Interval
  | NextRunAt
  | LastModifiedAt
