open AlertActionsTypes
open AlertActionsUtils
open LogicUtils
open Typography

module ActionCard = {
  @react.component
  let make = (
    ~action: alertAction,
    ~position=?,
    ~isDraggable=false,
    ~isDragging=false,
    ~actionButtons=React.null,
  ) => {
    <div
      className={`flex items-center gap-4 bg-white border border-nd_gray-150 rounded-lg p-4 ${isDragging
          ? "shadow-lg"
          : ""}`}>
      <RenderIf condition=isDraggable>
        <Icon name="nd-grip-vertical" size=20 className="cursor-grab text-nd_gray-400" />
      </RenderIf>
      {position->mapOptionOrDefault(React.null, position =>
        <span className={`${body.md.semibold} text-nd_gray-500 w-6`}>
          {position->Int.toString->React.string}
        </span>
      )}
      <div className="flex flex-col gap-1 w-64 min-w-0">
        <span className={`${body.md.semibold} text-nd_gray-800`}>
          {(action.actionType :> string)->snakeToTitle->React.string}
        </span>
        <span className={`${body.sm.regular} text-nd_gray-500 truncate`}>
          {action->getActionSummary->React.string}
        </span>
      </div>
      <div className="flex flex-col gap-1 flex-1 min-w-0">
        <span className={`${body.sm.medium} text-nd_gray-500`}> {"Applies to"->React.string} </span>
        <span className={`${body.md.regular} text-nd_gray-700 truncate`}>
          {action.matchRules->getMatchRulesText->React.string}
        </span>
      </div>
      <TableUtils.LabelCell
        labelColor={action.status->getActionStatusLabelColor}
        text={action.status->getActionStatusLabel}
      />
      actionButtons
    </div>
  }
}

let providerField = FormRenderer.makeFieldInfo(
  ~label="Provider",
  ~name="provider",
  ~customInput=InputFields.selectInput(
    ~options=chatProviderOptions,
    ~buttonText="Select provider",
    ~fullLength=true,
    ~deselectDisable=true,
  ),
  ~isRequired=true,
)

let channelField = FormRenderer.makeFieldInfo(
  ~label="Channel ID",
  ~name="channel",
  ~placeholder="Eg. C0BKV89MX2B",
  ~customInput=InputFields.textInput(),
  ~isRequired=true,
)

let silenceWindowField = FormRenderer.makeMultiInputFieldInfo(
  ~label="Silence window",
  ~isRequired=true,
  ~comboCustomInput=InputFields.dateRangeField(
    ~startKey="starts_at",
    ~endKey="ends_at",
    ~format="YYYY-MM-DDTHH:mm:ss[Z]",
    ~showTime=true,
    ~disablePastDates=true,
    ~numMonths=2,
    ~isTooltipVisible=false,
  ),
  ~inputFields=[],
)

let silenceReasonField = FormRenderer.makeFieldInfo(
  ~label="Reason",
  ~name="description",
  ~placeholder="Eg. Planned maintenance on the cache cluster",
  ~customInput=InputFields.textInput(),
  ~isRequired=true,
)

let groupByField = FormRenderer.makeFieldInfo(
  ~label="Group by labels",
  ~name="group_by",
  ~placeholder="Type a label key and press Enter",
  ~description="Occurrences with the same values for these labels go in one thread.",
  ~customInput=(~input, ~placeholder) =>
    InputFields.textTagInput(~input, ~placeholder, ~separateByComma=true),
  ~isRequired=true,
)

let matchRuleKeyField = prefix =>
  FormRenderer.makeFieldInfo(
    ~label="Label",
    ~name=`${prefix}.key`,
    ~placeholder="Eg. severity",
    ~customInput=InputFields.textInput(),
  )

let matchRuleOperatorField = prefix =>
  FormRenderer.makeFieldInfo(
    ~label="Operator",
    ~name=`${prefix}.op`,
    ~customInput=InputFields.selectInput(
      ~options=matchOperatorOptions,
      ~buttonText="=",
      ~fullLength=true,
      ~deselectDisable=true,
    ),
  )

let matchRuleValueField = prefix =>
  FormRenderer.makeFieldInfo(
    ~label="Value",
    ~name=`${prefix}.value`,
    ~placeholder="Eg. sev1",
    ~customInput=InputFields.textInput(),
  )

module ActionTypeCards = {
  @react.component
  let make = (~isDisabled) => {
    let actionTypeInput = ReactFinalForm.useField("alert_action_type").input
    let selectedType = actionTypeInput.value->getStringFromJson("")->actionTypeFromString

    <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
      {allActionTypes
      ->Array.map(actionType => {
        let isSelected = actionType == selectedType
        let isCardDisabled = isDisabled && !isSelected
        <div
          key={(actionType :> string)}
          className={`flex items-start gap-3 p-4 border rounded-xl ${isCardDisabled
              ? "cursor-not-allowed opacity-50"
              : "cursor-pointer"} ${isSelected
              ? "border-nd_primary_blue-500 bg-nd_primary_blue-50"
              : "border-nd_gray-150"}`}
          onClick={_ =>
            if !isDisabled {
              actionTypeInput.onChange((actionType :> string)->Identity.stringToFormReactEvent)
            }}>
          <RadioIconAdapter isSelected isDisabled=isCardDisabled />
          <div className="flex flex-col gap-1">
            <span className={`${body.md.semibold} text-nd_gray-800`}>
              {(actionType :> string)->snakeToTitle->React.string}
            </span>
            <span className={`${body.sm.regular} text-nd_gray-500`}>
              {actionType->getActionTypeDescription->React.string}
            </span>
          </div>
        </div>
      })
      ->React.array}
    </div>
  }
}

module ActionTypeFields = {
  @react.component
  let make = () => {
    let actionType =
      ReactFinalForm.useField("alert_action_type").input.value
      ->getStringFromJson("")
      ->actionTypeFromString

    switch actionType {
    | Notification =>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-x-6 gap-y-2">
        <FormRenderer.FieldRenderer field=providerField fieldWrapperClass="w-full" />
        <FormRenderer.FieldRenderer
          field=channelField fieldWrapperClass="w-full" showErrorOnChange=true
        />
      </div>
    | Silence =>
      <div className="flex flex-col gap-2">
        <FormRenderer.FieldRenderer field=silenceWindowField />
        <FormRenderer.FieldRenderer
          field=silenceReasonField fieldWrapperClass="w-full" showErrorOnChange=true
        />
      </div>
    | Grouping =>
      <FormRenderer.FieldRenderer
        field=groupByField fieldWrapperClass="w-full" showErrorOnChange=true
      />
    | UnknownActionType => React.null
    }
  }
}

module MatchRuleRows = {
  @react.component
  let make = () => {
    let matchRulesInput = ReactFinalForm.useField("match_rules").input
    let matchRules = matchRulesInput.value->getArrayFromJson([])
    let setMatchRules = rows =>
      matchRulesInput.onChange(rows->Identity.arrayOfGenericTypeToFormReactEvent)

    <div className="flex flex-col gap-3">
      <div className={`${body.md.medium} text-nd_gray-600`}> {"Applies to"->React.string} </div>
      <div className={`${body.sm.regular} text-nd_gray-500`}>
        {"Only occurrences whose labels match every condition. Leave empty to apply to every occurrence."->React.string}
      </div>
      <LabelVisibilityContext.Provider value={false}>
        {matchRules
        ->Array.mapWithIndex((_, index) => {
          let prefix = `match_rules[${index->Int.toString}]`
          <div key={index->Int.toString} className="flex items-center gap-4">
            <FormRenderer.FieldRenderer
              field={prefix->matchRuleKeyField} fieldWrapperClass="flex-1" showErrorOnChange=true
            />
            <FormRenderer.FieldRenderer
              field={prefix->matchRuleOperatorField} fieldWrapperClass="w-24"
            />
            <FormRenderer.FieldRenderer
              field={prefix->matchRuleValueField} fieldWrapperClass="flex-1" showErrorOnChange=true
            />
            <Icon
              name="nd-cross"
              size=16
              className="text-nd_gray-400 cursor-pointer shrink-0"
              onClick={_ => setMatchRules(matchRules->Array.filterWithIndex((_, i) => i !== index))}
            />
          </div>
        })
        ->React.array}
      </LabelVisibilityContext.Provider>
      <Button
        text="Add condition"
        buttonType=Secondary
        buttonSize=Small
        customButtonStyle="!w-fit"
        leftIcon={CustomIcon(<Icon name="nd-plus" size=14 />)}
        onClick={_ =>
          setMatchRules(
            matchRules->Array.concat([
              ({key: "", op: Equals, value: ""}: matchRule)->Identity.genericTypeToJson,
            ]),
          )}
      />
    </div>
  }
}

module ActionFormModal = {
  @react.component
  let make = (
    ~ruleId,
    ~priority,
    ~action: option<alertAction>,
    ~showModal,
    ~setShowModal,
    ~onSaved,
  ) => {
    open APIUtils
    let getURL = useGetURL()
    let updateDetails = useUpdateMethod(~showErrorToast=false)
    let showToast = ToastAdapter.useShowToast()
    let {email} = React.useContext(UserInfoProvider.defaultContext).getResolvedUserInfo()
    let isEdit = action->Option.isSome

    let onSubmit = async (values, _) => {
      try {
        let (url, body) = switch action {
        | Some(action) => (
            getURL(
              ~entityName=V1(ALERTS),
              ~methodType=Post,
              ~alertsType=#ALERT_ACTION_UPDATE,
              ~id=Some(action.id),
            ),
            getActionUpdateBody(
              ~userId=email,
              ~fields=[("config", values->getDictFromJsonObject->getActionConfig)],
            ),
          )
        | None => (
            getURL(~entityName=V1(ALERTS), ~methodType=Post, ~alertsType=#ALERT_ACTION_CREATE),
            values->getActionCreateBody(~ruleId, ~userId=email, ~priority),
          )
        }
        let _ = await updateDetails(url, body, Post)
        showToast(~message=isEdit ? "Action updated" : "Action created", ~toastType=ToastSuccess)
        setShowModal(_ => false)
        onSaved()
      } catch {
      | Exn.Error(e) =>
        showToast(
          ~message=e->AlertRulesUtils.getAlertRuleErrorMessage(
            ~fallback=isEdit ? "Failed to update the action" : "Failed to create the action",
          ),
          ~toastType=ToastError,
        )
      }
      Nullable.null
    }

    <Modal
      showModal
      setShowModal
      modalHeading={isEdit ? "Edit action" : "Create action"}
      alignModal="justify-center"
      modalClass="mt-20 overflow-auto max-h-85-vh">
      <Form
        key={action->mapOptionOrDefault("new", action => action.id)}
        onSubmit
        validate=validateActionForm
        initialValues={action->mapOptionOrDefault(
          createActionInitialValues,
          getEditActionInitialValues,
        )}>
        <div className="flex flex-col gap-5 p-4 w-200 max-w-full">
          <ActionTypeCards isDisabled=isEdit />
          <ActionTypeFields />
          <MatchRuleRows />
          <RenderIf condition={!isEdit}>
            <div className={`${body.sm.regular} text-nd_gray-500`}>
              {"It is added at the end of the order. Drag it in the Actions list to change where it runs."->React.string}
            </div>
          </RenderIf>
          <div className="flex justify-end gap-2 pt-3 border-t border-nd_gray-150">
            <Button text="Cancel" buttonType=Secondary onClick={_ => setShowModal(_ => false)} />
            <FormRenderer.SubmitButton
              text={isEdit ? "Save changes" : "Create action"} showToolTip=false
            />
          </div>
        </div>
      </Form>
    </Modal>
  }
}
