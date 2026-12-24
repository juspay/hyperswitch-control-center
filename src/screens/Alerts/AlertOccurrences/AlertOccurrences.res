open APIUtils
open AlertOccurrencesTypes
open AlertOccurrencesUtils
open LogicUtils

@react.component
let make = (~ruleId=?) => {
  let fetchOccurrences = AlertOccurrencesHooks.useAlertOccurrencesList()
  let getURL = useGetURL()
  let fetchDetails = useGetMethod(~showErrorToast=false)
  let (searchText, setSearchText) = React.useState(_ => "")
  let searchTypeRef = React.useRef(SearchOccurrenceId)
  let (offset, setOffset) = React.useState(_ => 0)

  let fetchOccurrenceById = async id => {
    try {
      let url = getURL(
        ~entityName=V1(ALERTS),
        ~methodType=Get,
        ~alertsType=#ALERT_OCCURRENCE_DETAILS,
        ~id=Some(id),
      )
      let response = await fetchDetails(url)
      response->getDictFromJsonObject->itemToObjMapper->singleOccurrencePage
    } catch {
    | Exn.Error(e) if e->getErrorCodeFromExn === "HE_02" => emptyOccurrencePage
    }
  }

  let fetchPage = async (~sortBy: cursor, ~direction) => {
    let searchValue = searchText->String.trim
    switch ruleId {
    | Some(ruleId) => await fetchOccurrences(~ruleId, ~sortBy, ~direction)
    | None =>
      switch searchTypeRef.current {
      | SearchOccurrenceId if searchValue->isNonEmptyString =>
        await fetchOccurrenceById(searchValue)
      | SearchOccurrenceId | SearchRuleId | UnknownOccurrenceSearchType =>
        await fetchOccurrences(~ruleId=searchValue, ~sortBy, ~direction)
      }
    }
  }

  let {
    items: occurrences,
    cursors,
    screenState,
    goToFirstPage,
    goToNextPage,
    goToPrevPage,
  }: cursorPaginationResult = AlertOccurrencesHooks.useCursorPagination(~fetchPage)

  React.useEffect(() => {
    goToFirstPage()
    None
  }, [])

  let handleSearchSubmit = (selectedType: option<string>) => {
    searchTypeRef.current =
      selectedType->mapOptionOrDefault(SearchOccurrenceId, searchTypeFromString)
    goToFirstPage()
  }

  <div className="flex flex-col gap-6">
    <RenderIf condition={ruleId->Option.isNone}>
      <PageUtils.PageHeading
        title="Occurrences" subTitle="What fired across every rule, newest first"
      />
      <SearchInput
        inputText=searchText
        onChange={value => setSearchText(_ => value)}
        placeholder="Search by ID"
        showTypeSelector=true
        typeSelectorOptions=searchTypeOptions
        onSubmitSearchDropdown=handleSearchSubmit
        showSearchIcon=true
        widthClass="w-max"
      />
    </RenderIf>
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
        visibleColumns=?{ruleId->Option.map(_ =>
          AlertOccurrencesEntity.defaultColumns->Array.filter(colType => colType !== RuleId)
        )}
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
