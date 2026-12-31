type zonedParts = {
  year: int,
  month: int,
  date: int,
  hour: int,
  minute: int,
  second: int,
}

type timeZoneOption = {
  value: string,
  label: string,
}

let utcTimeZone = "UTC"
let autoTimeZone = "auto"
let storageKey = "hs_timezone"

let supportedTimeZones = [
  {value: "UTC", label: "UTC"},
  {value: "Asia/Kolkata", label: "India"},
  {value: "America/New_York", label: "US Eastern"},
  {value: "America/Los_Angeles", label: "US Pacific"},
  {value: "Europe/London", label: "United Kingdom"},
  {value: "Asia/Singapore", label: "Singapore"},
]

let fallbackShortLabels = Dict.fromArray([("Asia/Singapore", "SGT")])

let isValidTimeZone = zone =>
  try {
    let _ = Intl.DateTimeFormat.makeWithLocaleAndOptions("en-US", {"timeZone": zone})
    zone->LogicUtils.isNonEmptyString
  } catch {
  | _ => false
  }

let getBrowserTimeZone = () =>
  try {
    let zone = Window.dateTimeFormat().resolvedOptions().timeZone
    zone->isValidTimeZone ? zone : utcTimeZone
  } catch {
  | _ => utcTimeZone
  }

let formatterCache: Dict.t<Intl.DateTimeFormat.t> = Dict.make()

let getCachedFormatter = (key, makeFormatter) =>
  switch formatterCache->Dict.get(key) {
  | Some(formatter) => formatter
  | None => {
      let formatter = makeFormatter()
      formatterCache->Dict.set(key, formatter)
      formatter
    }
  }

let getPartsFormatter = zone =>
  getCachedFormatter(`parts:${zone}`, () =>
    Intl.DateTimeFormat.makeWithLocaleAndOptions(
      "en-US",
      {
        "timeZone": zone,
        "hourCycle": "h23",
        "year": "numeric",
        "month": "2-digit",
        "day": "2-digit",
        "hour": "2-digit",
        "minute": "2-digit",
        "second": "2-digit",
      },
    )
  )

let getNameFormatter = (zone, locale) =>
  getCachedFormatter(`name:${locale}:${zone}`, () =>
    Intl.DateTimeFormat.makeWithLocaleAndOptions(
      locale,
      {"timeZone": zone, "timeZoneName": "short"},
    )
  )

let isValidDate = date => !(date->Date.getTime->Float.isNaN)

let parseDate = value => {
  let isZoneless = %re("/^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}(:\d{2}(\.\d+)?)?$/")->RegExp.test(value)
  isZoneless ? `${value->String.replace(" ", "T")}Z`->Date.fromString : value->Date.fromString
}

let getZonedParts = (date, zone) => {
  let parts = getPartsFormatter(zone)->Intl.DateTimeFormat.formatToParts(date)
  let getPart = key =>
    parts
    ->Array.find(part => part["type"] === key)
    ->Option.flatMap(part => part["value"]->Int.fromString)
    ->Option.getOr(0)
  {
    year: getPart("year"),
    month: getPart("month"),
    date: getPart("day"),
    hour: mod(getPart("hour"), 24),
    minute: getPart("minute"),
    second: getPart("second"),
  }
}

let getOffsetMinutes = (date, zone) => {
  let {year, month, date: day, hour, minute, second} = date->getZonedParts(zone)
  let wallClockAsUtc = Date.UTC.makeWithYMDHMS(
    ~year,
    ~month=month - 1,
    ~date=day,
    ~hours=hour,
    ~minutes=minute,
    ~seconds=second,
  )
  let wholeSeconds = Math.floor(date->Date.getTime /. 1000.0) *. 1000.0
  Math.round((wallClockAsUtc -. wholeSeconds) /. 60000.0)->Float.toInt
}

let makeDateInZone = (~year, ~month, ~date, ~hour, ~minute, ~second, ~millisecond=0, zone) => {
  let wallClockAsUtc =
    Date.UTC.makeWithYMDHMS(
      ~year,
      ~month=month - 1,
      ~date,
      ~hours=hour,
      ~minutes=minute,
      ~seconds=second,
    ) +.
    millisecond->Int.toFloat
  let toUtc = offset => wallClockAsUtc -. offset->Int.toFloat *. 60000.0
  let firstGuess = wallClockAsUtc->Date.fromTime->getOffsetMinutes(zone)->toUtc
  firstGuess->Date.fromTime->getOffsetMinutes(zone)->toUtc->Date.fromTime
}

let toZonedLocalDate = (date, zone) => {
  let {year, month, date: day, hour, minute, second} = date->getZonedParts(zone)
  let localDate = Date.makeWithYMDHMS(
    ~year,
    ~month=month - 1,
    ~date=day,
    ~hours=hour,
    ~minutes=minute,
    ~seconds=second,
  )
  localDate->Date.setMilliseconds(date->Date.getMilliseconds)
  localDate
}

let fromZonedLocalDate = (localDate, zone) =>
  makeDateInZone(
    ~year=localDate->Date.getFullYear,
    ~month=localDate->Date.getMonth + 1,
    ~date=localDate->Date.getDate,
    ~hour=localDate->Date.getHours,
    ~minute=localDate->Date.getMinutes,
    ~second=localDate->Date.getSeconds,
    ~millisecond=localDate->Date.getMilliseconds,
    zone,
  )

let getZonedNow = zone => Date.make()->toZonedLocalDate(zone)

let getRangeInZone = ((startDate, endDate), zone) => (
  startDate->fromZonedLocalDate(zone),
  endDate->fromZonedLocalDate(zone),
)

let getOffsetLabel = (zone, ~date=Date.make()) => {
  let date = date->isValidDate ? date : Date.make()
  let offset = date->getOffsetMinutes(zone)
  let absOffset = offset->Math.Int.abs
  let pad = value => value->Int.toString->String.padStart(2, "0")
  `UTC${offset < 0 ? "-" : "+"}${pad(absOffset / 60)}:${pad(mod(absOffset, 60))}`
}

let getShortLabel = (zone, ~date=Date.make()) => {
  let date = date->isValidDate ? date : Date.make()
  let isOffsetName = name => name->String.startsWith("GMT+") || name->String.startsWith("GMT-")
  let localeName = ["en-US", "en-GB", "en-IN"]->Array.findMap(locale =>
    try {
      getNameFormatter(zone, locale)
      ->Intl.DateTimeFormat.formatToParts(date)
      ->Array.find(part => part["type"] === "timeZoneName")
      ->Option.map(part => part["value"])
      ->Option.filter(name => !isOffsetName(name))
    } catch {
    | _ => None
    }
  )
  switch localeName {
  | Some(name) => name
  | None => fallbackShortLabels->Dict.get(zone)->Option.getOr(getOffsetLabel(zone, ~date))
  }
}

let getStoredTimeZone = () =>
  try {
    LocalStorage.getItem(storageKey)->Nullable.toOption->Option.getOr(autoTimeZone)
  } catch {
  | _ => autoTimeZone
  }

let storeTimeZone = selection =>
  try {
    LocalStorage.setItem(storageKey, selection)
  } catch {
  | _ => ()
  }

let resolveTimeZone = selection =>
  selection !== autoTimeZone && selection->isValidTimeZone ? selection : getBrowserTimeZone()

let activeTimeZone = ref(getBrowserTimeZone())

let getActiveTimeZone = () => activeTimeZone.contents

let setActiveTimeZone = zone => activeTimeZone := zone

let formatInZone = (date, zone, format) =>
  (date->toZonedLocalDate(zone)->DayJs.getDayJsForJsDate).format(format)

let getZonedTodayStart = zone => {
  let {year, month, date} = Date.make()->getZonedParts(zone)
  makeDateInZone(~year, ~month, ~date, ~hour=0, ~minute=0, ~second=0, zone)
}

let getActiveZonedNow = () => getActiveTimeZone()->getZonedNow

let toActiveZoneDayJs = value =>
  value->parseDate->toZonedLocalDate(getActiveTimeZone())->DayJs.getDayJsForJsDate

let selectorEnabled = ref(false)

let setSelectorEnabled = isEnabled => selectorEnabled := isEnabled

let formatForExport = value => {
  let date = value->parseDate
  if selectorEnabled.contents && date->isValidDate {
    let zone = getActiveTimeZone()
    `${date->formatInZone(zone, "YYYY-MM-DD HH:mm:ss")} ${zone->getShortLabel(~date)}`
  } else {
    value
  }
}

let shiftToActiveZone = date =>
  Date.fromTime(
    date->Date.getTime +. date->getOffsetMinutes(getActiveTimeZone())->Int.toFloat *. 60000.0,
  )

let formatInActiveZone = (value, format) =>
  value->parseDate->formatInZone(getActiveTimeZone(), format)
