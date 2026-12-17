open Typography
open LogicUtils

module EnterAccessCode = {
  @react.component
  let make = (
    ~setTwoFaPageState,
    ~onClickVerifyAccessCode,
    ~errorHandling,
    ~isSkippable,
    ~showOnlyRc=false,
  ) => {
    let showToast = ToastAdapter.useShowToast()
    let verifyRecoveryCodeLogic = TotpHooks.useVerifyRecoveryCode()
    let (recoveryCode, setRecoveryCode) = React.useState(_ => "")
    let (buttonState, setButtonState) = React.useState(_ => Button.Normal)

    let verifyAccessCode = async _ => {
      try {
        setButtonState(_ => Button.Loading)

        if recoveryCode->String.length > 0 {
          let body = [("recovery_code", recoveryCode->JSON.Encode.string)]->getJsonFromArrayOfJson
          let _ = await verifyRecoveryCodeLogic(body)
          onClickVerifyAccessCode(~skip_2fa=false)->ignore
        } else {
          showToast(~message="Recovery code cannot be empty!", ~toastType=ToastError)
        }
        setButtonState(_ => Button.Normal)
      } catch {
      | Exn.Error(e) => {
          let err = Exn.message(e)->Option.getOr("Something went wrong")
          let errorCode = err->safeParse->getDictFromJsonObject->getString("code", "")
          let errorMessage = err->safeParse->getDictFromJsonObject->getString("message", "")
          if errorCode->CommonAuthUtils.errorSubCodeMapper == UR_49 {
            errorHandling()
          }
          if errorCode->CommonAuthUtils.errorSubCodeMapper == UR_39 {
            showToast(~message=errorMessage, ~toastType=ToastError)
          }
          setRecoveryCode(_ => "")
          setButtonState(_ => Button.Normal)
        }
      }
    }

    let handleKeyUp = ev => {
      open ReactEvent.Keyboard
      let key = ev->key
      let keyCode = ev->keyCode

      if key === "Enter" || keyCode === 13 {
        verifyAccessCode()->ignore
      }
    }
    React.useEffect(() => {
      if recoveryCode->String.length == 9 {
        Window.addEventListener("keyup", handleKeyUp)
      } else {
        Window.removeEventListener("keyup", handleKeyUp)
      }

      Some(
        () => {
          Window.removeEventListener("keyup", handleKeyUp)
        },
      )
    }, [recoveryCode])

    <>
      <TwoFaElements.AuthCardHeader
        title="Enter recovery code"
        description="Enter one of the recovery codes you saved when you set up two-factor authentication."
        onBack=?{showOnlyRc ? None : Some(() => setTwoFaPageState(_ => TwoFaTypes.TOTP_SHOW_QR))}
      />
      <TwoFaElements.RecoveryCodesInput recoveryCode setRecoveryCode showLabel=false />
      <Button
        text="Verify recovery code"
        buttonType=Primary
        buttonSize=Large
        customButtonStyle="!w-full"
        buttonState={recoveryCode->String.length < 9 ? Disabled : buttonState}
        onClick={_ => verifyAccessCode()->ignore}
      />
      <RenderIf condition={isSkippable}>
        <TwoFaElements.SkipLink onClick={() => onClickVerifyAccessCode(~skip_2fa=true)->ignore} />
      </RenderIf>
    </>
  }
}

module ConfigureTotpScreen = {
  @react.component
  let make = (
    ~isQrVisible,
    ~totpUrl,
    ~twoFaStatus,
    ~setTwoFaPageState,
    ~terminateTwoFactorAuth,
    ~errorHandling,
    ~isSkippable,
    ~onGenerateNewQr,
    ~showNewQrNotice,
    ~showOnlyTotp=false,
  ) => {
    open TwoFaTypes

    let verifyTotpLogic = TotpHooks.useVerifyTotp()
    let {passwordDisabled} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

    let showToast = ToastAdapter.useShowToast()
    let (otp, setOtp) = React.useState(_ => "")
    let (buttonState, setButtonState) = React.useState(_ => Button.Normal)
    let (hasOtpError, setHasOtpError) = React.useState(_ => false)
    let (setupStep, setSetupStep) = React.useState(_ => SCAN_QR)
    let isQrReady = isQrVisible && totpUrl->isNonEmptyString

    let verifyTOTP = async () => {
      try {
        setButtonState(_ => Button.Loading)

        if otp->String.length > 0 {
          let body = [("totp", otp->JSON.Encode.string)]->getJsonFromArrayOfJson
          let methodType: Fetch.requestMethod = twoFaStatus === TWO_FA_SET ? Post : Put
          let _ = await verifyTotpLogic(body, methodType)

          if twoFaStatus === TWO_FA_SET || passwordDisabled {
            terminateTwoFactorAuth(~skip_2fa=false)->ignore
          } else {
            setTwoFaPageState(_ => TwoFaTypes.TOTP_SHOW_RC)
          }
        } else {
          showToast(~message="OTP field cannot be empty!", ~toastType=ToastError)
        }
        setButtonState(_ => Button.Normal)
      } catch {
      | Exn.Error(e) => {
          let err = Exn.message(e)->Option.getOr("Something went wrong")
          let errorCode = err->safeParse->getDictFromJsonObject->getString("code", "")
          if errorCode->CommonAuthUtils.errorSubCodeMapper == UR_48 {
            errorHandling()
          }
          if errorCode->CommonAuthUtils.errorSubCodeMapper == UR_37 {
            let incorrectCodeMessage = switch twoFaStatus {
            | TWO_FA_SET => "Incorrect code. Enter the code currently shown in your authenticator app."
            | TWO_FA_NOT_SET => "Incorrect code. If you've scanned a Hyperswitch QR code before, use the newest entry in your authenticator app."
            }
            showToast(~message=incorrectCodeMessage, ~toastType=ToastError)
            setHasOtpError(_ => true)
          }
          if errorCode->CommonAuthUtils.errorSubCodeMapper == UR_42 {
            showToast(
              ~message="This QR code has expired. Scan the new QR code and try again.",
              ~toastType=ToastError,
            )
            onGenerateNewQr()
          }
          setOtp(_ => "")
          setButtonState(_ => Button.Normal)
        }
      }
    }
    let skipTotpSetup = async () => {
      terminateTwoFactorAuth(~skip_2fa=true)->ignore
    }

    let handleKeyUp = ev => {
      open ReactEvent.Keyboard
      let key = ev->key
      let keyCode = ev->keyCode

      if key === "Enter" || keyCode === 13 {
        verifyTOTP()->ignore
      }
    }
    React.useEffect(() => {
      if otp->String.length == 6 {
        Window.addEventListener("keyup", handleKeyUp)
      } else {
        Window.removeEventListener("keyup", handleKeyUp)
      }

      Some(
        () => {
          Window.removeEventListener("keyup", handleKeyUp)
        },
      )
    }, [otp])

    React.useEffect(() => {
      if hasOtpError && otp->isNonEmptyString {
        setHasOtpError(_ => false)
      }
      None
    }, [otp])

    let otpField = <OTPInputAdapter value=otp setValue=setOtp hasError=hasOtpError />

    let skipLink =
      <RenderIf condition={isSkippable}>
        <TwoFaElements.SkipLink onClick={() => skipTotpSetup()->ignore} />
      </RenderIf>

    let verifyButton = (~text) =>
      <Button
        text
        buttonType=Primary
        buttonSize=Large
        customButtonStyle="!w-full"
        buttonState={otp->String.length === 6 ? buttonState : Disabled}
        onClick={_ => verifyTOTP()->ignore}
      />

    switch (twoFaStatus, setupStep) {
    | (TWO_FA_SET, _) =>
      <>
        <TwoFaElements.AuthCardHeader
          title="Enter verification code"
          description="Enter the 6-digit code from your authenticator app."
        />
        <div className="flex flex-col items-center gap-4">
          otpField
          <RenderIf condition={!showOnlyTotp}>
            <p className={`${body.md.regular} text-nd_gray-500`}>
              {"Didn't get a code? "->React.string}
              <span
                className={`${body.md.semibold} cursor-pointer text-primary`}
                onClick={_ => setTwoFaPageState(_ => TOTP_INPUT_RECOVERY_CODE)}>
                {"Use recovery code"->React.string}
              </span>
            </p>
          </RenderIf>
        </div>
        {verifyButton(~text="Verify")}
        skipLink
      </>
    | (TWO_FA_NOT_SET, SCAN_QR) =>
      <>
        <TwoFaElements.AuthCardHeader
          title="Set up two-factor authentication"
          description="Scan this QR code with your authenticator app."
        />
        <RenderIf condition={showNewQrNotice}>
          <TwoFaElements.NewQrNotice />
        </RenderIf>
        <TwoFaElements.SetupQrCode totpUrl isQrReady />
        <Button
          text="Next"
          buttonType=Primary
          buttonSize=Large
          customButtonStyle="!w-full"
          buttonState={isQrReady ? Normal : Disabled}
          onClick={_ => setSetupStep(_ => ENTER_CODE)}
        />
        skipLink
      </>
    | (TWO_FA_NOT_SET, ENTER_CODE) =>
      <>
        <TwoFaElements.AuthCardHeader
          title="Enable two-factor authentication"
          description="Enter the 6-digit code shown in your authenticator app."
          onBack={() => {
            setOtp(_ => "")
            setHasOtpError(_ => false)
            setSetupStep(_ => SCAN_QR)
          }}
        />
        <div className="flex justify-center"> otpField </div>
        {verifyButton(~text="Enable 2FA")}
        skipLink
      </>
    }
  }
}

@react.component
let make = (
  ~setTwoFaPageState,
  ~twoFaPageState,
  ~errorHandling,
  ~isSkippable,
  ~checkTwoFaResponse: TwoFaTypes.checkTwofaResponseType,
) => {
  open TwoFaTypes
  open HyperSwitchEntryUtils

  let getURL = APIUtils.useGetURL()
  let showToast = ToastAdapter.useShowToast()
  let fetchDetails = APIUtils.useGetMethod()
  let {setAuthStatus} = React.useContext(AuthInfoProvider.authStatusContext)
  let {passwordDisabled} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (isQrVisible, setIsQrVisible) = React.useState(_ => false)
  let (totpUrl, setTotpUrl) = React.useState(_ => "")
  let (twoFaStatus, setTwoFaStatus) = React.useState(_ => TWO_FA_NOT_SET)
  let (showNewQR, setShowNewQR) = React.useState(_ => false)
  let (showNewQrNotice, setShowNewQrNotice) = React.useState(_ => false)

  let delayTimer = () => {
    let timeoutId = {
      setTimeout(_ => {
        setIsQrVisible(_ => true)
      }, 1000)
    }

    Some(
      () => {
        clearTimeout(timeoutId)
      },
    )
  }

  let terminateTwoFactorAuth = async (~skip_2fa) => {
    try {
      open AuthUtils

      let url = getURL(
        ~entityName=V1(USERS),
        ~userType=#TERMINATE_TWO_FACTOR_AUTH,
        ~methodType=Get,
        ~queryParameters=Some(`skip_two_factor_auth=${skip_2fa->getStringFromBool}`),
      )

      let response = await fetchDetails(url)
      removeSessionData(~key=TwoFaUtils.totpQrIssuedSessionKey)
      setAuthStatus(PreLogin(getPreLoginInfo(response)))
    } catch {
    | Exn.Error(e) => {
        let err = Exn.message(e)->Option.getOr("Something went wrong")
        let errorCode = err->safeParse->getDictFromJsonObject->getString("code", "")

        if (
          errorCode->CommonAuthUtils.errorSubCodeMapper === UR_40 ||
            errorCode->CommonAuthUtils.errorSubCodeMapper === UR_41
        ) {
          setTwoFaPageState(_ => TOTP_SHOW_QR)
          showToast(~message="Failed to complete 2FA.", ~toastType=ToastError)
          setShowNewQR(prev => !prev)
        } else {
          showToast(~message="Something went wrong", ~toastType=ToastError)
          setScreenState(_ => PageLoaderWrapper.Error(err))
        }
      }
    }
  }

  let getTOTPString = async (~logoutOnFailure) => {
    let previousTotpUrl = totpUrl
    try {
      setTotpUrl(_ => "")
      let url = getURL(~entityName=V1(USERS), ~userType=#BEGIN_TOTP, ~methodType=Get)
      let response = await fetchDetails(url)
      let responseDict = response->getDictFromJsonObject->getJsonObjectFromDict("secret")
      switch responseDict->JSON.Classify.classify {
      | Object(objectValue) => {
          let otpUrl = objectValue->getString("totp_url", "")
          setTotpUrl(_ => otpUrl)
          setShowNewQrNotice(_ =>
            getSessionData(~key=TwoFaUtils.totpQrIssuedSessionKey)->isNonEmptyString
          )
          setSessionValue(~key=TwoFaUtils.totpQrIssuedSessionKey, ~value="true")
        }
      | _ => setTwoFaStatus(_ => TWO_FA_SET)
      }
      setScreenState(_ => PageLoaderWrapper.Success)
      // NOTE : added delay to show the QR code after loading animation
      delayTimer()->ignore
    } catch {
    | _ =>
      if logoutOnFailure {
        setScreenState(_ => PageLoaderWrapper.Error("Failed to fetch!"))
        setAuthStatus(LoggedOut)
      } else {
        setTotpUrl(_ => previousTotpUrl)
        showToast(
          ~message="Couldn't generate a new QR code. Please try again.",
          ~toastType=ToastError,
        )
      }
    }
  }

  React.useEffect(() => {
    getTOTPString(~logoutOnFailure=true)->ignore
    None
  }, [showNewQR])

  let (showOnlyTotp, showOnlyRc) = React.useMemo1(() => {
    switch checkTwoFaResponse.status {
    | Some(value) =>
      if passwordDisabled {
        (true, false)
      } else if value.totp.attemptsRemaining === 0 && value.recoveryCode.attemptsRemaining > 0 {
        (false, true)
      } else if value.recoveryCode.attemptsRemaining === 0 && value.totp.attemptsRemaining > 0 {
        (true, false)
      } else {
        (false, false)
      }
    | None => (true, true)
    }
  }, [checkTwoFaResponse.status])

  <PageLoaderWrapper screenState sectionHeight="h-screen">
    <CommonAuthHelper.AuthScreenCard>
      {switch twoFaPageState {
      | TOTP_SHOW_QR =>
        <ConfigureTotpScreen
          key=totpUrl
          isQrVisible
          totpUrl
          twoFaStatus
          setTwoFaPageState
          terminateTwoFactorAuth
          errorHandling
          isSkippable
          showOnlyTotp
          onGenerateNewQr={() => getTOTPString(~logoutOnFailure=false)->ignore}
          showNewQrNotice
        />
      | TOTP_SHOW_RC =>
        <TotpRecoveryCodes
          setTwoFaPageState onClickDownload={terminateTwoFactorAuth} setShowNewQR
        />
      | TOTP_INPUT_RECOVERY_CODE =>
        <EnterAccessCode
          setTwoFaPageState
          onClickVerifyAccessCode={terminateTwoFactorAuth}
          errorHandling
          isSkippable
          showOnlyRc
        />
      }}
    </CommonAuthHelper.AuthScreenCard>
  </PageLoaderWrapper>
}
