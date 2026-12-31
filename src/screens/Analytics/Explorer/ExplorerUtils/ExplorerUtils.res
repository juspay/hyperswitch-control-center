open LogicUtils
open ExplorerTypes
open ExplorerCatalog

let emptyResponses = {
  currentRows: [],
  previousRows: [],
  currentDaily: [],
  previousDaily: [],
}

let filterKey = (key: selectionKey) => `explore.${(key :> string)}`

let filterPrefix = "explore.f."

let getFilterUrlKey = (dimension: dimension) => `${filterPrefix}${(dimension :> string)}`

let topGroupCount = 5

let maxBreakdownGroups = 12

let isRate = (measure: measure) =>
  switch measure {
  | #success_rate
  | #failure_rate
  | #authorization_rate
  | #authorization_failure_rate
  | #not_completed_rate => true
  | #volume | #successful | #failed | #not_completed | #processed_amount | #lost_amount => false
  }

let isAmount = (measure: measure) =>
  switch measure {
  | #processed_amount | #lost_amount => true
  | #success_rate
  | #failure_rate
  | #authorization_rate
  | #authorization_failure_rate
  | #not_completed_rate
  | #volume
  | #successful
  | #failed
  | #not_completed => false
  }

let getGrouping = (split: array<dimension>) => split->isNonEmptyArray ? Split : Overall

let getOfferedDimensions = (source, ~backendDimensions: option<array<string>>) =>
  sourceConfig(source).dimensions->Array.filter(key =>
    backendDimensions->mapOptionOrDefault(true, names => names->Array.includes((key :> string)))
  )

let getSplitDimensions = (measure, ~dimensions: array<dimension>) =>
  dimensions->Array.filter(key =>
    !((isRate(measure) || isAmount(measure)) && statusDimensions->Array.includes(key)) &&
    !(isRate(measure) && errorDimensions->Array.includes(key)) &&
    !(isAmount(measure) && key == #currency)
  )

let getFilterDimensions = (measure, ~dimensions: array<dimension>) =>
  dimensions->Array.filter(key =>
    !((isRate(measure) || isAmount(measure)) && statusDimensions->Array.includes(key))
  )

let findDimension = (dimensions: array<dimension>, id) =>
  dimensions->Array.find(key => (key :> string) == id)

let getRowFlow = (dict): flow =>
  if dict->getBool((#off_session: dimension :> string), false) {
    #mit
  } else if dict->getString((#setup_future_usage: dimension :> string), "")->isNonEmptyString {
    #cit_saving
  } else {
    #cit
  }

let getDimensionValue = (dict, dimension: dimension) =>
  switch dimension {
  | #flow => (dict->getRowFlow :> string)
  | _ => dict->getString((dimension :> string), "")
  }

let getOutcomesOfStatus = (source: source, status) =>
  switch source {
  | #intent =>
    intentStatuses
    ->Array.find(item => (item :> string) == status)
    ->mapOptionOrDefault([], intentStatusOutcomes)
  | #attempt =>
    attemptStatuses
    ->Array.find(item => (item :> string) == status)
    ->mapOptionOrDefault([], attemptStatusOutcomes)
  | #refund =>
    refundStatuses
    ->Array.find(item => (item :> string) == status)
    ->mapOptionOrDefault([], refundStatusOutcomes)
  | #dispute => []
  }

let filterValuesFromJson = json =>
  json
  ->JSON.Decode.string
  ->mapOptionOrDefault(json->getStrArrayFromJson, value => [value])
  ->Array.filter(isNonEmptyString)

let getRowKey = values => values->getJsonFromArrayOfString->JSON.stringify

let getDailyKey = (~groupKey, ~day) => [groupKey, day]->getRowKey

let getRowDay = dict => dict->getString("time_bucket", "")->String.replace(" ", "T") ++ "Z"

let isRecordedGroup = (group: group) => group.values->Array.every(isNonEmptyString)

let getValuesLabel = (values, ~split: array<dimension>, ~labelFor) =>
  split
  ->Array.mapWithIndex((key, index) => labelFor(key, values->getValueFromArray(index, "")))
  ->Array.joinWith(" · ")

let sourceFromString = id =>
  sources->Array.find(source => (source :> string) == id)->Option.getOr(defaultSource)

let flowFromString = id => flows->Array.find(flow => (flow :> string) == id)->Option.getOr(#all)

let domainFromString = id => domains->Array.find(domain => (domain :> string) == id)

let getDefaultSource = domain => {
  let domainSources = domain->getDomainSources
  domainSources->Array.includes(defaultSource)
    ? defaultSource
    : domainSources->getValueFromArray(0, defaultSource)
}

let viewFromString = id => views->Array.find(view => (view :> string) == id)->Option.getOr(#trend)

let measureFromString = (source, id) =>
  sourceConfig(source).measures
  ->Array.find(measure => (measure :> string) == id)
  ->Option.getOr(defaultMeasure)

let formatPercentage = value => `${value->Float.toFixedWithPrecision(~digits=1)}%`

let formatSigned = value =>
  `${value > 0.0 ? "+" : ""}${value->Float.toFixedWithPrecision(~digits=1)}`

let formatDisplay = (measure, value, ~currency) =>
  if isRate(measure) {
    value->formatPercentage
  } else if isAmount(measure) {
    let digits = currency->CurrencyUtils.getAmountPrecisionDigits
    `${currency} ${value->formatNumberWithCommas(~digits)}`
  } else {
    value->formatNumberWithCommas
  }

let getDisplayedChange = (measure, current, previous) =>
  previous
  ->Option.flatMap(previousValue =>
    isRate(measure) || current == previousValue
      ? Some(current -. previousValue)
      : getPercentageChange(current, previousValue)
  )
  ->Option.map(change => Math.round(change *. 10.0) /. 10.0)

let formatChange = (measure, current, previous) =>
  switch getDisplayedChange(measure, current, previous) {
  | Some(0.0) => "no change"
  | Some(change) => `${change->formatSigned}${isRate(measure) ? " pp" : "%"}`
  | None => "new"
  }

let getChangeInWords = (measure, current, previous, ~period) =>
  switch getDisplayedChange(measure, current, Some(previous)) {
  | Some(0.0) => `unchanged from ${period}`
  | Some(change) =>
    `${change > 0.0 ? "up" : "down"} ${Math.abs(change)->Float.toFixedWithPrecision(
        ~digits=1,
      )}${isRate(measure) ? " percentage points" : "%"} from ${period}`
  | None => `up from 0 in ${period}`
  }

let getChangeImpact = (measure, current, previous) =>
  switch getDisplayedChange(measure, current, previous) {
  | Some(0.0) | None => Neutral
  | Some(change) => change > 0.0 != isLowerBetter(measure) ? Favorable : Unfavorable
  }

let getImpactClasses = (impact: changeImpact) =>
  switch impact {
  | Favorable => ("text-nd_green-600", "bg-nd_green-50")
  | Unfavorable => ("text-nd_red-600", "bg-nd_red-50")
  | Neutral => ("text-nd_gray-500", "bg-nd_gray-50")
  }

let periodLabel = (startTime, endTime) => {
  let first = startTime->TimeZoneUtils.toActiveZoneDayJs
  let last = (endTime->TimeZoneUtils.toActiveZoneDayJs).subtract(1, "millisecond")
  if first.format("YYYY-MM-DD") == last.format("YYYY-MM-DD") {
    first.format("MMM D")
  } else if first.format("YYYY-MM") == last.format("YYYY-MM") {
    `${first.format("MMM D")}–${last.format("D")}`
  } else {
    `${first.format("MMM D")} – ${last.format("MMM D")}`
  }
}

let toIso = ms =>
  ms->Js.Date.fromFloat->Js.Date.toISOString->String.replaceRegExp(%re("/\.\d{3}Z$/"), "Z")

let getWindowDays = (startTime, endTime) => {
  let dayMs = 86400000.0
  let startMs = startTime->Js.Date.fromString->Js.Date.getTime
  let endMs = endTime->Js.Date.fromString->Js.Date.getTime
  let first = Math.floor(startMs /. dayMs) *. dayMs
  let count = Math.Int.max(1, Math.ceil((endMs -. first) /. dayMs)->Float.toInt)
  Array.fromInitializer(~length=count, index => toIso(first +. index->Int.toFloat *. dayMs))
}
