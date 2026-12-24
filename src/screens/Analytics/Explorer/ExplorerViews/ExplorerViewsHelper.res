open Typography
open LogicUtils
open ExplorerTypes
open ExplorerCatalog
open ExplorerDescriptions
open InsightsHelper

module ViewTable = {
  @react.component
  let make = (~title, ~rows, ~entity, ~visibleColumns, ~onEntityClick=?) => {
    let (offset, setOffset) = React.useState(_ => 0)
    let defaultSort: Table.sortedObject = {key: "", order: Table.INC}
    <LoadedTable
      visibleColumns
      title
      hideTitle=true
      actualData={rows->Array.map(Nullable.make)}
      entity
      resultsPerPage=10
      totalResults={rows->Array.length}
      offset
      setOffset
      defaultSort
      currentFetchCount={rows->Array.length}
      tableLocalFilter=false
      tableheadingClass=tableBorderClass
      tableBorderClass
      ignoreHeaderBg=true
      tableDataBorderClass=tableBorderClass
      isAnalyticsModule=true
      ?onEntityClick
    />
  }
}

module BlankSplitNote = {
  @react.component
  let make = (~note) =>
    <div className={`px-5 pt-4 ${body.md.regular} text-nd_gray-600`}> {note->React.string} </div>
}

module ViewTabs = {
  @react.component
  let make = (~view: view, ~onViewChange) =>
    <ExplorerHelper.TabList
      value={(view :> string)}
      items={views->Array.map(view => ((view :> string), (view :> string)->capitalizeString))}
      onChange=onViewChange
      variant=Floating
      size=Md
    />
}

module SplitActions = {
  @react.component
  let make = (~suggestions: array<dimension>, ~onSelect, ~showClear, ~onClear) =>
    <div
      className={`flex flex-wrap items-center gap-2 border-t border-nd_br_gray-150 px-5 py-3 ${body.md.regular}`}>
      <RenderIf condition={suggestions->isNonEmptyArray}>
        <span className="text-nd_gray-500"> {"Break down by"->React.string} </span>
      </RenderIf>
      {suggestions
      ->Array.map(key =>
        <Button
          key={(key :> string)}
          text={dimensionLabel(key)}
          buttonType=Secondary
          buttonSize=XSmall
          onClick={_ => onSelect(key)}
        />
      )
      ->React.array}
      <RenderIf condition=showClear>
        <div className="ml-auto">
          <Button
            text="Clear split" buttonType=Secondary buttonSize=XSmall onClick={_ => onClear()}
          />
        </div>
      </RenderIf>
    </div>
}
