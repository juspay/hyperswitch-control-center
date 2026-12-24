open LogicUtils
open AlertActionsTypes

let actionPriorityStep = 10

let actionTypeFromString = actionType =>
  switch actionType {
  | "notification" => Notification
  | "silence" => Silence
  | "grouping" => Grouping
  | _ => UnknownActionType
  }

let actionStatusFromString = status =>
  switch status {
  | "active" => Active
  | "inactive" => Inactive
  | "archived" => Archived
  | _ => UnknownActionStatus
  }

let matchOperatorFromString = op =>
  switch op {
  | "ne" => NotEquals
  | "regex" => Regex
  | _ => Equals
  }

let getActionStatusLabel = status =>
  switch status {
  | Archived => "Deleted"
  | Active | Inactive | UnknownActionStatus => (status :> string)->snakeToTitle
  }

let matchOperatorSymbol = op =>
  switch op {
  | Equals => "="
  | NotEquals => "≠"
  | Regex => "=~"
  }

let getStatusUpdateMessage = status =>
  switch status {
  | Active => "Action resumed"
  | Inactive => "Action paused"
  | Archived => "Action deleted"
  | UnknownActionStatus => "Action updated"
  }

let getActionStatusLabelColor = (status): TableUtils.labelColor =>
  switch status {
  | Active => LabelGreen
  | Inactive | UnknownActionStatus => LabelGray
  | Archived => LabelLightGray
  }

let itemToObjMapper = (dict): alertAction => {
  let config = dict->getDictfromDict("config")
  let destination = config->getDictfromDict("destination")
  {
    id: dict->getString("id", ""),
    actionType: config->getString("alert_action_type", "")->actionTypeFromString,
    status: dict->getString("status", "")->actionStatusFromString,
    priority: dict->getInt("priority", 0),
    matchRules: config
    ->getJsonObjectFromDict("match_rules")
    ->getArrayDataFromJson((ruleDict): matchRule => {
      key: ruleDict->getString("key", ""),
      op: ruleDict->getString("op", "")->matchOperatorFromString,
      value: ruleDict->getString("value", ""),
    }),
    provider: destination->getString("provider", ""),
    channel: destination->getString("channel", ""),
    description: config->getString("description", ""),
    startsAt: config->getString("starts_at", ""),
    endsAt: config->getString("ends_at", ""),
    groupBy: config->getStrArrayFromDict("group_by", []),
  }
}

let actionsResponseMapper = json =>
  json
  ->getDictFromJsonObject
  ->getJsonObjectFromDict("items")
  ->getArrayDataFromJson(itemToObjMapper)
  ->Array.toSorted((first, second) => Int.compare(first.priority, second.priority))

let getMatchRulesText = (matchRules: array<matchRule>) =>
  matchRules->isEmptyArray
    ? "Every occurrence"
    : matchRules
      ->Array.map(rule => `${rule.key} ${rule.op->matchOperatorSymbol} ${rule.value}`)
      ->Array.joinWith(", ")

let getActionSummary = (action: alertAction) =>
  switch action.actionType {
  | Notification => `${action.provider->capitalizeString} · ${action.channel}`
  | Grouping => `By ${action.groupBy->Array.joinWith(", ")}`
  | Silence => action.description
  | UnknownActionType => ""
  }

let getLiveActions = (actions: array<alertAction>) =>
  actions->Array.filter(action => action.status !== Archived)

let getDeletedActions = (actions: array<alertAction>) =>
  actions->Array.filter(action => action.status === Archived)

let hasOrderChanged = (~orderedActions: array<alertAction>, ~liveActions: array<alertAction>) =>
  orderedActions->Array.map(action => action.id) != liveActions->Array.map(action => action.id)

let getReorderPriorities = (orderedActions: array<alertAction>) => {
  let targets =
    orderedActions->Array.mapWithIndex((action, index) => (
      action,
      (index + 1) * actionPriorityStep,
    ))
  let changed = targets->Array.filter(((action, priority)) => action.priority !== priority)
  let highestPriority =
    targets->Array.reduce(0, (highest, (action, priority)) =>
      Math.Int.max(highest, Math.Int.max(action.priority, priority))
    )
  let temporaryUpdates =
    changed->Array.mapWithIndex(((action, _), index) => (action.id, highestPriority + 1 + index))
  let finalUpdates = changed->Array.map(((action, priority)) => (action.id, priority))
  (temporaryUpdates, finalUpdates)
}

let getStatusUpdates = (action: alertAction, status: alertActionStatus) => [
  (action.id, [("status", (status :> string)->JSON.Encode.string)]),
]

let getPriorityUpdates = updates =>
  updates->Array.map(((actionId, priority)) => (
    actionId,
    [("priority", priority->JSON.Encode.int)],
  ))

let getActionUpdateBody = (~userId, ~fields) =>
  [("user_id", userId->JSON.Encode.string)]->Array.concat(fields)->getJsonFromArrayOfJson

let allActionTypes = [Notification, Silence, Grouping]

let getActionTypeDescription = actionType =>
  switch actionType {
  | Notification => "Send matching occurrences to a chat channel"
  | Silence => "Mute matching occurrences for a time window"
  | Grouping => "Thread occurrences that share label values"
  | UnknownActionType => ""
  }

let chatProviderOptions: array<SelectBox.dropdownOption> = [Slack, Xyne]->Array.map((
  provider
): SelectBox.dropdownOption => {
  label: (provider :> string)->snakeToTitle,
  value: (provider :> string),
})

let matchOperatorOptions: array<SelectBox.dropdownOption> = [Equals, NotEquals, Regex]->Array.map((
  op
): SelectBox.dropdownOption => {
  label: op->matchOperatorSymbol,
  value: (op :> string),
})

let createActionInitialValues =
  [
    ("alert_action_type", (Notification :> string)->JSON.Encode.string),
    ("provider", (Slack :> string)->JSON.Encode.string),
    ("match_rules", []->JSON.Encode.array),
  ]->getJsonFromArrayOfJson

let getEditActionInitialValues = (action: alertAction) =>
  [
    ("alert_action_type", (action.actionType :> string)->JSON.Encode.string),
    ("provider", action.provider->JSON.Encode.string),
    ("channel", action.channel->JSON.Encode.string),
    ("starts_at", action.startsAt->JSON.Encode.string),
    ("ends_at", action.endsAt->JSON.Encode.string),
    ("description", action.description->JSON.Encode.string),
    ("group_by", action.groupBy->getJsonFromArrayOfString),
    ("match_rules", action.matchRules->Identity.genericTypeToJson),
  ]->getJsonFromArrayOfJson

let getNextActionPriority = (actions: array<alertAction>) =>
  actions
  ->getLiveActions
  ->Array.reduce(0, (highest, action) => Math.Int.max(highest, action.priority)) +
    actionPriorityStep

let getActionConfig = dict => {
  let actionType = dict->getString("alert_action_type", "")->actionTypeFromString
  let typeFields = switch actionType {
  | Notification => [
      ("notification_config_version", "v1"->JSON.Encode.string),
      (
        "destination",
        [
          ("provider", dict->getString("provider", "")->JSON.Encode.string),
          ("channel", dict->getString("channel", "")->String.trim->JSON.Encode.string),
        ]->getJsonFromArrayOfJson,
      ),
    ]
  | Silence => [
      ("silence_config_version", "v1"->JSON.Encode.string),
      ("starts_at", dict->getString("starts_at", "")->JSON.Encode.string),
      ("ends_at", dict->getString("ends_at", "")->JSON.Encode.string),
      ("description", dict->getString("description", "")->String.trim->JSON.Encode.string),
    ]
  | Grouping => [
      ("grouping_config_version", "v1"->JSON.Encode.string),
      ("group_by", dict->getStrArrayFromDict("group_by", [])->getJsonFromArrayOfString),
    ]
  | UnknownActionType => []
  }
  [
    ("alert_action_type", (actionType :> string)->JSON.Encode.string),
    (
      "match_rules",
      dict
      ->getJsonObjectFromDict("match_rules")
      ->getArrayDataFromJson((ruleDict): matchRule => {
        key: ruleDict->getString("key", "")->String.trim,
        op: ruleDict->getString("op", "")->matchOperatorFromString,
        value: ruleDict->getString("value", "")->String.trim,
      })
      ->Array.filter(rule => rule.key->isNonEmptyString)
      ->Identity.genericTypeToJson,
    ),
  ]
  ->Array.concat(typeFields)
  ->getJsonFromArrayOfJson
}

let getActionCreateBody = (values, ~ruleId, ~userId, ~priority) =>
  [
    ("user_id", userId->JSON.Encode.string),
    ("rule_id", ruleId->JSON.Encode.string),
    ("priority", priority->JSON.Encode.int),
    ("config", values->getDictFromJsonObject->getActionConfig),
  ]->getJsonFromArrayOfJson

let getMatchRuleErrors = ruleDict => {
  let rowErrors = Dict.make()
  let hasKey = ruleDict->getString("key", "")->String.trim->isNonEmptyString
  let hasValue = ruleDict->getString("value", "")->String.trim->isNonEmptyString
  if !hasKey && hasValue {
    rowErrors->Dict.set("value", "Add a label for this value"->JSON.Encode.string)
  } else if hasKey && !hasValue {
    rowErrors->Dict.set("key", "Add a value for this label"->JSON.Encode.string)
  }
  rowErrors->JSON.Encode.object
}

let validateActionForm = values => {
  let dict = values->getDictFromJsonObject
  let isEmptyField = field => dict->getString(field, "")->String.trim->isEmptyString
  let missingFields = switch dict->getString("alert_action_type", "")->actionTypeFromString {
  | Notification => ["provider", "channel"]->Array.filter(isEmptyField)
  | Silence => ["starts_at", "ends_at", "description"]->Array.filter(isEmptyField)
  | Grouping => dict->getStrArrayFromDict("group_by", [])->isEmptyArray ? ["group_by"] : []
  | UnknownActionType => []
  }
  let errors =
    missingFields->Array.map(field => (field, "Required"->JSON.Encode.string))->Dict.fromArray
  let matchRuleErrors =
    dict->getJsonObjectFromDict("match_rules")->getArrayDataFromJson(getMatchRuleErrors)
  if matchRuleErrors->Array.some(rowErrors => !(rowErrors->getDictFromJsonObject->isEmptyDict)) {
    errors->Dict.set("match_rules", matchRuleErrors->JSON.Encode.array)
  }
  errors->JSON.Encode.object
}
