open AlertRulesTypes
open AlertRulesUtils
open LogicUtils

let defaultColumns = [
  RuleId,
  RuleName,
  RuleStatus,
  Datasource,
  Region,
  Interval,
  NextRunAt,
  LastModifiedAt,
]

let getHeading = colType =>
  switch colType {
  | RuleId => Table.makeHeaderInfo(~key="id", ~title="Rule ID")
  | RuleName => Table.makeHeaderInfo(~key="name", ~title="Name")
  | RuleStatus => Table.makeHeaderInfo(~key="status", ~title="Status")
  | Datasource => Table.makeHeaderInfo(~key="datasource", ~title="Datasource")
  | Region => Table.makeHeaderInfo(~key="region", ~title="Region", ~customWidth="min-w-32")
  | Interval => Table.makeHeaderInfo(~key="interval_seconds", ~title="Interval")
  | NextRunAt => Table.makeHeaderInfo(~key="next_run_at", ~title="Next Run")
  | LastModifiedAt => Table.makeHeaderInfo(~key="last_modified_at", ~title="Last Modified")
  }

let dateCell = (timestamp): Table.cell => CustomCell(
  <TableUtils.DateCell
    timestamp textAlign={TableUtils.Left} hideTimeZone=true customDateStyle="DD MMM YYYY, hh:mm A"
  />,
  timestamp,
)

let getCell = (rule: alertRule, colType): Table.cell =>
  switch colType {
  | RuleId =>
    CustomCell(
      <HelperComponents.CopyTextCustomComp
        customTextCss="w-36 truncate whitespace-nowrap" displayValue=Some(rule.id) showTooltip=true
      />,
      rule.id,
    )
  | RuleName =>
    CustomCell(
      <HelperComponents.CopyTextCustomComp
        customTextCss="w-64 truncate whitespace-nowrap"
        displayValue=Some(rule.name)
        showTooltip=true
      />,
      rule.name,
    )
  | RuleStatus =>
    Label({
      title: (rule.status :> string)->capitalizeString,
      color: rule.status->getRuleStatusLabelColor,
    })
  | Datasource => {
      let datasource = (rule.datasource :> string)->snakeToTitle
      CustomCell(<div className="whitespace-nowrap"> {datasource->React.string} </div>, datasource)
    }
  | Region => Text(rule.region)
  | Interval => Text(rule.intervalSeconds->getSecondsText)
  | NextRunAt => rule.nextRunAt->dateCell
  | LastModifiedAt => rule.lastModifiedAt->dateCell
  }

let alertRulesEntity = EntityType.makeEntity(
  ~uri="",
  ~getObjects=_ => [],
  ~defaultColumns,
  ~getHeading,
  ~getCell,
  ~dataKey="",
  ~getShowLink={
    rule => GlobalVars.appendDashboardPath(~url=rule.id->getRulePath)
  },
)
