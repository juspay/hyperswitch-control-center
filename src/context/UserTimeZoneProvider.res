let defaultSetter = _ => ()

let userTimeContext = React.createContext((TimeZoneUtils.getActiveTimeZone(), defaultSetter))

module TimeZone = {
  let make = React.Context.provider(userTimeContext)
}

@react.component
let make = (~children) => {
  let (zone, setZoneBase) = React.useState(_ => TimeZoneUtils.getActiveTimeZone())
  let setZone = React.useCallback(value => {
    TimeZoneUtils.setActiveTimeZone(value)
    setZoneBase(_ => value)
  }, [setZoneBase])

  <TimeZone value=(zone, setZone)> children </TimeZone>
}
