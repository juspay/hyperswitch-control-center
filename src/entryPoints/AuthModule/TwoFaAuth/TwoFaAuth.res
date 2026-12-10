@react.component
let make = (~setAuthStatus, ~authType, ~setAuthType) => {
  open APIUtils
  open CommonAuthForm
  open GlobalVars
  open LogicUtils
  open TwoFaUtils
  open AuthProviderTypes
  let getURL = useGetURL()
  let url = RescriptReactRouter.useUrl()

  let mixpanelEvent = MixpanelHook.useSendEvent()
  let setMixpanelIdentity = MixpanelHook.useSetIdentity()

  let initialValues = Dict.make()->JSON.Encode.object
  let clientCountry = HSwitchUtils.getBrowserDetails().clientCountry
  let country = clientCountry.isoAlpha2->CountryUtils.getCountryCodeStringFromVariant
  let showToast = ToastAdapter.useShowToast()
  let updateDetails = useUpdateMethod(~showErrorToast=false)
  let (email, setEmail) = React.useState(_ => "")
  let featureFlagValues = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let authId = HyperSwitchEntryUtils.getSessionData(~key="auth_id")
  let themeId = HyperSwitchEntryUtils.getThemeIdfromStore()->Option.getOr("")
  let domain = HSLocalStorage.getDomainfromStore()->Option.getOr("")
  let {
    isMagicLinkEnabled,
    isSignUpAllowed,
    checkAuthMethodExists,
  } = AuthModuleHooks.useAuthMethods()
  let (signUpAllowed, signupMethod) = isSignUpAllowed()
  let handleAuthError = e => {
    open CommonAuthUtils
    let error = e->parseErrorMessage
    switch error.code->errorSubCodeMapper {
    | UR_03 => "An account already exists with this email"
    | UR_05 => {
        setAuthType(_ => CommonAuthTypes.ResendVerifyEmail)
        "Kindly verify your account"
      }
    | UR_16 => "Please use a valid email"
    | UR_01 => "Incorrect email or password"
    | UR_67 => "Account locked after too many failed sign in attempts. Please try again later"
    | UR_70 => "Workspace not found"
    | FE_429 => error.message
    | _ => "Register failed, Try again"
    }
  }
  let getUserWithEmail = async body => {
    try {
      let url = if featureFlagValues.authV2 {
        getURL(
          ~entityName=V1(USERS),
          ~userType=#CONNECT_ACCOUNT_V2,
          ~methodType=Post,
          ~queryParameters=Some(
            authId->isNonEmptyString
              ? `auth_owner_name=${authId->encodeURIComponent}&theme_id=${themeId}`
              : `theme_id=${themeId}`,
          ),
        )
      } else {
        getURL(
          ~entityName=V1(USERS),
          ~userType=#CONNECT_ACCOUNT,
          ~methodType=Post,
          ~queryParameters=Some(`auth_id=${authId}&domain=${domain}&theme_id=${themeId}`), // todo: domain shall be removed from query params later
        )
      }
      let res = await updateDetails(url, body, Post)
      let valuesDict = res->getDictFromJsonObject
      let magicLinkSent = valuesDict->LogicUtils.getBool("is_email_sent", false)

      if magicLinkSent {
        setAuthType(_ =>
          switch authType {
          | CommonAuthTypes.MagicLinkFallback | CommonAuthTypes.MagicLinkFallbackEmailSent =>
            CommonAuthTypes.MagicLinkFallbackEmailSent
          | _ => MagicLinkEmailSent
          }
        )
      } else {
        showToast(~message="Failed to send an email, Try again", ~toastType=ToastError)
      }
    } catch {
    | Exn.Error(e) =>
      let errorCode =
        (e->CommonAuthUtils.parseErrorMessage).code->CommonAuthUtils.errorSubCodeMapper
      switch (authType, errorCode) {
      | (CommonAuthTypes.MagicLinkFallback, UR_01)
      | (CommonAuthTypes.MagicLinkFallbackEmailSent, UR_01) =>
        setAuthType(_ => MagicLinkFallbackEmailSent)
      | _ => showToast(~message={e->handleAuthError}, ~toastType=ToastError)
      }
    }
    Nullable.null
  }

  let getUserWithEmailPassword = async (body, userType, ~fallbackToMagicLink=false) => {
    try {
      let url = getURL(~entityName=V1(USERS), ~userType, ~methodType=Post)
      let res = await updateDetails(url, body, Post)
      setAuthStatus(PreLogin(AuthUtils.getPreLoginInfo(res)))
    } catch {
    | Exn.Error(e) =>
      let errorCode =
        (e->CommonAuthUtils.parseErrorMessage).code->CommonAuthUtils.errorSubCodeMapper
      switch (fallbackToMagicLink, errorCode) {
      | (true, UR_01) | (true, UR_67) => setAuthType(_ => CommonAuthTypes.MagicLinkFallback)
      | _ => showToast(~message={e->handleAuthError}, ~toastType=ToastError)
      }
    }
    Nullable.null
  }

  let openPlayground = _ => {
    open CommonAuthUtils
    let body = getEmailPasswordBody(playgroundUserEmail, playgroundUserPassword, country)
    getUserWithEmailPassword(body, #SIGNINV2)->ignore
    HSLocalStorage.setIsPlaygroundInLocalStorage(true)
  }

  let setResetPassword = async body => {
    try {
      // Need to check this
      let url = getURL(~entityName=V1(USERS), ~userType=#RESET_PASSWORD, ~methodType=Post)
      let _ = await updateDetails(url, body, Post)
      let _ = CommonAuthUtils.clearLocalStorage()
      showToast(~message=`Password Changed Successfully`, ~toastType=ToastSuccess)
      setAuthType(_ => LoginWithEmail)
    } catch {
    | _ => showToast(~message="Password Reset Failed, Try again", ~toastType=ToastError)
    }
    Nullable.null
  }

  let setForgetPassword = async body => {
    try {
      // Need to check this
      let url = getURL(
        ~entityName=V1(USERS),
        ~userType=#FORGOT_PASSWORD,
        ~methodType=Post,
        ~queryParameters=Some(`auth_id=${authId}&theme_id=${themeId}`),
      )
      let _ = await updateDetails(url, body, Post)
      setAuthType(_ => ForgetPasswordEmailSent)
      showToast(~message="Please check your registered e-mail", ~toastType=ToastSuccess)
    } catch {
    | _ => showToast(~message="Forgot Password Failed, Try again", ~toastType=ToastError)
    }
    Nullable.null
  }

  let resendVerifyEmail = async body => {
    try {
      // Need to check this
      let url = getURL(
        ~entityName=V1(USERS),
        ~userType=#VERIFY_EMAIL_REQUEST,
        ~methodType=Post,
        ~queryParameters=Some(`auth_id=${authId}&theme_id=${themeId}`),
      )
      let _ = await updateDetails(url, body, Post)
      setAuthType(_ => ResendVerifyEmailSent)
      showToast(~message="Please check your registered e-mail", ~toastType=ToastSuccess)
    } catch {
    | _ => showToast(~message="Resend mail failed, Try again", ~toastType=ToastError)
    }
    Nullable.null
  }

  let logMixpanelEvents = email => {
    open CommonAuthTypes
    switch authType {
    | LoginWithPassword => mixpanelEvent(~eventName=`signin_using_email&password`, ~email)
    | LoginWithEmail => mixpanelEvent(~eventName=`signin_using_magic_link`, ~email)
    | SignUP => mixpanelEvent(~eventName=`signup_using_magic_link`, ~email)
    | _ => ()
    }
  }

  let onSubmit = async (values, _) => {
    try {
      open CommonAuthUtils
      let valuesDict = values->getDictFromJsonObject
      let email = valuesDict->getString("email", "")
      setEmail(_ => email)
      logMixpanelEvents(email)
      setMixpanelIdentity(~distinctId=email)->ignore

      let _ = await (
        switch (signupMethod, signUpAllowed, isMagicLinkEnabled(), authType) {
        | (MAGIC_LINK, true, true, SignUP) => {
            let body = getEmailBody(email, ~country)
            getUserWithEmail(body)
          }
        | (PASSWORD, true, _, SignUP) => {
            let password = getString(valuesDict, "password", "")
            let body = getEmailPasswordBody(email, password, country)
            getUserWithEmailPassword(body, #SIGNUP)
          }

        | (_, _, true, LoginWithEmail) | (_, _, true, MagicLinkFallback) => {
            let body = getEmailBody(email, ~country)
            getUserWithEmail(body)
          }

        | (_, _, magicLinkEnabled, LoginWithPassword) => {
            let password = getString(valuesDict, "password", "")
            let body = getEmailPasswordBody(email, password, country)
            getUserWithEmailPassword(
              body,
              #SIGNINV2,
              ~fallbackToMagicLink=featureFlagValues.signinMagicLinkFallback && magicLinkEnabled,
            )
          }
        | (_, _, _, ResendVerifyEmail) => {
            let exists = checkAuthMethodExists([PASSWORD])
            if exists {
              let body = email->getEmailBody
              resendVerifyEmail(body)
            } else {
              Promise.make((resolve, _) => resolve(Nullable.null))
            }
          }

        | (_, _, _, ForgetPassword) => {
            let exists = checkAuthMethodExists([PASSWORD])
            if exists {
              let body = email->getEmailBody

              setForgetPassword(body)
            } else {
              Promise.make((resolve, _) => resolve(Nullable.null))
            }
          }

        | (_, _, _, ResetPassword) => {
            let queryDict = url.search->getDictFromUrlSearchParams
            let password_reset_token = queryDict->Dict.get("token")->Option.getOr("")
            let password = getString(valuesDict, "create_password", "")
            let body = getResetpasswordBodyJson(password, password_reset_token)
            setResetPassword(body)
          }
        | _ =>
          switch (featureFlagValues.email, authType) {
          | (true, ForgetPassword) =>
            let body = email->getEmailBody

            setForgetPassword(body)
          | _ => Promise.make((resolve, _) => resolve(Nullable.null))
          }
        }
      )
    } catch {
    | _ => showToast(~message="Something went wrong, Try again", ~toastType=ToastError)
    }
    Nullable.null
  }

  let resendEmail = () => {
    open CommonAuthUtils
    let body = email->getEmailBody
    switch authType {
    | MagicLinkEmailSent | MagicLinkFallbackEmailSent => getUserWithEmail(body)->ignore
    | ForgetPasswordEmailSent => setForgetPassword(body)->ignore
    | ResendVerifyEmailSent => resendVerifyEmail(body)->ignore
    | _ => ()
    }
  }

  let submitBtnText = switch authType {
  | LoginWithPassword | LoginWithEmail | MagicLinkFallback => "Continue"
  | ResetPassword => "Confirm"
  | ForgetPassword => "Reset password"
  | ResendVerifyEmail => "Send mail"
  | _ => "Get started, for free!"
  }

  let validateKeys = switch authType {
  | ForgetPassword
  | ResendVerifyEmail
  | MagicLinkFallback
  | LoginWithEmail => ["email"]
  | SignUP => featureFlagValues.email ? ["email"] : ["email", "password"]
  | LoginWithPassword => ["email"]
  | ResetPassword => ["create_password", "confirm_password"]
  | _ => []
  }

  let equalKeys = switch authType {
  | ResetPassword =>
    Some(({key1: "create_password", key2: "confirm_password"}: TwoFaTypes.equalValidationKeys))
  | _ => None
  }

  React.useEffect(() => {
    if url.hash === "playground" {
      openPlayground()
    }
    None
  }, [])

  let note = AuthModuleHooks.useNote(authType, setAuthType)
  <ReactFinalForm.Form
    key="auth"
    initialValues
    subscription=ReactFinalForm.subscribeToValues
    validate={values => validateTotpForm(values, validateKeys, equalKeys)}
    onSubmit
    render={({handleSubmit}) => {
      <>
        <CommonAuth.Header authType setAuthType email />
        <form
          onSubmit={handleSubmit}
          className={`flex flex-col justify-evenly gap-5 h-full w-full !overflow-visible text-grey-600`}>
          {switch authType {
          | LoginWithPassword => <EmailPasswordForm />
          | ForgetPassword =>
            <RenderIf condition={featureFlagValues.email && checkAuthMethodExists([PASSWORD])}>
              <EmailForm />
            </RenderIf>
          | ResendVerifyEmail
          | SignUP =>
            <>
              <RenderIf condition={signUpAllowed && signupMethod === SSOTypes.MAGIC_LINK}>
                <EmailForm />
              </RenderIf>
              <RenderIf condition={signUpAllowed && signupMethod == SSOTypes.PASSWORD}>
                <EmailPasswordForm />
              </RenderIf>
            </>

          | LoginWithEmail =>
            isMagicLinkEnabled() || featureFlagValues.passwordDisabled
              ? <EmailForm />
              : <EmailPasswordForm />
          | MagicLinkFallback => <EmailForm />
          | ResetPassword => <ResetPasswordForm />
          | MagicLinkEmailSent
          | MagicLinkFallbackEmailSent
          | ForgetPasswordEmailSent
          | ResendVerifyEmailSent =>
            <ResendBtn callBackFun={resendEmail} />
          | _ => React.null
          }}
          <AddDataAttributes attributes=[("data-testid", "auth-submit-btn")]>
            <div id="auth-submit-btn" className="flex flex-col gap-2">
              {switch authType {
              | LoginWithPassword
              | LoginWithEmail
              | MagicLinkFallback
              | ResetPassword
              | ForgetPassword
              | ResendVerifyEmail
              | SignUP =>
                <FormRenderer.SubmitButton
                  customSubmitButtonStyle="!w-full"
                  text=submitBtnText
                  userInteractionRequired=true
                  showToolTip=false
                  loadingText="Loading..."
                />
              | _ => React.null
              }}
            </div>
          </AddDataAttributes>
          <AddDataAttributes attributes=[("data-testid", "card-foot-text")]>
            <div> {note} </div>
          </AddDataAttributes>
        </form>
      </>
    }}
  />
}
