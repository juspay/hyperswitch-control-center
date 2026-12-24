@react.component
let make = () => {
  let url = RescriptReactRouter.useUrl()
  let {devAlerts, devAlertRules} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {userHasAccess} = GroupACLHooks.useUserGroupACLHook()
  let alertsViewAccess = userHasAccess(~groupAccess=AlertsView)

  switch url.path->HSwitchUtils.urlPath {
  | list{"alerts-business-insights", ...remainingPath} =>
    <AccessControl isEnabled=devAlerts authorization=alertsViewAccess>
      <FilterContext key="Alerts" index="Alerts">
        <EntityScaffold
          entityName="Alerts"
          remainingPath
          access=alertsViewAccess
          renderList={() => <Alerts />}
          renderShow={(id, _) => <ShowAlert id={id->decodeURIComponent} />}
        />
      </FilterContext>
    </AccessControl>
  | list{"alerts-rules", ...remainingPath} =>
    <AccessControl isEnabled={devAlerts && devAlertRules} authorization=alertsViewAccess>
      <EntityScaffold
        entityName="AlertRules"
        remainingPath
        access=alertsViewAccess
        renderList={() => <AlertRules />}
        renderNewForm={() => <CreateAlertRule />}
        renderShow={(id, key) =>
          switch key {
          | Some("edit") => <EditAlertRule id={id->decodeURIComponent} />
          | _ => <ShowAlertRule id={id->decodeURIComponent} />
          }}
      />
    </AccessControl>
  | list{"alerts-occurrences", ...remainingPath} =>
    <AccessControl isEnabled={devAlerts && devAlertRules} authorization=alertsViewAccess>
      <EntityScaffold
        entityName="AlertOccurrences"
        remainingPath
        access=alertsViewAccess
        renderList={() => <AlertOccurrences />}
        renderShow={(id, _) => <ShowAlertOccurrence id={id->decodeURIComponent} />}
      />
    </AccessControl>
  | list{"unauthorized"} => <UnauthorizedPage />
  | _ => <NotFoundPage />
  }
}
