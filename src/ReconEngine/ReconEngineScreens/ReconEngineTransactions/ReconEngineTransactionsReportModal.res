open Typography
open ReconEngineGenerateReportTypes
open ReconEngineGenerateReportUtils
open ReconEngineGenerateReportHelper

module FlowConfigField = {
  @react.component
  let make = (~ruleId) => {
    open APIUtils
    open LogicUtils
    let getURL = useGetURL()
    let fetchDetails = useGetMethod(~showErrorToast=false)
    let showToast = ToastAdapter.useShowToast()
    let (flowConfigs, setFlowConfigs) = React.useState(_ => [])
    let (isLoading, setIsLoading) = React.useState(_ => true)

    let fetchFlowConfigs = async () => {
      try {
        let url = getURL(
          ~entityName=V1(HYPERSWITCH_RECON),
          ~hyperswitchReconType=#FLOW_CONFIGS,
          ~methodType=Get,
          ~queryParameters=Some(`rule_id=${ruleId}&is_active=true`),
        )
        let res = await fetchDetails(url)
        setFlowConfigs(_ => res->getArrayDataFromJson(flowConfigItemToObjMapper))
      } catch {
      | _ => showToast(~message="Failed to load flow configs.", ~toastType=ToastError)
      }
      setIsLoading(_ => false)
    }

    React.useEffect(() => {
      fetchFlowConfigs()->ignore
      None
    }, [ruleId])

    let validateFlowConfig = React.useCallback((value, _) =>
      (value->Option.getOr("")->isEmptyString ? Some("Select a flow config.") : None)
      ->Nullable.fromOption
      ->Promise.resolve
    , [])

    let options = flowConfigs->Array.map(config => {
      SelectBox.label: config.name,
      value: config.flow_config_id,
    })
    let hasNoFlowConfigs = !isLoading && options->isEmptyArray

    <ReactFinalForm.Field name="flow_config_id" validate=validateFlowConfig>
      {_ => <>
        <FormRenderer.FieldRenderer
          field={FormRenderer.makeFieldInfo(
            ~label="Flow Config",
            ~name="flow_config_id",
            ~isRequired=true,
            ~customInput=InputFields.selectInput(
              ~options,
              ~buttonText=isLoading ? "Loading flow configs..." : "Select flow config",
              ~disableSelect=isLoading || hasNoFlowConfigs,
              ~fullLength=true,
            ),
          )}
        />
        <RenderIf condition=hasNoFlowConfigs>
          <p
            role="alert"
            className={`mt-1 ml-2 text-left ${body.sm.regular} text-nd_red-600 dark:text-nd_red-400`}>
            {"No active flow configs found for this rule."->React.string}
          </p>
        </RenderIf>
      </>}
    </ReactFinalForm.Field>
  }
}

module TransactionReportForm = {
  @react.component
  let make = (~setShowModal, ~ruleId) => {
    open APIUtils
    open LogicUtils

    let getURL = useGetURL()
    let showToast = ToastAdapter.useShowToast()
    let updateDetails = useUpdateMethod(~showErrorToast=false)
    let mixpanelEvent = MixpanelHook.useSendEvent()
    let globalDateFilters = ReconEngineAtoms.globalDateFiltersAtom->Recoil.useRecoilValueFromAtom

    let initialValues = React.useMemo(
      () => getReportInitialValues(~globalDateFilters, ~ruleId),
      (globalDateFilters.startTime, globalDateFilters.endTime, ruleId),
    )

    let generateReport = async reportBody => {
      try {
        let url = getURL(
          ~entityName=V1(HYPERSWITCH_RECON),
          ~hyperswitchReconType=transactionReportConfig.endpoint,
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
        ~metadata=reportBody->getReportEventMetadata(~reportEventType="transactions"),
      )
      generateReport(reportBody->JSON.Encode.object)
    }

    <Form onSubmit initialValues>
      <ReportFields reportConfig=transactionReportConfig />
    </Form>
  }
}

module FlowReportForm = {
  @react.component
  let make = (~setShowModal, ~ruleId) => {
    open APIUtils
    open LogicUtils

    let getURL = useGetURL()
    let showToast = ToastAdapter.useShowToast()
    let updateDetails = useUpdateMethod(~showErrorToast=false)
    let mixpanelEvent = MixpanelHook.useSendEvent()
    let globalDateFilters = ReconEngineAtoms.globalDateFiltersAtom->Recoil.useRecoilValueFromAtom

    let initialValues = React.useMemo(
      () => getReportInitialValues(~globalDateFilters, ~ruleId),
      (globalDateFilters.startTime, globalDateFilters.endTime, ruleId),
    )

    let generateReport = async reportBody => {
      try {
        let url = getURL(
          ~entityName=V1(HYPERSWITCH_RECON),
          ~hyperswitchReconType=flowReportConfig.endpoint,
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
        ~metadata=reportBody->getReportEventMetadata(~reportEventType="flows"),
      )
      generateReport(reportBody->JSON.Encode.object)
    }

    <Form onSubmit initialValues>
      <ReportFields reportConfig=flowReportConfig additionalFields={<FlowConfigField ruleId />} />
    </Form>
  }
}

module ReportTabs = {
  @react.component
  let make = (~setShowModal, ~ruleId) => {
    let tabs: array<Tabs.tab> = React.useMemo(() => [
      {
        Tabs.title: "Transactions",
        renderContent: () =>
          <div className="mt-4">
            <TransactionReportForm setShowModal ruleId />
          </div>,
      },
      {
        title: "Flows",
        renderContent: () =>
          <div className="mt-4">
            <FlowReportForm setShowModal ruleId />
          </div>,
      },
    ], (setShowModal, ruleId))

    <Tabs tabs variant=Boxed size=Md fitContent=true />
  }
}

@react.component
let make = (~showModal, ~setShowModal, ~rule: ReconEngineRulesTypes.rulePayload) =>
  <Modal
    modalHeading="Generate Report"
    showModal
    modalHeadingDescriptionElement={<RuleDescription ruleName=rule.rule_name />}
    setShowModal
    modalClass="w-full max-w-2xl mx-auto my-auto">
    <ReportTabs setShowModal ruleId=rule.rule_id />
  </Modal>
