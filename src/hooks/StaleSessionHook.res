open LogicUtils

let useReloadOnSessionChange = (~isEnabled) => {
  React.useEffect(() => {
    if isEnabled {
      let handleStorage = (ev: Window.storageEvent) => {
        let isSessionKey =
          ev.key
          ->getOptionalFromNullable
          ->mapOptionOrDefault(true, key => key === AuthUtils.userInfoStorageKey)
        if isSessionKey {
          RescriptReactRouter.dangerouslyGetInitialUrl().path
          ->OMPSwitchUtils.getPathAfterSwitch
          ->Window.Location.replace
        }
      }

      Window.addEventListener("storage", handleStorage)

      Some(() => Window.removeEventListener("storage", handleStorage))
    } else {
      None
    }
  }, [isEnabled])
}
