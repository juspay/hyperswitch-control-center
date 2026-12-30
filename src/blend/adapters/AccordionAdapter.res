open LogicUtils
type accordion = {
  title: string,
  renderContent: (~currentAccordionState: bool, ~closeAccordionFn: unit => unit) => React.element,
  renderContentOnTop: option<unit => React.element>,
  onItemExpandClick?: unit => unit,
  onItemCollapseClick?: unit => unit,
}

type arrowPosition = Left | Right

@react.component
let make = (
  ~accordion: array<accordion>,
  ~arrowPosition=Left,
  ~gapClass="",
  ~singleOpen=false,
  ~initialOpenIndex=-1,
  ~initialExpandedArray=[],
) => {
  let initialOpen = if singleOpen {
    initialOpenIndex >= 0 ? [initialOpenIndex->Int.toString] : []
  } else {
    initialExpandedArray->getNonEmptyArray->Option.mapOr([], arr => arr->Array.map(Int.toString))
  }
  let (openValues, setOpenValues) = React.useState(_ => initialOpen)

  let mapChevronPosition = pos =>
    switch pos {
    | Left => AccordionBinding.Left
    | Right => AccordionBinding.Right
    }

  // Blend passes string when isMultiple=false, array<string> when isMultiple=true
  let normalizeValue = (v: AccordionBinding.Value.t): array<string> => {
    if Js.Array.isArray(v) {
      v->AccordionBinding.Value.toArray
    } else {
      let s = v->AccordionBinding.Value.toString
      s->getNonEmptyString->Option.mapOr([], s => [s])
    }
  }

  let handleValueChange = newVal => {
    let newValues = normalizeValue(newVal)

    // Fire onItemExpandClick for newly opened items
    newValues->Array.forEach(v => {
      if !(openValues->Array.includes(v)) {
        let idx = v->getIntFromString(-1)
        accordion
        ->Array.get(idx)
        ->Option.forEach(item => {
          item.onItemExpandClick->Option.forEach(fn => fn())
        })
      }
    })

    let isSwitch = singleOpen && newValues->isNonEmptyArray
    if !isSwitch {
      openValues->Array.forEach(v => {
        if !(newValues->Array.includes(v)) {
          let idx = v->getIntFromString(-1)
          accordion
          ->Array.get(idx)
          ->Option.forEach(item => {
            item.onItemCollapseClick->Option.forEach(fn => fn())
          })
        }
      })
    }

    setOpenValues(_ => newValues)
  }

  // Allows renderContent to close its own item programmatically
  let makeCloseAccordionFn = (i: int) => () => {
    setOpenValues(prev => prev->Array.filter(v => v !== i->Int.toString))
  }

  let blendValue = if singleOpen {
    openValues->getValueFromArray(0, "")->AccordionBinding.Value.fromString
  } else {
    openValues->AccordionBinding.Value.fromArray
  }

  <AccordionBinding
    accordionType=AccordionBinding.Border
    value={blendValue}
    onValueChange={handleValueChange}
    isCollapsible=true
    isMultiple={!singleOpen}
    className=gapClass>
    {accordion
    ->Array.mapWithIndex((item, i) => {
      let isOpen = openValues->Array.includes(i->Int.toString)

      let titleElem = switch item.renderContentOnTop {
      | Some(fn) => fn()
      | None => React.string(item.title)
      }

      <AccordionBinding.Item
        key={i->Int.toString}
        value={i->Int.toString}
        title={titleElem}
        chevronPosition={mapChevronPosition(arrowPosition)}>
        {item.renderContent(
          ~currentAccordionState=isOpen,
          ~closeAccordionFn=makeCloseAccordionFn(i),
        )}
      </AccordionBinding.Item>
    })
    ->React.array}
  </AccordionBinding>
}
