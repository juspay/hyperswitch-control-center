@react.component
let make = () => {
  open HSwitchUtils

  let url = RescriptReactRouter.useUrl()

  if SuperpositionUtils.isConfigured() {
    switch url.path->urlPath {
    | list{"specializations", ..._} => <SuperpositionSpecializations />
    | list{"audit-log", ..._} => <SuperpositionAuditLog />
    | _ => <SuperpositionFeatures />
    }
  } else {
    <NoDataFound message="Superposition configuration is missing" renderType=NotFound />
  }
}
