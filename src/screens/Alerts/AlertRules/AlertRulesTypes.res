type ruleStatus =
  | @as("active") Active
  | @as("inactive") Inactive
  | @as("unknown") UnknownRuleStatus

type datasource =
  | @as("grafana_cloudwatch") GrafanaCloudwatch
  | @as("grafana_loki") GrafanaLoki
  | @as("unknown") UnknownDatasource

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

type alertRule = {
  id: string,
  name: string,
  status: ruleStatus,
  datasource: datasource,
  region: string,
  intervalSeconds: int,
  nextRunAt: string,
  lastModifiedAt: string,
  severities: array<(severity, severityThreshold)>,
  namespace: string,
  metricName: string,
  statistic: statistic,
  dimensions: array<dimension>,
  expr: string,
  context: array<dimension>,
  periodSeconds: int,
  endOffsetSeconds: int,
  noDataState: noDataState,
  noDataSeverity: severity,
}

type metricPoint = {
  timestamp: string,
  value: float,
}

type metricSeries = {
  labels: array<dimension>,
  points: array<metricPoint>,
}

type ruleDatapoints = {
  periodSeconds: int,
  series: array<metricSeries>,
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
  context: array<dimension>,
  period: option<int>,
  endOffsetSeconds: option<int>,
  severities: array<(severity, severityThreshold)>,
  noDataState: noDataState,
  noDataSeverity: severity,
}

type metricTimePresetId = [
  | #last_1_minute
  | #last_5_minutes
  | #last_30_minutes
  | #last_1_hour
  | #last_3_hours
  | #last_12_hours
  | #last_24_hours
  | #last_3_days
  | #last_7_days
]

type metricTimePreset = {
  id: metricTimePresetId,
  label: string,
  minutes: float,
}

type metricGranularity = [#one_minute | #five_minutes | #one_hour]

type metricChartData = {
  startTime: float,
  endTime: float,
  datapoints: ruleDatapoints,
}
