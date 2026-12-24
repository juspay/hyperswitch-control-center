open LogicUtils
open SuperpositionTypes
open SuperpositionHelper
open SuperpositionHooks

let initialPagination = {loadedPages: 0, totalPages: 0, totalItems: 0, skippedCount: 0}

@react.component
let make = () => {
  let superpositionApi = useSuperpositionApi()
  let showToast = ToastAdapter.useShowToast()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (auditLogs, setAuditLogs) = React.useState(_ => [])
  let (pagination, setPagination) = React.useState(_ => initialPagination)
  let (isFetchingMore, setIsFetchingMore) = React.useState(_ => false)
  let isFetchingRef = React.useRef(false)
  let (offset, setOffset) = React.useState(_ => 0)
  let (selectedLog, setSelectedLog) = React.useState(_ => None)

  let hasMorePages = pagination.loadedPages < pagination.totalPages
  let totalResults = hasMorePages
    ? pagination.totalItems - pagination.skippedCount
    : auditLogs->Array.length

  let fetchAuditLogs = async (~page) => {
    isFetchingRef.current = true
    setIsFetchingMore(_ => page > 1)
    try {
      let auditLogPage = await superpositionApi.listAuditLogs(~page)
      setAuditLogs(prev => prev->Array.concat(auditLogPage.auditLogs))
      setPagination(prev => {
        loadedPages: page,
        totalPages: auditLogPage.totalPages,
        totalItems: auditLogPage.totalItems,
        skippedCount: prev.skippedCount + auditLogPage.skippedCount,
      })
      if page == 1 {
        let hasAuditLogs = auditLogPage.auditLogs->isNonEmptyArray || page < auditLogPage.totalPages
        setScreenState(_ => hasAuditLogs ? Success : Custom)
      }
    } catch {
    | error => {
        let message = error->getExnMessage("Could not load the audit log")
        if page == 1 {
          setScreenState(_ => PageLoaderWrapper.Error(message))
        } else {
          showToast(~message, ~toastType=ToastError)
          setPagination(prev => {...prev, totalPages: prev.loadedPages})
        }
      }
    }
    isFetchingRef.current = false
    setIsFetchingMore(_ => false)
  }

  let fetchNextPage = () =>
    if !isFetchingRef.current && hasMorePages {
      fetchAuditLogs(~page=pagination.loadedPages + 1)->ignore
    }

  React.useEffect(() => {
    fetchAuditLogs(~page=1)->ignore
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
        totalResults
        resultsPerPage=20
        offset
        setOffset
        currentFetchCount={auditLogs->Array.length}
        handleRefetch=fetchNextPage
        tableDataLoading=isFetchingMore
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
