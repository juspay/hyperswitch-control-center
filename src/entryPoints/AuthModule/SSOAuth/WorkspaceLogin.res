module UseDifferentWorkspace = {
  @react.component
  let make = () => {
    let {fetchAuthMethods} = AuthModuleHooks.useAuthMethods()

    let leaveWorkspace = async () => {
      HyperSwitchEntryUtils.removeAuthIdFromSession()
      let _ = await fetchAuthMethods()
      AuthUtils.redirectToLogin()
    }

    <div
      className={`${Typography.body.md.regular} text-center text-grey-650 cursor-pointer hover:underline underline-offset-2`}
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

  let onSubmit = async (values, _) => {
    try {
      HyperSwitchEntryUtils.setAuthIdInSession(values->SSOUtils.getWorkspaceNameFromValues)
      let _ = await fetchAuthMethods()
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
        [(CommonInputFields.workspaceFieldName, errorMessage->JSON.Encode.string)]
        ->getJsonFromArrayOfJson
        ->Nullable.make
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
            <FormRenderer.SubmitButton
              text="Continue with Workspace"
              buttonType={PrimaryOutline}
              customSubmitButtonStyle="!w-full"
              userInteractionRequired=true
              showToolTip=false
              loadingText="Loading..."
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
