open APIUtils
open AlertActionsHelper
open AlertActionsTypes
open AlertActionsUtils
open AlertRulesUtils
open LogicUtils
open Typography

@react.component
let make = (~ruleId) => {
  let getURL = useGetURL()
  let fetchDetails = useGetMethod(~showErrorToast=false)
  let updateDetails = useUpdateMethod(~showErrorToast=false)
  let showToast = ToastAdapter.useShowToast()
  let showPopUp = PopUpState.useShowPopUp()
  let authorization = AlertsHooks.useAlertsManageAccess()
  let {email} = React.useContext(UserInfoProvider.defaultContext).getResolvedUserInfo()
  let (actions, setActions) = React.useState(_ => [])
  let (orderedActions, setOrderedActions) = React.useState(_ => [])
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (isSaving, setIsSaving) = React.useState(_ => false)
  let (showDeleted, setShowDeleted) = React.useState(_ => false)
  let (showActionModal, setShowActionModal) = React.useState(_ => false)
  let (editingAction, setEditingAction) = React.useState(_ => None)

  let liveActions = actions->getLiveActions
  let deletedActions = actions->getDeletedActions
  let isOrderChanged = hasOrderChanged(~orderedActions, ~liveActions)

  let getActions = async () => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      let url = getURL(
        ~entityName=V1(ALERTS),
        ~methodType=Get,
        ~alertsType=#ALERT_ACTIONS_LIST,
        ~queryParameters=Some(`rule_id=${ruleId}`),
      )
      let response = await fetchDetails(url)
      let fetchedActions = response->actionsResponseMapper
      setActions(_ => fetchedActions)
      setOrderedActions(_ => fetchedActions->getLiveActions)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | Exn.Error(e) =>
      setScreenState(_ => PageLoaderWrapper.Error(
        e->getAlertRuleErrorMessage(~fallback="Failed to fetch alert actions"),
      ))
    }
  }

  React.useEffect(() => {
    getActions()->ignore
    None
  }, [ruleId])

  let applyUpdates = async updates => {
    let _ =
      await updates
      ->Array.map(((actionId, fields)) =>
        updateDetails(
          getURL(
            ~entityName=V1(ALERTS),
            ~methodType=Post,
            ~alertsType=#ALERT_ACTION_UPDATE,
            ~id=Some(actionId),
          ),
          getActionUpdateBody(~userId=email, ~fields),
          Post,
        )
      )
      ->Promise.all
  }

  let saveUpdates = async (~temporaryUpdates=[], ~updates, ~successMessage, ~errorMessage) => {
    setIsSaving(_ => true)
    try {
      await applyUpdates(temporaryUpdates)
      await applyUpdates(updates)
      showToast(~message=successMessage, ~toastType=ToastSuccess)
    } catch {
    | Exn.Error(e) =>
      showToast(~message=e->getAlertRuleErrorMessage(~fallback=errorMessage), ~toastType=ToastError)
    }
    setIsSaving(_ => false)
    await getActions()
  }

  let saveOrder = () => {
    let (temporaryUpdates, finalUpdates) = orderedActions->getReorderPriorities
    saveUpdates(
      ~temporaryUpdates=temporaryUpdates->getPriorityUpdates,
      ~updates=finalUpdates->getPriorityUpdates,
      ~successMessage="Action order saved",
      ~errorMessage="Failed to save the action order",
    )
  }

  let setStatus = (action, status) =>
    saveUpdates(
      ~updates=action->getStatusUpdates(status),
      ~successMessage=status->getStatusUpdateMessage,
      ~errorMessage="Failed to update the alert action",
    )->ignore

  let confirmDelete = action =>
    showPopUp({
      popUpType: (Warning, WithIcon),
      heading: "Delete this action?",
      description: "It stops running on new occurrences and can't be restored. You can still view it under deleted actions."->React.string,
      handleConfirm: {text: "Delete", onClick: _ => action->setStatus(Archived)},
      handleCancel: {text: "Cancel"},
    })

  let openActionModal = action => {
    setEditingAction(_ => action)
    setShowActionModal(_ => true)
  }

  let rowButtonState: Button.buttonState = isSaving || isOrderChanged ? Disabled : Normal

  let keyExtractor = (index, action: alertAction, isDragging, _) =>
    <ActionCard
      action
      position={index + 1}
      isDraggable={authorization !== CommonAuthTypes.NoAccess}
      isDragging
      actionButtons={<div className="flex gap-2">
        <ACLButton
          authorization
          text="Edit"
          buttonType=Secondary
          buttonSize=Small
          buttonState={action.actionType === UnknownActionType ? Disabled : rowButtonState}
          onClick={_ => openActionModal(Some(action))}
        />
        <ACLButton
          authorization
          text={action.status === Active ? "Pause" : "Resume"}
          buttonType=Secondary
          buttonSize=Small
          buttonState={action.status === UnknownActionStatus ? Disabled : rowButtonState}
          onClick={_ => action->setStatus(action.status === Active ? Inactive : Active)}
        />
        <ACLButton
          authorization
          text="Delete"
          buttonType=Secondary
          buttonSize=Small
          buttonState=rowButtonState
          onClick={_ => action->confirmDelete}
        />
      </div>}
    />

  <PageLoaderWrapper screenState>
    <div className="flex flex-col gap-4 pt-4">
      <div className="flex items-center justify-between gap-4">
        <span className={`${body.md.regular} text-nd_gray-500`}>
          {"Actions run top to bottom on every occurrence they match. A silence or grouping only affects the notifications below it."->React.string}
        </span>
        <RenderIf condition={!isOrderChanged}>
          <ACLButton
            authorization
            text="Create action"
            buttonType=Primary
            buttonSize=Small
            buttonState={isSaving ? Disabled : Normal}
            customButtonStyle="!w-fit shrink-0"
            onClick={_ => openActionModal(None)}
          />
        </RenderIf>
        <RenderIf condition=isOrderChanged>
          <div className="flex gap-2 shrink-0">
            <Button
              text="Cancel"
              buttonType=Secondary
              buttonSize=Small
              onClick={_ => setOrderedActions(_ => liveActions)}
            />
            <ACLButton
              authorization
              text="Save order"
              buttonType=Primary
              buttonSize=Small
              buttonState={isSaving ? Loading : Normal}
              onClick={_ => saveOrder()->ignore}
            />
          </div>
        </RenderIf>
      </div>
      <RenderIf condition={orderedActions->isEmptyArray}>
        <NewAnalyticsHelper.NoData height="h-52" message="No actions yet" />
      </RenderIf>
      <DragDropComponent
        listItems=orderedActions
        setListItems={updatedActions => setOrderedActions(_ => updatedActions)}
        keyExtractor
        isHorizontal=false
        gap="gap-3"
        isDragDisabled={(_, _) => authorization === CommonAuthTypes.NoAccess || isSaving}
      />
      <RenderIf condition={deletedActions->isNonEmptyArray}>
        <div className="flex flex-col gap-3">
          <Button
            text={`${showDeleted ? "Hide" : "View"} deleted actions (${deletedActions
              ->Array.length
              ->Int.toString})`}
            buttonType=Secondary
            buttonSize=Small
            customButtonStyle="!w-fit"
            onClick={_ => setShowDeleted(prev => !prev)}
          />
          <RenderIf condition=showDeleted>
            {deletedActions
            ->Array.map(action => <ActionCard key=action.id action />)
            ->React.array}
          </RenderIf>
        </div>
      </RenderIf>
      <ActionFormModal
        ruleId
        priority={actions->getNextActionPriority}
        action=editingAction
        showModal=showActionModal
        setShowModal=setShowActionModal
        onSaved={() => getActions()->ignore}
      />
    </div>
  </PageLoaderWrapper>
}
