open APIUtils
open AlertRulesHelper
open AlertRulesUtils
open LogicUtils

@react.component
let make = (~id) => {
  let authorization = AlertsHooks.useAlertsManageAccess()
  let fetchRuleDetails = AlertRulesHooks.useAlertRuleDetails()
  let getURL = useGetURL()
  let updateDetails = useUpdateMethod(~showErrorToast=false)
  let showToast = ToastAdapter.useShowToast()
  let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
  let (initialValues, setInitialValues) = React.useState(_ => JSON.Encode.null)
  let rulePath = id->getRulePath

  let goToRule = () => RescriptReactRouter.push(GlobalVars.appendDashboardPath(~url=rulePath))

  let getRule = async () => {
    try {
      let rule = await fetchRuleDetails(~id)
      setInitialValues(_ => rule->alertRuleFormInitialValues)
      setScreenState(_ =>
        rule.id->isNonEmptyString ? PageLoaderWrapper.Success : PageLoaderWrapper.Custom
      )
    } catch {
    | Exn.Error(e) =>
      setScreenState(_ =>
        e->getErrorCodeFromExn === "HE_02"
          ? PageLoaderWrapper.Custom
          : PageLoaderWrapper.Error(Exn.message(e)->Option.getOr("Failed to fetch alert rule"))
      )
    }
  }

  React.useEffect(() => {
    setScreenState(_ => PageLoaderWrapper.Loading)
    getRule()->ignore
    None
  }, [id])

  let onSubmit = async (values, _) => {
    try {
      let url = getURL(
        ~entityName=V1(ALERTS),
        ~methodType=Put,
        ~alertsType=#ALERT_RULE_DETAILS,
        ~id=Some(id),
      )
      let body = values->getDictFromJsonObject->alertRuleFormValuesMapper->getAlertRuleUpdateBody
      let _ = await updateDetails(url, body, Put)
      showToast(~message="Alert rule updated", ~toastType=ToastSuccess)
      goToRule()
    } catch {
    | Exn.Error(e) =>
      showToast(
        ~message=e->getAlertRuleErrorMessage(~fallback="Failed to update the alert rule"),
        ~toastType=ToastError,
      )
    }
    Nullable.null
  }

  let customUI = <NoDataFound message="Rule not found" renderType={Painting} />

  <AccessControl authorization>
    <PageLoaderWrapper screenState customUI>
      <div className="flex flex-col gap-6">
        <div>
          <PageUtils.PageHeading title="Edit Rule" customHeadingStyle="mb-2" />
          <BreadCrumbNavigation
            path=[{title: "Rules", link: "/alerts-rules"}, {title: id, link: rulePath}]
            currentPageTitle="Edit"
          />
        </div>
        <Form onSubmit validate=validateAlertRuleForm initialValues>
          <div className="flex flex-col gap-6">
            <AlertRuleFormSections isRuleIdDisabled=true />
            <div className="flex justify-end gap-4">
              <Button text="Cancel" buttonType=Secondary onClick={_ => goToRule()} />
              <FormRenderer.SubmitButton
                text="Save changes" buttonType=Primary loadingText="Saving..."
              />
            </div>
          </div>
        </Form>
      </div>
    </PageLoaderWrapper>
  </AccessControl>
}
