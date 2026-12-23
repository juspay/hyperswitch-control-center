open AlertRulesHelper
open AlertRulesUtils
open LogicUtils

@react.component
let make = () => {
  let authorization = AlertsHooks.useAlertsManageAccess()
  let createAlertRule = AlertRulesHooks.useCreateAlertRule()
  let showToast = ToastAdapter.useShowToast()

  let goToRulesList = () =>
    RescriptReactRouter.push(GlobalVars.appendDashboardPath(~url="/alerts-rules"))

  let onSubmit = async (values, _) => {
    try {
      let body = values->getDictFromJsonObject->alertRuleFormValuesMapper->getAlertRuleCreateBody
      await createAlertRule(~body)
      showToast(~message="Alert rule created", ~toastType=ToastSuccess)
      goToRulesList()
    } catch {
    | Exn.Error(e) =>
      showToast(
        ~message=e->getAlertRuleErrorMessage(~fallback="Failed to create the alert rule"),
        ~toastType=ToastError,
      )
    }
    Nullable.null
  }

  <AccessControl authorization>
    <div className="flex flex-col gap-6">
      <div>
        <PageUtils.PageHeading
          title="New Rule"
          subTitle="A rule reads one metric on a schedule and raises an alert when the value crosses a threshold"
        />
        <BreadCrumbNavigation
          path=[{title: "Rules", link: "/alerts-rules"}] currentPageTitle="New Rule"
        />
      </div>
      <Form onSubmit validate=validateAlertRuleForm initialValues=alertRuleInitialValues>
        <div className="flex flex-col gap-6">
          <AlertRuleFormSections isRuleIdDisabled=false />
          <div className="flex justify-end gap-4">
            <Button text="Cancel" buttonType=Secondary onClick={_ => goToRulesList()} />
            <FormRenderer.SubmitButton
              text="Create Rule" buttonType=Primary loadingText="Processing..."
            />
          </div>
        </div>
      </Form>
    </div>
  </AccessControl>
}
