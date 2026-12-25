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

type severity =
  | @as("sev1") Sev1
  | @as("sev2") Sev2
  | @as("sev3") Sev3

type noDataState =
  | @as("no_data") NoData
  | @as("alerting") Alerting
  | @as("ok") Healthy
  | @as("keep_last") KeepLast

type comparisonOperator =
  | GreaterThanThreshold
  | GreaterThanOrEqualToThreshold
  | LessThanThreshold
  | LessThanOrEqualToThreshold

type statistic = Average | Maximum | Minimum | Sum

type dimension = {
  key: string,
  value: string,
}

type severityThreshold = {
  enabled: bool,
  comparisonOperator: comparisonOperator,
  threshold: option<float>,
  description: string,
}

type alertRuleFormValues = {
  id: string,
  name: string,
  status: ruleStatus,
  intervalSeconds: option<int>,
  datasource: datasource,
  region: string,
  namespace: string,
  metricName: string,
  dimensions: array<dimension>,
  statistic: statistic,
  expr: string,
  period: option<int>,
  endOffsetSeconds: option<int>,
  severities: array<(severity, severityThreshold)>,
  noDataState: noDataState,
  noDataSeverity: severity,
}
