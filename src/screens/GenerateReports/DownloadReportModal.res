type startAndEndTime = {
  startTime: JSON.t,
  endTime: JSON.t,
}

type timeRange = {timeRange: startAndEndTime}

@react.component
let make = (~reportModal, ~setReportModal, ~entityName) => {
  open APIUtils
  open HSwitchRemoteFilter
  open LogicUtils
  open OrderUIUtils
  open APIUtilsTypes

  let getURL = useGetURL()
  let showToast = ToastAdapter.useShowToast()
  let updateDetails = useUpdateMethod(~showErrorToast=false)
  let mixpanelEvent = MixpanelHook.useSendEvent()
  let {getCommonSessionDetails, getResolvedUserInfo} = React.useContext(
    UserInfoProvider.defaultContext,
  )
  let {transactionEntity} = getResolvedUserInfo()
  let {version} = getCommonSessionDetails()
  let (_, getNameForId) = OMPSwitchHooks.useOMPData()
  let defaultDate = getDateFilteredObject(~range=last30DaysRange)
  let {filterValueJson} = FilterContext.filterContext->React.useContext
  let {devTimezoneSelector} = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let zone = TimeZoneHook.useTimeZone()
  let rowLimitNote = "Each generated report is limited to 50,000 rows. Narrow the date range if needed."
  let reportNote = devTimezoneSelector
    ? `${rowLimitNote} The date range uses ${zone->TimeZoneUtils.getShortLabel}; timestamps in the report are in UTC.`
    : rowLimitNote

  let report_type = switch entityName {
  | V2(REVENUE_RECOVERY_REPORT) => Some("revenue_recovery")
  | _ => None
  }

  let downloadReport = async body => {
    try {
      let url = getURL(~entityName, ~methodType=Post)
      let _ = await updateDetails(url, body, Post)
      setReportModal(_ => false)
      showToast(~message="Email Sent", ~toastType=ToastSuccess)
    } catch {
    | _ => showToast(~message="Something went wrong. Please try again.", ~toastType=ToastError)
    }
    Nullable.null
  }

  let onSubmit = (values, _) => {
    let metadata = values->Identity.genericTypeToJson
    mixpanelEvent(~eventName="generate_reports_download", ~metadata)
    let bodyDict = metadata->getDictFromJsonObject
    report_type->Option.mapOr((), value =>
      bodyDict->Dict.set("reportType", value->JSON.Encode.string)
    )
    downloadReport(bodyDict->JSON.Encode.object)
  }

  let initialValues = {
    timeRange: {
      startTime: filterValueJson
      ->getString(startTimeFilterKey(version), defaultDate.start_time)
      ->JSON.Encode.string,
      endTime: filterValueJson
      ->getString(endTimeFilterKey(version), defaultDate.end_time)
      ->JSON.Encode.string,
    },
  }->Identity.genericTypeToJson

  let category = switch entityName {
  | V1(PAYMENT_REPORT) => "Payment"
  | V1(PAYOUT_REPORT) => "Payout"
  | V1(REFUND_REPORT) => "Refund"
  | V1(DISPUTE_REPORT) => "Dispute"
  | _ => ""
  }
  let currentview = `${(transactionEntity :> string)} (${getNameForId(transactionEntity)})`
  let viewInput: ReactFinalForm.fieldRenderPropsInput = {
    name: "view",
    onBlur: _ => (),
    onChange: _ => (),
    onFocus: _ => (),
    value: currentview->JSON.Encode.string,
    checked: true,
  }
  <Modal
    modalHeading={`Generate ${category} Reports`}
    showModal=reportModal
    modalHeadingDescriptionElement={<div
      className="text-md font-medium leading-7 opacity-50 mt-1 w-full">
      {"The generated reports will be emailed to you."->React.string}
    </div>}
    setShowModal=setReportModal
    modalClass="m-auto">
    <Form onSubmit initialValues>
      <div className="mb-4">
        <AlertV2Binding
          alertType=Primary
          slot={{
            slot: <Icon name="nd-toast-info" size=20 className="text-nd_primary_blue-450" />,
          }}
          description=reportNote
        />
      </div>
      <FormRenderer.FieldRenderer
        field={FormRenderer.makeMultiInputFieldInfo(
          ~label="Date Range",
          ~comboCustomInput=InputFields.dateRangeField(
            ~startKey="timeRange.startTime",
            ~endKey="timeRange.endTime",
            ~format="YYYY-MM-DDTHH:mm:ss[Z]",
            ~showTime=true,
            ~disablePastDates={false},
            ~disableFutureDates={true},
            ~predefinedDays=[Today, Yesterday, ThisMonth, LastMonth],
            ~numMonths=2,
            ~dateRangeLimit=400,
            ~disableApply=false,
            ~optFieldKey="timeRange.opt",
            ~isTooltipVisible=false,
          ),
          ~inputFields=[],
          ~isRequired=true,
        )}
      />
      <FormRenderer.FieldRenderer
        field={FormRenderer.makeFieldInfo(~label="Report Type", ~name="view", ~customInput=(
          ~input as _,
          ~placeholder as _,
        ) => <TextInputAdapter input={viewInput} placeholder="" isDisabled=true />)}
      />
      <FormRenderer.SubmitButton text="Generate" customSubmitButtonStyle="mt-5 mb-3  " />
    </Form>
  </Modal>
}
