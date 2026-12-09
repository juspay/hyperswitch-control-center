open ReconEngineGenerateReportUtils
open ReconEngineGenerateReportHelper

module ReportForm = {
  @react.component
  let make = (~setShowModal, ~rule: ReconEngineRulesTypes.rulePayload) => {
    open APIUtils
    open LogicUtils

    let getURL = useGetURL()
    let showToast = ToastAdapter.useShowToast()
    let updateDetails = useUpdateMethod(~showErrorToast=false)
    let mixpanelEvent = MixpanelHook.useSendEvent()
    let globalDateFilters = ReconEngineAtoms.globalDateFiltersAtom->Recoil.useRecoilValueFromAtom

    let initialValues = React.useMemo(
      () => getReportInitialValues(~globalDateFilters, ~ruleId=rule.rule_id),
      (globalDateFilters.startTime, globalDateFilters.endTime, rule.rule_id),
    )

    let generateReport = async reportBody => {
      try {
        let url = getURL(
          ~entityName=V1(HYPERSWITCH_RECON),
          ~hyperswitchReconType=exceptionReportConfig.endpoint,
          ~methodType=Post,
        )
        let _ = await updateDetails(url, reportBody, Post)
        setShowModal(_ => false)
        showToast(
          ~message="Report requested. You'll receive an email when it's ready.",
          ~toastType=ToastSuccess,
        )
      } catch {
      | _ => showToast(~message="Something went wrong. Please try again.", ~toastType=ToastError)
      }
      Nullable.null
    }

    let onSubmit = (values, _) => {
      let reportBody = values->Identity.genericTypeToJson->getDictFromJsonObject->getReportBody
      mixpanelEvent(
        ~eventName="recon_engine_generate_report_submit",
        ~metadata=reportBody->getReportEventMetadata(~reportEventType="exceptions"),
      )
      generateReport(reportBody->JSON.Encode.object)
    }

    <Form onSubmit initialValues>
      <ReportFields reportConfig=exceptionReportConfig />
    </Form>
  }
}

@react.component
let make = (~showModal, ~setShowModal, ~rule: ReconEngineRulesTypes.rulePayload) =>
  <Modal
    modalHeading="Generate Exception Report"
    showModal
    modalHeadingDescriptionElement={<RuleDescription ruleName=rule.rule_name />}
    setShowModal
    modalClass="w-full max-w-2xl mx-auto my-auto">
    <ReportForm rule setShowModal />
  </Modal>
