@react.component
let make = (~children) => {
  <BlendContext.Provider value=true> children </BlendContext.Provider>
}
