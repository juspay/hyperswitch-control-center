open LogicUtils
open ExplorerTypes
open ExplorerDescriptions

let getBlankSplitNote = (selection, dataset) =>
  selection.split
  ->Array.filterWithIndex((_, index) =>
    dataset.groups->isNonEmptyArray &&
      dataset.groups->Array.every(group =>
        group.values->getValueFromArray(index, "")->isEmptyString
      )
  )
  ->Array.map(key =>
    `${dimensionLabel(key)} is blank for everything counted in this measure, so it can't split it.`
  )
  ->Array.joinWith(" ")
