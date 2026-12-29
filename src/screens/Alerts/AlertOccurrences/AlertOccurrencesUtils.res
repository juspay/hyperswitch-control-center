open LogicUtils
open AlertOccurrencesTypes

let occurrencesPageSize = 20
let createdAtSortField = "created_at"

let reasonFromString = reason =>
  switch reason {
  | "threshold_breached" => ThresholdBreached
  | "no_data" => NoData
  | _ => UnknownReason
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
    lastModifiedAt: dict->getString("last_modified_at", ""),
  }
}

let getOccurrencePath = id => `/alerts-occurrences/${id->encodeURIComponent}`

let occurrenceLabelsMapper = (json): array<AlertRulesTypes.dimension> =>
  json
  ->getDictFromJsonObject
  ->getJsonObjectFromDict("labels")
  ->getArrayDataFromJson((labelDict): AlertRulesTypes.dimension => {
    key: labelDict->getString("key", ""),
    value: labelDict->getString("value", ""),
  })

let isErrorLabel = (label: AlertRulesTypes.dimension) =>
  label.key->String.toLowerCase->String.includes("error")

let getBreachedPeriodStart = (~createdAt, ~endOffsetSeconds, ~periodSeconds) => {
  let periodMilliseconds = periodSeconds->AlertRulesUtils.getPeriodMilliseconds
  let settledAt =
    createdAt->Date.fromString->Date.getTime -. endOffsetSeconds->Int.toFloat *. 1000.0
  Math.floor(settledAt /. periodMilliseconds) *. periodMilliseconds -. periodMilliseconds
}

let cursorFromDict = (dict): cursor => {
  let cursorValueDict = dict->getDictfromDict("cursor_value")
  {
    sortField: dict->getString("sort_field", createdAtSortField),
    cursorValue: Some({
      createdAt: cursorValueDict->getString("created_at", ""),
      id: cursorValueDict->getString("id", ""),
    }),
  }
}

let defaultCursorSortBy: cursor = {sortField: createdAtSortField, cursorValue: None}

let cursorsFromDict = (dict): cursors => {
  let getCursor = key => dict->getOptionObj(key)->Option.map(cursorFromDict)
  {next: getCursor("next_cursor"), prev: getCursor("prev_cursor")}
}

let occurrencesPageMapper = (json): cursorPage => {
  let dict = json->getDictFromJsonObject
  {
    items: dict->getJsonObjectFromDict("items")->getArrayDataFromJson(itemToObjMapper),
    cursors: dict->cursorsFromDict,
  }
}

let singleOccurrencePage = (occurrence): cursorPage => {
  items: [occurrence],
  cursors: {next: None, prev: None},
}

let emptyOccurrencePage: cursorPage = {
  items: [],
  cursors: {next: None, prev: None},
}

let searchTypeFromString = str =>
  switch str {
  | "occurrence_id" => SearchOccurrenceId
  | "rule_id" => SearchRuleId
  | _ => UnknownOccurrenceSearchType
  }

let searchTypeOptions: array<SearchInput.searchTypeOption> = [
  SearchOccurrenceId,
  SearchRuleId,
]->Array.map((searchType): SearchInput.searchTypeOption => {
  label: (searchType :> string)->snakeToTitle,
  value: (searchType :> string),
})

let getOccurrencesListBody = (~ruleId, ~sortBy, ~direction) => {
  let filters = Dict.make()
  filters->setOptionString("rule_id", ruleId->getNonEmptyString)
  let cursorPayload: occurrencesCursorPayload = {
    limit: occurrencesPageSize,
    direction,
    order: #desc,
    sortBy,
  }
  [
    ("filters", filters->JSON.Encode.object),
    ("cursor_payload", cursorPayload->Identity.genericTypeToJson),
  ]->getJsonFromArrayOfJson
}
