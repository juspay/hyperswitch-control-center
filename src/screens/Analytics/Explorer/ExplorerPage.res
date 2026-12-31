@react.component
let make = () => {
  open HSAnalyticsUtils
  let {updateExistingKeys} = React.useContext(FilterContext.filterContext)
  let {updateAnalytcisEntity} = OMPSwitchHooks.useUserInfo()
  let {isCurrentMerchantPlatform} = OMPSwitchHooks.useOMPType()
  let {getResolvedUserInfo, checkUserEntity} = React.useContext(UserInfoProvider.defaultContext)
  let {analyticsEntity} = getResolvedUserInfo()
  let setInitialFilters = HSwitchRemoteFilter.useSetInitialFilters(
    ~updateExistingKeys,
    ~startTimeFilterKey,
    ~endTimeFilterKey,
    ~origin="analytics",
    (),
  )
  React.useEffect(() => {
    setInitialFilters()
    None
  }, [])

  <div className="flex flex-col gap-4">
    <div className="flex flex-wrap items-start justify-between gap-4">
      <PageUtils.PageHeading
        title="Explorer"
        subTitle="Measure performance, segment results and filter data to understand what drives each metric."
      />
      <div className="flex items-center gap-2">
        <TimeZoneSelector customStyle="mt-2" />
        <DynamicFilter
          title="Explorer"
          initialFilters=[]
          options=[]
          popupFilterFields=[]
          initialFixedFilters={initialFixedFilterFields(JSON.Encode.null)}
          defaultFilterKeys=[startTimeFilterKey, endTimeFilterKey]
          tabNames=[]
          updateUrlWith=updateExistingKeys
          filterFieldsPortalName
          showCustomFilter=false
          filtersDisplayOption=false
          refreshFilters=false
        />
      </div>
      <Portal to="ExplorerOMPView">
        <OMPSwitchHelper.OMPViews
          views={OMPSwitchUtils.analyticsViewList(~checkUserEntity, ~isCurrentMerchantPlatform)}
          selectedEntity={analyticsEntity}
          onChange={updateAnalytcisEntity}
          entityMapper=UserInfoUtils.analyticsEntityMapper
        />
      </Portal>
    </div>
    <PlatformAggregatedDataBanner />
    <Explorer />
  </div>
}
