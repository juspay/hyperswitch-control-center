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

let allSeverities = [Sev1, Sev2, Sev3]

let severityFromString = severity =>
  switch severity {
  | "sev1" => Sev1
  | "sev2" => Sev2
  | "sev3" => Sev3
  | _ => Sev1
  }

let noDataStateFromString = state =>
  switch state {
  | "alerting" => Alerting
  | "ok" => Healthy
  | "keep_last" => KeepLast
  | _ => NoData
  }

let comparisonOperatorFromString = operator =>
  switch operator {
  | "GreaterThanOrEqualToThreshold" => GreaterThanOrEqualToThreshold
  | "LessThanThreshold" => LessThanThreshold
  | "LessThanOrEqualToThreshold" => LessThanOrEqualToThreshold
  | _ => GreaterThanThreshold
  }

let statisticFromString = statistic =>
  switch statistic {
  | "Maximum" => Maximum
  | "Minimum" => Minimum
  | "Sum" => Sum
  | _ => Average
  }

let severityLabel = (severity: severity) => (severity :> string)->String.toUpperCase

let severityOptions = allSeverities->Array.map((severity): SelectBox.dropdownOption => {
  label: severity->severityLabel,
  value: (severity :> string),
})

let datasourceOptions: array<SelectBox.dropdownOption> = [
  {label: "CloudWatch", value: (GrafanaCloudwatch :> string)},
  {label: "Loki", value: (GrafanaLoki :> string)},
]

let statisticOptions =
  [Average, Maximum, Minimum, Sum]
  ->Array.map((statistic): string => (statistic :> string))
  ->SelectBox.makeOptions

let comparisonOperatorOptions: array<SelectBox.dropdownOption> = [
  {label: ">", value: (GreaterThanThreshold :> string)},
  {label: "≥", value: (GreaterThanOrEqualToThreshold :> string)},
  {label: "<", value: (LessThanThreshold :> string)},
  {label: "≤", value: (LessThanOrEqualToThreshold :> string)},
]

let noDataStateOptions: array<SelectBox.dropdownOption> = [
  {
    label: "Do nothing",
    value: (NoData :> string),
    description: "Log it and raise no alert.",
  },
  {
    label: "Raise an alert",
    value: (Alerting :> string),
    description: "Record an occurrence at a severity you pick.",
  },
  {
    label: "Treat as healthy",
    value: (Healthy :> string),
    description: "For counts, where no data means nothing went wrong.",
  },
  {
    label: "Judge the last value",
    value: (KeepLast :> string),
    description: "Use the newest sample in the lookback instead.",
  },
]

let severityTagColor = (severity): TagBinding.tagColor =>
  switch severity {
  | Sev1 => Error
  | Sev2 => Warning
  | Sev3 => Neutral
  }

let defaultEndOffsetSeconds = datasource =>
  switch datasource {
  | GrafanaLoki => 0
  | _ => 120
  }

let severityFieldName = (severity: severity, field) => `${(severity :> string)}_${field}`

let alertRuleInitialValues =
  [
    ("is_active", true->JSON.Encode.bool),
    ("interval_seconds", 60->JSON.Encode.int),
    ("datasource", (GrafanaCloudwatch :> string)->JSON.Encode.string),
    ("dimensions", [Dict.make()->JSON.Encode.object]->JSON.Encode.array),
    ("statistic", (Average :> string)->JSON.Encode.string),
    ("period", 60->JSON.Encode.int),
    ("end_offset_seconds", GrafanaCloudwatch->defaultEndOffsetSeconds->JSON.Encode.int),
    ("no_data_state", (NoData :> string)->JSON.Encode.string),
    ("no_data_severity", (Sev2 :> string)->JSON.Encode.string),
  ]
  ->Array.concat(
    allSeverities->Array.flatMap(severity => [
      (severity->severityFieldName("enabled"), (severity == Sev1)->JSON.Encode.bool),
      (
        severity->severityFieldName("comparison_operator"),
        (GreaterThanThreshold :> string)->JSON.Encode.string,
      ),
    ]),
  )
  ->getJsonFromArrayOfJson

let alertRuleFormValuesMapper = (dict): alertRuleFormValues => {
  id: dict->getString("id", "")->String.trim,
  name: dict->getString("name", "")->String.trim,
  status: dict->getBool("is_active", false) ? Active : Inactive,
  intervalSeconds: dict->getOptionInt("interval_seconds"),
  datasource: dict->getString("datasource", "")->datasourceFromString,
  region: dict->getString("region", "")->String.trim,
  namespace: dict->getString("namespace", "")->String.trim,
  metricName: dict->getString("metric_name", "")->String.trim,
  dimensions: dict
  ->getArrayFromDict("dimensions", [])
  ->Array.map(json => {
    let dimensionDict = json->getDictFromJsonObject
    {
      key: dimensionDict->getString("key", "")->String.trim,
      value: dimensionDict->getString("value", "")->String.trim,
    }
  }),
  statistic: dict->getString("statistic", "")->statisticFromString,
  expr: dict->getString("expr", "")->String.trim,
  period: dict->getOptionInt("period"),
  endOffsetSeconds: dict->getOptionInt("end_offset_seconds"),
  severities: allSeverities->Array.map(severity => (
    severity,
    {
      enabled: dict->getBool(severity->severityFieldName("enabled"), false),
      comparisonOperator: dict
      ->getString(severity->severityFieldName("comparison_operator"), "")
      ->comparisonOperatorFromString,
      threshold: dict->getOptionFloat(severity->severityFieldName("threshold")),
      description: dict->getString(severity->severityFieldName("description"), "")->String.trim,
    },
  )),
  noDataState: dict->getString("no_data_state", "")->noDataStateFromString,
  noDataSeverity: dict->getString("no_data_severity", "")->severityFromString,
}

let ruleIdRegex = %re("/^[a-z0-9][a-z0-9_-]{0,63}$/")
let maxRuleNameLength = 255
let maxEndOffsetSeconds = 3600

let isPositiveInt = value => value->mapOptionOrDefault(false, seconds => seconds > 0)

let getDimensionErrors = (dimensions: array<dimension>) =>
  dimensions->Array.mapWithIndex((dimension, index) => {
    let rowErrors = Dict.make()
    let hasKey = dimension.key->isNonEmptyString
    let hasValue = dimension.value->isNonEmptyString
    let isDuplicate =
      hasKey &&
      dimensions
      ->Array.slice(~start=0, ~end=index)
      ->Array.some(previous => previous.key == dimension.key)
    if !hasKey && hasValue {
      rowErrors->Dict.set("value", "Add a name for this value"->JSON.Encode.string)
    }
    if isDuplicate {
      rowErrors->Dict.set("key", "This dimension is already added"->JSON.Encode.string)
    } else if hasKey && !hasValue {
      rowErrors->Dict.set("key", "Add a value for this dimension"->JSON.Encode.string)
    }
    rowErrors->JSON.Encode.object
  })

let validateAlertRuleForm = values => {
  let errors = Dict.make()
  let formValues = values->getDictFromJsonObject->alertRuleFormValuesMapper
  let enabledSeverities = formValues.severities->Array.filter(((_, threshold)) => threshold.enabled)

  if !RegExp.test(ruleIdRegex, formValues.id) {
    errors->Dict.set(
      "id",
      "Use 1 to 64 lowercase letters, digits, - or _, starting with a letter or digit"->JSON.Encode.string,
    )
  }
  if formValues.name->isEmptyString || formValues.name->String.length > maxRuleNameLength {
    errors->Dict.set(
      "name",
      `Enter a name of up to ${maxRuleNameLength->Int.toString} characters`->JSON.Encode.string,
    )
  }
  if !(formValues.intervalSeconds->isPositiveInt) {
    errors->Dict.set("interval_seconds", "Enter whole seconds, more than 0"->JSON.Encode.string)
  }
  if formValues.region->isEmptyString {
    errors->Dict.set("region", "Enter the region"->JSON.Encode.string)
  }
  switch formValues.datasource {
  | GrafanaLoki =>
    if formValues.expr->isEmptyString {
      errors->Dict.set("expr", "Enter a LogQL query"->JSON.Encode.string)
    }
  | _ =>
    if formValues.namespace->isEmptyString {
      errors->Dict.set("namespace", "Enter the namespace"->JSON.Encode.string)
    }
    if formValues.metricName->isEmptyString {
      errors->Dict.set("metric_name", "Enter the metric name"->JSON.Encode.string)
    }
    let dimensionErrors = formValues.dimensions->getDimensionErrors
    if (
      dimensionErrors->Array.some(rowErrors =>
        rowErrors->getDictFromJsonObject->Dict.keysToArray->isNonEmptyArray
      )
    ) {
      errors->Dict.set("dimensions", dimensionErrors->JSON.Encode.array)
    }
  }
  if !(formValues.period->isPositiveInt) {
    errors->Dict.set("period", "Enter whole seconds, more than 0"->JSON.Encode.string)
  }
  if (
    formValues.endOffsetSeconds->mapOptionOrDefault(true, offset =>
      offset < 0 || offset > maxEndOffsetSeconds
    )
  ) {
    errors->Dict.set(
      "end_offset_seconds",
      `Enter 0 to ${maxEndOffsetSeconds->Int.toString} seconds`->JSON.Encode.string,
    )
  }
  if enabledSeverities->isEmptyArray {
    errors->Dict.set("severities", "Turn on at least one severity"->JSON.Encode.string)
  }
  enabledSeverities->Array.forEach(((severity, threshold)) =>
    if threshold.threshold->Option.isNone {
      errors->Dict.set(
        severity->severityFieldName("threshold"),
        "Enter a number"->JSON.Encode.string,
      )
    }
  )
  errors->JSON.Encode.object
}

let getAlertRuleCreateBody = (formValues: alertRuleFormValues) => {
  let commonQueryFields = [
    ("datasource", (formValues.datasource :> string)->JSON.Encode.string),
    ("region", formValues.region->JSON.Encode.string),
    ("period", formValues.period->Option.getOr(0)->JSON.Encode.int),
    ("end_offset_seconds", formValues.endOffsetSeconds->Option.getOr(0)->JSON.Encode.int),
  ]
  let query = switch formValues.datasource {
  | GrafanaLoki => commonQueryFields->Array.concat([("expr", formValues.expr->JSON.Encode.string)])
  | _ =>
    commonQueryFields->Array.concat([
      ("namespace", formValues.namespace->JSON.Encode.string),
      ("metric_name", formValues.metricName->JSON.Encode.string),
      ("statistic", (formValues.statistic :> string)->JSON.Encode.string),
      (
        "dimensions",
        formValues.dimensions
        ->Array.filter(dimension => dimension.key->isNonEmptyString)
        ->Array.map(dimension => (dimension.key, dimension.value->JSON.Encode.string))
        ->getJsonFromArrayOfJson,
      ),
    ])
  }
  let severities =
    formValues.severities
    ->Array.filter(((_, threshold)) => threshold.enabled)
    ->Array.map(((severity, threshold)) => (
      (severity :> string),
      [
        ("threshold", threshold.threshold->Option.getOr(0.0)->JSON.Encode.float),
        ("comparison_operator", (threshold.comparisonOperator :> string)->JSON.Encode.string),
        ("description", threshold.description->JSON.Encode.string),
      ]->getJsonFromArrayOfJson,
    ))
    ->getJsonFromArrayOfJson
  let noDataState = switch formValues.noDataState {
  | Alerting =>
    [
      (
        "alerting",
        [
          ("severity", (formValues.noDataSeverity :> string)->JSON.Encode.string),
        ]->getJsonFromArrayOfJson,
      ),
    ]->getJsonFromArrayOfJson
  | state => (state :> string)->JSON.Encode.string
  }

  [
    ("id", formValues.id->JSON.Encode.string),
    ("name", formValues.name->JSON.Encode.string),
    ("status", (formValues.status :> string)->JSON.Encode.string),
    (
      "alerts_configuration",
      [
        ("interval_seconds", formValues.intervalSeconds->Option.getOr(0)->JSON.Encode.int),
        ("query", query->getJsonFromArrayOfJson),
        ("thresholds", [("severities", severities)]->getJsonFromArrayOfJson),
        ("no_data_state", noDataState),
      ]->getJsonFromArrayOfJson,
    ),
  ]->getJsonFromArrayOfJson
}
