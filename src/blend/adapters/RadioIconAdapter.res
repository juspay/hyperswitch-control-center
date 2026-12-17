type size = CheckBoxIconAdapter.size

@react.component
let make = (~isSelected, ~isDisabled=false, ~setIsSelected=?, ~size: size=Small) => {
  open LogicUtils

  let mapSize = (s: size) =>
    switch s {
    | Small => RadioBinding.Small
    | Large => RadioBinding.Medium
    }

  let onChange = setIsSelected->mapOptionOrDefault(_e => (), fn => _e => fn(true))

  <RadioBinding checked={isSelected} onChange disabled={isDisabled} size={mapSize(size)} />
}
