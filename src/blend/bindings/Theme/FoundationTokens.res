type foundationThemeType

@module("@juspay/blend-design-system")
external foundationTheme: foundationThemeType = "FOUNDATION_THEME"

let defaultFoundationTokens = foundationTheme

let darkColorOverrides = [
  (
    "gray",
    [
      ("0", "#171A21"),
      ("25", "#1B1F27"),
      ("50", "#1F232C"),
      ("100", "#1C2029"),
      ("150", "#2A2F3A"),
      ("200", "#313744"),
      ("300", "#444B5A"),
      ("400", "#7D8596"),
      ("500", "#9AA2B3"),
      ("600", "#B4BBC8"),
      ("700", "#D5DAE3"),
      ("800", "#E4E8EE"),
      ("900", "#EEF1F5"),
      ("950", "#F3F5F8"),
      ("1000", "#FFFFFF"),
    ],
  ),
  ("primary", [("50", "#19263C"), ("100", "#1B2E4D"), ("200", "#1D3864")]),
  ("purple", [("50", "#291F3C"), ("100", "#35234D"), ("200", "#442764")]),
  ("orange", [("50", "#33231D"), ("100", "#452A1A"), ("200", "#5D3217")]),
  ("red", [("50", "#321C24"), ("100", "#451E25"), ("200", "#5B1F27")]),
  ("green", [("50", "#142F27"), ("100", "#123D2B"), ("200", "#104E2F")]),
  ("yellow", [("50", "#312C1D"), ("100", "#42381A"), ("200", "#584717")]),
]

let darkFoundationTokens: foundationThemeType = {
  open LogicUtils
  let tokens = foundationTheme->Identity.genericTypeToDictOfJson->Dict.copy
  let colors = tokens->getDictfromDict("colors")->Dict.copy
  darkColorOverrides->Array.forEach(((family, shades)) => {
    let palette = colors->getDictfromDict(family)->Dict.copy
    shades->Array.forEach(((shade, hex)) => palette->Dict.set(shade, hex->JSON.Encode.string))
    colors->Dict.set(family, palette->JSON.Encode.object)
  })
  tokens->Dict.set("colors", colors->JSON.Encode.object)
  let focusRing = family =>
    `0px 0px 0px 3px ${colors->getDictfromDict(family)->getString("200", "")}`->JSON.Encode.string
  let shadows = tokens->getDictfromDict("shadows")->Dict.copy
  shadows->Dict.set("focusPrimary", focusRing("primary"))
  shadows->Dict.set("focusError", focusRing("red"))
  tokens->Dict.set("shadows", shadows->JSON.Encode.object)
  tokens->JSON.Encode.object->Identity.jsonToAnyType
}

let darkComponentTokens = {
  let switchTokens = {"switchContainer": {"thumb": {"backgroundColor": "#FFFFFF"}}}
  {"SWITCH": {"sm": switchTokens, "lg": switchTokens}}->Identity.genericObjectOrRecordToJson
}
