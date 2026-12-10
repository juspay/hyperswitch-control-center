module UseDifferentWorkspace = {
  @react.component
  let make = () => {
    let {fetchAuthMethods} = AuthModuleHooks.useAuthMethods()

    let leaveWorkspace = async () => {
      try {
        HyperSwitchEntryUtils.removeAuthIdFromSession()
        let _ = await fetchAuthMethods()
        AuthUtils.redirectToLogin()
      } catch {
      | _ => AuthUtils.redirectToLogin()
      }
    }

    <div
      className="text-sm text-center text-grey-650 cursor-pointer hover:underline underline-offset-2"
      onClick={_ => leaveWorkspace()->ignore}>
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
  let (buttonState, setButtonState) = React.useState(_ => Button.Normal)

  let onSubmit = async (values, _) => {
    try {
      setButtonState(_ => Button.Loading)
      HyperSwitchEntryUtils.setAuthIdInSession(values->SSOUtils.getWorkspaceNameFromValues)
      let _ = await fetchAuthMethods()
      setButtonState(_ => Button.Normal)
      AuthUtils.redirectToLogin()
      Nullable.null
    } catch {
    | Exn.Error(e) => {
        let errorCode =
          (e->CommonAuthUtils.parseErrorMessage).code->CommonAuthUtils.errorSubCodeMapper
        let errorMessage = switch errorCode {
        | UR_70 => "Workspace not found"
        | _ => "Something went wrong, Try again"
        }
        setButtonState(_ => Button.Normal)
        [("workspace", errorMessage->JSON.Encode.string)]->getJsonFromArrayOfJson->Nullable.make
      }
    }
  }

  <>
    {PreLoginUtils.divider}
    {if showWorkspaceInput {
      <ReactFinalForm.Form
        key="workspace"
        initialValues={Dict.make()->JSON.Encode.object}
        subscription=ReactFinalForm.subscribeToValues
        validate=SSOUtils.validateWorkspaceForm
        onSubmit
        render={({handleSubmit}) =>
          <form onSubmit={handleSubmit} className="flex flex-col gap-5">
            <FormRenderer.FieldRenderer
              field=CommonInputFields.workspaceField labelClass fieldWrapperClass
            />
            <Button
              text="Continue with Workspace"
              buttonType={PrimaryOutline}
              buttonState
              type_="submit"
              customButtonStyle="!w-full"
            />
          </form>}
      />
    } else {
      <Button
        text="Continue with Workspace"
        buttonType={PrimaryOutline}
        customButtonStyle="!w-full"
        onClick={_ => setShowWorkspaceInput(_ => true)}
      />
    }}
  </>
}
