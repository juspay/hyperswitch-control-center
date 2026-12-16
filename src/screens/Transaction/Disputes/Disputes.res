@react.component
let make = () => {
  open APIUtils
  open HSwitchRemoteFilter
  open DisputesUtils
  open LogicUtils

  let getURL = useGetURL()
  let fetchDetails = useGetMethod()
  let {filterValueJson, updateExistingKeys} = React.useContext(FilterContext.filterContext)
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (disputesData, setDisputesData) = React.useState(_ => [])
  let (hasNext, setHasNext) = React.useState(_ => false)
  let (searchText, setSearchText) = React.useState(_ => "")
  let (offset, setOffset) = React.useState(_ => 0)

  let (filters, setFilters) = React.useState(_ => None)
  let (transactionViewStatuses, setTransactionViewStatuses) = React.useState(_ => [])

  let handleSearchTextChange = updater => {
    setOffset(_ => 0)
    setSearchText(updater)
  }

  let {generateReport, email, transactionView} =
    HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {updateTransactionEntity} = OMPSwitchHooks.useUserInfo()
  let {getCommonSessionDetails, getResolvedUserInfo, checkUserEntity} = React.useContext(
    UserInfoProvider.defaultContext,
  )
  let {transactionEntity} = getResolvedUserInfo()
  let {orgId, merchantId} = getCommonSessionDetails()
  let startTime = filterValueJson->getString("start_time", "")

  let handleExtendDateButtonClick = _ => {
    let startDateObj = startTime->DayJs.getDayJsForString
    let prevStartdate = startDateObj.toDate()->Date.toISOString
    let extendedStartDate = startDateObj.subtract(90, "day").toDate()->Date.toISOString

    updateExistingKeys(Dict.fromArray([("start_time", {extendedStartDate})]))
    updateExistingKeys(Dict.fromArray([("end_time", {prevStartdate})]))
  }

  let getDisputesList = async () => {
    try {
      setScreenState(_ => Loading)
      let queryFilters = Dict.copy(filterValueJson)
      if searchText->isNonEmptyString {
        queryFilters->Dict.set("dispute_id", searchText->String.trim->JSON.Encode.string)
        queryFilters->Dict.set("payment_id", searchText->String.trim->JSON.Encode.string)
      }
      let queryParam =
        queryFilters
        ->Dict.toArray
        ->Array.map(item => {
          let (key, value) = item
          let value = switch value->JSON.Classify.classify {
          | String(str) => str
          | Array(arr) => {
              let valueString = arr->getStrArrayFromJsonArray->Array.joinWith(",")
              valueString
            }
          | _ => ""
          }
          `${key}=${value}`
        })
        ->Array.joinWith("&")
      let paginationParams = `limit=${disputesFetchLimit->Int.toString}&offset=${offset->Int.toString}`
      let queryParam =
        queryParam->isNonEmptyString ? `${queryParam}&${paginationParams}` : paginationParams
      let disputesUrl = getURL(
        ~entityName=V1(DISPUTES),
        ~methodType=Get,
        ~queryParameters=Some(queryParam),
      )
      let response = await fetchDetails(disputesUrl)
      let disputesValue = response->getArrayDataFromJson(DisputesEntity.itemToObjMapper)
      let dataLen = disputesValue->Array.length
      if dataLen == 0 && offset > 0 {
        // Landed past the end of the list - step back to the previous page
        setHasNext(_ => false)
        setOffset(_ => Math.Int.max(0, offset - disputesFetchLimit))
      } else if dataLen > 0 {
        let padding = Array.make(~length=offset, Dict.make()->DisputesEntity.itemToObjMapper)
        setDisputesData(_ => padding->Array.concat(disputesValue))
        // The list response has no total_count - a full page means more rows may exist
        setHasNext(_ => dataLen == disputesFetchLimit)
        setScreenState(_ => Success)
      } else {
        setScreenState(_ => Custom)
      }
    } catch {
    | Exn.Error(e) =>
      let err = Exn.message(e)->Option.getOr("Failed to Fetch!")
      if err->String.includes("HE_02") {
        setScreenState(_ => Custom)
      } else {
        setScreenState(_ => PageLoaderWrapper.Error(err))
      }
    }
  }
  React.useEffect(() => {
    if filters->isNonEmptyValue {
      getDisputesList()->ignore
    }
    None
  }, (offset, filters, searchText))

  let fetchDisputes = () => getDisputesList()->ignore

  let customUI =
    <>
      <Portal to="DisputesCustomizeColumn">
        <TableRefreshButton onRefresh=fetchDisputes />
      </Portal>
      <NoDataFound
        customCssClass="my-6"
        message="No results found"
        renderType=ExtendDateUI
        handleClick=handleExtendDateButtonClick
      />
    </>

  let filtersUI =
    <RemoteTableFilters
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
          ->getArrayFromDict("dispute_status", [])
          ->getStrArrayFromJsonArray
        )}
      customLeftView={<SearchBarFilter
        placeholder="Search for dispute ID"
        setSearchVal=handleSearchTextChange
        searchVal=searchText
        isValidSearchInput=HSwitchRemoteFilter.isValidTransactionId
      />}
      entityName=V1(DISPUTE_FILTERS)
      title="Disputes"
    />

  <div>
    <div className="flex justify-between items-center">
      <PageUtils.PageHeading title="Disputes" subTitle="View and manage all disputes" />
      <div className="flex gap-4">
        <Portal to="DisputesOMPView">
          <OMPSwitchHelper.OMPViews
            views={OMPSwitchUtils.transactionViewList(~checkUserEntity)}
            selectedEntity={transactionEntity}
            onChange={updateTransactionEntity}
            entityMapper=UserInfoUtils.transactionEntityMapper
          />
        </Portal>
        <RenderIf condition={generateReport && email && disputesData->Array.length > 0}>
          <GenerateReport entityName={V1(DISPUTE_REPORT)} />
        </RenderIf>
      </div>
    </div>
    <RenderIf condition={transactionView}>
      <TransactionView
        entity=TransactionViewTypes.Disputes
        allStatuses=transactionViewStatuses
        hasSearchText={searchText->String.trim->isNonEmptyString}
      />
    </RenderIf>
    <div className="flex-1"> {filtersUI} </div>
    <RenderIf
      condition={disputesData->Array.some(dispute => {
        dispute.is_already_refunded
      })}>
      <DisputesHelper.DualRefundsAlert subText="Click on Dispute ID to learn more" />
    </RenderIf>
    <PageLoaderWrapper screenState customUI>
      <div className="flex flex-col gap-4">
        <LoadedTableWithCustomColumns
          title="Disputes"
          hideTitle=true
          actualData={disputesData->Array.map(Nullable.make)}
          entity={DisputesEntity.disputesEntity(merchantId, orgId)}
          resultsPerPage=disputesFetchLimit
          showSerialNumber=true
          totalResults={disputesData->Array.length}
          offset
          setOffset
          onRefresh=fetchDisputes
          currentFetchCount={disputesData->Array.length}
          showPagination=false
          bottomActions={<PrevNextPaginationButtons
            isLoading={screenState === PageLoaderWrapper.Loading}
            hasData={disputesData->Array.length > 0}
            prevDisabled={offset == 0}
            nextDisabled={!hasNext}
            onPrev={() => setOffset(prev => Math.Int.max(0, prev - disputesFetchLimit))}
            onNext={() => setOffset(prev => prev + disputesFetchLimit)}
          />}
          defaultColumns={DisputesEntity.defaultColumns}
          customColumnMapper={TableAtoms.disputesMapDefaultCols}
          showSerialNumberInCustomizeColumns=false
          sortingBasedOnDisabled=false
          showAutoScroll=true
          isDraggable=true
          visitedRows={{
            getId: dispute => dispute.dispute_id,
            prefix_key: "dispute",
          }}
        />
      </div>
    </PageLoaderWrapper>
  </div>
}
