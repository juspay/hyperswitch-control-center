open APIUtils
open AlertOccurrencesTypes
open AlertOccurrencesUtils
open LogicUtils

let useAlertOccurrencesList = () => {
  let getURL = useGetURL()
  let updateDetails = useUpdateMethod(~showErrorToast=false)

  async (~ruleId, ~sortBy, ~direction) => {
    try {
      let url = getURL(
        ~entityName=V1(ALERTS),
        ~methodType=Post,
        ~alertsType=#ALERT_OCCURRENCES_LIST,
      )
      let body = getOccurrencesListBody(~ruleId, ~sortBy, ~direction)
      let response = await updateDetails(url, body, Post)
      response->occurrencesPageMapper
    } catch {
    | Exn.Error(e) =>
      Exn.raiseError(Exn.message(e)->Option.getOr("Failed to fetch alert occurrences"))
    }
  }
}

let useAlertOccurrenceDetails = () => {
  let getURL = useGetURL()
  let fetchDetails = useGetMethod(~showErrorToast=false)

  async (~id) => {
    try {
      let url = getURL(
        ~entityName=V1(ALERTS),
        ~methodType=Get,
        ~alertsType=#ALERT_OCCURRENCE_DETAILS,
        ~id=Some(id),
      )
      let response = await fetchDetails(url)
      response->getDictFromJsonObject->itemToObjMapper
    } catch {
    | Exn.Error(e) =>
      Exn.raiseError(Exn.message(e)->Option.getOr("Failed to fetch alert occurrence"))
    }
  }
}

let useAlertOccurrenceLabels = () => {
  let getURL = useGetURL()
  let fetchDetails = useGetMethod(~showErrorToast=false)

  async (~occurrenceId) => {
    try {
      let url = getURL(
        ~entityName=V1(ALERTS),
        ~methodType=Get,
        ~alertsType=#ALERT_OCCURRENCE_LABELS,
        ~id=Some(occurrenceId),
      )
      let response = await fetchDetails(url)
      response->labelsResponseMapper
    } catch {
    | Exn.Error(e) => Exn.raiseError(Exn.message(e)->Option.getOr("Failed to fetch labels"))
    }
  }
}

let useCursorPagination = (
  ~fetchPage: (~sortBy: cursor, ~direction: cursorDirection) => promise<cursorPage>,
) => {
  let (items, setItems) = React.useState(_ => [])
  let (cursors, setCursors) = React.useState((_): cursors => {
    next: None,
    prev: None,
  })
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)

  let goTo = async (~sortBy, ~direction) => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      let page = await fetchPage(~sortBy, ~direction)
      setItems(_ => page.items)
      setCursors(_ => page.cursors)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | _ => setScreenState(_ => PageLoaderWrapper.Error("Failed to fetch"))
    }
  }

  let goToFirstPage = () => goTo(~sortBy=defaultCursorSortBy, ~direction=#next)->ignore

  let goToNextPage = () =>
    switch cursors.next {
    | Some(cursor) => goTo(~sortBy=cursor, ~direction=#next)->ignore
    | None => ()
    }

  let goToPrevPage = () =>
    switch cursors.prev {
    | Some(cursor) => goTo(~sortBy=cursor, ~direction=#previous)->ignore
    | None => ()
    }

  let result: cursorPaginationResult = {
    items,
    cursors,
    screenState,
    goToFirstPage,
    goToNextPage,
    goToPrevPage,
  }
  result
}
