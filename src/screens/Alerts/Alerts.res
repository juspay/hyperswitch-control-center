open LogicUtils
open Typography
open AlertsUtils

@react.component
let make = () => {
  open HSAnalyticsUtils
  open AlertsFilters

  let fetchDictionary = AlertsHooks.useAlertsDictionary()
  let {filterValueJson, filterValue, updateExistingKeys, reset, setfilterKeys} = React.useContext(
    FilterContext.filterContext,
  )
  let showToast = ToastAdapter.useShowToast()
  let getURL = APIUtils.useGetURL()
  let updateDetails = APIUtils.useUpdateMethod(~showErrorToast=false)
  let isoStringToCustomTimeZone = TimeZoneHook.useIsoStringToCustomTimeZone()
  let (zone, _) = React.useContext(UserTimeZoneProvider.userTimeContext)

  let (alertsDictionary, setAlertsDictionary) = React.useState(_ =>
    Dict.make()->JSON.Encode.object->alertsDictionaryResponseMapper
  )
  let (alertsRefetch, setAlertsRefetch) = React.useState(() => () => ())
  let (resolvedRefetch, setResolvedRefetch) = React.useState(() => () => ())
  let (downloadButtonState, setDownloadButtonState) = React.useState(_ => Button.Normal)

  let defaultDate = HSwitchRemoteFilter.getDateFilteredObject(
    ~range=HSwitchRemoteFilter.last7DaysRange,
  )
  let startTime = filterValueJson->getString(startTimeFilterKey, defaultDate.start_time)
  let endTime = filterValueJson->getString(endTimeFilterKey, defaultDate.end_time)

  let getAlertsDictionary = async () => {
    try {
      let result = await fetchDictionary()
      setAlertsDictionary(_ => result)
      setfilterKeys(keys => keys->Array.map(key => key))
    } catch {
    | Exn.Error(_) => showToast(~message="Failed to fetch alerts dictionary", ~toastType=ToastError)
    }
  }

  React.useEffect(() => {
    getAlertsDictionary()->ignore
    None
  }, [])

  let refresh = () => {
    alertsRefetch()
    resolvedRefetch()
    getAlertsDictionary()->ignore
  }

  let downloadAlerts = async () => {
    try {
      setDownloadButtonState(_ => Button.Loading)
      let url = getURL(~entityName=V1(ALERTS), ~methodType=Post, ~alertsType=#ALERTS_LIST)
      let body = buildExportBody(~startTime, ~endTime, ~filterValueJson)
      let response = await updateDetails(url, body, Post)
      let alerts = response->getArrayFromJson([])
      if alerts->isNonEmptyArray {
        DownloadUtils.downloadTableAsCsv(
          ~csvHeaders=getAlertsCsvHeaders(~timeZone=TimeZoneData.getTimeZoneData(zone).title),
          ~rawData=alerts,
          ~tableItemToObjMapper=dict => dict,
          ~itemToCSVMapping=alert => alert->convertAlertCsvTimes(~isoStringToCustomTimeZone),
          ~fileName=getAlertsCsvFileName(~startTime, ~endTime),
          ~toast=(~message, ~toastType) => showToast(~message, ~toastType),
        )
      } else {
        showToast(~message="No alerts to download for this time range", ~toastType=ToastInfo)
      }
    } catch {
    | _ => showToast(~message="Failed to download alerts", ~toastType=ToastError)
    }
    setDownloadButtonState(_ => Button.Normal)
  }

  let filters = AlertsFilters.initialFilters(~dictionary=alertsDictionary)

  <div className="flex flex-col gap-4">
    <div className="flex justify-between items-center">
      <PageUtils.PageHeading
        title="Alerts" customHeadingStyle="mb-2" subTitle="Monitoring & Merchant Success alerts"
      />
      <div className="flex items-center gap-2">
        <Button
          text="Download"
          buttonType=Secondary
          buttonState=downloadButtonState
          leftIcon={CustomIcon(<Icon name="nd-download-down" size=14 />)}
          onClick={_ => downloadAlerts()->ignore}
        />
        <Button
          text="Refresh"
          buttonType=Secondary
          leftIcon={CustomIcon(<Icon name="sync" size=14 />)}
          onClick={_ => refresh()}
        />
      </div>
    </div>
    <Filter
      key="AlertsFilters"
      title="Alerts"
      defaultFilters={""->JSON.Encode.string}
      fixedFilters={initialFixedFilter()}
      requiredSearchFieldsList=[]
      localFilters=filters
      localOptions=[]
      remoteOptions=[]
      remoteFilters=filters
      autoApply=false
      defaultFilterKeys=[
        startTimeFilterKey,
        endTimeFilterKey,
        priorityFilterKey,
        stateFilterKey,
        orgIdFilterKey,
        merchantIdFilterKey,
        profileIdFilterKey,
        connectorFilterKey,
        paymentMethodFilterKey,
      ]
      updateUrlWith=updateExistingKeys
      clearFilters={() => reset()}
    />
    <div className="flex flex-col gap-2">
      <div className={`${heading.sm.semibold} text-nd_gray-800`}>
        {"Unresolved Alerts"->React.string}
      </div>
      <AlertsTable
        isResolved=false
        startTime
        endTime
        filterValueJson
        filterValue
        registerRefetch={fn => setAlertsRefetch(_ => fn)}
      />
    </div>
    <div className="flex flex-col gap-2 mt-3">
      <div className="flex justify-between items-center">
        <div className={`${heading.sm.semibold} text-nd_gray-800`}>
          {"Resolved Alerts"->React.string}
        </div>
        <PortalCapture key="ResolvedAlertsCustomizeColumn" name="ResolvedAlertsCustomizeColumn" />
      </div>
      <AlertsTable
        isResolved=true
        startTime
        endTime
        filterValueJson
        filterValue
        registerRefetch={fn => setResolvedRefetch(_ => fn)}
      />
    </div>
  </div>
}
