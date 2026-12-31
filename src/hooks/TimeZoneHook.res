type dateTimeString = {
  year: string,
  month: string,
  date: string,
  hour: string,
  minute: string,
  second: string,
}
type dateTimeFloat = {
  year: float,
  month: float,
  date: float,
  hour: float,
  minute: float,
  second: float,
}

let formatter = str => {
  let strLen = str->String.length
  strLen == 0 ? "00" : strLen == 1 ? `0${str}` : str
}

let dateTimeObjectToDate = (dateTimeObject: dateTimeFloat) => {
  Js.Date.makeWithYMDHMS(
    ~year=dateTimeObject.year,
    ~month=dateTimeObject.month -. 1.0,
    ~date=dateTimeObject.date,
    ~hours=dateTimeObject.hour,
    ~minutes=dateTimeObject.minute,
    ~seconds=dateTimeObject.second,
    (),
  )
}

let stringToFloat = element => {
  switch Float.fromString(element) {
  | Some(a) => a
  | _ => 0.0
  }
}

let dateTimeStringToDateTimeFloat = (dateTime: dateTimeString) => {
  {
    year: dateTime.year->stringToFloat,
    month: dateTime.month->stringToFloat,
    date: dateTime.date->stringToFloat,
    hour: dateTime.hour->stringToFloat,
    minute: dateTime.minute->stringToFloat,
    second: dateTime.second->stringToFloat,
  }
}

let formattedDateTimeFloat = (dateTime: dateTimeFloat, format: string) => {
  (dateTime->dateTimeObjectToDate->Date.toString->DayJs.getDayJsForString).format(format)
}

let formattedDateTimeString = (dateTime: dateTimeString, format: string) => {
  formattedDateTimeFloat(dateTime->dateTimeStringToDateTimeFloat, format)
}

let formattedISOString = (dateTimeIsoString: string, format: string) => {
  // 2021-08-29T18:30:00.000Z
  let tempTimeDateString = dateTimeIsoString->String.replace("Z", "")
  let tempTimeDate = tempTimeDateString->String.split("T")
  let time = tempTimeDate[1]
  let date = tempTimeDate[0]
  let dateComponents = date->Option.getOr("")->String.split("-")
  let timeComponents = time->Option.getOr("")->String.split(":")
  let dateTimeObject: dateTimeFloat = {
    year: dateComponents[0]->Option.getOr("")->stringToFloat,
    month: dateComponents[1]->Option.getOr("")->stringToFloat,
    date: dateComponents[2]->Option.getOr("")->stringToFloat,
    hour: timeComponents[0]->Option.getOr("")->stringToFloat,
    minute: timeComponents[1]->Option.getOr("")->stringToFloat,
    second: timeComponents[2]->Option.getOr("")->stringToFloat,
  }
  formattedDateTimeFloat(dateTimeObject, format)
}

let zonedPartsToDateTimeString = (parts: TimeZoneUtils.zonedParts): dateTimeString => {
  year: parts.year->Int.toString,
  month: parts.month->Int.toString->formatter,
  date: parts.date->Int.toString->formatter,
  hour: parts.hour->Int.toString->formatter,
  minute: parts.minute->Int.toString->formatter,
  second: parts.second->Int.toString->formatter,
}

let isoStringToZonedParts = (isoString, zone) => {
  let date = isoString->TimeZoneUtils.parseDate
  date->TimeZoneUtils.isValidDate
    ? date->TimeZoneUtils.getZonedParts(zone)
    : ({year: 0, month: 0, date: 0, hour: 0, minute: 0, second: 0}: TimeZoneUtils.zonedParts)
}

let useTimeZone = () => {
  let (zone, _setZone) = React.useContext(UserTimeZoneProvider.userTimeContext)
  zone
}

let useCustomTimeZoneToIsoString = () => {
  let zone = useTimeZone()

  React.useCallback((year, month, day, hours, minutes, seconds) => {
    let toInt = (value, ~default) =>
      value->LogicUtils.isEmptyString ? default : value->Int.fromString
    switch (
      year->toInt(~default=None),
      month->toInt(~default=None),
      day->toInt(~default=None),
      hours->toInt(~default=Some(0)),
      minutes->toInt(~default=Some(0)),
      seconds->toInt(~default=Some(0)),
    ) {
    | (Some(year), Some(month), Some(date), Some(hour), Some(minute), Some(second)) =>
      TimeZoneUtils.makeDateInZone(
        ~year,
        ~month,
        ~date,
        ~hour,
        ~minute,
        ~second,
        zone,
      )->Date.toISOString
    | _ => Js.Exn.raiseRangeError("Invalid time value")
    }
  }, [zone])
}

let useIsoStringToCustomTimeZone = () => {
  let zone = useTimeZone()

  React.useCallback(
    isoString => isoString->isoStringToZonedParts(zone)->zonedPartsToDateTimeString,
    [zone],
  )
}

let useIsoStringToCustomTimeZoneInFloat = () => {
  let zone = useTimeZone()

  React.useCallback(isoString =>
    isoString
    ->isoStringToZonedParts(zone)
    ->zonedPartsToDateTimeString
    ->dateTimeStringToDateTimeFloat
  , [zone])
}

let useGetTimeInCustomTimeZone = () => {
  let zone = useTimeZone()

  React.useCallback((format, ~includeTimeZone=false) => {
    let formattedDate = (zone->TimeZoneUtils.getZonedNow->DayJs.getDayJsForJsDate).format(format)
    includeTimeZone ? `${formattedDate} ${zone->TimeZoneUtils.getShortLabel}` : formattedDate
  }, [zone])
}
