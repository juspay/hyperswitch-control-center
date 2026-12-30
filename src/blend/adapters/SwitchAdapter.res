@react.component
let make = (~isSelected, ~setIsSelected, ~isDisabled=false) => {
  <AddDataAttributes attributes=[("data-bool-value", isSelected ? "on" : "off")]>
    <div className="inline-flex items-center">
      <SwitchBinding checked=isSelected onChange=setIsSelected disabled=isDisabled />
    </div>
  </AddDataAttributes>
}
