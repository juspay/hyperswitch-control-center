@react.component
let make = (~setTwoFaPageState, ~onClickDownload, ~setShowNewQR) => {
  let showToast = ToastAdapter.useShowToast()
  let getURL = APIUtils.useGetURL()
  let fetchDetails = APIUtils.useGetMethod()
  let (recoveryCodes, setRecoveryCodes) = React.useState(_ => [])
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Success)

  let generateRecoveryCodes = async () => {
    open LogicUtils
    try {
      setScreenState(_ => PageLoaderWrapper.Loading)
      let url = getURL(~entityName=V1(USERS), ~userType=#GENERATE_RECOVERY_CODES, ~methodType=Get)
      let response = await fetchDetails(url)
      let recoveryCodesValue = response->getDictFromJsonObject->getStrArray("recovery_codes")
      setRecoveryCodes(_ => recoveryCodesValue)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | Exn.Error(e) => {
        let err = Exn.message(e)->Option.getOr("Something went wrong")
        let errorCode = err->safeParse->getDictFromJsonObject->getString("code", "")

        if errorCode->CommonAuthUtils.errorSubCodeMapper === UR_38 {
          setTwoFaPageState(_ => TwoFaTypes.TOTP_SHOW_QR)
          setShowNewQR(prev => !prev)
        } else {
          showToast(~message="Something went wrong", ~toastType=ToastError)
          setScreenState(_ => PageLoaderWrapper.Error(err))
        }
      }
    }
  }

  let copyRecoveryCodes = ev => {
    open LogicUtils
    ev->ReactEvent.Mouse.stopPropagation
    Clipboard.writeText(JSON.stringifyWithIndent(recoveryCodes->getJsonFromArrayOfString, 3))
    showToast(~message="Copied to Clipboard!", ~toastType=ToastSuccess)
  }

  React.useEffect(() => {
    generateRecoveryCodes()->ignore
    None
  }, [])

  <PageLoaderWrapper screenState>
    <div className="flex flex-col gap-6">
      <TwoFaElements.AuthCardHeader
        title="Save your recovery codes"
        description="Use these codes to access your account if you lose your device and can't receive two-factor authentication codes."
      />
      <AlertV2Binding
        alertType=Warning
        slot={{slot: <Icon name="nd-toast-warning" size=20 className="text-nd_yellow-500" />}}
        description="These codes are the last resort for accessing your account in case you lose your password and second factors. If you cannot find these codes, you will lose access to your account."
      />
      <TwoFaElements.ShowRecoveryCodes recoveryCodes />
      <Button
        leftIcon={FontAwesome("download-api-key")}
        text="Download and continue"
        buttonType=Primary
        buttonSize=Large
        customButtonStyle="!w-full"
        onClick={_ => {
          TwoFaUtils.downloadRecoveryCodes(~recoveryCodes)
          onClickDownload(~skip_2fa=false)->ignore
        }}
      />
      <p
        className={`${Typography.body.md.semibold} text-primary text-center cursor-pointer`}
        onClick={copyRecoveryCodes}>
        {"Copy codes"->React.string}
      </p>
    </div>
  </PageLoaderWrapper>
}
