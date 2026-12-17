open LogicUtils

@react.component
let make = (
  ~isResolved,
  ~startTime,
  ~endTime,
  ~filterValueJson,
  ~filterValue,
  ~registerRefetch,
) => {
  let fetchAlerts = AlertsHooks.useAlertsList()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (alertsData, setAlertsData) = React.useState(_ => [])
  let (totalCount, setTotalCount) = React.useState(_ => 0)
  let (filters, setFilters) = React.useState(_ => None)
  let title = isResolved ? "ResolvedAlerts" : "Alerts"
  let defaultPageDetail: LoadedTable.pageDetails = {offset: 0, resultsPerPage: 10}
  let (pageDetailDict, setPageDetails) = Recoil.useRecoilState(LoadedTable.table_pageDetails)
  let pageDetail = pageDetailDict->Dict.get(title)->Option.getOr(defaultPageDetail)
  let resultsPerPage = pageDetail.resultsPerPage
  let (offset, setOffset) = React.useState(_ => pageDetail.offset)

  let getAlerts = async () => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      let list = await fetchAlerts(
        ~limit=resultsPerPage,
        ~offset,
        ~startTime,
        ~endTime,
        ~filterValueJson,
        ~isResolved,
        ~onTotalCount=total => setTotalCount(_ => total),
      )

      if list->isEmptyArray && offset > 0 {
        setPageDetails(prev => {
          let currentPageDetail = prev->getValueFromDict(title, defaultPageDetail)
          let updatedPageDetails = prev->Dict.toArray->Dict.fromArray
          updatedPageDetails->Dict.set(title, {...currentPageDetail, offset: 0})
          updatedPageDetails
        })
        setOffset(_ => 0)
      } else if list->isNonEmptyArray {
        let padding = Array.make(~length=offset, Dict.make()->AlertsUtils.itemToObjMapper)
        setAlertsData(_ => padding->Array.concat(list))
        setScreenState(_ => PageLoaderWrapper.Success)
      } else {
        setAlertsData(_ => [])
        setScreenState(_ => PageLoaderWrapper.Custom)
      }
    } catch {
    | Exn.Error(e) =>
      setScreenState(_ => PageLoaderWrapper.Error(
        Exn.message(e)->Option.getOr("Failed to fetch alerts"),
      ))
    }
  }

  React.useEffect(() => {
    if filters->Option.isSome {
      setOffset(_ => 0)
    }
    setFilters(_ => Some(filterValue))
    None
  }, [filterValue])

  React.useEffect(() => {
    if filters->Option.isSome {
      getAlerts()->ignore
      registerRefetch(() => getAlerts()->ignore)
    }
    None
  }, (offset, filters, resultsPerPage))

  let customUI =
    <NoDataFound
      message={isResolved ? "No resolved alerts found" : "No alerts found"} renderType={Painting}
    />

  <PageLoaderWrapper screenState customUI>
    <LoadedTableWithCustomColumns
      title
      hideTitle=true
      actualData={alertsData->Array.map(Nullable.make)}
      entity=AlertsEntity.alertsEntity
      resultsPerPage
      totalResults=totalCount
      offset
      setOffset
      currentFetchCount={alertsData->Array.length}
      customColumnMapper={isResolved
        ? TableAtoms.resolvedAlertsMapDefaultCols
        : TableAtoms.alertsMapDefaultCols}
      defaultColumns={AlertsEntity.defaultColumns}
      showSerialNumber=false
      showSerialNumberInCustomizeColumns=false
      sortingBasedOnDisabled=false
      showAutoScroll=true
      isDraggable=true
      visitedRows={{getId: alert => alert.id, prefix_key: isResolved ? "resolved-alert" : "alert"}}
    />
  </PageLoaderWrapper>
}
