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
  let {fetchAuthMethods} = AuthModuleHooks.useAuthMethods()
  let (showWorkspaceInput, setShowWorkspaceInput) = React.useState(_ => false)
  let (workspaceName, setWorkspaceName) = React.useState(_ => "")
  let (workspaceError, setWorkspaceError) = React.useState(_ => "")
  let (buttonState, setButtonState) = React.useState(_ => Button.Normal)

  let onContinueWithWorkspace = async () => {
    let name = workspaceName->String.trim->String.toLowerCase
    if !showWorkspaceInput {
      setShowWorkspaceInput(_ => true)
    } else if name->isEmptyString {
      setWorkspaceError(_ => "Enter your workspace.")
    } else if !(name->SSOUtils.isValidWorkspaceName) {
      setWorkspaceError(_ => "Enter a valid workspace.")
    } else {
      try {
        setButtonState(_ => Button.Loading)
        HyperSwitchEntryUtils.setAuthIdInSession(name)
        let _ = await fetchAuthMethods()
        setWorkspaceError(_ => "")
        setWorkspaceName(_ => "")
        setShowWorkspaceInput(_ => false)
        setButtonState(_ => Button.Normal)
        AuthUtils.redirectToLogin()
      } catch {
      | Exn.Error(e) => {
          let errorCode =
            (e->CommonAuthUtils.parseErrorMessage).code->CommonAuthUtils.errorSubCodeMapper
          setWorkspaceError(_ =>
            switch errorCode {
            | UR_70 => "Workspace not found"
            | _ => "Something went wrong, Try again"
            }
          )
          setButtonState(_ => Button.Normal)
        }
      }
    }
  }

  <>
    {PreLoginUtils.divider}
    <RenderIf condition=showWorkspaceInput>
      <form
        className="flex flex-col gap-1"
        onSubmit={ev => {
          ev->ReactEvent.Form.preventDefault
          onContinueWithWorkspace()->ignore
        }}>
        <FormRenderer.FieldWrapper
          label="Workspace"
          labelClass=CommonAuthForm.labelClass
          fieldWrapperClass=CommonAuthForm.fieldWrapperClass>
          {InputFields.textInput(~autoComplete="off", ~autoFocus=true)(
            ~input={
              name: "workspace",
              onBlur: _ => (),
              onFocus: _ => (),
              onChange: ev => {
                let value = ReactEvent.Form.target(ev)["value"]
                setWorkspaceName(_ => value)
                setWorkspaceError(_ => "")
              },
              value: workspaceName->JSON.Encode.string,
              checked: false,
            },
            ~placeholder="Enter your Workspace",
          )}
        </FormRenderer.FieldWrapper>
        <RenderIf condition={workspaceError->isNonEmptyString}>
          <p className={`${Typography.body.sm.medium} text-nd_red-500`}>
            {workspaceError->React.string}
          </p>
        </RenderIf>
      </form>
    </RenderIf>
    <Button
      text="Continue with Workspace"
      buttonType={PrimaryOutline}
      buttonState
      customButtonStyle="!w-full"
      onClick={_ => onContinueWithWorkspace()->ignore}
    />
  </>
}
