open ReactFinalForm
open LogicUtils
open DateRangePickerAdapter

external mouseTargetToElement: {..} => Dom.element = "%identity"

let isPickerOpeningClick = (ev: ReactEvent.Mouse.t) => {
  open Webapi.Dom
  let container = ev->ReactEvent.Mouse.currentTarget->mouseTargetToElement
  ev
  ->ReactEvent.Mouse.target
  ->mouseTargetToElement
  ->Element.closest(`[aria-haspopup="dialog"]`)
  ->Option.filter(trigger => container->Element.contains(~child=trigger))
  ->Option.mapOr(false, trigger =>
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
  let startInput = useField(startKey).input
  let endInput = useField(endKey).input
  let blendValue = switch (
    startInput.value->getStringFromJson("")->getNonEmptyString,
    endInput.value->getStringFromJson("")->getNonEmptyString,
  ) {
  | (Some(start), Some(end)) =>
    Some(
      (
        {
          startDate: start->Date.fromString,
          endDate: Some(end->Date.fromString),
        }: DateRangePickerBinding.dateRange
      ),
    )
  | _ => None
  }

  let handleChange = React.useCallback((range: DateRangePickerBinding.dateRange) => {
    let endDate = range.endDate->Option.getOr(range.startDate)
    startInput.onChange(formatIsoToFormat(range.startDate, format)->Identity.stringToFormReactEvent)
    endInput.onChange(formatIsoToFormat(endDate, format)->Identity.stringToFormReactEvent)
  }, (startInput.onChange, endInput.onChange, format))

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

  let customPresets =
    predefinedDays
    ->filterPresetsByLimit(dateRangeLimit)
    ->Array.map(day => toBlendPreset(day, ~disableFutureDates, ~disablePastDates))

  let (minDate, maxDate) = allowedRangeBounds(allowedDateRange)

  let formatConfig = showTime ? None : Some({DateRangePickerBinding.includeTime: false})

  let onClick = events->Option.map(fn => ev =>
    if isPickerOpeningClick(ev) {
      fn()
    })

  <div className="contents" ?onClick>
    <DateRangePickerBinding
      value=?blendValue
      onChange=handleChange
      onPresetSelection=handlePresetSelection
      showDateTimePicker=showTime
      isDisabled=disable
      disableFutureDates
      disablePastDates
      customPresets
      maxRangeDays=?{dateRangeLimit->toMaxRangeDays}
      ?minDate
      ?maxDate
      ?formatConfig
    />
  </div>
}
