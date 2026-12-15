@react.component
let make = (~id) => {
  open LogicUtils
  open ReconEngineUtils
  open ReconEngineTransformedEntryExceptionsHelper
  open ReconEngineHooks

  let getStagingEntryVersions = useGetStagingEntryVersions()

  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (currentTransformedEntryDetails, setCurrentTransformedEntryDetails) = React.useState(_ =>
    Dict.make()->processingItemToObjMapper
  )
  let (updatedTransformedEntryDetails, setUpdatedTransformedEntryDetails) = React.useState(_ =>
    Dict.make()->processingItemToObjMapper
  )

  let getTransformedEntryDetails = async _ => {
    try {
      setScreenState(_ => PageLoaderWrapper.Loading)
      let transformedEntriesPage = await getStagingEntryVersions(~stagingEntryId=id, ~limit=1)
      let currentTransformedEntry =
        transformedEntriesPage.items->getValueFromArray(0, Dict.make()->processingItemToObjMapper)
      if currentTransformedEntry.id->isNonEmptyString {
        setCurrentTransformedEntryDetails(_ => currentTransformedEntry)
        setUpdatedTransformedEntryDetails(_ => currentTransformedEntry)
        setScreenState(_ => PageLoaderWrapper.Success)
      } else {
        setScreenState(_ => PageLoaderWrapper.Custom)
      }
    } catch {
    | _ => setScreenState(_ => PageLoaderWrapper.Error("Failed to fetch transformed entry details"))
    }
  }

  React.useEffect(() => {
    getTransformedEntryDetails()->ignore
    None
  }, [])

  let tabs: array<Tabs.tab> = React.useMemo(() => {
    open Tabs
    [
      {
        title: "Entry Details",
        renderContent: () =>
          <ReconEngineTransformedEntryExceptionEntry
            currentTransformedEntryDetails
            setUpdatedTransformedEntryDetails
            updatedTransformedEntryDetails
          />,
      },
      {
        title: "Audit Trail",
        renderContent: () => <AuditTrailTab stagingEntryId=id />,
      },
    ]
  }, (currentTransformedEntryDetails, updatedTransformedEntryDetails))

  <>
    <div className="flex flex-col gap-4">
      <BreadCrumbNavigation
        path=[
          {
            title: "Transformed Entry Exceptions",
            link: `/v1/recon-engine/exceptions/transformed-entries`,
          },
        ]
        currentPageTitle=id
      />
      <PageUtils.PageHeading title="Transformed Entry Detail" />
    </div>
    <PageLoaderWrapper
      screenState
      customUI={<NoDataFound
        message="Transformed entry does not exist in our records" renderType=NotFound
      />}>
      <div className="flex flex-col gap-4">
        <TransformedEntryDetailsInfo
          currentProcessingEntryDetails={currentTransformedEntryDetails}
          detailsFields=[StagingEntryId, Status, AccountName, EffectiveAt]
        />
        <Tabs tabs />
      </div>
    </PageLoaderWrapper>
  </>
}
