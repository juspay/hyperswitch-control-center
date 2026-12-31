@react.component
let make = () => {
  open Typography
  open HSAnalyticsUtils
  open RoutingAnalyticsUtils

  let {updateExistingKeys} = React.useContext(FilterContext.filterContext)
  let {updateAnalytcisEntity} = OMPSwitchHooks.useUserInfo()
  let {isCurrentMerchantPlatform} = OMPSwitchHooks.useOMPType()
  let {getResolvedUserInfo, checkUserEntity} = React.useContext(UserInfoProvider.defaultContext)
  let {analyticsEntity} = getResolvedUserInfo()
  let url = RescriptReactRouter.useUrl()
  let featureFlagAtom = HyperswitchAtom.featureFlagAtom
  let {isLiveMode, debitRouting} = featureFlagAtom->Recoil.useRecoilValueFromAtom
  let mixpanelEvent = MixpanelHook.useSendEvent()

  let dateDropDownTriggerMixpanelCallback = () => {
    mixpanelEvent(~eventName="routing_analytics_date_filter_opened")
  }
  let (tabIndex, setTabIndex) = React.useState(_ => url->getPageIndex)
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

  let handleTabChange = tabId => {
    setTabIndex(_ => tabId)
    let url = (getPageFromIndex(tabId) :> string)
    RescriptReactRouter.replace(GlobalVars.appendDashboardPath(~url))
  }

  let tabs: array<Tabs.tab> = if isLiveMode && !debitRouting {
    [
      {
        title: "Overall Routing",
        renderContent: () => <OverallRoutingAnalytics />,
      },
    ]
  } else {
    [
      {
        title: "Overall Routing",
        renderContent: () => <OverallRoutingAnalytics />,
      },
      {
        title: "Least Cost Routing",
        renderContent: () => <LeastCostRoutingAnalytics />,
      },
    ]
  }

  <div className="flex flex-col gap-2">
    <div className="flex items-center justify-between">
      <PageUtils.PageHeading
        title="Routing Analytics" customHeadingStyle={`${body.lg.semibold} !text-nd_gray-800`}
      />
      <TimeZoneSelector />
    </div>
    <HSAnalyticsUtils.PlatformAggregatedDataBanner />
    <div className="flex flex-row justify-end items-center 2xl:ml-4">
      <div className="2xl:-mr-2 -ml-6">
        <DynamicFilter
          title="RoutingAnalytics"
          initialFilters=[]
          options=[]
          popupFilterFields=[]
          initialFixedFilters={initialFixedFilterFields(
            null,
            ~events=dateDropDownTriggerMixpanelCallback,
          )}
          defaultFilterKeys=[startTimeFilterKey, endTimeFilterKey]
          tabNames=[]
          key="0"
          updateUrlWith=updateExistingKeys
          filterFieldsPortalName={filterFieldsPortalName}
          showCustomFilter=false
          refreshFilters=false
        />
      </div>
      <div className="mt-2">
        <OMPSwitchHelper.OMPViews
          views={OMPSwitchUtils.analyticsViewList(~checkUserEntity, ~isCurrentMerchantPlatform)}
          selectedEntity={analyticsEntity}
          onChange={updateAnalytcisEntity}
          entityMapper=UserInfoUtils.analyticsEntityMapper
          disabledDisplayName="Hyperswitch_test"
        />
      </div>
    </div>
    <Tabs initialIndex={tabIndex} tabs onTitleClick={tabId => handleTabChange(tabId)} />
  </div>
}
