open AlertOccurrencesTypes
open AlertOccurrencesUtils

let defaultColumns = [
  OccurrenceId,
  RuleId,
  Severity,
  Reason,
  Value,
  Threshold,
  Description,
  CreatedAt,
]

let getHeading = colType =>
  switch colType {
  | OccurrenceId => Table.makeHeaderInfo(~key="id", ~title="Occurrence ID")
  | RuleId => Table.makeHeaderInfo(~key="rule_id", ~title="Rule ID")
  | Severity => Table.makeHeaderInfo(~key="severity", ~title="Severity")
  | Reason => Table.makeHeaderInfo(~key="reason", ~title="Reason")
  | Value => Table.makeHeaderInfo(~key="value", ~title="Value")
  | Threshold => Table.makeHeaderInfo(~key="threshold", ~title="Threshold")
  | Description => Table.makeHeaderInfo(~key="description", ~title="Description")
  | CreatedAt => Table.makeHeaderInfo(~key="created_at", ~title="When")
  }

let getCell = (occurrence: alertOccurrence, colType): Table.cell =>
  switch colType {
  | CreatedAt => AlertRulesEntity.dateCell(occurrence.createdAt)
  | RuleId =>
    CustomCell(
      <HelperComponents.CopyTextCustomComp
        customTextCss="w-32 truncate whitespace-nowrap"
        displayValue=Some(occurrence.ruleId)
        showTooltip=true
      />,
      occurrence.ruleId,
    )
  | Severity =>
    Label({
      title: occurrence.severity->AlertRulesUtils.severityLabel,
      color: occurrence.severity->severityToLabelColor,
    })
  | Reason => Text((occurrence.reason :> string)->LogicUtils.snakeToTitle)
  | Value => Text(occurrence.current->AlertRulesUtils.formatMetricValue)
  | Threshold => Text(occurrence.threshold->AlertRulesUtils.formatMetricValue)
  | Description =>
    CustomCell(
      <HelperComponents.EllipsisText
        displayValue=occurrence.description endValue=40 showCopy=false
      />,
      occurrence.description,
    )
  | OccurrenceId =>
    CustomCell(
      <HelperComponents.CopyTextCustomComp
        customTextCss="w-40 truncate whitespace-nowrap"
        displayValue=Some(occurrence.id)
        showTooltip=true
      />,
      occurrence.id,
    )
  }

let alertOccurrencesEntity = EntityType.makeEntity(
  ~uri="",
  ~getObjects=_ => [],
  ~defaultColumns,
  ~getHeading,
  ~getCell,
  ~dataKey="",
  ~getShowLink={
    occurrence => GlobalVars.appendDashboardPath(~url=occurrence.id->getOccurrencePath)
  },
)
