open AlertRulesUtils
open AlertRulesHelper
open LogicUtils

@react.component
let make = (~id) => {
  let fetchRuleDetails = AlertRulesHooks.useAlertRuleDetails()
  let authorization = AlertsHooks.useAlertsManageAccess()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (rule, setRule) = React.useState(_ => Dict.make()->itemToObjMapper)

  let getRuleDetails = async () => {
    try {
      let fetchedRule = await fetchRuleDetails(~id)
      setRule(_ => fetchedRule)
      setScreenState(_ =>
        fetchedRule.id->isNonEmptyString ? PageLoaderWrapper.Success : PageLoaderWrapper.Custom
      )
    } catch {
    | Exn.Error(e) =>
      setScreenState(_ =>
        e->getErrorCodeFromExn === "HE_02"
          ? PageLoaderWrapper.Custom
          : PageLoaderWrapper.Error(Exn.message(e)->Option.getOr("Failed to fetch alert rule"))
      )
    }
  }

  React.useEffect(() => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    getRuleDetails()->ignore
    None
  }, [id])

  let customUI = <NoDataFound message="Rule not found" renderType={Painting} />

  <PageLoaderWrapper screenState customUI>
    <div className="flex flex-col gap-5">
      <div className="flex justify-between items-start gap-4">
        <div>
          <PageUtils.PageHeading title=rule.name customHeadingStyle="mb-2" />
          <BreadCrumbNavigation
            path=[{title: "Rules", link: "/alerts-rules"}] currentPageTitle=rule.id
          />
        </div>
        <div className="flex items-center gap-3">
          <Table.TableCell cell={rule->AlertRulesEntity.getCell(RuleStatus)} textAlign=Table.Left />
          <ACLButton
            authorization
            text="Edit"
            buttonType=Secondary
            onClick={_ =>
              RescriptReactRouter.push(
                GlobalVars.appendDashboardPath(~url=`${id->getRulePath}/edit`),
              )}
          />
        </div>
      </div>
      <RuleSummary rule />
      <RuleMetricCard rule />
      <AlertsHelper.Card title="Occurrences">
        <AlertOccurrences ruleId=rule.id />
      </AlertsHelper.Card>
    </div>
  </PageLoaderWrapper>
}
