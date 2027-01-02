@react.component
let make = () => {
  open APIUtils
  open HSwitchRemoteFilter
  open LogicUtils
  open PayoutsUtils
  let getURL = useGetURL()
  let updateDetails = useUpdateMethod()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (payoutData, setPayoutsData) = React.useState(_ => [])
  let (totalCount, setTotalCount) = React.useState(_ => 0)
  let (searchText, setSearchText) = React.useState(_ => "")
  let (filters, setFilters) = React.useState(_ => None)
  let (transactionViewStatuses, setTransactionViewStatuses) = React.useState(_ => [])
  let defaultValue: LoadedTable.pageDetails = {offset: 0, resultsPerPage: 20}
  let pageDetailDict = Recoil.useRecoilValueFromAtom(LoadedTable.table_pageDetails)
  let pageDetail = pageDetailDict->Dict.get("Payouts")->Option.getOr(defaultValue)
  let (offset, setOffset) = React.useState(_ => pageDetail.offset)
  let {generateReport, email, transactionView} =
    HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {updateTransactionEntity} = OMPSwitchHooks.useUserInfo()
  let {getCommonSessionDetails, getResolvedUserInfo, checkUserEntity} = React.useContext(
    UserInfoProvider.defaultContext,
  )
  let {transactionEntity} = getResolvedUserInfo()
  let {orgId, merchantId} = getCommonSessionDetails()
  let {filterValueJson, updateExistingKeys} = React.useContext(FilterContext.filterContext)
  let startTime = filterValueJson->getString("start_time", "")

  let handleExtendDateButtonClick = _ => {
    let startDateObj = startTime->DayJs.getDayJsForString
    let prevStartdate = startDateObj.toDate()->Date.toISOString
    let extendedStartDate = startDateObj.subtract(90, "day").toDate()->Date.toISOString

    updateExistingKeys(Dict.fromArray([("start_time", {extendedStartDate})]))
    updateExistingKeys(Dict.fromArray([("end_time", {prevStartdate})]))
  }

  let fetchPayouts = () => {
    switch filters {
    | Some(dict) =>
      let filters = [("offset", offset->Int.toFloat->JSON.Encode.float)]->Dict.fromArray
      filters->Dict.set("limit", 20->Int.toFloat->JSON.Encode.float)
      if !(searchText->isEmptyString) {
        filters->Dict.set("payout_id", searchText->String.trim->JSON.Encode.string)
      }

      dict
      ->Dict.toArray
      ->Array.forEach(item => {
        let (key, value) = item
        filters->Dict.set(key, value)
      })

      filters
      ->getPayoutsList(
        ~updateDetails=(url, body, method) => updateDetails(url, body, method),
        ~setPayoutsData,
        ~setScreenState,
        ~offset,
        ~setOffset,
        ~setTotalCount,
        ~getURL,
      )
      ->ignore
    | _ => ()
    }
  }

  React.useEffect(() => {
    if filters->OrderUIUtils.isNonEmptyValue {
      fetchPayouts()
    }
    None
  }, (offset, filters, searchText))

  let customUI =
    <>
      <Portal to="PayoutsCustomizeColumn">
        <TableRefreshButton onRefresh=fetchPayouts />
      </Portal>
      <NoDataFound
        customCssClass="my-6"
        message="No results found"
        renderType=ExtendDateUI
        handleClick=handleExtendDateButtonClick
      />
    </>

  <ErrorBoundary>
    <div className="min-h-[50vh]">
      <div className="flex justify-between items-center">
        <PageUtils.PageHeading title="Payouts" subTitle="View and manage all payouts" />
        <Portal to="PayoutsOMPView">
          <OMPSwitchHelper.OMPViews
            views={OMPSwitchUtils.transactionViewList(~checkUserEntity)}
            selectedEntity={transactionEntity}
            onChange={updateTransactionEntity}
            entityMapper=UserInfoUtils.transactionEntityMapper
          />
        </Portal>
        <RenderIf condition={generateReport && email && payoutData->Array.length > 0}>
          <GenerateReport entityName={V1(PAYOUT_REPORT)} />
        </RenderIf>
      </div>
      <RenderIf condition={transactionView}>
        <TransactionView
          entity=TransactionViewTypes.Payouts
          allStatuses=transactionViewStatuses
          hasSearchText={searchText->String.trim->isNonEmptyString}
        />
      </RenderIf>
      <div className="flex justify-between gap-3">
        <div className="flex-1">
          <RemoteTableFilters
            title="Payouts"
            apiType=Post
            setFilters
            endTimeFilterKey
            startTimeFilterKey
            initialFilters
            initialFixedFilter
            setOffset
            setRemoteFilterData={filterData =>
              setTransactionViewStatuses(_ =>
                filterData
                ->getDictFromJsonObject
                ->getArrayFromDict("status", [])
                ->getStrArrayFromJsonArray
              )}
            customLeftView={<SearchBarFilter
              placeholder="Search for payout ID"
              setSearchVal=setSearchText
              searchVal=searchText
              isValidSearchInput=HSwitchRemoteFilter.isValidTransactionId
            />}
            entityName=V1(PAYOUTS_FILTERS)
            connectorTypes=[PayoutProcessor]
          />
        </div>
      </div>
      <PageLoaderWrapper screenState customUI>
        <LoadedTableWithCustomColumns
          hideTitle=true
          title="Payouts"
          actualData=payoutData
          entity={PayoutsEntity.payoutEntity(merchantId, orgId)}
          resultsPerPage=20
          showSerialNumber=true
          totalResults={totalCount}
          offset
          setOffset
          onRefresh=fetchPayouts
          currentFetchCount={payoutData->Array.length}
          defaultColumns={PayoutsEntity.defaultColumns}
          customColumnMapper=TableAtoms.payoutsMapDefaultCols
          showSerialNumberInCustomizeColumns=false
          sortingBasedOnDisabled=false
          showAutoScroll=true
          isDraggable=true
          visitedRows={{
            getId: payout => payout.payout_id,
            prefix_key: "payout",
          }}
        />
      </PageLoaderWrapper>
    </div>
  </ErrorBoundary>
}
