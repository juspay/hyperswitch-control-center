open ExplorerTypes
open ExplorerCatalog

let metricCardMeasures = selection => {
  let offered = sourceConfig(selection.source).measures
  let headlineMeasures: array<measure> = switch selection.measure {
  | #failure_rate => [#failed, #volume, #successful]
  | #not_completed_rate => [#not_completed, #volume, #success_rate]
  | #authorization_rate | #authorization_failure_rate => [
      #authorization_rate,
      #authorization_failure_rate,
      #success_rate,
      #volume,
    ]
  | _ => [#success_rate, #volume, #successful, #failed]
  }
  let hasStatusFilter =
    selection.filters->Array.some(((key, _)) => statusDimensions->Array.includes(key))
  [selection.measure]->Array.concat(
    headlineMeasures
    ->Array.filter(measure =>
      measure != selection.measure &&
      offered->Array.includes(measure) &&
      !(hasStatusFilter && ExplorerUtils.isRate(measure))
    )
    ->Array.slice(~start=0, ~end=3),
  )
}
