@react.component
let make = (~flowType) => {
  open APIUtils
  open LogicUtils
  open FramerMotion.Motion
  open CommonAuthTypes
  open CommonAuthUtils
  open CommonAuthForm

  let getURL = useGetURL()

  let initialValues = Dict.make()->JSON.Encode.object
  let showToast = ToastAdapter.useShowToast()
  let updateDetails = useUpdateMethod(~showErrorToast=false)
  let {authStatus, setAuthStatus} = React.useContext(AuthInfoProvider.authStatusContext)

  let setResetPassword = async body => {
    try {
      let url = getURL(~entityName=V1(USERS), ~userType=#RESET_PASSWORD, ~methodType=Post)
      let _ = await updateDetails(url, body, Post)
      showToast(~message=`Password Changed Successfully`, ~toastType=ToastSuccess)
      setAuthStatus(LoggedOut)
    } catch {
    | Exn.Error(e) => {
        let err = Exn.message(e)->Option.getOr("Failed to update!")
        Exn.raiseError(err)
      }
    }
  }

  let rotatePassword = async password => {
    try {
      let url = getURL(~entityName=V1(USERS), ~userType=#ROTATE_PASSWORD, ~methodType=Post)
      let body = [("password", password->JSON.Encode.string)]->getJsonFromArrayOfJson
      let _ = await updateDetails(url, body, Post)
      showToast(~message=`Password Changed Successfully`, ~toastType=ToastSuccess)
      setAuthStatus(LoggedOut)
    } catch {
    | Exn.Error(e) => {
        let err = Exn.message(e)->Option.getOr("Failed to update!")
        Exn.raiseError(err)
      }
    }
  }

  let {branding, newAuthDesign} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  let (logoVariant, iconUrl) = switch (Window.env.urlThemeConfig.logoUrl, branding) {
  | (Some(url), true) => (IconWithURL, Some(url))
  | (Some(url), false) => (IconWithURL, Some(url))
  | _ => (IconWithText, None)
  }

  let confirmButtonAction = async password => {
    open PreLoginTypes
    open TwoFaUtils
    try {
      switch flowType {
      | FORCE_SET_PASSWORD => await rotatePassword(password)
      | _ => {
          let emailToken = authStatus->getEmailToken
          switch emailToken {
          | Some(email_token) => {
              let body = getResetpasswordBodyJson(password, email_token)
              await setResetPassword(body)
            }
          | None => Exn.raiseError("Missing Token")
          }
        }
      }
    } catch {
    | Exn.Error(e) => {
        let err = Exn.message(e)->Option.getOr("Failed to update!")
        Exn.raiseError(err)
      }
    }
  }

  let onSubmit = async (values, _) => {
    try {
      let valuesDict = values->getDictFromJsonObject
      let password = getString(valuesDict, "create_password", "")
      let _ = await confirmButtonAction(password)
    } catch {
    | Exn.Error(e) => {
        let err = Exn.message(e)->Option.getOr("Something went wrong")
        let errorCode = err->safeParse->getDictFromJsonObject->getString("code", "")
        let errorMessage = err->safeParse->getDictFromJsonObject->getString("message", "")

        if errorCode->errorSubCodeMapper === UR_29 {
          showToast(~message=errorMessage, ~toastType=ToastError)
        } else {
          showToast(~message="Password Reset Failed, Try again", ~toastType=ToastError)
          setAuthStatus(LoggedOut)
        }
      }
    }
    Nullable.null
  }

  let headerText = switch flowType {
  | FORCE_SET_PASSWORD => "Set password"
  | _ => "Reset password"
  }

  React.useEffect(_ => {
    open GlobalVars
    RescriptReactRouter.replace(appendDashboardPath(~url="/reset_password"))
    None
  }, [])

  let resetPasswordForm =
    <Form
      key="auth"
      initialValues
      validate={values =>
        TwoFaUtils.validateTotpForm(
          values,
          ["create_password", "confirm_password"],
          Some({
            key1: "create_password",
            key2: "confirm_password",
          }),
        )}
      onSubmit>
      <div className="flex flex-col gap-6">
        <h1 id="card-header" className={Typography.heading.lg.semibold}>
          {headerText->React.string}
        </h1>
        <div
          className="flex flex-col justify-evenly gap-5 h-full w-full !overflow-visible text-nd_gray-600">
          <ResetPasswordForm />
          <div id="auth-submit-btn" className="flex flex-col gap-2">
            <FormRenderer.SubmitButton
              customSubmitButtonStyle="!w-full !rounded"
              text="Confirm"
              userInteractionRequired=true
              showToolTip=false
              loadingText="Loading..."
            />
          </div>
        </div>
      </div>
    </Form>

  <>
    <RenderIf condition={newAuthDesign}>
      <CommonAuthHelper.AuthCardLayout logoVariant iconUrl>
        resetPasswordForm
      </CommonAuthHelper.AuthCardLayout>
    </RenderIf>
    <RenderIf condition={!newAuthDesign}>
      <HSwitchUtils.BackgroundImageWrapper
        customPageCss="flex flex-col items-center justify-center overflow-scroll ">
        <div
          className="h-full flex flex-col items-center justify-between text-nd_gray-0 w-full mobile:w-30-rem">
          <div className="flex flex-col items-center justify-center gap-6 flex-1 mt-4 w-30-rem">
            <Div layoutId="form" className="bg-white w-full text-black mobile:border rounded-lg">
              <div className="px-7 py-6">
                <Div layoutId="logo">
                  <HyperSwitchLogo logoHeight="h-6" logoVariant iconUrl />
                </Div>
              </div>
              <Div layoutId="border" className="border-b w-full" />
              <div className="p-7"> resetPasswordForm </div>
            </Div>
          </div>
        </div>
      </HSwitchUtils.BackgroundImageWrapper>
    </RenderIf>
  </>
}
