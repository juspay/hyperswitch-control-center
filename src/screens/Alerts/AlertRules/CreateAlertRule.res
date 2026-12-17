open AlertRulesHelper
open AlertRulesUtils
open LogicUtils
open Typography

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
      let err = Exn.message(e)->Option.getOr("Failed to create the alert rule")
      let errorMessage = err->safeParse->getDictFromJsonObject->getString("message", "")
      showToast(~message=getErrorMessage(~message=errorMessage, ~error=err), ~toastType=ToastError)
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
          <AlertsHelper.Card title="Basics">
            <FieldRow
              fields=[ruleIdField, ruleNameField, intervalField, statusField]
              columnsClass="md:grid-cols-4"
            />
          </AlertsHelper.Card>
          <AlertsHelper.Card title="What to read">
            <QueryFields />
          </AlertsHelper.Card>
          <AlertsHelper.Card title="Thresholds">
            <div className={`${body.sm.regular} text-nd_gray-500`}>
              {"Checked from SEV1 down. The first one crossed sets the severity."->React.string}
            </div>
            {allSeverities
            ->Array.map(severity => <SeverityThresholdFields key={(severity :> string)} severity />)
            ->React.array}
          </AlertsHelper.Card>
          <AlertsHelper.Card title="When there's no data">
            <NoDataFields />
          </AlertsHelper.Card>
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
