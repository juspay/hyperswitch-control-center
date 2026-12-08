@react.component
let make = () => {
  let getURL = APIUtils.useGetURL()
  let fetchDetails = APIUtils.useGetMethod()
  let {version} = React.useContext(UserInfoProvider.defaultContext).getCommonSessionDetails()
  let (merchantInfo, setMerchantInfo) = React.useState(() =>
    JSON.Encode.null->MerchantAccountDetailsMapper.getMerchantDetails
  )
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)

  let getMerchantDetails = async () => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    try {
      let entityName: APIUtilsTypes.entityTypeWithVersion = switch version {
      | V1 => V1(MERCHANT_ACCOUNT)
      | V2 => V2(MERCHANT_ACCOUNT)
      }
      let accountUrl = getURL(~entityName, ~methodType=Get)
      let merchantDetails = await fetchDetails(accountUrl)
      let merchantInfo = merchantDetails->MerchantAccountDetailsMapper.getMerchantDetails
      setMerchantInfo(_ => merchantInfo)
      setScreenState(_ => PageLoaderWrapper.Success)
    } catch {
    | Exn.Error(e) =>
      setScreenState(_ => PageLoaderWrapper.Error(Exn.message(e)->Option.getOr("Error")))
    }
  }

  React.useEffect(() => {
    getMerchantDetails()->ignore
    None
  }, [])

  <PageLoaderWrapper screenState sectionHeight="h-40-vh">
    <div className="mt-10">
      <div className="flex items-center pb-3">
        <h2
          className="font-bold text-xl text-black text-opacity-75 dark:text-white dark:text-opacity-75">
          {"Publishable Key"->React.string}
        </h2>
        <div className="ml-1 mt-0.5 h-5 w-5">
          <ToolTip
            description="Visit Dev Docs"
            toolTipFor={<div
              className="cursor-pointer"
              onClick={_ => {
                "https://hyperswitch.io/docs"->Window._open
              }}>
              <Icon name="open_arrow" size=12 />
            </div>}
            toolTipPosition=ToolTip.Top
          />
        </div>
      </div>
      <div
        className="px-2 py-4 border border-jp-gray-500 dark:border-jp-gray-960 bg-white dark:bg-jp-gray-lightgray_background rounded-md">
        <FormRenderer.DesktopRow>
          <HelperComponents.CopyTextCustomComp
            displayValue={Some(merchantInfo.publishable_key)}
            customTextCss="break-all text-sm truncate md:whitespace-normal font-semibold text-jp-gray-800 text-opacity-75"
            customParentClass="flex items-center gap-5"
            customIconCss="text-jp-gray-700"
          />
        </FormRenderer.DesktopRow>
      </div>
    </div>
  </PageLoaderWrapper>
}
