open Typography

@react.component
let make = (~customStyle="") => {
  let {devTimezoneSelector} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let mixpanelEvent = MixpanelHook.useSendEvent()
  let zone = TimeZoneHook.useTimeZone()
  let selection = TimeZoneUtils.getStoredTimeZone()
  let browserTimeZone = TimeZoneUtils.getBrowserTimeZone()
  let zoneLabel =
    zone === TimeZoneUtils.utcTimeZone
      ? "UTC"
      : `${zone->TimeZoneUtils.getShortLabel} (${zone->TimeZoneUtils.getOffsetLabel})`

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
    <div className={`shrink-0 ${customStyle}`}>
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
          <ToolTip
            description={`Times on this page are shown in ${zone}`}
            toolTipFor={<div
              className={`flex items-center gap-2 h-9 px-3 rounded-lg border border-nd_gray-200 bg-white text-nd_gray-700 cursor-pointer hover:bg-nd_gray-50 whitespace-nowrap ${body.md.medium}`}>
              <Icon name="clock" size=14 className="text-nd_gray-500" />
              {zoneLabel->React.string}
              <Icon name="nd-angle-down" size=12 />
            </div>}
            toolTipPosition=Bottom
          />}
      />
    </div>
  </RenderIf>
}
