open LogicUtils
open ReconEngineGenerateReportTypes

let linkedReportMaxDays = 7

let transactionReportConfig: reportConfig = {
  endpoint: #GENERATE_TRANSACTION_REPORT,
  dateRangeLimit: 180,
  predefinedDays: [Today, Yesterday, ThisMonth, LastMonth],
  description: "The generated report will be emailed to you and is limited to 100,000 rows. Narrow the date range if needed.",
}

let exceptionReportConfig = {...transactionReportConfig, endpoint: #GENERATE_EXCEPTION_REPORT}

let flowReportConfig: reportConfig = {
  endpoint: #GENERATE_LINKED_REPORT,
  dateRangeLimit: linkedReportMaxDays,
  predefinedDays: [Today, Yesterday, Day(linkedReportMaxDays->Int.toFloat)],
  description: "Flows will be emailed to you. Choose a date range of up to 7 days.",
}

let getReportInitialValues = (
  ~globalDateFilters: ReconEngineFilterTypes.globalDateFilter,
  ~ruleId,
) => {
  let defaultDate = HSwitchRemoteFilter.getDateFilteredObject(
    ~range=HSwitchRemoteFilter.last30DaysRange,
  )
  let (startTime, endTime) = ReconEngineFilterUtils.hasGlobalDateFilterValue(~globalDateFilters)
    ? (globalDateFilters.startTime, globalDateFilters.endTime)
    : (defaultDate.start_time, defaultDate.end_time)
  {
    "rule_id": ruleId,
    "start_time": startTime,
    "end_time": endTime,
  }->Identity.genericTypeToJson
}

// Form values carry the request fields; only the times need the recon API format.
let getReportBody = formValues => {
  open ReconEngineFilterUtils
  let reportBody = formValues->Dict.copy
  ["start_time", "end_time"]->Array.forEach(key =>
    reportBody->Dict.set(key, formValues->getString(key, "")->toReconTimeString->JSON.Encode.string)
  )
  reportBody->Dict.delete("opt")
  reportBody
}

let getReportEventMetadata = (reportBody, ~reportEventType) =>
  {
    "report_type": reportEventType,
    "start_time": reportBody->getString("start_time", ""),
    "end_time": reportBody->getString("end_time", ""),
  }->Identity.genericTypeToJson

let flowConfigItemToObjMapper = (dict): flowConfig => {
  flow_config_id: dict->getString("flow_config_id", ""),
  name: dict->getString("name", ""),
}

// Match the pickers' inclusive calendar-day limits, including inherited form values.
let getReportDateRangeError = (~limit, values) => {
  let dates = values->getDictFromJsonObject
  let start = dates->getString("start_time", "")
  let end = dates->getString("end_time", "")
  let startDate = start->DayJs.getDayJsForString
  let endDate = end->DayJs.getDayJsForString
  if start->isEmptyString || end->isEmptyString || !startDate.isValid() || !endDate.isValid() {
    Some("Choose a valid start and end date.")
  } else if endDate.diff(start, "millisecond") < 0 {
    Some("End date must be after start date.")
  } else {
    let calendarDays = (endDate.format("YYYY-MM-DD")->DayJs.getDayJsForString).diff(
      startDate.format("YYYY-MM-DD"),
      "day",
    )
    calendarDays >= limit ||
      DateRangeUtils.getStartEndDiff(start, end) > limit->Int.toFloat *. 86400000. -. 1000.
      ? Some(`Choose a date range of ${limit->Int.toString} days or less.`)
      : None
  }
}
