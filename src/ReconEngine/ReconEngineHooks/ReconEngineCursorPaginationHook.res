open ReconEngineTypes
open LogicUtils
open ReconEngineUtils

type persistedCursorState = {
  sortBy: cursor,
  direction: cursorDirection,
}

type cursorPaginationResult<'item> = {
  items: array<'item>,
  cursors: cursors,
  screenState: PageLoaderWrapper.viewType,
  isLoadingMore: bool,
  hasMore: bool,
  goToFirstPage: unit => unit,
  goToNextPage: unit => unit,
  goToPrevPage: unit => unit,
}

let cursorFromPersistedDict = (dict): cursor => {
  let cursorValue =
    dict
    ->getOptionObj("cursor_value")
    ->Option.map((cursorValueDict): cursorValue => {
      effectiveAt: cursorValueDict->getString("effective_at", ""),
      cursorId: cursorValueDict->getString("id", ""),
      version: cursorValueDict->getInt("version", 0),
    })
  {
    sortField: dict->getString("sort_field", "effective_at"),
    cursorValue,
  }
}

let restorePersistedCursor = (persistKey): option<(cursor, cursorDirection)> => {
  open SessionStorage

  sessionStorage.getItem(persistKey)
  ->Nullable.toOption
  ->mapOptionOrDefault(None, value => {
    value
    ->safeParseOpt
    ->mapOptionOrDefault(None, json => {
      let dict = json->getDictFromJsonObject
      let sortBy = dict->getDictfromDict("sortBy")->cursorFromPersistedDict
      let direction: cursorDirection =
        dict->getString("direction", "next") === "previous" ? #previous : #next
      Some((sortBy, direction))
    })
  })
}

let useCursorPagination = (
  ~fetchPage: (~sortBy: cursor, ~direction: cursorDirection) => promise<cursorPage<'item>>,
  ~persistKey: option<string>=None,
  ~initialSortBy=defaultCursorSortBy,
  ~appendPages=false,
  ~loadOnMount=false,
) => {
  open SessionStorage

  let (items, setItems) = React.useState(_ => [])
  let (cursors, setCursors) = React.useState((_): cursors => {next: None, prev: None})
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let hasRestoredRef = React.useRef(false)
  let showToast = ToastAdapter.useShowToast()
  let hasItems = items->isNonEmptyArray
  let isLoadingMore = appendPages && hasItems && screenState == PageLoaderWrapper.Loading
  let hasMore = cursors.next->Option.isSome

  let goTo = async (~sortBy, ~direction, ~isLoadMore=false) => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      let page = await fetchPage(~sortBy, ~direction)
      setItems(prev => appendPages ? prev->Array.concat(page.items) : page.items)
      setCursors(_ => page.cursors)
      switch persistKey {
      | Some(key) =>
        sessionStorage.setItem(
          key,
          ({sortBy, direction}: persistedCursorState)->Identity.genericTypeToJson->JSON.stringify,
        )
      | None => ()
      }
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | _ =>
      setScreenState(_ => PageLoaderWrapper.Error("Failed to fetch"))
      if isLoadMore {
        showToast(~message="Failed to load more results. Please try again.", ~toastType=ToastError)
      }
    }
  }

  let goToFirstPage = () => {
    let restored = hasRestoredRef.current
      ? None
      : persistKey->Option.flatMap(key => restorePersistedCursor(key))
    hasRestoredRef.current = true
    if appendPages {
      setItems(_ => [])
    }
    switch restored {
    | Some(sortBy, direction) => goTo(~sortBy, ~direction)->ignore
    | None => goTo(~sortBy=initialSortBy, ~direction=#next)->ignore
    }
  }

  let goToNextPage = () =>
    switch cursors.next {
    | Some(cursor) => goTo(~sortBy=cursor, ~direction=#next, ~isLoadMore=appendPages)->ignore
    | None => ()
    }

  let goToPrevPage = () =>
    switch cursors.prev {
    | Some(cursor) => goTo(~sortBy=cursor, ~direction=#previous)->ignore
    | None => ()
    }

  React.useEffect(() => {
    if loadOnMount {
      goToFirstPage()
    }
    None
  }, [])

  let screenState = appendPages && hasItems ? PageLoaderWrapper.Success : screenState

  {items, cursors, screenState, isLoadingMore, hasMore, goToFirstPage, goToNextPage, goToPrevPage}
}
