open DateRangePickerAdapter

let isPickerOpeningClick = (ev: ReactEvent.Mouse.t) => {
  open Webapi.Dom
  let container = ev->ReactEvent.Mouse.currentTarget->Identity.genericObjectToDomElement
  ev
  ->ReactEvent.Mouse.target
  ->Identity.genericObjectToDomElement
  ->Element.closest(`[aria-haspopup="dialog"]`)
  ->Option.filter(trigger => container->Element.contains(~child=trigger))
  ->LogicUtils.mapOptionOrDefault(false, trigger =>
    trigger->Element.getAttribute("aria-expanded") == Some("false") &&
      trigger->Element.getAttribute("aria-disabled") != Some("true")
  )
}

@react.component
let make = (
  ~startKey: string,
  ~endKey: string,
  ~showTime=false,
  ~disable=false,
  ~disablePastDates=true,
  ~disableFutureDates=false,
  ~predefinedDays: array<DateRangeUtils.customDateRange>=[],
  ~format="YYYY-MM-DDTHH:mm:ss.SSS[Z]",
  ~dateRangeLimit: option<int>=?,
  ~allowedDateRange: option<Calendar.dateObj>=?,
  ~events: option<unit => unit>=?,
) => {
  let handlePresetSelection = React.useCallback(
    (data: DateRangePickerBinding.presetSelectionData) => {
      let {startDate, endDate} = data.dateRange
      DateRangePresetUtils.savePresetSelection({
        startKey,
        endKey,
        preset: data.preset,
        startTime: formatIsoToFormat(startDate, format),
        endTime: formatIsoToFormat(endDate->Option.getOr(startDate), format),
      })
    },
    (startKey, endKey, format),
  )

  let onClick = events->Option.map(fn => ev =>
    if isPickerOpeningClick(ev) {
      fn()
    })

  <div className="contents" ?onClick>
    <DateRangePickerAdapter
      startKey
      endKey
      showTime
      disable
      disablePastDates
      disableFutureDates
      predefinedDays
      format
      ?dateRangeLimit
      ?allowedDateRange
      onPresetSelection=handlePresetSelection
    />
  </div>
}
