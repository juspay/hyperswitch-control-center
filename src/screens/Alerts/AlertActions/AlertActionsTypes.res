type alertActionType =
  | @as("notification") Notification
  | @as("silence") Silence
  | @as("grouping") Grouping
  | @as("unknown") UnknownActionType

type chatProvider =
  | @as("slack") Slack
  | @as("xyne") Xyne

type alertActionStatus =
  | @as("active") Active
  | @as("inactive") Inactive
  | @as("archived") Archived
  | @as("unknown") UnknownActionStatus

type matchOperator =
  | @as("eq") Equals
  | @as("ne") NotEquals
  | @as("regex") Regex

type matchRule = {
  key: string,
  op: matchOperator,
  value: string,
}

type alertAction = {
  id: string,
  actionType: alertActionType,
  status: alertActionStatus,
  priority: int,
  matchRules: array<matchRule>,
  provider: string,
  channel: string,
  description: string,
  startsAt: string,
  endsAt: string,
  groupBy: array<string>,
}
