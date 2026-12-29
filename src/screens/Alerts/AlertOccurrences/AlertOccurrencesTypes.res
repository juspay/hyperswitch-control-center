type occurrenceReason =
  | @as("threshold_breached") ThresholdBreached
  | @as("no_data") NoData
  | @as("unknown") UnknownReason

type alertOccurrence = {
  id: string,
  ruleId: string,
  severity: AlertRulesTypes.severity,
  reason: occurrenceReason,
  current: option<float>,
  threshold: option<float>,
  description: string,
  createdAt: string,
  lastModifiedAt: string,
}

type occurrenceSearchType =
  | @as("occurrence_id") SearchOccurrenceId
  | @as("rule_id") SearchRuleId
  | @as("unknown") UnknownOccurrenceSearchType

type cursorDirection = [#next | #previous]

type cursorValue = {
  @as("created_at") createdAt: string,
  id: string,
}

type cursor = {
  @as("sort_field") sortField: string,
  @as("cursor_value") cursorValue: option<cursorValue>,
}

type cursors = {
  next: option<cursor>,
  prev: option<cursor>,
}

type cursorPage = {
  items: array<alertOccurrence>,
  cursors: cursors,
}

type cursorPaginationResult = {
  items: array<alertOccurrence>,
  cursors: cursors,
  screenState: PageLoaderWrapper.viewType,
  goToFirstPage: unit => unit,
  goToNextPage: unit => unit,
  goToPrevPage: unit => unit,
}

type occurrencesCursorPayload = {
  limit: int,
  direction: cursorDirection,
  order: [#asc | #desc],
  @as("sort_by") sortBy: cursor,
}

type colType =
  | OccurrenceId
  | RuleId
  | Severity
  | Reason
  | Value
  | Threshold
  | Description
  | CreatedAt
