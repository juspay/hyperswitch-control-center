module Binding = {
  @module("@juspay/blend-design-system") @react.component
  external make: (
    ~children: React.element,
    ~foundationTokens: FoundationTokens.foundationThemeType=?,
    ~componentTokens: JSON.t=?,
  ) => React.element = "ThemeProvider"
}

@react.component
let make = (~children, ~foundationTokens=?, ~componentTokens=?) => {
  let (foundationTokens, componentTokens) = switch ThemeProvider.useTheme() {
  | Dark => (
      Some(FoundationTokens.darkFoundationTokens),
      Some(FoundationTokens.darkComponentTokens),
    )
  | Light => (foundationTokens, componentTokens)
  }
  <Binding ?foundationTokens ?componentTokens> children </Binding>
}
