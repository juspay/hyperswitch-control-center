open LogicUtils
open AlertOccurrencesTypes

let occurrencesPageSize = 20

let reasonFromString = reason =>
  switch reason {
  | "threshold_breached" => ThresholdBreached
  | "no_data" => NoData
  | _ => UnknownReason
  }

let reasonLabel = reason =>
  switch reason {
  | ThresholdBreached => "Threshold breached"
  | NoData => "No data"
  | UnknownReason => "Unknown"
  }

let severityToLabelColor = (severity: AlertRulesTypes.severity): TableUtils.labelColor =>
  switch severity {
  | Sev1 => LabelRed
  | Sev2 => LabelOrange
  | Sev3 => LabelGray
  }

let itemToObjMapper = (dict): alertOccurrence => {
  let occurrenceData = dict->getDictfromDict("occurrence_data")
  {
    id: dict->getString("id", ""),
    ruleId: dict->getString("rule_id", ""),
    severity: dict->getString("severity", "")->AlertRulesUtils.severityFromString,
    reason: occurrenceData->getString("reason", "")->reasonFromString,
    current: occurrenceData->getOptionFloat("current"),
    threshold: occurrenceData->getOptionFloat("threshold"),
    description: occurrenceData->getString("description", ""),
    createdAt: dict->getString("created_at", ""),
  }
}

let cursorFromDict = (dict): cursor => {
  let cursorValueDict = dict->getDictfromDict("cursor_value")
  {
    sortField: dict->getString("sort_field", "created_at"),
    cursorValue: Some({
      createdAt: cursorValueDict->getString("created_at", ""),
      id: cursorValueDict->getString("id", ""),
    }),
  }
}

let defaultCursorSortBy: cursor = {sortField: "created_at", cursorValue: None}

let cursorsFromDict = (dict): cursors => {
  let getCursor = key => dict->getOptionObj(key)->Option.map(cursorFromDict)
  {next: getCursor("next_cursor"), prev: getCursor("prev_cursor")}
}

let labelsResponseMapper = json =>
  json
  ->getDictFromJsonObject
  ->getJsonObjectFromDict("labels")
  ->getArrayDataFromJson((dict): alertLabel => {
    key: dict->getString("key", ""),
    value: dict->getString("value", ""),
  })

let getOccurrencesListBody = (~ruleId, ~sortBy, ~direction) => {
  let filters = ruleId->isNonEmptyString ? [("rule_id", ruleId->JSON.Encode.string)] : []
  let cursorPayload: occurrencesCursorPayload = {
    limit: occurrencesPageSize,
    direction,
    order: #desc,
    sortBy,
  }
  [
    ("filters", filters->getJsonFromArrayOfJson),
    ("cursor_payload", cursorPayload->Identity.genericTypeToJson),
  ]->getJsonFromArrayOfJson
}

let formatMetricValue = value =>
  value->mapOptionOrDefault("-", value =>
    value->Float.toFixedWithPrecision(~digits=2)->removeTrailingZero
  )
