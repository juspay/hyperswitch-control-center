open CheckBoxBinding
open CheckedValue

type size = Small | Large

let mapSize = (s: size): CheckBoxBinding.size =>
  switch s {
  | Small => Small
  | Large => Medium
  }

@react.component
let make = (
  ~isSelected,
  ~isDisabled=false,
  ~setIsSelected=?,
  ~size: size=Small,
  ~isSelectedStateMinus=false,
  ~stopPropagationNeeded=false,
) => {
  let checkedValue = if isSelectedStateMinus && isSelected {
    fromIndeterminate("indeterminate")
  } else {
    fromBool(isSelected)
  }

  let onCheckedChange = v =>
    switch setIsSelected {
    | Some(fn) => fn(v->toBool)
    | None => ()
    }

  <div
    className="relative"
    onClick=?{stopPropagationNeeded ? Some(e => e->ReactEvent.Mouse.stopPropagation) : None}>
    <CheckBoxBinding
      checked={checkedValue} onCheckedChange disabled={isDisabled} size={mapSize(size)}
    />
  </div>
}
