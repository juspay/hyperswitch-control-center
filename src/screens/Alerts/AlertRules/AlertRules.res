@react.component
let make = () => {
  open LogicUtils

  let fetchAlertRules = AlertRulesHooks.useAlertRulesList()
  let fetchAlertRuleDetails = AlertRulesHooks.useAlertRuleDetails()
  let showToast = ToastAdapter.useShowToast()
  let (alertRules, setAlertRules) = React.useState(_ => [])
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (offset, setOffset) = React.useState(_ => 0)
  let (searchText, setSearchText) = React.useState(_ => "")

  let setSearchTextAndResetOffset = updateSearchText => {
    setOffset(_ => 0)
    setSearchText(updateSearchText)
  }

  let getAlertRules = async () => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      let ruleId = searchText->String.trim
      let rules =
        ruleId->isNonEmptyString
          ? [await fetchAlertRuleDetails(~id=ruleId)]
          : await fetchAlertRules()
      setAlertRules(_ => rules)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | Exn.Error(e) =>
      let err = Exn.message(e)->Option.getOr("Failed to fetch alert rules")
      err->String.includes("HE_02")
        ? {
            setAlertRules(_ => [])
            setScreenState(_ => PageLoaderWrapper.Success)
          }
        : {
            showToast(~message="Failed to fetch alert rules", ~toastType=ToastError)
            setScreenState(_ => PageLoaderWrapper.Error(err))
          }
    }
  }

  React.useEffect(() => {
    getAlertRules()->ignore
    None
  }, [searchText])

  <div className="flex flex-col gap-6">
    <PageUtils.PageHeading title="Rules" subTitle="Alert rules and how often they run" />
    <HSwitchRemoteFilter.SearchBarFilter
      placeholder="Search by rule ID" setSearchVal=setSearchTextAndResetOffset searchVal=searchText
    />
    <PageLoaderWrapper screenState>
      <LoadedTable
        title="Rules"
        hideTitle=true
        actualData={alertRules->Array.map(Nullable.make)}
        totalResults={alertRules->Array.length}
        resultsPerPage=20
        offset
        setOffset
        currentFetchCount={alertRules->Array.length}
        entity=AlertRulesEntity.alertRulesEntity
        noDataMsg="No alert rules found."
      />
    </PageLoaderWrapper>
  </div>
}
