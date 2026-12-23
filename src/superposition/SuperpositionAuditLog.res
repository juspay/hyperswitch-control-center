open LogicUtils
open SuperpositionHelper
open SuperpositionHooks

@react.component
let make = () => {
  let superpositionApi = useSuperpositionApi()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (auditLogs, setAuditLogs) = React.useState(_ => [])
  let (offset, setOffset) = React.useState(_ => 0)
  let (selectedLog, setSelectedLog) = React.useState(_ => None)

  let fetchAuditLogs = async () => {
    try {
      let auditLogs = await superpositionApi.listAuditLogs()
      setAuditLogs(_ => auditLogs)
      setScreenState(_ => auditLogs->isNonEmptyArray ? Success : Custom)
    } catch {
    | error =>
      setScreenState(_ => PageLoaderWrapper.Error(
        error->getExnMessage("Could not load the audit log"),
      ))
    }
  }

  React.useEffect(() => {
    fetchAuditLogs()->ignore
    None
  }, [])

  <div className="flex flex-col gap-4">
    <PageUtils.PageHeading
      title="Audit Log" subTitle="Changes to feature values for this profile."
    />
    <FixedScope />
    <PageLoaderWrapper
      screenState
      sectionHeight="h-40"
      customUI={<NewAnalyticsHelper.NoData height="h-40" message="No changes recorded yet." />}>
      <LoadedTable
        title="Superposition audit log"
        hideTitle=true
        actualData={auditLogs->Array.map(Nullable.make)}
        totalResults={auditLogs->Array.length}
        resultsPerPage=20
        offset
        setOffset
        currentFetchCount={auditLogs->Array.length}
        entity=SuperpositionTableEntity.auditEntity
        onEntityClick={log => setSelectedLog(_ => Some(log))}
        showResultsPerPageSelector=false
      />
    </PageLoaderWrapper>
    {selectedLog->mapOptionOrDefault(React.null, log =>
      <SuperpositionModals.AuditDetailModal
        showModal=true setShowModal={_ => setSelectedLog(_ => None)} log
      />
    )}
  </div>
}
