let useThemeFromEvent = () => {
  let (eventTheme, setEventTheme) = React.useState(_ => None)

  React.useEffect(() => {
    let setEventThemeVal = (eventName, dict) => {
      if eventName === "AuthenticationDetails" {
        let payloadDict = dict->Dict.get("payload")->Option.flatMap(obj => obj->JSON.Decode.object)
        let theme =
          payloadDict->Option.mapOr("", finalDict => LogicUtils.getString(finalDict, "theme", ""))
        setEventTheme(_ => Some(theme))
      } else if eventName == "themeToggle" {
        let theme = LogicUtils.getString(dict, "payload", "")
        setEventTheme(_ => Some(theme))
      } else {
        Js.log2(`Event name is ${eventName}`, dict)
      }
    }

    let handleEventMessage = (ev: Dom.event) => {
      let optionalDict =
        ev->EmbeddedIframeUtils.isTrustedParentMessage ? HandlingEvents.getEventDict(ev) : None
      switch optionalDict {
      | Some(dict) => {
          let optionalEventName =
            dict->Dict.get("eventType")->Option.flatMap(obj => obj->JSON.Decode.string)
          switch optionalEventName {
          | Some(eventName) => setEventThemeVal(eventName, dict)
          | None => Js.log2("Event Data is not found", dict)
          }
        }

      | None => ()
      }
    }

    Window.addEventListener("message", handleEventMessage)
    Some(() => Window.removeEventListener("message", handleEventMessage))
  }, [])

  eventTheme
}
open LogicUtils

let hexColorRegex = %re("/^#([0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/")
let cssSizeRegex = %re("/^\d+(\.\d+)?(px|rem|em|%)$/")
let fontFamilyRegex = %re("/^[a-zA-Z0-9 ,'\"_-]+$/")

let parseThemeJson = (
  ~uiConfig: JSON.t,
  ~fallbackThemeConfig: HyperSwitchConfigTypes.customStylesTheme,
): HyperSwitchConfigTypes.customStylesTheme => {
  let dict = uiConfig->getDictFromJsonObject
  let settings = dict->getDictfromDict("settings")
  let url = dict->getDictfromDict("urls")
  let colorsConfig = settings->getDictfromDict("colors")
  let sidebarConfig = settings->getDictfromDict("sidebar")
  let typography = settings->getDictfromDict("typography")
  let borders = settings->getDictfromDict("borders")
  let spacing = settings->getDictfromDict("spacing")
  let colorsBtnPrimary = settings->getDictfromDict("buttons")->getDictfromDict("primary")
  let colorsBtnSecondary = settings->getDictfromDict("buttons")->getDictfromDict("secondary")
  let {settings: defaultSettings, _} = fallbackThemeConfig
  let getValidString = (dict, key, default, ~regex) => {
    let value = dict->getString(key, default)
    RegExp.test(regex, value) ? value : default
  }
  let getColor = (dict, key, default) => dict->getValidString(key, default, ~regex=hexColorRegex)
  let getSize = (dict, key, default) => dict->getValidString(key, default, ~regex=cssSizeRegex)
  let getFontFamily = (dict, key, default) =>
    dict->getValidString(key, default, ~regex=fontFamilyRegex)
  {
    settings: {
      colors: {
        primary: colorsConfig->getColor("primary", defaultSettings.colors.primary),
        secondary: colorsConfig->getColor("secondary", defaultSettings.colors.secondary),
        background: colorsConfig->getColor("background", defaultSettings.colors.background),
      },
      sidebar: {
        primary: sidebarConfig->getColor("primary", defaultSettings.sidebar.primary),
        textColor: sidebarConfig->getColor("textColor", defaultSettings.sidebar.textColor),
        textColorPrimary: sidebarConfig->getColor(
          "textColorPrimary",
          defaultSettings.sidebar.textColorPrimary,
        ),
      },
      typography: {
        fontFamily: typography->getFontFamily("fontFamily", defaultSettings.typography.fontFamily),
        fontSize: typography->getSize("fontSize", defaultSettings.typography.fontSize),
        headingFontSize: typography->getSize(
          "headingFontSize",
          defaultSettings.typography.headingFontSize,
        ),
        textColor: typography->getColor("textColor", defaultSettings.typography.textColor),
        linkColor: typography->getColor("linkColor", defaultSettings.typography.linkColor),
        linkHoverColor: typography->getColor(
          "linkHoverColor",
          defaultSettings.typography.linkHoverColor,
        ),
      },
      buttons: {
        primary: {
          backgroundColor: colorsBtnPrimary->getColor(
            "backgroundColor",
            defaultSettings.buttons.primary.backgroundColor,
          ),
          textColor: colorsBtnPrimary->getColor(
            "textColor",
            defaultSettings.buttons.primary.textColor,
          ),
          hoverBackgroundColor: colorsBtnPrimary->getColor(
            "hoverBackgroundColor",
            defaultSettings.buttons.primary.hoverBackgroundColor,
          ),
        },
        secondary: {
          backgroundColor: colorsBtnSecondary->getColor(
            "backgroundColor",
            defaultSettings.buttons.secondary.backgroundColor,
          ),
          textColor: colorsBtnSecondary->getColor(
            "textColor",
            defaultSettings.buttons.secondary.textColor,
          ),
          hoverBackgroundColor: colorsBtnSecondary->getColor(
            "hoverBackgroundColor",
            defaultSettings.buttons.secondary.hoverBackgroundColor,
          ),
        },
      },
      borders: {
        defaultRadius: borders->getSize("defaultRadius", defaultSettings.borders.defaultRadius),
        borderColor: borders->getColor("borderColor", defaultSettings.borders.borderColor),
      },
      spacing: {
        padding: spacing->getSize("padding", defaultSettings.spacing.padding),
        margin: spacing->getSize("margin", defaultSettings.spacing.margin),
      },
    },
    urls: {
      faviconUrl: url->getOptionString("faviconUrl"),
      logoUrl: url->getOptionString("logoUrl"),
    },
  }
}

@module("react-dom") external flushSync: (unit => unit) => unit = "flushSync"

type pointerPosition = {clientX: float, clientY: float}

let useCircularThemeTransition = () => {
  let lastPointer = React.useRef({clientX: 0., clientY: 0.})

  React.useEffect(() => {
    let handler = (ev: pointerPosition) =>
      lastPointer.current = {clientX: ev.clientX, clientY: ev.clientY}
    Window.addEventListener("pointerdown", handler)
    Some(() => Window.removeEventListener("pointerdown", handler))
  }, [])

  React.useCallback(applyTheme => {
    let apply = () => flushSync(applyTheme)
    if Document.ViewTransition.isSupported() {
      let {clientX, clientY} = lastPointer.current
      let width = Window.innerWidth->Int.toFloat
      let height = Window.innerHeight->Int.toFloat
      let radius = Math.hypot(
        Math.max(clientX, width -. clientX),
        Math.max(clientY, height -. clientY),
      )
      let origin = `at ${clientX->Float.toString}px ${clientY->Float.toString}px`
      let transition = Webapi.Dom.document->Document.ViewTransition.start(apply)
      transition.ready
      ->Promise.thenResolve(() =>
        Webapi.Dom.document
        ->Webapi.Dom.Document.documentElement
        ->Webapi.Dom.Element.animate(
          {"clipPath": [`circle(0px ${origin})`, `circle(${radius->Float.toString}px ${origin})`]},
          {
            "duration": 450,
            "easing": "ease-in-out",
            "pseudoElement": "::view-transition-new(root)",
          },
        )
        ->ignore
      )
      ->ignore
    } else {
      apply()
    }
  }, [])
}
