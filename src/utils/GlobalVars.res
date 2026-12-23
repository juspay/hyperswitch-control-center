@val external appVersion: string = "appVersion"

type appName = [
  | #hyperswitch
]

type appEnv = [#production | #sandbox | #integration | #development]

let isLocalhost =
  Window.Location.hostname === "localhost" || Window.Location.hostname === "127.0.0.1"

let dashboardPrefix = if Window.Location.pathName->String.includes("embedded") {
  "embedded"
} else {
  "dashboard"
}

let dashboardBasePath = Some(`/${dashboardPrefix}`)

let appendTrailingSlash = url => {
  url->String.startsWith("/") ? url : `/${url}`
}

let isPathWithinDashboard = (~path, ~dashboardBaseUrl) => {
  let resolvedUrl = Window.URL.make(path, Window.Location.origin)
  let resolvedPath = resolvedUrl->Window.URL.pathname
  resolvedUrl->Window.URL.origin === Window.Location.origin &&
    (resolvedPath === dashboardBaseUrl || resolvedPath->String.startsWith(`${dashboardBaseUrl}/`))
}

let appendDashboardPath = (~url) => {
  switch dashboardBasePath {
  | Some(dashboardBaseUrl) => {
      let path = `${dashboardBaseUrl}${url->appendTrailingSlash}`
      url->LogicUtils.isNonEmptyString && isPathWithinDashboard(~path, ~dashboardBaseUrl)
        ? path
        : dashboardBaseUrl
    }
  | None => url
  }
}

let extractModulePath = (~path: list<string>, ~query="", ~end) => {
  open LogicUtils
  let currentPathList = path->List.toArray
  let slicedPath = currentPathList->Array.slice(~start=0, ~end)
  let pathString = slicedPath->Array.joinWith("/")->appendTrailingSlash

  switch query->getNonEmptyString {
  | Some(q) => `${pathString}?${q}`
  | None => pathString
  }
}

type usHostType = [#Live | #Sandbox | #Integ]
type euHostType = [#Live]
type hostType = US(usHostType) | EU(euHostType) | Local

let hostName = Window.Location.hostname

let hostType = switch hostName {
| "live.hyperswitch.io" => US(#Live)
| "app.hyperswitch.io" => US(#Sandbox)
| "integ.hyperswitch.io" => US(#Integ)
| "eu.hyperswitch.io" => EU(#Live)
| _ => Local
}

let getEnvironment = hostType =>
  switch hostType {
  | US(#Live) => "production"
  | US(#Sandbox) => "sandbox"
  | US(#Integ) => "integ"
  | EU(#Live) => "production_eu"
  | Local => "localhost"
  }
let getHostUrlWithBasePath = `${Window.Location.origin}${appendDashboardPath(~url="")}`

let getHostUrl = Window.Location.origin

let playgroundUserEmail = "dummyuser@dummymerchant.com"
let playgroundUserPassword = "Dummy@1234"

let maximumRecoveryCodes = 8

let supportEmail = "support.global@juspay.io"
let supportMailtoUrl = `mailto:${supportEmail}`
