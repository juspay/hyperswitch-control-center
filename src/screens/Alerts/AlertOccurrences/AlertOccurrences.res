open AlertOccurrencesUtils
open LogicUtils

@react.component
let make = () => {
  let fetchOccurrences = AlertOccurrencesHooks.useAlertOccurrencesList()
  let fetchOccurrenceDetails = AlertOccurrencesHooks.useAlertOccurrenceDetails()
  let (searchText, setSearchText) = React.useState(_ => "")
  let (offset, setOffset) = React.useState(_ => 0)

  let fetchPage = async (~sortBy: AlertOccurrencesTypes.cursor, ~direction) => {
    let searchValue = searchText->String.trim
    let isFirstPage = sortBy.cursorValue->Option.isNone
    if searchValue->isNonEmptyString && isFirstPage {
      try {
        let occurrence = await fetchOccurrenceDetails(~id=searchValue)
        let page: AlertOccurrencesTypes.cursorPage = {
          items: [occurrence],
          cursors: {next: None, prev: None},
        }
        page
      } catch {
      | Exn.Error(e) if Exn.message(e)->Option.getOr("")->String.includes("HE_02") =>
        await fetchOccurrences(~ruleId=searchValue, ~sortBy, ~direction)
      }
    } else {
      await fetchOccurrences(~ruleId=searchValue, ~sortBy, ~direction)
    }
  }

  let {
    items: occurrences,
    cursors,
    screenState,
    goToFirstPage,
    goToNextPage,
    goToPrevPage,
  }: AlertOccurrencesTypes.cursorPaginationResult = AlertOccurrencesHooks.useCursorPagination(
    ~fetchPage,
  )

  let setSearchTextAndResetOffset = updateSearchText => {
    setOffset(_ => 0)
    setSearchText(updateSearchText)
  }

  React.useEffect(() => {
    goToFirstPage()
    None
  }, [searchText])

  <div className="flex flex-col gap-6">
    <PageUtils.PageHeading
      title="Occurrences" subTitle="What fired across every rule, newest first"
    />
    <HSwitchRemoteFilter.SearchBarFilter
      placeholder="Search by occurrence ID or rule ID"
      setSearchVal=setSearchTextAndResetOffset
      searchVal=searchText
    />
    <PageLoaderWrapper screenState>
      <LoadedTable
        title="Occurrences"
        hideTitle=true
        actualData={occurrences->Array.map(Nullable.make)}
        totalResults={occurrences->Array.length}
        resultsPerPage=occurrencesPageSize
        offset
        setOffset
        currentFetchCount={occurrences->Array.length}
        entity=AlertOccurrencesEntity.alertOccurrencesEntity
        showPagination=false
        bottomActions={<PrevNextPaginationButtons
          isLoading={screenState === PageLoaderWrapper.Loading}
          hasData={occurrences->isNonEmptyArray}
          prevDisabled={cursors.prev->Option.isNone}
          nextDisabled={cursors.next->Option.isNone}
          onPrev=goToPrevPage
          onNext=goToNextPage
        />}
        noDataMsg="No alert occurrences found."
      />
    </PageLoaderWrapper>
  </div>
}
