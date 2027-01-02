include TableUtils

module TableFilterRow = {
  @react.component
  let make = (
    ~item: array<filterRow>,
    ~removeVerticalLines,
    ~removeHorizontalLines,
    ~evenVerticalLines,
    ~tableDataBorderClass,
    ~customFilterRowStyle,
    ~showCheckbox,
    ~customSeparationArray=?,
  ) => {
    let customSeparationArray = customSeparationArray->Option.getOr([])
    let colsLen = item->Array.length
    let borderColor = "border-jp-gray-light_table_border_color dark:border-jp-gray-960"
    let paddingClass = "px-8 py-3"
    let hoverClass = "hover:bg-jp-gray-table_hover dark:hover:bg-jp-gray-table_hover_dark"
    <tr
      className={`filterColumns group rounded-md h-10 bg-white dark:bg-jp-gray-lightgray_background ${hoverClass} transition duration-300 ease-in-out text-fs-13 text-jp-gray-900 text-opacity-75 dark:text-jp-gray-text_darktheme dark:text-opacity-75 ${customFilterRowStyle}`}>
      {if showCheckbox {
        <td />
      } else {
        React.null
      }}
      {item
      ->Array.mapWithIndex((obj: filterRow, cellIndex) => {
        let isLast = cellIndex === colsLen - 1
        let showBorderTop = true
        let borderTop = showBorderTop ? "border-t" : "border-t-0"
        let borderClass = if removeHorizontalLines && removeVerticalLines {
          ""
        } else if isLast {
          `${borderTop} ${borderColor}`
        } else if customSeparationArray->Array.some(((start, _)) => cellIndex === start) {
          `${borderTop} border-r-2 border-blue-500 ${borderColor}`
        } else if removeVerticalLines || (evenVerticalLines && mod(cellIndex, 2) === 0) {
          `${borderTop} ${borderColor}`
        } else {
          `${borderTop} border-r ${borderColor}`
        }
        <td
          key={Int.toString(cellIndex)}
          className={`align-top ${borderClass} ${tableDataBorderClass}`}>
          <div className={`box-border ${paddingClass}`}>
            <TableFilterCell cell=obj />
          </div>
        </td>
      })
      ->React.array}
    </tr>
  }
}

module TableRow = {
  @react.component
  let make = (
    ~title,
    ~item: array<cell>,
    ~rowIndex,
    ~onRowClick,
    ~onRowDoubleClick,
    ~onRowClickPresent,
    ~offset,
    ~removeVerticalLines,
    ~removeHorizontalLines,
    ~evenVerticalLines,
    ~highlightEnabledFieldsArray,
    ~tableDataBorderClass="",
    ~collapseTableRow=false,
    ~expandedRow: _ => React.element,
    ~onMouseEnter,
    ~onMouseLeave,
    ~highlightText,
    ~clearFormatting=false,
    ~rowHeightClass="",
    ~rowCustomClass="",
    ~fixedWidthClass,
    ~isHighchartLegend=false,
    ~labelMargin="",
    ~isEllipsisTextRelative=true,
    ~customMoneyStyle="",
    ~ellipseClass="",
    ~selectedRowColor="bg-white dark:bg-jp-gray-lightgray_background",
    ~lastColClass="",
    ~fixLastCol=false,
    ~alignCellContent="",
    ~customCellColor="",
    ~highlightSelectedRow=false,
    ~selectedIndex,
    ~setSelectedIndex,
    ~areLastCellsRounded=false,
    ~customSeparationArray=?,
    ~isVisited=false,
  ) => {
    let customSeparationArray = customSeparationArray->Option.getOr([])
    open Window
    let (isCurrentRowExpanded, setIsCurrentRowExpanded) = React.useState(_ => false)
    let (expandedData, setExpandedData) = React.useState(_ => React.null)
    let actualIndex = offset + rowIndex

    let onClick = React.useCallback(_ => {
      let isRangeSelected = getSelection().\"type" == "Range"

      switch (onRowClick, isRangeSelected) {
      | (Some(fn), false) => {
          setSelectedIndex(_ => actualIndex)
          fn(actualIndex)
        }
      | _ => ()
      }
    }, (onRowClick, actualIndex))

    let onDoubleClick = React.useCallback(_ => {
      switch onRowDoubleClick {
      | Some(fn) => fn(actualIndex)
      | _ => ()
      }
    }, (onRowDoubleClick, actualIndex))

    let onMouseEnter = React.useCallback(_ => {
      switch onMouseEnter {
      | Some(fn) => fn(actualIndex)
      | _ => ()
      }
    }, (onMouseEnter, actualIndex))

    let onMouseLeave = React.useCallback(_ => {
      switch onMouseLeave {
      | Some(fn) => fn(actualIndex)
      | _ => ()
      }
    }, (onMouseLeave, actualIndex))
    let colsLen = item->Array.length
    let cursorClass = onRowClickPresent ? "cursor-pointer" : ""
    let rowRef = React.useRef(Nullable.null)
    let coloredRow =
      // colour based on custom cell's value
      item
      ->Array.find(obj => {
        switch obj {
        | CustomCell(_, x) => x === "true"
        | _ => false
        }
      })
      ->Option.isSome
    let bgColor = isVisited
      ? "bg-nd_gray-50"
      : coloredRow
      ? selectedRowColor
      : highlightSelectedRow && selectedIndex == actualIndex
      ? "bg-nd_gray-150"
      : "bg-white dark:bg-jp-gray-lightgray_background"
    let fontSize = "text-fs-14"
    let fontWeight = "font-medium"
    let textColor = "text-nd_gray-600 dark:text-jp-gray-text_darktheme dark:text-opacity-75"
    let hoverClass = onRowClickPresent
      ? "hover:bg-nd_gray-50 dark:hover:bg-jp-gray-table_hover_dark"
      : ""
    let tableBodyText = if isHighchartLegend {
      `group rounded-md ${cursorClass} text-fs-10 font-medium dark:text-jp-gray-dark_chart_legend_text jp-gray-light_chart_legend_text pb-4 whitespace-nowrap text-ellipsis overflow-x-hidden`
    } else {
      `group rounded-md ${cursorClass} ${bgColor} ${fontSize} ${fontWeight} ${rowCustomClass} ${textColor} ${hoverClass} transition duration-300 ease-in-out`
    }
    <>
      <tr
        ref={rowRef->ReactDOM.Ref.domRef}
        className=tableBodyText
        onClick
        onMouseEnter
        onMouseLeave
        onDoubleClick>
        {item
        ->Array.mapWithIndex((obj: cell, cellIndex) => {
          let isFirstCell = cellIndex === 0
          let isLastCell = cellIndex === item->Array.length - 1

          let lastCellsRounded = areLastCellsRounded
            ? {
                if isFirstCell {
                  "rounded-bl-xl"
                } else if isLastCell {
                  "rounded-br-xl"
                } else {
                  ""
                }
              }
            : ""
          let isLast = cellIndex === colsLen - 1
          let showBorderTop = switch obj {
          | Text(x) => x !== "-"
          | _ => true
          }

          let paddingClass = switch obj {
          | Link(_) => "pt-2"
          | _ => "py-3"
          }
          let coloredRow = switch obj {
          | CustomCell(_, x) => x === "true"
          | _ => false
          }

          let customColorCell = coloredRow ? customCellColor : ""

          let highlightCell = highlightEnabledFieldsArray->Array.includes(cellIndex)
          let highlightClass = highlightCell ? "hover:font-bold" : ""
          let borderColor = "border-nd_br_gray-150 dark:border-jp-gray-960"
          let borderTop = showBorderTop ? "border-t" : "border-t-0"
          let borderClass = if removeHorizontalLines && removeVerticalLines {
            ""
          } else if isLast {
            `${borderTop} ${borderColor}`
          } else if customSeparationArray->Array.some(((start, _)) => cellIndex === start) {
            `${borderTop} border-r-2 border-blue-500 ${borderColor}`
          } else if removeVerticalLines || (evenVerticalLines && mod(cellIndex, 2) === 0) {
            `${borderTop} ${borderColor}`
          } else {
            `${borderTop} border-r ${borderColor}`
          }
          let cursorI = cellIndex == 0 && collapseTableRow ? "cursor-pointer" : ""
          let isLast = cellIndex === colsLen - 1
          let lastColProp =
            isLast && fixLastCol ? "border-l h-full !py-0 flex flex-col justify-center" : ""
          let tableRowBorderClass = if isHighchartLegend {
            `align-center ${highlightClass} ${tableDataBorderClass} ${cursorI} ${rowHeightClass}`
          } else if isLast {
            `align-center ${lastColClass} ${borderClass} ${highlightClass} ${tableDataBorderClass} ${cursorI} ${rowHeightClass}`
          } else {
            `align-center ${borderClass} ${highlightClass} ${tableDataBorderClass} ${cursorI} ${rowHeightClass}`
          }
          let paddingClass = `px-8 ${paddingClass}`
          let tableRowPaddingClass = if isHighchartLegend {
            `box-border py-1 ${lastColProp} ${alignCellContent}`
          } else {
            `box-border ${paddingClass} ${lastColProp} ${alignCellContent}`
          }
          let location = `${title}_tr${(rowIndex + 1)->Int.toString}_td${(cellIndex + 1)
              ->Int.toString}`
          <AddDataAttributes
            key={cellIndex->Int.toString} attributes=[("data-table-location", location)]>
            <td
              key={Int.toString(cellIndex)}
              className={`${tableRowBorderClass} ${customColorCell} ${lastCellsRounded}`}
              style={width: fixedWidthClass}
              onClick={_ => {
                if collapseTableRow && cellIndex == 0 {
                  setIsCurrentRowExpanded(prev => !prev)
                  setExpandedData(_ => expandedRow())
                }
              }}>
              <div className=tableRowPaddingClass>
                {if collapseTableRow {
                  <div className="flex flex-row gap-4 items-center">
                    {if cellIndex === 0 {
                      <Icon name={isCurrentRowExpanded ? "caret-down" : "caret-right"} size=14 />
                    } else {
                      React.null
                    }}
                    <TableCell
                      cell=obj
                      highlightText
                      clearFormatting
                      labelMargin
                      isEllipsisTextRelative
                      customMoneyStyle
                      ellipseClass
                    />
                  </div>
                } else {
                  <TableCell
                    cell=obj
                    highlightText
                    clearFormatting
                    labelMargin
                    isEllipsisTextRelative
                    customMoneyStyle
                    ellipseClass
                  />
                }}
              </div>
            </td>
          </AddDataAttributes>
        })
        ->React.array}
      </tr>
      {if isCurrentRowExpanded {
        <tr className="dark:border-jp-gray-dark_disable_border_color">
          <td colSpan=12 className=""> {expandedData} </td>
        </tr>
      } else {
        React.null
      }}
    </>
  }
}

module SortAction = {
  @react.component
  let make = (
    ~item: TableUtils.header,
    ~sortedObj: option<TableUtils.sortedObject>,
    ~setSortedObj,
    ~sortIconSize,
    ~isLastCol=false,
    ~filterRow: option<filterRow>,
  ) => {
    if item.showSort || filterRow->Option.isSome {
      let order: sortOrder = switch sortedObj {
      | Some(obj: sortedObject) => obj.key === item.key ? obj.order : NONE
      | None => NONE
      }
      let handleSortClick = _ => {
        switch setSortedObj {
        | Some(fn) =>
          fn(_ => Some({
            key: item.key,
            order: order === DEC ? INC : DEC,
          }))
        | None => ()
        }
      }

      <AddDataAttributes attributes=[("data-table", "tableSort")]>
        <div className="cursor-pointer text-gray-300 pl-4" onClick=handleSortClick>
          <SortIcons order size=sortIconSize />
        </div>
      </AddDataAttributes>
    } else {
      React.null
    }
  }
}

module TableHeadingCell = {
  @react.component
  let make = (
    ~item,
    ~index,
    ~headingArray,
    ~isHighchartLegend,
    ~frozenUpto,
    ~heightHeadingClass,
    ~tableheadingClass,
    ~sortedObj,
    ~setSortedObj,
    ~filterObj,
    ~fixedWidthClass,
    ~setFilterObj,
    ~headingCenter,
    ~filterIcon=?,
    ~filterDropdownClass=?,
    ~filterDropdownMaxHeight=?,
    ~selectAllCheckBox: option<multipleSelectRows>,
    ~setSelectAllCheckBox,
    ~isFrozen=false,
    ~lastHeadingClass="",
    ~fixLastCol=false,
    ~headerCustomBgColor=?,
    ~filterRow,
    ~customizeColumnNewTheme=?,
    ~tableHeadingTextClass="",
  ) => {
    let i = index
    let isFirstCol = i === 0
    let isLastCol = i === headingArray->Array.length - 1

    let handleUpdateFilterObj = (ev, i) => {
      switch setFilterObj {
      | Some(fn) =>
        fn((prevFilterObj: array<filterObject>) => {
          prevFilterObj->Array.map(obj => {
            obj.key === Int.toString(i)
              ? {
                  key: Int.toString(i),
                  options: obj.options,
                  selected: ev->Identity.formReactEventToArrayOfString,
                }
              : obj
          })
        })
      | None => ()
      }
    }

    let setIsSelected = isAllSelected => {
      setSelectAllCheckBox->Option.forEach(fn =>
        fn(_ =>
          switch (selectAllCheckBox, isAllSelected) {
          | (Some(PARTIAL), _) => None
          | (_, true) => Some(ALL)
          | _ => None
          }
        )
      )
    }

    let headerBgColor =
      headerCustomBgColor->Option.isSome
        ? headerCustomBgColor->Option.getOr("")
        : " bg-nd_gray-25 dark:bg-jp-gray-darkgray_background"
    let paddingClass = "px-8 py-3"
    let roundedClass = if isFirstCol {
      "rounded-tl"
    } else if isLastCol {
      "rounded-tr"
    } else {
      ""
    }

    let headerTextClass = "text-nd_gray-400 leading-18 dark:text-jp-gray-text_darktheme dark:text-opacity-75"
    let fontWeight = "font-medium"
    let fontSize = "text-fs-13 "
    let lastColProp = isLastCol && fixLastCol ? "sticky right-0 !px-0 !py-0 z-20" : ""
    let borderlastCol =
      isLastCol && fixLastCol ? "border-l px-4 py-3 h-full justify-center !flex-col" : ""
    let tableHeaderClass = if isHighchartLegend {
      `tableHeader ${lastColProp} p-3 justify-between items-center dark:text-jp-gray-dark_chart_legend_text jp-gray-light_chart_legend_text text-opacity-75 dark:text-opacity-75 whitespace-pre select-none ${isLastCol
          ? lastHeadingClass
          : ""}`
    } else {
      let heightHeadingClass2 = frozenUpto == 0 ? "" : heightHeadingClass
      `tableHeader ${lastColProp} ${item.customWidth->Option.getOr(
          "",
        )} justify-between items-center ${headerTextClass} whitespace-pre select-none ${headerBgColor} ${paddingClass} ${roundedClass} ${heightHeadingClass2} ${tableheadingClass} ${isLastCol
          ? lastHeadingClass
          : ""}`
    }
    let tableHeadingTextClass = if isHighchartLegend {
      "text-fs-11 dark:text-blue-300 text-jp-gray-900 text-opacity-80 dark:text-opacity-100 font-medium not-italic whitespace-nowrap text-ellipsis overflow-x-hidden "
    } else {
      `${fontWeight} ${fontSize} ${tableHeadingTextClass}`
    }
    let (isAllSelected, isSelectedStateMinus, checkboxDimension) = (
      selectAllCheckBox->Option.isSome,
      selectAllCheckBox === Some(PARTIAL),
      "h-4 w-4",
    )

    let sortIconSize = isHighchartLegend ? 11 : 15
    let justifyClass = ""
    <AddDataAttributes attributes=[("data-table-heading", item.title)]>
      <th key={Int.toString(i)} className=tableHeaderClass style={width: fixedWidthClass}>
        {switch customizeColumnNewTheme {
        | Some(value) =>
          <div className="flex flex-row justify-center items-center"> value.customizeColumnUi </div>
        | None =>
          <div
            className={`flex flex-row ${borderlastCol}  ${headingCenter
                ? "justify-center"
                : justifyClass}`}>
            <div className="">
              <div className={"flex flex-row"}>
                <RenderIf condition={item.showMultiSelectCheckBox->Option.getOr(false)}>
                  <div className=" mt-1 mr-2">
                    <CheckBoxIconAdapter
                      isSelected={isAllSelected}
                      setIsSelected
                      isSelectedStateMinus
                      checkboxDimension
                    />
                  </div>
                </RenderIf>
                <div className="flex justify-between items-center">
                  {switch item.headerElement {
                  | Some(headerElement) => headerElement
                  | _ => <div className=tableHeadingTextClass> {React.string(item.title)} </div>
                  }}
                  <RenderIf condition={item.data->Option.isSome}>
                    <AddDataAttributes
                      attributes=[("data-heading-value", item.data->Option.getOr(""))]>
                      <div
                        className="flex justify-start text-fs-10 font-medium text-gray-400 whitespace-pre text-ellipsis overflow-x-hidden">
                        {React.string(` (${item.data->Option.getOr("")})`)}
                      </div>
                    </AddDataAttributes>
                  </RenderIf>
                  {if item.showFilter || item.showSort || filterRow->Option.isSome {
                    let selfClass = "self-end"
                    <div className={`flex flex-row ${selfClass} items-center`}>
                      <SortAction
                        item sortedObj setSortedObj sortIconSize filterRow isLastCol={false}
                      />
                      {if item.showFilter {
                        let (options, selected) = switch filterObj {
                        | Some(obj) =>
                          switch obj[i] {
                          | Some(ele) => (ele.options, ele.selected)
                          | None => ([], [])
                          }
                        | None => ([], [])
                        }
                        if options->Array.length > 1 {
                          let filterInput: ReactFinalForm.fieldRenderPropsInput = {
                            name: "filterInput",
                            onBlur: _ => (),
                            onChange: ev => handleUpdateFilterObj(ev, i),
                            onFocus: _ => (),
                            value: selected->Array.map(JSON.Encode.string)->JSON.Encode.array,
                            checked: true,
                          }
                          let icon = switch filterIcon {
                          | Some(icon) => icon
                          | None =>
                            <Icon className="align-middle text-gray-400" name="filter" size=12 />
                          }

                          let dropdownClass = switch filterDropdownClass {
                          | Some(className) => className
                          | None => ""
                          }

                          let maxHeight = filterDropdownMaxHeight
                          <div className={`${dropdownClass}`}>
                            <SelectBoxAdapter.BaseDropdown
                              allowMultiSelect=true
                              hideMultiSelectButtons=true
                              buttonText=""
                              input={filterInput}
                              options={options->SelectBox.makeOptions}
                              deselectDisable=false
                              baseComponent=icon
                              autoApply=false
                              ?maxHeight
                            />
                          </div>
                        } else {
                          React.null
                        }
                      } else {
                        React.null
                      }}
                    </div>
                  } else {
                    React.null
                  }}
                </div>
                <RenderIf condition={item.isMandatory->Option.getOr(false)}>
                  <div className="text-red-400 text-sm ml-1"> {React.string("*")} </div>
                </RenderIf>
                <RenderIf
                  condition={item.description->Option.getOr("")->LogicUtils.isNonEmptyString}>
                  <div className="text-sm text-gray-500 mx-2">
                    <ToolTip
                      description={item.description->Option.getOr("")}
                      toolTipPosition={ToolTip.Bottom}
                    />
                  </div>
                </RenderIf>
              </div>
            </div>
          </div>
        }}
      </th>
    </AddDataAttributes>
  }
}

module TableHeadingRow = {
  @react.component
  let make = (
    ~headingArray,
    ~isHighchartLegend,
    ~frozenUpto,
    ~heightHeadingClass,
    ~tableheadingClass,
    ~sortedObj,
    ~setSortedObj,
    ~filterObj,
    ~fixedWidthClass,
    ~setFilterObj,
    ~headingCenter,
    ~filterIcon=?,
    ~filterDropdownClass=?,
    ~selectAllCheckBox,
    ~setSelectAllCheckBox,
    ~isFrozen=false,
    ~lastHeadingClass="",
    ~fixLastCol=false,
    ~headerCustomBgColor=?,
    ~filterDropdownMaxHeight=?,
    ~columnFilterRow,
    ~customizeColumnNewTheme=?,
    ~tableHeadingTextClass="",
    ~stickyHeader=false,
  ) => {
    if headingArray->Array.length !== 0 {
      <thead className={stickyHeader ? "sticky top-0 z-20" : ""}>
        <tr>
          {headingArray
          ->Array.mapWithIndex((item, i) => {
            let columnFilterRow: array<filterRow> = columnFilterRow->Option.getOr([])
            let filterRow = columnFilterRow->Array.get(i)
            <TableHeadingCell
              key={Int.toString(i)}
              item
              index=i
              headingArray
              isHighchartLegend
              frozenUpto
              heightHeadingClass
              tableheadingClass
              sortedObj
              setSortedObj
              filterObj
              fixedWidthClass
              setFilterObj
              headingCenter
              ?filterIcon
              ?filterDropdownClass
              selectAllCheckBox
              setSelectAllCheckBox
              isFrozen
              lastHeadingClass
              fixLastCol
              ?headerCustomBgColor
              ?filterDropdownMaxHeight
              filterRow
              ?customizeColumnNewTheme
              tableHeadingTextClass
            />
          })
          ->React.array}
        </tr>
      </thead>
    } else {
      React.null
    }
  }
}

let useViewportFitHeight = (ref: React.ref<Nullable.t<Dom.element>>, ~enabled) => {
  let (maxHeight, setMaxHeight) = React.useState(_ => "")

  React.useLayoutEffect(() => {
    let window = Webapi.Dom.window
    let isInIframe = window->Webapi.Dom.Window.self !== window->Webapi.Dom.Window.top
    switch (enabled && !isInIframe, ref.current->Nullable.toOption) {
    | (true, Some(element)) => {
        let rec scrolledBy = (node, acc) =>
          switch node->Webapi.Dom.Element.parentElement {
          | Some(parent) => scrolledBy(parent, acc +. parent->Webapi.Dom.Element.scrollTop)
          | None => acc
          }
        let measure = () => {
          let top =
            element->Webapi.Dom.Element.getBoundingClientRect->Webapi.Dom.DomRect.top +.
              scrolledBy(element, 0.0)
          let startsAboveFold = top < window->Webapi.Dom.Window.innerHeight->Int.toFloat
          setMaxHeight(_ =>
            startsAboveFold ? `max(calc(100vh - ${top->Float.toFixed}px - 7rem), 20rem)` : ""
          )
        }
        measure()
        let observer = DOMUtils.createResizeObserver(_ => measure())
        Webapi.Dom.document
        ->Webapi.Dom.Document.asHtmlDocument
        ->Option.flatMap(Webapi.Dom.HtmlDocument.body)
        ->Option.forEach(body => observer->DOMUtils.observeElement(body))
        Some(() => observer->DOMUtils.disconnectObserver)
      }
    | _ => {
        setMaxHeight(_ => "")
        None
      }
    }
  }, [enabled])

  maxHeight
}

@react.component
let make = (
  ~title="Title",
  ~heading=[],
  ~rows,
  ~offset=0,
  ~onRowClick=?,
  ~onRowDoubleClick=?,
  ~onRowClickPresent=false,
  ~fullWidth=true,
  ~removeVerticalLines=true,
  ~removeHorizontalLines=false,
  ~evenVerticalLines=false,
  ~showScrollBar=false,
  ~setSortedObj=?,
  ~sortedObj=?,
  ~setFilterObj=?,
  ~filterObj=?,
  ~columnFilterRow=?,
  ~tableheadingClass="",
  ~tableBorderClass="",
  ~tableDataBorderClass="",
  ~collapseTableRow=false,
  ~getRowDetails=?,
  ~actualData=?,
  ~onExpandClickData as _=?,
  ~onMouseEnter=?,
  ~onMouseLeave=?,
  ~highlightText="",
  ~heightHeadingClass="h-16",
  ~frozenUpto=0,
  ~clearFormatting=false,
  ~rowHeightClass="",
  ~isMinHeightRequired=false,
  ~rowCustomClass="",
  ~enableEqualWidthCol=false,
  ~isHighchartLegend=false,
  ~headingCenter=false,
  ~filterIcon=?,
  ~filterDropdownClass=?,
  ~showHeading=true,
  ~maxTableHeight="",
  ~fitToViewport=false,
  ~labelMargin="",
  ~customFilterRowStyle="",
  ~selectAllCheckBox=?,
  ~setSelectAllCheckBox=?,
  ~isEllipsisTextRelative=true,
  ~customMoneyStyle="",
  ~ellipseClass="",
  ~selectedRowColor=?,
  ~lastHeadingClass="",
  ~showCheckbox=false,
  ~lastColClass="",
  ~fixLastCol=false,
  ~headerCustomBgColor=?,
  ~alignCellContent=?,
  ~minTableHeightClass="",
  ~filterDropdownMaxHeight=?,
  ~customizeColumnNewTheme=?,
  ~customCellColor=?,
  ~customBorderClass=?,
  ~showborderColor=true,
  ~tableHeadingTextClass="",
  ~nonFrozenTableParentClass="",
  ~showAutoScroll=false,
  ~showVerticalScroll=false,
  ~showPagination=true,
  ~highlightSelectedRow=false,
  ~freezeFirstColumn=false,
  ~customSeparation=?,
  ~visitedRows=?,
) => {
  let isMobileView = MatchMedia.useMobileChecker()
  let rowInfo: array<array<cell>> = rows
  let actualData: option<array<Nullable.t<'t>>> = actualData
  let numberOfCols = heading->Array.length
  let (selectedIndex, setSelectedIndex) = React.useState(_ => -1)

  // Validate custom separation array - numbers should be consecutive
  let validateCustomSeparation = (separationArray: array<(int, int)>) => {
    separationArray->Array.every(((start, end)) => {
      end === start + 1
    })
  }

  let customSeparationArray = switch customSeparation {
  | Some(sep) => validateCustomSeparation(sep) ? sep : []
  | None => []
  }

  open Webapi
  let totalTableWidth =
    Dom.document
    ->Dom.Document.getElementById(`table`)
    ->Option.mapOr(0, ele => ele->Document.offsetWidth)

  let equalColWidth = (totalTableWidth / numberOfCols)->Int.toString
  let fixedWidthClass = enableEqualWidthCol ? `${equalColWidth}px` : ""
  let widthClass = if fullWidth {
    "min-w-full"
  } else {
    ""
  }
  let stickCol = {"sticky left-0 z-10"}
  let scrollBarClass = if showScrollBar {
    "show-scrollbar"
  } else {
    ""
  }
  let filterPresent = heading->Array.find(head => head.showFilter)->Option.isSome

  let highlightEnabledFieldsArray = heading->Array.reduceWithIndex([], (acc, item, index) => {
    if item.highlightCellOnHover {
      let _ = Array.push(acc, index)
    }
    acc
  })

  let getRowDetails = (rowIndex: int) => {
    switch actualData {
    | Some(actualData) =>
      switch getRowDetails {
      | Some(fn) => fn(actualData->Array.get(rowIndex)->Option.getOr(Nullable.null))
      | None => React.null
      }
    | None => React.null
    }
  }

  let tableRows = (rowArr, isCustomiseColumn) => {
    rowArr
    ->Array.mapWithIndex((item: array<cell>, rowIndex) => {
      let actualIndex = offset + rowIndex
      let rowDataItem: option<'t> =
        actualData->Option.flatMap(data =>
          data->Array.get(actualIndex)->Option.flatMap(LogicUtils.getOptionalFromNullable)
        )

      let isVisited =
        visitedRows->Option.mapOr(false, config => TableUtils.isRowVisited(config, rowDataItem))

      let handleRowClick = index => {
        visitedRows->Option.forEach(config => TableUtils.markRowAsVisited(config, rowDataItem))
        onRowClick->Option.forEach(fn => fn(index))
      }

      <TableRow
        title
        key={Int.toString(actualIndex)}
        item
        rowIndex
        offset
        onRowClick={Some(handleRowClick)}
        onRowDoubleClick
        onRowClickPresent
        removeVerticalLines
        removeHorizontalLines
        evenVerticalLines
        highlightEnabledFieldsArray
        tableDataBorderClass
        collapseTableRow
        expandedRow={_ => getRowDetails(actualIndex)}
        onMouseEnter
        onMouseLeave
        highlightText
        clearFormatting
        rowHeightClass
        rowCustomClass={`${rowCustomClass} ${isCustomiseColumn ? "opacity-0" : ""}`}
        fixedWidthClass
        isHighchartLegend
        labelMargin
        isEllipsisTextRelative
        customMoneyStyle
        ellipseClass
        ?selectedRowColor
        lastColClass
        fixLastCol
        ?alignCellContent
        ?customCellColor
        selectedIndex
        setSelectedIndex
        highlightSelectedRow
        customSeparationArray
        isVisited
      />
    })
    ->React.array
  }

  let tableContainerRef = React.useRef(Nullable.null)
  let viewportFitHeight = useViewportFitHeight(
    tableContainerRef,
    ~enabled=fitToViewport &&
    maxTableHeight->LogicUtils.isEmptyString &&
    frozenUpto == 0 &&
    customizeColumnNewTheme->Option.isNone &&
    !isHighchartLegend &&
    !filterPresent &&
    !isMinHeightRequired,
  )
  let maxTableHeight =
    maxTableHeight->LogicUtils.isNonEmptyString ? maxTableHeight : viewportFitHeight
  let isHeightCapped = maxTableHeight->LogicUtils.isNonEmptyString

  let renderTableHeadingRow = (headingArray, isFrozen, isCustomiseColumn, lastHeadingClass) => {
    let columnFilterRow = switch columnFilterRow {
    | Some(filterRows) =>
      switch isFrozen {
      | true => Some(filterRows->Array.slice(~start=0, ~end=frozenUpto))
      | false => Some(filterRows->Array.sliceToEnd(~start=frozenUpto))
      }
    | None => None
    }
    let tableheadingClass =
      customizeColumnNewTheme->Option.isSome
        ? `${tableheadingClass} ${heightHeadingClass}`
        : tableheadingClass

    let customizeColumnNewTheme = isCustomiseColumn ? customizeColumnNewTheme : None
    <TableHeadingRow
      headingArray
      isHighchartLegend
      frozenUpto
      heightHeadingClass
      tableheadingClass
      sortedObj
      setSortedObj
      filterObj
      fixedWidthClass
      setFilterObj
      headingCenter
      ?filterIcon
      ?filterDropdownClass
      selectAllCheckBox
      setSelectAllCheckBox
      isFrozen
      lastHeadingClass
      fixLastCol
      ?headerCustomBgColor
      ?filterDropdownMaxHeight
      columnFilterRow
      ?customizeColumnNewTheme
      tableHeadingTextClass
      stickyHeader=isHeightCapped
    />
  }

  let tableFilterRow = (~isFrozen) => {
    switch columnFilterRow {
    | Some(filterRows) => {
        let filterRows = switch isFrozen {
        | true => filterRows->Array.slice(~start=0, ~end=frozenUpto)
        | false => filterRows->Array.sliceToEnd(~start=frozenUpto)
        }

        <TableFilterRow
          item=filterRows
          removeVerticalLines
          removeHorizontalLines
          tableDataBorderClass
          evenVerticalLines
          customFilterRowStyle
          showCheckbox
          customSeparationArray
        />
      }

    | None => React.null
    }
  }

  let frozenHeading = heading->Array.slice(~start=0, ~end=frozenUpto)
  let frozenCustomiseColumnHeading = [
    makeHeaderInfo(~key="", ~title="Customize Column", ~showMultiSelectCheckBox=true),
  ]
  let frozenRow = rowInfo->Array.map(row => {
    row->Array.slice(~start=0, ~end=frozenUpto)
  })

  let remainingHeading = heading->Array.sliceToEnd(~start=frozenUpto)
  let remainingRow = rowInfo->Array.map(row => {
    row->Array.sliceToEnd(~start=frozenUpto)
  })

  let frozenTableWidthClass = isMobileView ? "w-48" : "w-auto"

  let parentBoderColor = "border rounded-lg  dark:border-jp-gray-960"

  let boderColor = !showborderColor ? "" : " dark:border-jp-gray-960"

  let frozenTable = {
    <table
      className={`table-auto ${frozenTableWidthClass} ${parentBoderColor} ${tableBorderClass} ${stickCol}`}>
      <RenderIf condition=showHeading>
        {renderTableHeadingRow(frozenHeading, true, false, lastHeadingClass)}
      </RenderIf>
      <tbody>
        {tableFilterRow(~isFrozen=true)}
        {tableRows(frozenRow, false)}
      </tbody>
    </table>
  }

  let totalLength = rowInfo->Array.length

  let customizeColumn = {
    <table className={`table-auto rounded-lg sticky right-0 !px-0 !py-0 z-10`}>
      <RenderIf condition=showHeading>
        {renderTableHeadingRow(
          frozenCustomiseColumnHeading,
          true,
          true,
          `${lastHeadingClass} rounded-tl-none rounded-tr-lg`,
        )}
      </RenderIf>
      <tbody>
        {tableRows(
          Array.fromInitializer(~length=totalLength, i => i + 1)->Array.map(_ => [Text("")]),
          true,
        )}
      </tbody>
    </table>
  }

  let tableBorderClass = if isHighchartLegend {
    `table-auto ${widthClass}`
  } else {
    `table-auto ${widthClass} ${tableBorderClass} ${boderColor} rounded-lg`
  }
  let (lclFilterOpen, _) = React.useContext(DataTableFilterOpenContext.filterOpenContext)

  let nonFrozenTable = {
    <table id="table" className=tableBorderClass>
      <RenderIf condition=showHeading>
        {renderTableHeadingRow(remainingHeading, false, false, `${lastHeadingClass}`)}
      </RenderIf>
      <tbody>
        {tableFilterRow(~isFrozen=false)}
        {tableRows(remainingRow, false)}
      </tbody>
    </table>
  }
  let parentMinWidthClass = frozenUpto > 0 ? "min-w-max" : ""
  let childMinWidthClass = frozenUpto > 0 ? "" : "min-w-full"
  let overflowClass =
    lclFilterOpen->Dict.valuesToArray->Array.reduce(false, (acc, item) => item || acc)
      ? ""
      : isMinHeightRequired
      ? ""
      : "overflow-scroll"
  let roundedBorders = showPagination ? "rounded-t-lg" : "rounded-lg"
  let parentBorderRadius = !isHighchartLegend
    ? `border border-nd_br_gray-150 ${roundedBorders}`
    : ""
  let tableScrollbarCss = `
  @supports (-webkit-appearance: none) {
    .table-scrollbar {
      scrollbar-width: auto;
      scrollbar-color: #CACFD8; 
    }

    .table-scrollbar::-webkit-scrollbar {
      display: block;
      height: 6px;
      width: 5px;
    }

    .table-scrollbar::-webkit-scrollbar-thumb {
      background-color: #CACFD8; 
      border-radius: 3px;
    }

    .table-scrollbar::-webkit-scrollbar-track {
      display:none;
    }
  }
    `
  let autoscrollcss = showAutoScroll ? "table-scrollbar" : ""
  let verticalScroll = !showVerticalScroll && !isHeightCapped ? "overflow-y-hidden" : ""
  let frozenFirstColumnCss = if freezeFirstColumn {
    `
  .loadedTable th:first-child,
  .loadedTable .tableHeader:first-child {
    position: sticky !important;
    left: 0 !important;
    z-index: 20 !important;
    background-color: rgb(245 247 250) !important;
  }
  .loadedTable .dark th:first-child,
  .loadedTable .dark .tableHeader:first-child {
    background-color: rgb(31 41 55) !important;
  }
   .loadedTable td:first-child {
    position: sticky !important;
    left: 0 !important;
    z-index: 10 !important;
    background-color: white !important;
  } 
  .loadedTable .dark td:first-child {
    background-color: rgb(31 41 55) !important;
  }
  .loadedTable th:first-child::after,
  .loadedTable td:first-child::after {
    content: '';
    position: absolute;
    top: 0;
    right: -1px;
    bottom: 0;
    width: 1px;
    background: #e5e7eb;
    pointer-events: none;
  }
  .loadedTable .dark th:first-child::after,
  .loadedTable .dark td:first-child::after {
    background: #374151;
  }
  `
  } else {
    ""
  }

  // Horizontal tables keep their scrollbar at the table's own bottom edge, which falls below
  // the fold on tall tables and is then unreachable with a mouse. This floats a synced scrollbar
  // at the bottom of the viewport while the table is tall enough to hide its native one.
  let scrollContainerRef = React.useRef(Nullable.null)
  let floatingScrollRef = React.useRef(Nullable.null)
  let (floatingScrollbar, setFloatingScrollbar) = React.useState(_ => None)

  let updateFloatingScrollbar = () => {
    switch scrollContainerRef.current->Nullable.toOption {
    | Some(el) =>
      let hasOverflow = Webapi.Dom.Element.scrollWidth(el) > Webapi.Dom.Element.clientWidth(el)
      let rect = el->Webapi.Dom.Element.getBoundingClientRect
      let viewportHeight = Webapi.Dom.Window.innerHeight(Webapi.Dom.window)->Int.toFloat
      let nativeScrollbarOutOfView =
        Webapi.Dom.DomRect.bottom(rect) > viewportHeight &&
          Webapi.Dom.DomRect.top(rect) < viewportHeight
      let next = if hasOverflow && nativeScrollbarOutOfView {
        Some((
          Webapi.Dom.DomRect.left(rect),
          Webapi.Dom.DomRect.width(rect),
          Webapi.Dom.Element.scrollWidth(el)->Int.toFloat,
        ))
      } else {
        None
      }
      setFloatingScrollbar(prev => prev == next ? prev : next)
    | None => setFloatingScrollbar(prev => prev == None ? prev : None)
    }
  }

  let syncScrollLeft = (~fromEl, ~toEl) => {
    let target = Webapi.Dom.Element.scrollLeft(fromEl)
    if Webapi.Dom.Element.scrollLeft(toEl) != target {
      Webapi.Dom.Element.setScrollLeft(toEl, target)
    }
  }

  let syncMainFromFloating = () => {
    switch (
      scrollContainerRef.current->Nullable.toOption,
      floatingScrollRef.current->Nullable.toOption,
    ) {
    | (Some(mainEl), Some(floatingEl)) => syncScrollLeft(~fromEl=floatingEl, ~toEl=mainEl)
    | _ => ()
    }
  }

  let syncFloatingFromMain = () => {
    switch (
      scrollContainerRef.current->Nullable.toOption,
      floatingScrollRef.current->Nullable.toOption,
    ) {
    | (Some(mainEl), Some(floatingEl)) => syncScrollLeft(~fromEl=mainEl, ~toEl=floatingEl)
    | _ => ()
    }
  }

  let isFloatingScrollbarVisible = floatingScrollbar->Option.isSome
  React.useEffect(() => {
    if isFloatingScrollbarVisible {
      syncFloatingFromMain()
    }
    None
  }, [isFloatingScrollbarVisible])

  React.useEffect(() => {
    if showAutoScroll {
      let handleScrollOrResize = _ => updateFloatingScrollbar()
      let resizeObserver = DOMUtils.createResizeObserver(_ => updateFloatingScrollbar())
      scrollContainerRef.current
      ->Nullable.toOption
      ->Option.forEach(el => {
        DOMUtils.observeElement(resizeObserver, el)
        el
        ->Webapi.Dom.Element.firstElementChild
        ->Option.forEach(child => DOMUtils.observeElement(resizeObserver, child))
      })
      updateFloatingScrollbar()
      Webapi.Dom.Window.addEventListenerWithOptions(
        Webapi.Dom.window,
        "scroll",
        handleScrollOrResize,
        {"capture": true, "once": false, "passive": true},
      )
      Webapi.Dom.Window.addEventListener(Webapi.Dom.window, "resize", handleScrollOrResize)
      Some(
        () => {
          DOMUtils.disconnectObserver(resizeObserver)
          Webapi.Dom.Window.removeEventListenerWithOptions(
            Webapi.Dom.window,
            "scroll",
            handleScrollOrResize,
            {"capture": true, "passive": true},
          )
          Webapi.Dom.Window.removeEventListener(Webapi.Dom.window, "resize", handleScrollOrResize)
        },
      )
    } else {
      None
    }
  }, (showAutoScroll, rows->Array.length))

  <div
    ref={tableContainerRef->ReactDOM.Ref.domRef}
    className={`flex flex-row items-stretch ${scrollBarClass} loadedTable ${parentMinWidthClass} ${customBorderClass->Option.getOr(
        parentBorderRadius,
      )}`}
    style={
      minHeight: {
        minTableHeightClass->LogicUtils.isNonEmptyString
          ? minTableHeightClass
          : filterPresent || isMinHeightRequired
          ? "25rem"
          : ""
      },
      maxHeight: maxTableHeight,
    } //replaced "overflow-auto" -> to be tested with master
  >
    <RenderIf condition={frozenUpto > 0}> {frozenTable} </RenderIf>
    <style> {React.string(tableScrollbarCss)} </style>
    <RenderIf condition={freezeFirstColumn}>
      <style> {React.string(frozenFirstColumnCss)} </style>
    </RenderIf>
    <div
      ref={scrollContainerRef->ReactDOM.Ref.domRef}
      onScroll={_ => {
        syncFloatingFromMain()
        updateFloatingScrollbar()
      }}
      className={`flex-1 ${overflowClass} no-scrollbar rounded-lg ${childMinWidthClass} ${nonFrozenTableParentClass} ${autoscrollcss} ${verticalScroll} `}>
      nonFrozenTable
    </div>
    <RenderIf condition={showAutoScroll && floatingScrollbar->Option.isSome}>
      {switch floatingScrollbar {
      | Some((left, width, scrollWidth)) =>
        <div
          ref={floatingScrollRef->ReactDOM.Ref.domRef}
          onScroll={_ => syncMainFromFloating()}
          className="fixed bottom-1 z-40 table-scrollbar overflow-x-scroll overflow-y-hidden"
          style={ReactDOM.Style.make(
            ~left=`${left->Float.toString}px`,
            ~width=`${width->Float.toString}px`,
            ~height="10px",
            (),
          )}>
          <div
            style={ReactDOM.Style.make(
              ~width=`${scrollWidth->Float.toString}px`,
              ~height="1px",
              (),
            )}
          />
        </div>
      | None => React.null
      }}
    </RenderIf>
    {switch customizeColumnNewTheme {
    | Some(customizeColumnObj) =>
      <RenderIf condition={customizeColumnObj.customizeColumnUi !== React.null}>
        {customizeColumn}
      </RenderIf>
    | None => React.null
    }}
  </div>
}
