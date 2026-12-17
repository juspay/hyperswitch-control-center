open AlertOccurrencesTypes
open AlertsHelper
open LogicUtils

@react.component
let make = (~id) => {
  let fetchOccurrenceDetails = AlertOccurrencesHooks.useAlertOccurrenceDetails()
  let fetchLabels = AlertOccurrencesHooks.useAlertOccurrenceLabels()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (occurrence, setOccurrence) = React.useState(_ => None)
  let (labels, setLabels) = React.useState(_ => [])

  let getOccurrenceDetails = async () => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      let (fetchedOccurrence, fetchedLabels) = await Promise.all2((
        fetchOccurrenceDetails(~id),
        fetchLabels(~occurrenceId=id),
      ))
      setOccurrence(_ => Some(fetchedOccurrence))
      setLabels(_ => fetchedLabels)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | Exn.Error(e) =>
      let err = Exn.message(e)->Option.getOr("Failed to fetch alert occurrence")
      setScreenState(_ => err->String.includes("HE_02") ? PageLoaderWrapper.Custom : Error(err))
    }
  }

  React.useEffect(() => {
    getOccurrenceDetails()->ignore
    None
  }, [id])

  let customUI = <NoDataFound message="Occurrence not found" renderType={Painting} />

  <PageLoaderWrapper screenState customUI>
    {switch occurrence {
    | Some(occurrence) =>
      <div className="flex flex-col gap-5">
        <div>
          <PageUtils.PageHeading title=occurrence.id customHeadingStyle="mb-2" />
          <BreadCrumbNavigation
            path=[{title: "Occurrences", link: "/alerts-occurrences"}]
            currentPageTitle=occurrence.id
          />
        </div>
        <Card title="Details">
          <div className="flex flex-col">
            {[OccurrenceId, RuleId, Severity, Reason, Value, Threshold, CreatedAt]
            ->Array.map(colType =>
              <AlertDetailRow
                key={(colType->AlertOccurrencesEntity.getHeading).title}
                label={(colType->AlertOccurrencesEntity.getHeading).title}
                cell={occurrence->AlertOccurrencesEntity.getCell(colType)}
              />
            )
            ->React.array}
            <AlertDetailRow label="Description" cell={Text(occurrence.description)} />
          </div>
        </Card>
        <Card title="Labels">
          <RenderIf condition={labels->isEmptyArray}>
            <NoDataFound message="No labels on this occurrence" renderType={Painting} />
          </RenderIf>
          <div className="flex flex-col">
            {labels
            ->Array.map(label =>
              <AlertDetailRow key=label.key label=label.key cell={Text(label.value)} />
            )
            ->React.array}
          </div>
        </Card>
      </div>
    | None => React.null
    }}
  </PageLoaderWrapper>
}
