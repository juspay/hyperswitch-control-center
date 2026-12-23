open LogicUtils
open AlertRulesTypes
open Typography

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

let severityThresholdsMapper = severities =>
  allSeverities->Array.map(severity => {
    let threshold = severities->getDictfromDict((severity :> string))
    (
      severity,
      {
        enabled: severities->Dict.get((severity :> string))->Option.isSome,
        comparisonOperator: threshold
        ->getString("comparison_operator", "")
        ->comparisonOperatorFromString,
        threshold: threshold->getOptionFloat("threshold"),
        description: threshold->getString("description", ""),
      },
    )
  })

let keyValuePairsMapper = (dict): array<dimension> =>
  dict->Dict.toArray->Array.map(((key, value)) => {key, value: value->getStringFromJson("")})

let itemToObjMapper = (dict): alertRule => {
  let alertsConfiguration = dict->getDictfromDict("alerts_configuration")
  let query = alertsConfiguration->getDictfromDict("query")
  let noDataAlerting = alertsConfiguration->getDictfromDict("no_data_state")->Dict.get("alerting")
  {
    id: dict->getString("id", ""),
    name: dict->getString("name", ""),
    status: dict->getString("status", "")->ruleStatusFromString,
    datasource: query->getString("datasource", "")->datasourceFromString,
    region: query->getString("region", ""),
    intervalSeconds: alertsConfiguration->getInt("interval_seconds", 0),
    nextRunAt: dict->getString("next_run_at", ""),
    lastModifiedAt: dict->getString("last_modified_at", ""),
    severities: alertsConfiguration
    ->getDictfromDict("thresholds")
    ->getDictfromDict("severities")
    ->severityThresholdsMapper,
    namespace: query->getString("namespace", ""),
    metricName: query->getString("metric_name", ""),
    statistic: query->getString("statistic", "")->statisticFromString,
    dimensions: query->getDictfromDict("dimensions")->keyValuePairsMapper,
    expr: query->getString("expr", ""),
    context: query->getDictfromDict("context")->keyValuePairsMapper,
    periodSeconds: query->getInt("period", 0),
    endOffsetSeconds: query->getInt("end_offset_seconds", 0),
    noDataState: noDataAlerting->Option.isSome
      ? Alerting
      : alertsConfiguration->getString("no_data_state", "")->noDataStateFromString,
    noDataSeverity: noDataAlerting
    ->Option.flatMap(JSON.Decode.object)
    ->Option.getOr(Dict.make())
    ->getString("severity", "")
    ->severityFromString,
  }
}

let getRulePath = id => `/alerts-rules/${id->encodeURIComponent}`

let responseToAlertRuleDetail = json => json->getDictFromJsonObject->itemToObjMapper

let alertRulesResponseMapper = json =>
  json->getDictFromJsonObject->getJsonObjectFromDict("rules")->getArrayDataFromJson(itemToObjMapper)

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
  context: dict->getDictfromDict("context")->keyValuePairsMapper,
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
let reservedRuleIds = ["new"]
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
  } else if reservedRuleIds->Array.includes(formValues.id) {
    errors->Dict.set("id", `"${formValues.id}" is reserved, choose another ID`->JSON.Encode.string)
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
    if dimensionErrors->Array.some(rowErrors => !(rowErrors->getDictFromJsonObject->isEmptyDict)) {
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

let keyValuePairsToJson = (pairs: array<dimension>) =>
  pairs->Array.map(label => (label.key, label.value->JSON.Encode.string))->getJsonFromArrayOfJson

let getAlertsConfiguration = (formValues: alertRuleFormValues) => {
  let commonQueryFields = [
    ("datasource", (formValues.datasource :> string)->JSON.Encode.string),
    ("region", formValues.region->JSON.Encode.string),
  ]
  let query = switch formValues.datasource {
  | GrafanaLoki =>
    commonQueryFields->Array.concat([
      ("expr", formValues.expr->JSON.Encode.string),
      ("context", formValues.context->keyValuePairsToJson),
    ])
  | _ =>
    commonQueryFields->Array.concat([
      ("namespace", formValues.namespace->JSON.Encode.string),
      ("metric_name", formValues.metricName->JSON.Encode.string),
      ("statistic", (formValues.statistic :> string)->JSON.Encode.string),
      (
        "dimensions",
        formValues.dimensions
        ->Array.filter(dimension => dimension.key->isNonEmptyString)
        ->keyValuePairsToJson,
      ),
    ])
  }->Dict.fromArray
  query->setOptionInt("period", formValues.period)
  query->setOptionInt("end_offset_seconds", formValues.endOffsetSeconds)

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

  let alertsConfiguration =
    [
      ("query", query->JSON.Encode.object),
      ("thresholds", [("severities", severities)]->getJsonFromArrayOfJson),
      ("no_data_state", noDataState),
    ]->Dict.fromArray
  alertsConfiguration->setOptionInt("interval_seconds", formValues.intervalSeconds)
  alertsConfiguration->JSON.Encode.object
}

let getAlertRuleUpdateBody = (formValues: alertRuleFormValues) =>
  [
    ("name", formValues.name->JSON.Encode.string),
    ("status", (formValues.status :> string)->JSON.Encode.string),
    ("alerts_configuration", formValues->getAlertsConfiguration),
  ]->getJsonFromArrayOfJson

let getAlertRuleCreateBody = (formValues: alertRuleFormValues) =>
  [
    ("id", formValues.id->JSON.Encode.string),
    ("name", formValues.name->JSON.Encode.string),
    ("status", (formValues.status :> string)->JSON.Encode.string),
    ("alerts_configuration", formValues->getAlertsConfiguration),
  ]->getJsonFromArrayOfJson

let getAlertRuleErrorMessage = (error, ~fallback) => {
  let err = error->Exn.message->Option.getOr(fallback)
  let errorMessage = err->safeParse->getDictFromJsonObject->getString("message", "")
  getErrorMessage(~message=errorMessage, ~error=err)
}

let keyValuesToJson = (labels: array<dimension>) =>
  labels->Array.map(label =>
    [
      ("key", label.key->JSON.Encode.string),
      ("value", label.value->JSON.Encode.string),
    ]->getJsonFromArrayOfJson
  )

let alertRuleFormInitialValues = (rule: alertRule) =>
  [
    ("id", rule.id->JSON.Encode.string),
    ("name", rule.name->JSON.Encode.string),
    ("is_active", (rule.status === Active)->JSON.Encode.bool),
    ("interval_seconds", rule.intervalSeconds->JSON.Encode.int),
    ("datasource", (rule.datasource :> string)->JSON.Encode.string),
    ("region", rule.region->JSON.Encode.string),
    ("namespace", rule.namespace->JSON.Encode.string),
    ("metric_name", rule.metricName->JSON.Encode.string),
    ("dimensions", rule.dimensions->keyValuesToJson->JSON.Encode.array),
    ("statistic", (rule.statistic :> string)->JSON.Encode.string),
    ("expr", rule.expr->JSON.Encode.string),
    ("context", rule.context->keyValuePairsToJson),
    ("period", rule.periodSeconds->JSON.Encode.int),
    ("end_offset_seconds", rule.endOffsetSeconds->JSON.Encode.int),
    ("no_data_state", (rule.noDataState :> string)->JSON.Encode.string),
    ("no_data_severity", (rule.noDataSeverity :> string)->JSON.Encode.string),
  ]
  ->Array.concat(
    rule.severities->Array.flatMap(((severity, threshold)) => [
      (severity->severityFieldName("enabled"), threshold.enabled->JSON.Encode.bool),
      (
        severity->severityFieldName("comparison_operator"),
        (threshold.comparisonOperator :> string)->JSON.Encode.string,
      ),
      (
        severity->severityFieldName("threshold"),
        threshold.threshold->mapOptionOrDefault(JSON.Encode.null, JSON.Encode.float),
      ),
      (severity->severityFieldName("description"), threshold.description->JSON.Encode.string),
    ]),
  )
  ->getJsonFromArrayOfJson

let comparisonOperatorSymbol = (operator: comparisonOperator) =>
  comparisonOperatorOptions
  ->Array.find(option => option.value == (operator :> string))
  ->mapOptionOrDefault("", option => option.label)

let getEnabledThresholds = (severities: array<(severity, severityThreshold)>) =>
  severities->Array.filter(((_, threshold)) => threshold.enabled)

let getSecondsText = seconds => `${seconds->Int.toString}s`

let getPeriodLabel = period =>
  if period >= 3600 && mod(period, 3600) == 0 {
    let hours = period / 3600
    hours == 1 ? "1 hour" : `${hours->Int.toString} hours`
  } else if period >= 60 && mod(period, 60) == 0 {
    `${(period / 60)->Int.toString} min`
  } else {
    `${period->Int.toString} sec`
  }

let getRuleReadsText = (rule: alertRule) => {
  let source = switch rule.datasource {
  | GrafanaLoki => ["LogQL"]
  | GrafanaCloudwatch | UnknownDatasource => [
      rule.namespace,
      rule.metricName,
      (rule.statistic :> string),
    ]
  }
  source
  ->Array.concat([`${rule.periodSeconds->getPeriodLabel} period`])
  ->Array.filter(isNonEmptyString)
  ->Array.joinWith(" · ")
}

let getNoDataStateLabel = (rule: alertRule) => {
  let label =
    noDataStateOptions
    ->Array.find(option => option.value == (rule.noDataState :> string))
    ->mapOptionOrDefault((rule.noDataState :> string), option => option.label)
  rule.noDataState === Alerting ? `${label} (${rule.noDataSeverity->severityLabel})` : label
}

let metricPointMapper = (dict): metricPoint => {
  timestamp: dict->getString("timestamp", ""),
  value: dict->getFloat("value", 0.0),
}

let ruleDatapointsMapper = (json): ruleDatapoints => {
  let dict = json->getDictFromJsonObject
  {
    periodSeconds: dict->getInt("period_seconds", 0),
    series: dict
    ->getJsonObjectFromDict("series")
    ->getArrayDataFromJson((seriesDict): metricSeries => {
      points: seriesDict->getJsonObjectFromDict("points")->getArrayDataFromJson(metricPointMapper),
    }),
  }
}

external nullableValues: array<Nullable.t<float>> => array<float> = "%identity"

let valueChartColor = "#1C6DEA"

let cloudwatchTimePresets: array<metricTimePreset> = [
  {id: "last_5_minutes", label: "Last 5 minutes", minutes: 5.0},
  {id: "last_30_minutes", label: "Last 30 minutes", minutes: 30.0},
  {id: "last_1_hour", label: "Last 1 hour", minutes: 60.0},
  {id: "last_3_hours", label: "Last 3 hours", minutes: 180.0},
  {id: "last_12_hours", label: "Last 12 hours", minutes: 720.0},
  {id: "last_24_hours", label: "Last 24 hours", minutes: 1440.0},
  {id: "last_3_days", label: "Last 3 days", minutes: 4320.0},
  {id: "last_7_days", label: "Last 7 days", minutes: 10080.0},
]

let lokiTimePresets: array<metricTimePreset> = [
  {id: "last_1_minute", label: "Last 1 minute", minutes: 1.0},
  {id: "last_5_minutes", label: "Last 5 minutes", minutes: 5.0},
]

let cloudwatchRetentionDays = 455

let defaultMetricChartData: metricChartData = {
  startTime: 0.0,
  endTime: 0.0,
  datapoints: {periodSeconds: 0, series: []},
}

let severityChartColor = (severity: severity) =>
  switch severity {
  | Sev1 => "#DD2B0EA6"
  | Sev2 => "#FF6900A6"
  | Sev3 => "#606B85A6"
  }

let getMetricGranularity = (~startTime, ~endTime): metricGranularity => {
  let rangeHours = (endTime -. startTime) /. 3600000.0
  if rangeHours > 72.0 {
    #one_hour
  } else if rangeHours > 24.0 {
    #five_minutes
  } else {
    #one_minute
  }
}

let getDatapointsQueryParams = (~startTime, ~endTime) => {
  let toIsoString = time => time->Date.fromTime->Date.toISOString
  `start_time=${startTime->toIsoString}&end_time=${endTime->toIsoString}&granularity=${(getMetricGranularity(
      ~startTime,
      ~endTime,
    ) :> string)}`
}

let getMetricWindow = minutes => {
  let now = Math.floor(Date.now() /. 1000.0) *. 1000.0
  (now -. minutes *. 60000.0, now)
}

let getRelativeMinutes = (~presets: array<metricTimePreset>, ~selectedAt, (startTime, endTime)) =>
  presets
  ->Array.find(preset =>
    Math.abs(endTime -. startTime -. preset.minutes *. 60000.0) < 1000.0 &&
      Math.abs(selectedAt -. endTime) < 60000.0
  )
  ->Option.map(preset => preset.minutes)

let getRefreshedWindow = (~relativeMinutes, (startTime, endTime)) =>
  relativeMinutes->mapOptionOrDefault((startTime, endTime), getMetricWindow)

let getRuleTimePresets = (rule: alertRule) =>
  switch rule.datasource {
  | GrafanaLoki => lokiTimePresets
  | GrafanaCloudwatch | UnknownDatasource => cloudwatchTimePresets
  }

let getDefaultMetricMinutes = (rule: alertRule) =>
  rule->getRuleTimePresets->Array.get(0)->mapOptionOrDefault(1.0, preset => preset.minutes)

let getMetricMaxRangeDays = (rule: alertRule) =>
  switch rule.datasource {
  | GrafanaLoki => None
  | GrafanaCloudwatch | UnknownDatasource =>
    Some(cloudwatchRetentionDays)->DateRangePickerAdapter.toMaxRangeDays
  }

let formatMetricValue = value =>
  value->mapOptionOrDefault("-", value =>
    value->Float.toFixedWithPrecision(~digits=2)->removeTrailingZero
  )

let getConditionText = (comparisonOperator, threshold) =>
  `${comparisonOperator->comparisonOperatorSymbol} ${threshold->formatMetricValue}`

let getThresholdLabel = (severity, threshold: severityThreshold) =>
  `${severity->severityLabel} ${getConditionText(
      threshold.comparisonOperator,
      threshold.threshold,
    )}`

let metricTooltipFormatter = (~categories) => {
  open InsightsUtils

  (
    @this
    (this: LineGraphTypes.pointFormatter) => {
      let defaultPoint: LineGraphTypes.point = {
        color: "",
        x: "",
        y: 0.0,
        point: {index: 0},
        series: {name: ""},
      }
      let firstPoint = this.points->getValueFromArray(0, defaultPoint)
      getContentsUI(
        ~title=`<div class="${body.sm.semibold} text-nd_gray-700">${categories->getValueFromArray(
            firstPoint.point.index,
            "",
          )}</div>`,
        ~tableItems=this.points
        ->Array.map(point =>
          getRowsHtml(
            ~iconColor=point.color,
            ~date="",
            ~name=point.series.name,
            ~value=point.y,
            ~metricType=Default,
            ~currency="",
            ~suffix="",
            ~showNameInTooltip=true,
          )
        )
        ->Array.joinWith(""),
      )
    }
  )->LineGraphTypes.asTooltipPointFormatter
}

let getMetricCaption = (~rule: alertRule, ~period) => {
  let metricText = switch rule.datasource {
  | GrafanaCloudwatch => [rule.metricName, (rule.statistic :> string)]
  | GrafanaLoki | UnknownDatasource => []
  }
  metricText
  ->Array.concat([`${period->getPeriodLabel} period`])
  ->Array.filter(isNonEmptyString)
  ->Array.joinWith(" · ")
}

let getPeriodMilliseconds = period => period->Int.toFloat *. 1000.0

let getMetricGrid = ({startTime, endTime, datapoints}: metricChartData) => {
  let periodMilliseconds = datapoints.periodSeconds->getPeriodMilliseconds
  if periodMilliseconds <= 0.0 {
    []
  } else {
    let firstSlot = Math.floor(startTime /. periodMilliseconds) *. periodMilliseconds
    let slotCount = Math.floor((endTime -. firstSlot) /. periodMilliseconds)->Float.toInt + 1
    Array.fromInitializer(~length=slotCount, index =>
      firstSlot +. index->Int.toFloat *. periodMilliseconds
    )
  }
}

let getGridIndex = (~grid, ~period, time) =>
  Math.round(
    (time -. grid->getValueFromArray(0, 0.0)) /. period->getPeriodMilliseconds,
  )->Float.toInt

let getGridValues = (~grid, ~indexedValues: array<(int, float)>) => {
  let valuesByIndex =
    indexedValues
    ->Array.map(((index, value)) => (index->Int.toString, value))
    ->Dict.fromArray
  grid->Array.mapWithIndex((_, index) => valuesByIndex->Dict.get(index->Int.toString))
}

let getFirstSeriesPoints = (datapoints: ruleDatapoints) =>
  (datapoints.series->getValueFromArray(0, {points: []})).points

let getMetricValues = (~grid, ~period, ~points: array<metricPoint>) =>
  getGridValues(
    ~grid,
    ~indexedValues=points->Array.map(point => (
      getGridIndex(~grid, ~period, point.timestamp->Date.fromString->Date.getTime),
      point.value,
    )),
  )

let countNoDataGaps = (values: array<option<float>>) =>
  values
  ->Array.filterWithIndex((value, index) =>
    value->Option.isNone &&
      (index == 0 || values->getValueFromArray(index - 1, None)->Option.isSome)
  )
  ->Array.length

let getMetricSummaryText = gapCount =>
  `${gapCount->Int.toString} ${pluralize(~count=gapCount, ~singular="no-data gap")} in this range`

let toChartData = (values: array<option<float>>) =>
  values
  ->Array.map(value => value->mapOptionOrDefault(Nullable.null, Nullable.make))
  ->nullableValues

let getMetricGraphOptions = (~rule: alertRule, ~grid, ~values, ~formatDate) => {
  let valueSeries: LineGraphTypes.dataObj = {
    showInLegend: true,
    name: "Value",
    data: values->toChartData,
    color: valueChartColor,
  }
  let thresholdSeries =
    rule.severities
    ->getEnabledThresholds
    ->Array.map(((severity, threshold)): LineGraphTypes.dataObj => {
      showInLegend: true,
      name: `${severity->severityLabel} threshold`,
      data: grid->Array.map(_ => threshold.threshold)->toChartData,
      color: severity->severityChartColor,
    })
  let categories = grid->Array.map(slot => slot->Date.fromTime->Date.toISOString->formatDate)
  let base = LineGraphUtils.getLineGraphOptions({
    chartHeight: LineGraphTypes.DefaultHeight,
    chartLeftSpacing: LineGraphTypes.DefaultLeftSpacing,
    categories,
    data: [valueSeries]->Array.concat(thresholdSeries),
    title: {text: ""},
    yAxisMaxValue: None,
    yAxisMinValue: None,
    tooltipFormatter: metricTooltipFormatter(~categories),
    yAxisFormatter: LineGraphUtils.lineGraphYAxisFormatter(~statType=Default),
    legend: {
      useHTML: true,
      labelFormatter: LineGraphUtils.valueFormatter,
    },
  })
  {
    ...base,
    tooltip: {...base.tooltip, style: {...base.tooltip.style, fontSize: "12px"}},
    plotOptions: {...base.plotOptions, line: {marker: {enabled: false}, connectNulls: false}},
  }
}
