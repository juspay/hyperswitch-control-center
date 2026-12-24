open HyperSwitchEntryUtils

module UseDifferentWorkspace = {
  @react.component
  let make = () => {
    let {fetchAuthMethods} = AuthModuleHooks.useAuthMethods()

    let leaveWorkspace = async () => {
      try {
        removeSessionData(~key="auth_id")
        let _ = await fetchAuthMethods()
        AuthUtils.redirectToLogin()
      } catch {
      | _ => AuthUtils.redirectToLogin()
      }
    }

    <div
      className={`${Typography.body.md.regular} text-nd_gray-500 hover:text-nd_gray-700 flex items-center justify-center gap-1.5 cursor-pointer`}
      onClick={_ => leaveWorkspace()->ignore}>
      <Icon name="nd-arrow-left" size=14 />
      {"Use a different workspace"->React.string}
    </div>
  }
}

@react.component
let make = () => {
  open LogicUtils
  open CommonAuthForm
  let {fetchAuthMethods} = AuthModuleHooks.useAuthMethods()
  let (showWorkspaceInput, setShowWorkspaceInput) = React.useState(_ => false)
  let continueWithWorkspaceText = "Continue with Workspace"

  let onSubmit = async (values, _) => {
    try {
      setSessionValue(~key="auth_id", ~value=values->SSOUtils.getWorkspaceNameFromValues)
      let _ = await fetchAuthMethods()
      AuthUtils.redirectToLogin()
      Nullable.null
    } catch {
    | Exn.Error(e) => {
        let errorCode =
          (e->CommonAuthUtils.parseErrorMessage).code->CommonAuthUtils.errorSubCodeMapper
        let errorMessage = switch errorCode {
        | UR_70 => AuthUtils.workspaceNotFoundText
        | _ => "Something went wrong, Try again"
        }
        [(CommonInputFields.workspaceFieldName, errorMessage->JSON.Encode.string)]
        ->getJsonFromArrayOfJson
        ->Nullable.make
      }
    }
  }

  <>
    {PreLoginUtils.divider}
    <ReactFinalForm.Form
      initialValues={Dict.make()->JSON.Encode.object}
      subscription=ReactFinalForm.subscribeToValues
      validate=SSOUtils.validateWorkspaceForm
      onSubmit
      render={({handleSubmit}) =>
        <form onSubmit={handleSubmit} className="flex flex-col">
          <RenderIf condition={showWorkspaceInput}>
            <FramerMotion.TransitionComponent id="workspace-input">
              <div className="pb-5">
                <FormRenderer.FieldRenderer
                  field=CommonInputFields.workspaceField labelClass fieldWrapperClass
                />
              </div>
            </FramerMotion.TransitionComponent>
          </RenderIf>
          <RenderIf condition={showWorkspaceInput}>
            <FormRenderer.SubmitButton
              text=continueWithWorkspaceText
              buttonType={Secondary}
              customSubmitButtonStyle="!w-full"
              userInteractionRequired=true
              showToolTip=false
              loadingText="Loading..."
            />
          </RenderIf>
          <RenderIf condition={!showWorkspaceInput}>
            <Button
              text=continueWithWorkspaceText
              buttonType={Secondary}
              customButtonStyle="!w-full"
              onClick={_ => setShowWorkspaceInput(_ => true)}
            />
          </RenderIf>
        </form>}
    />
  </>
}
