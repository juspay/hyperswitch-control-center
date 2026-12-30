open APIUtils
open AlertOccurrencesEntity
open AlertOccurrencesHelper
open AlertOccurrencesTypes
open AlertOccurrencesUtils
open LogicUtils

@react.component
let make = (~id) => {
  open AlertsHelper
  let getURL = useGetURL()
  let fetchDetails = useGetMethod(~showErrorToast=false)
  let fetchRuleDetails = AlertRulesHooks.useAlertRuleDetails()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (occurrence, setOccurrence) = React.useState(_ => Dict.make()->itemToObjMapper)
  let (labels, setLabels) = React.useState(_ => [])
  let (rule, setRule) = React.useState(_ => Dict.make()->AlertRulesUtils.itemToObjMapper)

  let getOccurrence = async () => {
    try {
      let (occurrenceResponse, labelsResponse) = await Promise.all2((
        fetchDetails(
          getURL(
            ~entityName=V1(ALERTS),
            ~methodType=Get,
            ~alertsType=#ALERT_OCCURRENCE_DETAILS,
            ~id=Some(id),
          ),
        ),
        fetchDetails(
          getURL(
            ~entityName=V1(ALERTS),
            ~methodType=Get,
            ~alertsType=#ALERT_OCCURRENCE_LABELS,
            ~queryParameters=Some(`occurrence_id=${id}`),
          ),
        ),
      ))
      let fetchedOccurrence = occurrenceResponse->getDictFromJsonObject->itemToObjMapper
      let fetchedRule = await fetchRuleDetails(~id=fetchedOccurrence.ruleId)
      setOccurrence(_ => fetchedOccurrence)
      setLabels(_ => labelsResponse->occurrenceLabelsMapper)
      setRule(_ => fetchedRule)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | Exn.Error(e) =>
      setScreenState(_ =>
        e->getErrorCodeFromExn === "HE_02"
          ? PageLoaderWrapper.Custom
          : PageLoaderWrapper.Error(Exn.message(e)->Option.getOr("Failed to fetch occurrence"))
      )
    }
  }

  React.useEffect(() => {
    getOccurrence()->ignore
    None
  }, [id])

  <PageLoaderWrapper
    screenState customUI={<NoDataFound message="Occurrence not found" renderType={Painting} />}>
    <div className="flex flex-col gap-5">
      <div className="flex justify-between items-start gap-4">
        <div>
          <div className="flex items-center gap-3">
            <PageUtils.PageHeading title=rule.name customHeadingStyle="mb-2" />
            <Table.TableCell cell={occurrence->getCell(Severity)} textAlign=Table.Left />
          </div>
          <BreadCrumbNavigation
            path=[{title: "Occurrences", link: "/alerts-occurrences"}]
            currentPageTitle=occurrence.id
          />
        </div>
        <Button
          text="View rule"
          buttonType=Secondary
          onClick={_ =>
            RescriptReactRouter.push(
              GlobalVars.appendDashboardPath(~url=rule.id->AlertRulesUtils.getRulePath),
            )}
        />
      </div>
      <Card title="Details">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-x-6 gap-y-5">
          {[OccurrenceId, RuleId, Severity, CreatedAt]
          ->Array.map(colType =>
            <AlertDetailRow
              key={getHeading(colType).title}
              label={getHeading(colType).title}
              stacked=true
              cell={occurrence->getCell(colType)}
            />
          )
          ->React.array}
        </div>
      </Card>
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-5 items-start">
        <OccurrenceSummary occurrence rule />
        <OccurrenceLabels labels />
      </div>
      <OccurrenceMetricCard occurrence rule />
    </div>
  </PageLoaderWrapper>
}
