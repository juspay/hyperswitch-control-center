open Typography
open ReconEngineGenerateReportTypes
open ReconEngineGenerateReportUtils

module RuleDescription = {
  @react.component
  let make = (~ruleName) =>
    <div className="flex items-center gap-1 mt-1 w-full min-w-0">
      <span className={`${body.sm.regular} text-nd_gray-500 shrink-0`}>
        {"Rule: "->React.string}
      </span>
      <span className={`${body.sm.medium} text-nd_gray-700 truncate`}>
        {ruleName->React.string}
      </span>
    </div>
}

module ReportFields = {
  @react.component
  let make = (~reportConfig: reportConfig, ~additionalFields=React.null) => {
    open LogicUtils
    let form = ReactFinalForm.useForm()
    let validateRange = React.useCallback((_, values) =>
      getReportDateRangeError(~limit=reportConfig.dateRangeLimit, values)
      ->Nullable.fromOption
      ->Promise.resolve
    , [reportConfig.dateRangeLimit])
    let recipients =
      form.getState().values
      ->getDictFromJsonObject
      ->getArrayFromDict("emails", [])
      ->Array.map(email => email->getStringFromJson(""))

    <>
      <div className="mb-4">
        <AlertV2Binding
          alertType=Primary
          slot={{
            slot: <Icon name="nd-toast-info" size=20 className="text-nd_primary_blue-450" />,
          }}
          description=reportConfig.description
        />
      </div>
      {additionalFields}
      <ReactFinalForm.Field name="end_time" validate=validateRange>
        {({meta}) => <>
          <FormRenderer.FieldRenderer
            field={FormRenderer.makeMultiInputFieldInfo(
              ~label="Date Range",
              ~comboCustomInput=InputFields.dateRangeField(
                ~startKey="start_time",
                ~endKey="end_time",
                ~format="YYYY-MM-DDTHH:mm:ss[Z]",
                ~showTime=true,
                ~disablePastDates=false,
                ~disableFutureDates=true,
                ~predefinedDays=reportConfig.predefinedDays,
                ~numMonths=2,
                ~dateRangeLimit=reportConfig.dateRangeLimit,
                ~disableApply=false,
                ~optFieldKey="opt",
                ~isTooltipVisible=false,
              ),
              ~inputFields=[],
              ~isRequired=true,
            )}
          />
          <RenderIf condition={meta.error->Nullable.toOption->Option.isSome}>
            <p
              role="alert"
              className={`mt-1 ml-2 text-left ${body.sm.regular} text-nd_red-600 dark:text-nd_red-400`}>
              {meta.error->Nullable.toOption->Option.getOr("")->React.string}
            </p>
          </RenderIf>
        </>}
      </ReactFinalForm.Field>
      <FormRenderer.FieldRenderer
        field={FormRenderer.makeFieldInfo(
          ~label="Additional Recipients",
          ~name="emails",
          ~customInput=(~input as _, ~placeholder as _) => {
            <PillInput
              name="emails" initialItems=recipients placeholder="Enter email(s)" singleLine=true
            />
          },
        )}
      />
      <FormRenderer.SubmitButton text="Generate" customSubmitButtonStyle="mt-5 mb-3" />
    </>
  }
}
