open Typography

@react.component
let make = (~customStyle="") => {
  let {devTimezoneSelector} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let mixpanelEvent = MixpanelHook.useSendEvent()
  let zone = TimeZoneHook.useTimeZone()
  let selection = TimeZoneUtils.getStoredTimeZone()
  let browserTimeZone = TimeZoneUtils.getBrowserTimeZone()

  let autoOption: SelectBox.dropdownOption = {
    label: `Auto (browser) · ${browserTimeZone}`,
    value: TimeZoneUtils.autoTimeZone,
  }
  let options = [autoOption]->Array.concat(
    TimeZoneUtils.supportedTimeZones->Array.map(({label, value}): SelectBox.dropdownOption => {
      label: value === TimeZoneUtils.utcTimeZone
        ? label
        : `${label} · ${value->TimeZoneUtils.getOffsetLabel}`,
      value,
    }),
  )

  let onChange = ev => {
    let value = ev->Identity.formReactEventToString
    if value->LogicUtils.isNonEmptyString && value !== selection {
      mixpanelEvent(
        ~eventName="timezone_changed",
        ~metadata=[
          ("from", selection->JSON.Encode.string),
          ("to", value->JSON.Encode.string),
        ]->LogicUtils.getJsonFromArrayOfJson,
      )
      TimeZoneUtils.storeTimeZone(value)
      Window.Location.reload()
    }
  }

  <RenderIf condition=devTimezoneSelector>
    <div
      className={`flex flex-wrap items-center justify-between gap-3 px-4 py-2 rounded-lg border border-nd_primary_blue-200 bg-nd_primary_blue-50 ${customStyle}`}>
      <div className={`flex items-center gap-2 text-nd_gray-700 ${body.md.medium}`}>
        <Icon name="info-circle-unfilled" size=14 />
        <span>
          {(
            zone === TimeZoneUtils.utcTimeZone
              ? "Times shown in UTC"
              : `Times shown in ${zone->TimeZoneUtils.getShortLabel} (${zone->TimeZoneUtils.getOffsetLabel}) · ${zone}`
          )->React.string}
        </span>
      </div>
      <SelectBox.BaseDropdown
        allowMultiSelect=false
        hideMultiSelectButtons=true
        buttonText="Change timezone"
        options
        input={
          name: "dashboardTimeZone",
          onBlur: _ => (),
          onFocus: _ => (),
          onChange,
          value: selection->JSON.Encode.string,
          checked: false,
        }
        searchable=false
        deselectDisable=true
        baseComponentMethod={_isOpen =>
          <div
            className={`flex items-center gap-1 cursor-pointer text-nd_primary_blue-500 ${body.md.semibold}`}>
            {"Change"->React.string}
            <Icon name="nd-angle-down" size=12 />
          </div>}
      />
    </div>
  </RenderIf>
}
