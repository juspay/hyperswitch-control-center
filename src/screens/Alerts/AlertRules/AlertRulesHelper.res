open AlertRulesTypes
open AlertRulesUtils
open LogicUtils
open Typography

let ruleIdField = FormRenderer.makeFieldInfo(
  ~label="Rule ID",
  ~name="id",
  ~placeholder="Eg. rds-cpu-high",
  ~description="Lowercase letters, digits, - and _. It can't be changed once saved.",
  ~toolTipPosition=Right,
  ~customInput=InputFields.textInput(),
  ~isRequired=true,
)

let ruleNameField = FormRenderer.makeFieldInfo(
  ~label="Name",
  ~name="name",
  ~placeholder="Eg. RDS CPU high",
  ~customInput=InputFields.textInput(),
  ~isRequired=true,
)

let intervalField = FormRenderer.makeFieldInfo(
  ~label="Check Every (seconds)",
  ~name="interval_seconds",
  ~placeholder="Eg. 60",
  ~description="How often the rule runs",
  ~toolTipPosition=Right,
  ~customInput=InputFields.numericTextInput(~precision=0),
  ~isRequired=true,
)

let statusField = FormRenderer.makeFieldInfo(
  ~label="Active",
  ~name="is_active",
  ~customInput=InputFields.switchInput(~isDisabled=false, ~boolCustomClass="rounded-lg"),
)

module DatasourceTabs = {
  @react.component
  let make = (~input: ReactFinalForm.fieldRenderPropsInput) => {
    let form = ReactFinalForm.useForm()
    let onValueChange = datasource => {
      input.onChange(datasource->Identity.stringToFormReactEvent)
      form.change(
        "end_offset_seconds",
        datasource->datasourceFromString->defaultEndOffsetSeconds->JSON.Encode.int,
      )
    }

    <TabsBinding value={input.value->getStringFromJson("")} onValueChange variant=Boxed size=Md>
      <TabsBinding.List variant=Boxed size=Md fitContent=true>
        {datasourceOptions
        ->Array.map(({label, value}) =>
          <TabsBinding.Trigger key=value value variant=Boxed size=Md>
            {label->React.string}
          </TabsBinding.Trigger>
        )
        ->React.array}
      </TabsBinding.List>
    </TabsBinding>
  }
}

let datasourceField = FormRenderer.makeFieldInfo(
  ~label="Source",
  ~name="datasource",
  ~customInput=(~input, ~placeholder as _) => <DatasourceTabs input />,
  ~isRequired=true,
)

let regionField = FormRenderer.makeFieldInfo(
  ~label="Region",
  ~name="region",
  ~placeholder="Eg. us-east-1",
  ~customInput=InputFields.textInput(),
  ~isRequired=true,
)

let namespaceField = FormRenderer.makeFieldInfo(
  ~label="Namespace",
  ~name="namespace",
  ~placeholder="Eg. AWS/RDS",
  ~customInput=InputFields.textInput(),
  ~isRequired=true,
)

let metricNameField = FormRenderer.makeFieldInfo(
  ~label="Metric",
  ~name="metric_name",
  ~placeholder="Eg. CPUUtilization",
  ~customInput=InputFields.textInput(),
  ~isRequired=true,
)

let statisticField = FormRenderer.makeFieldInfo(
  ~label="Statistic",
  ~name="statistic",
  ~customInput=InputFields.selectInput(
    ~options=statisticOptions,
    ~buttonText="Select Statistic",
    ~fullLength=true,
    ~deselectDisable=true,
    ~marginTop="mt-0",
  ),
  ~isRequired=true,
)

let exprField = FormRenderer.makeFieldInfo(
  ~label="Query (LogQL)",
  ~name="expr",
  ~placeholder=`Eg. sum by (merchant_id) (count_over_time({app="router"} |= "ERROR" [5m]))`,
  ~description="Must return a number per series. Each series is judged on its own.",
  ~toolTipPosition=Right,
  ~customInput=InputFields.multiLineTextInput(~isDisabled=false, ~rows=Some(4), ~cols=None),
  ~isRequired=true,
)

let periodField = FormRenderer.makeFieldInfo(
  ~label="Period (seconds)",
  ~name="period",
  ~placeholder="Eg. 60",
  ~description="Length of one sample",
  ~toolTipPosition=Right,
  ~customInput=InputFields.numericTextInput(~precision=0),
  ~isRequired=true,
)

let endOffsetField = FormRenderer.makeFieldInfo(
  ~label="Settle Delay (seconds)",
  ~name="end_offset_seconds",
  ~placeholder="Eg. 120",
  ~description="How long ago the judged period ended. CloudWatch takes a couple of minutes to settle; logs usually need 0.",
  ~toolTipPosition=Right,
  ~customInput=InputFields.numericTextInput(~precision=0),
  ~isRequired=true,
)

let dimensionKeyField = prefix =>
  FormRenderer.makeFieldInfo(
    ~label="Dimension name",
    ~name=`${prefix}.key`,
    ~placeholder="Eg. DBInstanceIdentifier",
    ~customInput=InputFields.textInput(),
  )

let dimensionValueField = prefix =>
  FormRenderer.makeFieldInfo(
    ~label="Dimension value",
    ~name=`${prefix}.value`,
    ~placeholder="Eg. hs-prod-primary",
    ~customInput=InputFields.textInput(),
  )

let severityEnabledField = severity =>
  FormRenderer.makeFieldInfo(
    ~label=severity->severityLabel,
    ~name=severity->severityFieldName("enabled"),
    ~customInput=InputFields.boolInput(~isDisabled=false, ~isCheckBox=true),
  )

let comparisonOperatorField = (severity, ~isDisabled) =>
  FormRenderer.makeFieldInfo(
    ~label="Comparison",
    ~name=severity->severityFieldName("comparison_operator"),
    ~customInput=InputFields.selectInput(
      ~options=comparisonOperatorOptions,
      ~buttonText="Select",
      ~fullLength=true,
      ~deselectDisable=true,
      ~marginTop="mt-0",
      ~disableSelect=isDisabled,
    ),
    ~isRequired=true,
  )

let thresholdField = (severity, ~isDisabled) =>
  FormRenderer.makeFieldInfo(
    ~label="Threshold",
    ~name=severity->severityFieldName("threshold"),
    ~placeholder="Value",
    ~customInput=InputFields.textInput(~type_="number", ~isDisabled),
    ~isRequired=true,
  )

let severityDescriptionField = (severity, ~isDisabled) =>
  FormRenderer.makeFieldInfo(
    ~label="Description",
    ~name=severity->severityFieldName("description"),
    ~placeholder="What crossing it means",
    ~customInput=InputFields.textInput(~isDisabled),
  )

let noDataSeverityField = FormRenderer.makeFieldInfo(
  ~label="Severity To Raise",
  ~name="no_data_severity",
  ~customInput=InputFields.selectInput(
    ~options=severityOptions,
    ~buttonText="Select Severity",
    ~fullLength=true,
    ~deselectDisable=true,
    ~marginTop="mt-0",
  ),
  ~isRequired=true,
)

module FieldRow = {
  @react.component
  let make = (~fields, ~columnsClass="md:grid-cols-2") => {
    <div className={`grid grid-cols-1 ${columnsClass} gap-x-6 gap-y-2`}>
      {fields
      ->Array.mapWithIndex((field, index) =>
        <FormRenderer.FieldRenderer
          key={index->Int.toString} field fieldWrapperClass="w-full" showErrorOnChange=true
        />
      )
      ->React.array}
    </div>
  }
}

module DimensionRows = {
  @react.component
  let make = () => {
    let dimensionsInput = ReactFinalForm.useField("dimensions").input
    let dimensions = dimensionsInput.value->getArrayFromJson([])
    let setDimensions = rows =>
      dimensionsInput.onChange(rows->Identity.arrayOfGenericTypeToFormReactEvent)

    <div className="flex flex-col gap-3">
      <div className={`${body.md.medium} text-nd_gray-600`}> {"Dimensions"->React.string} </div>
      <div className={`${body.sm.regular} text-nd_gray-500`}>
        {"Must match the metric's dimensions exactly and select one series. Leave empty for a metric without dimensions."->React.string}
      </div>
      <LabelVisibilityContext.Provider value={false}>
        {dimensions
        ->Array.mapWithIndex((_, index) => {
          let prefix = `dimensions[${index->Int.toString}]`
          <div key={index->Int.toString} className="flex items-center gap-4">
            <FormRenderer.FieldRenderer
              field={prefix->dimensionKeyField} fieldWrapperClass="flex-1" showErrorOnChange=true
            />
            <span className={`${body.md.medium} text-nd_gray-500`}> {"="->React.string} </span>
            <FormRenderer.FieldRenderer
              field={prefix->dimensionValueField} fieldWrapperClass="flex-1" showErrorOnChange=true
            />
            <Icon
              name="close"
              size=16
              className="text-nd_gray-400 cursor-pointer shrink-0"
              onClick={_ => setDimensions(dimensions->Array.filterWithIndex((_, i) => i !== index))}
            />
          </div>
        })
        ->React.array}
      </LabelVisibilityContext.Provider>
      <Button
        text="Add dimension"
        buttonType=Secondary
        buttonSize=Small
        leftIcon={CustomIcon(<Icon name="nd-plus" size=14 />)}
        onClick={_ => setDimensions(dimensions->Array.concat([Dict.make()->JSON.Encode.object]))}
      />
    </div>
  }
}

module QueryFields = {
  @react.component
  let make = () => {
    let datasource =
      ReactFinalForm.useField("datasource").input.value
      ->getStringFromJson("")
      ->datasourceFromString

    <>
      <FieldRow
        fields=[datasourceField, regionField, periodField, endOffsetField]
        columnsClass="md:grid-cols-4"
      />
      <RenderIf condition={datasource == GrafanaCloudwatch}>
        <FieldRow
          fields=[namespaceField, metricNameField, statisticField] columnsClass="md:grid-cols-3"
        />
        <DimensionRows />
      </RenderIf>
      <RenderIf condition={datasource == GrafanaLoki}>
        <FormRenderer.FieldRenderer
          field=exprField fieldWrapperClass="w-full" showErrorOnChange=true
        />
      </RenderIf>
    </>
  }
}

module SeverityThresholdFields = {
  @react.component
  let make = (~severity) => {
    let isEnabled =
      ReactFinalForm.useField(severity->severityFieldName("enabled")).input.value->getBoolFromJson(
        false,
      )

    let isDisabled = !isEnabled

    <LabelVisibilityContext.Provider value={false}>
      <div className="flex items-start gap-3">
        <div className="flex items-center gap-2 h-9 w-24">
          <FormRenderer.FieldRenderer
            field={severity->severityEnabledField} fieldWrapperClass="flex items-center"
          />
          <TagBinding
            text={severity->severityLabel}
            color={severity->severityTagColor}
            variant=Subtle
            size=Sm
            shape=Squarical
          />
        </div>
        <FormRenderer.FieldRenderer
          field={severity->comparisonOperatorField(~isDisabled)} fieldWrapperClass="w-24"
        />
        <FormRenderer.FieldRenderer
          field={severity->thresholdField(~isDisabled)}
          fieldWrapperClass="w-40"
          showErrorOnChange=true
        />
        <FormRenderer.FieldRenderer
          field={severity->severityDescriptionField(~isDisabled)} fieldWrapperClass="flex-1"
        />
      </div>
    </LabelVisibilityContext.Provider>
  }
}

module NoDataFields = {
  @react.component
  let make = () => {
    let noDataStateInput = ReactFinalForm.useField("no_data_state").input
    let noDataState = noDataStateInput.value->getStringFromJson("")

    <>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
        {noDataStateOptions
        ->Array.map(({label, value, ?description}) => {
          let isSelected = value == noDataState
          <div
            key=value
            className={`flex items-start gap-3 p-4 border rounded-xl cursor-pointer ${isSelected
                ? "border-nd_primary_blue-500 bg-nd_primary_blue-50"
                : "border-nd_gray-150"}`}
            onClick={_ => noDataStateInput.onChange(value->Identity.stringToFormReactEvent)}>
            <RadioIconAdapter isSelected />
            <div className="flex flex-col gap-1">
              <span className={`${body.md.semibold} text-nd_gray-800`}>
                {label->React.string}
              </span>
              <span className={`${body.md.regular} text-nd_gray-500`}>
                {description->Option.getOr("")->React.string}
              </span>
            </div>
          </div>
        })
        ->React.array}
      </div>
      <RenderIf condition={noDataState->noDataStateFromString == Alerting}>
        <FieldRow fields=[noDataSeverityField] />
      </RenderIf>
    </>
  }
}
