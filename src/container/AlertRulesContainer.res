@react.component
let make = () => {
  let url = RescriptReactRouter.useUrl()
  let {userHasAccess} = GroupACLHooks.useUserGroupACLHook()

  switch url.path->HSwitchUtils.urlPath {
  | list{"alerts-rules", ...remainingPath} =>
    <EntityScaffold
      entityName="AlertRules"
      remainingPath
      access={userHasAccess(~groupAccess=AlertsView)}
      renderList={() => <AlertRules />}
      renderNewForm={() => <CreateAlertRule />}
      renderShow={(_, _) => <NotFoundPage />}
    />
  | _ => <NotFoundPage />
  }
}
