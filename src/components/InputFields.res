type customInputFn = (
  ~input: ReactFinalForm.fieldRenderPropsInput,
  ~placeholder: string,
) => React.element

type comboCustomInputFn = array<ReactFinalForm.fieldRenderProps> => React.element
type comboCustomInputRecord = {
  fn: comboCustomInputFn,
  names: array<string>,
}

let selectInput = (
  ~options: array<SelectBox.dropdownOption>,
  ~buttonText,
  ~deselectDisable=false,
  ~isHorizontal=true,
  ~disableSelect=false,
  ~fullLength=false,
  ~customButtonStyle="",
  ~textStyle="",
  ~marginTop="mt-12",
  ~customStyle="",
  ~searchable=?,
  ~showBorder=?,
  ~showToolTipOptions=false,
  ~textEllipsisForDropDownOptions=false,
  ~showCustomBtnAtEnd=false,
  ~dropDownCustomBtnClick=false,
  ~addDynamicValue=false,
  ~showMatchingRecordsText=true,
  ~fixedDropDownDirection=?,
  ~customButton=React.null,
  ~buttonType=Button.SecondaryFilled,
  ~dropdownCustomWidth="w-80",
  ~allowButtonTextMinWidth=?,
  ~setExtSearchString=_ => (),
  ~textStyleClass=?,
  ~ellipsisOnly=false,
  ~showBtnTextToolTip=false,
  ~dropdownClassName="",
  ~descriptionOnHover=false,
  ~buttonSize=Button.Large,
  ~maxButtonWidth="",
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <SelectBoxAdapter
    input
    options
    buttonText
    allowMultiSelect=false
    deselectDisable
    isHorizontal
    disableSelect
    fullLength
    customButtonStyle
    textStyle
    marginTop
    customStyle
    ?showBorder
    showToolTipOptions
    textEllipsisForDropDownOptions
    ?searchable
    showCustomBtnAtEnd
    dropDownCustomBtnClick
    addDynamicValue
    showMatchingRecordsText
    ?fixedDropDownDirection
    customButton
    buttonType
    dropdownCustomWidth
    ?allowButtonTextMinWidth
    setExtSearchString
    ?textStyleClass
    ellipsisOnly
    showBtnTextToolTip
    dropdownClassName
    descriptionOnHover
    buttonSize
    maxButtonWidth
  />
}

let infraSelectInput = (
  ~options: array<SelectBox.dropdownOption>,
  ~deselectDisable=false,
  ~borderRadius="rounded-full",
  ~selectedClass="border-jp-gray-900 dark:border-jp-gray-300 text-jp-gray-900 dark:text-jp-gray-300 font-semibold",
  ~nonSelectedClass="border-jp-gray-600 dark:border-jp-gray-800 text-jp-gray-850 dark:text-jp-gray-400",
  ~showTickMark=true,
  ~allowMultiSelect=true,
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <SelectBox.InfraSelectBox
    input
    options
    deselectDisable
    borderRadius
    selectedClass
    nonSelectedClass
    showTickMark
    allowMultiSelect
  />
}

let filterMultiSelectInput = (
  ~options: array<FilterSelectBox.dropdownOption>,
  ~optionSize: CheckBoxIconAdapter.size=Small,
  ~buttonText,
  ~buttonSize=?,
  ~hideMultiSelectButtons=false,
  ~allowMultiSelect=true,
  ~showSelectionAsChips=true,
  ~showToggle=false,
  ~isDropDown=true,
  ~searchable=false,
  ~showBorder=?,
  ~optionRightElement=?,
  ~customStyle="",
  ~customMargin="",
  ~customButtonStyle=?,
  ~hideBorder=false,
  ~allSelectType=FilterSelectBox.Icon,
  ~showToolTip=false,
  ~showNameAsToolTip=false,
  ~buttonType=Button.SecondaryFilled,
  ~showSelectAll=true,
  ~isHorizontal=false,
  ~fullLength=?,
  ~fixedDropDownDirection=?,
  ~dropdownCustomWidth=?,
  ~customMarginStyle=?,
  ~buttonTextWeight=?,
  ~marginTop=?,
  ~customButtonLeftIcon=?,
  ~customButtonPaddingClass=?,
  ~customButtonIconMargin=?,
  ~customTextPaddingClass=?,
  ~listFlexDirection="",
  ~buttonClickFn=?,
  ~showDescriptionAsTool=true,
  ~optionClass="",
  ~selectClass="",
  ~toggleProps="",
  ~showSelectCountButton=false,
  ~showAllSelectedOptions=true,
  ~leftIcon=?,
  ~customBackColor=?,
  ~customSelectAllStyle=?,
  ~onItemSelect=(_, _) => (),
  ~wrapBasis="",
  ~dropdownClassName="",
  ~baseComponentMethod=?,
  ~disableSelect=false,
  (),
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <FilterSelectBoxAdapter
    input
    options
    optionSize
    buttonText
    ?buttonSize
    allowMultiSelect
    hideMultiSelectButtons
    showSelectionAsChips
    isDropDown
    showToggle
    searchable
    ?showBorder
    customStyle
    customMargin
    ?optionRightElement
    hideBorder
    allSelectType
    ?customButtonStyle
    ?fixedDropDownDirection
    showToolTip
    showNameAsToolTip
    disableSelect
    buttonType
    showSelectAll
    ?fullLength
    isHorizontal
    ?customMarginStyle
    ?dropdownCustomWidth
    ?buttonTextWeight
    ?marginTop
    ?customButtonLeftIcon
    ?customButtonPaddingClass
    ?customButtonIconMargin
    ?customTextPaddingClass
    listFlexDirection
    ?buttonClickFn
    showDescriptionAsTool
    optionClass
    selectClass
    toggleProps
    showSelectCountButton
    showAllSelectedOptions
    ?leftIcon
    ?customBackColor
    ?customSelectAllStyle
    onItemSelect
    wrapBasis
    dropdownClassName
    ?baseComponentMethod
  />
}

let multiSelectInput = (
  ~options: array<SelectBox.dropdownOption>,
  ~optionSize: CheckBoxIconAdapter.size=Small,
  ~buttonText,
  ~buttonSize=?,
  ~hideMultiSelectButtons=false,
  ~showSelectionAsChips=true,
  ~showToggle=false,
  ~isDropDown=true,
  ~searchable=false,
  ~showBorder=?,
  ~optionRightElement=?,
  ~customStyle="",
  ~customMargin="",
  ~customButtonStyle=?,
  ~hideBorder=false,
  ~allSelectType=SelectBox.Icon,
  ~showToolTip=false,
  ~showNameAsToolTip=false,
  ~buttonType=Button.SecondaryFilled,
  ~showSelectAll=true,
  ~isHorizontal=false,
  ~fullLength=?,
  ~fixedDropDownDirection=?,
  ~dropdownCustomWidth=?,
  ~customMarginStyle=?,
  ~buttonTextWeight=?,
  ~marginTop=?,
  ~customButtonLeftIcon=?,
  ~customButtonPaddingClass=?,
  ~customButtonIconMargin=?,
  ~customTextPaddingClass=?,
  ~listFlexDirection="",
  ~buttonClickFn=?,
  ~showDescriptionAsTool=true,
  ~optionClass="",
  ~selectClass="",
  ~toggleProps="",
  ~showSelectCountButton=false,
  ~showAllSelectedOptions=true,
  ~leftIcon=?,
  ~customBackColor=?,
  ~customSelectAllStyle=?,
  ~onItemSelect=(_, _) => (),
  ~wrapBasis="",
  ~dropdownClassName="",
  ~baseComponentMethod=?,
  ~disableSelect=false,
  ~searchInputPlaceHolder=?,
  ~enableVirtualization=?,
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <SelectBoxAdapter
    input
    options
    optionSize
    buttonText
    ?buttonSize
    allowMultiSelect=true
    hideMultiSelectButtons
    showSelectionAsChips
    isDropDown
    showToggle
    searchable
    ?showBorder
    customStyle
    customMargin
    ?optionRightElement
    hideBorder
    allSelectType
    ?customButtonStyle
    ?fixedDropDownDirection
    showToolTip
    showNameAsToolTip
    disableSelect
    buttonType
    showSelectAll
    ?fullLength
    isHorizontal
    ?customMarginStyle
    ?dropdownCustomWidth
    ?buttonTextWeight
    ?marginTop
    ?customButtonLeftIcon
    ?customButtonPaddingClass
    ?customButtonIconMargin
    ?customTextPaddingClass
    listFlexDirection
    ?buttonClickFn
    showDescriptionAsTool
    optionClass
    selectClass
    toggleProps
    showSelectCountButton
    showAllSelectedOptions
    ?leftIcon
    ?customBackColor
    ?customSelectAllStyle
    onItemSelect
    wrapBasis
    dropdownClassName
    ?baseComponentMethod
    ?searchInputPlaceHolder
    ?enableVirtualization
  />
}

let radioInput = (
  ~options: array<SelectBox.dropdownOption>,
  ~buttonText,
  ~disableSelect=true,
  ~optionSize: CheckBoxIconAdapter.size=Small,
  ~isHorizontal=false,
  ~deselectDisable=true,
  ~customStyle="",
  ~baseComponentCustomStyle="",
  ~customSelectStyle="",
  ~fill=?,
  ~maxHeight=?,
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <SelectBox
    input
    disableSelect
    optionSize
    options
    buttonText
    allowMultiSelect=false
    isDropDown=false
    isHorizontal
    deselectDisable
    customStyle
    baseComponentCustomStyle
    customSelectStyle
    ?fill
    ?maxHeight
  />
}

let textInput = (
  ~description="",
  ~isDisabled=false,
  ~autoFocus=false,
  ~type_="text",
  ~inputMode="text",
  ~pattern=?,
  ~autoComplete=?,
  ~maxLength=?,
  ~leftIcon=?,
  ~rightIcon=?,
  ~rightIconOnClick=?,
  ~customWidth="w-full",
  ~phoneInput=false,
  ~shouldSubmitForm=true,
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder) => {
  <TextInputAdapter
    input
    placeholder
    description
    isDisabled
    inputType=type_
    inputMode
    ?pattern
    ?autoComplete
    ?maxLength
    ?leftIcon
    ?rightIcon
    ?rightIconOnClick
    customWidth
    autoFocus
    phoneInput
    shouldSubmitForm
  />
}

let textTagInput = (
  ~input: ReactFinalForm.fieldRenderPropsInput,
  ~placeholder,
  ~name="",
  ~customStyle=?,
  ~disabled=false,
  ~separateByComma=false,
  ~separateBySpace=false,
  ~customButtonStyle=?,
) => {
  <MultipleTextInput
    input name disabled separateByComma separateBySpace ?customStyle ?customButtonStyle placeholder
  />
}

let fileInput = () => (~input: ReactFinalForm.fieldRenderPropsInput) => {
  <MultipleFileUpload input />
}

let numericTextInput = (
  ~isDisabled=false,
  ~precision=?,
  ~maxLength=?,
  ~removeLeadingZeroes=false,
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder) => {
  <NumericTextInputAdapter input placeholder isDisabled ?precision ?maxLength removeLeadingZeroes />
}

let singleDatePickerInput = (
  ~disablePastDates=true,
  ~disableFutureDates=false,
  ~format="YYYY-MM-DDTHH:mm:ss",
  ~currentDateHourFormat="00",
  ~currentDateMinuteFormat="00",
  ~currentDateSecondsFormat="00",
  ~showTime=?,
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <DatePickerAdapter
    input
    disablePastDates
    disableFutureDates
    format
    currentDateHourFormat
    currentDateMinuteFormat
    currentDateSecondsFormat
    ?showTime
  />
}

let filterDateRangeField = (
  ~startKey: string,
  ~endKey: string,
  ~format,
  ~disablePastDates=false,
  ~disableFutureDates=false,
  ~showTime=false,
  ~predefinedDays=[],
  ~dateRangeLimit=?,
  ~allowedDateRange=?,
  ~events=?,
  ~disable=false,
): comboCustomInputRecord => {
  let fn = (_fieldsArray: array<ReactFinalForm.fieldRenderProps>) => {
    <DateRangeFieldAdapter
      disablePastDates
      disableFutureDates
      format
      predefinedDays
      showTime
      startKey
      endKey
      ?dateRangeLimit
      ?allowedDateRange
      ?events
      disable
    />
  }

  {fn, names: [startKey, endKey]}
}

let filterCompareDateRangeField = (
  ~startKey: string,
  ~endKey: string,
  ~comparisonKey: string,
  ~format,
  ~disablePastDates=false,
  ~disableFutureDates=false,
  ~showTime=false,
  ~predefinedDays=[],
  ~disableApply=false,
  ~numMonths=1,
  ~dateRangeLimit=?,
  ~removeFilterOption=?,
  ~optFieldKey=?,
  ~showSeconds=true,
  ~hideDate=false,
  ~selectStandardTime=false,
  ~isTooltipVisible=true,
  ~compareWithStartTime: string,
  ~compareWithEndTime: string,
  ~disable=false,
  ~textStyle=?,
  ~customButtonStyle="!rounded-lg !bg-none",
): comboCustomInputRecord => {
  let fn = (_fieldsArray: array<ReactFinalForm.fieldRenderProps>) => {
    <DateRangeCompareFields
      disablePastDates
      disableFutureDates
      format
      predefinedDays
      numMonths
      showTime
      disableApply
      startKey
      endKey
      comparisonKey
      ?dateRangeLimit
      ?removeFilterOption
      ?optFieldKey
      showSeconds
      hideDate
      selectStandardTime
      isTooltipVisible
      compareWithStartTime
      compareWithEndTime
      disable
      ?textStyle
      customButtonStyle
    />
  }

  {fn, names: [startKey, endKey]}
}

let dateRangeField = (
  ~startKey: string,
  ~endKey: string,
  ~format,
  ~disablePastDates=false,
  ~disableFutureDates=false,
  ~showTime=false,
  ~predefinedDays=[],
  ~dateRangeLimit=?,
): comboCustomInputRecord => {
  let fn = (_fieldsArray: array<ReactFinalForm.fieldRenderProps>) => {
    <DateRangePickerAdapter
      disablePastDates
      disableFutureDates
      format
      predefinedDays
      showTime
      startKey
      endKey
      ?dateRangeLimit
    />
  }

  {fn, names: [startKey, endKey]}
}

let multiLineTextInput = (~isDisabled, ~rows, ~cols, ~leftIcon=?, ~maxLength=?) => (
  ~input: ReactFinalForm.fieldRenderPropsInput,
  ~placeholder,
) => {
  <MultiLineTextInputAdapter ?maxLength input placeholder isDisabled ?rows ?cols ?leftIcon />
}

let iconFieldWithMessageDes = (mainInputField, ~description="") => (
  ~input: ReactFinalForm.fieldRenderPropsInput,
  ~placeholder,
) => {
  <div>
    <div> {mainInputField(~input, ~placeholder)} </div>
    <div>
      {switch description {
      | "" => React.null
      | _ =>
        <div
          className="pt-2 pb-2 text-sm text-bold text-jp-gray-900 text-opacity-50 dark:text-jp-gray-text_darktheme dark:text-opacity-50 ">
          {React.string(description)}
        </div>
      }}
    </div>
  </div>
}

let passwordMatchField = (~leftIcon=?) => (
  ~input: ReactFinalForm.fieldRenderPropsInput,
  ~placeholder,
) => {
  <PasswordStrengthInput input placeholder displayStatus=false ?leftIcon />
}

let checkboxInput = (
  ~isHorizontal=false,
  ~options: array<SelectBox.dropdownOption>,
  ~optionSize: CheckBoxIconAdapter.size=Small,
  ~isSelectedStateMinus=false,
  ~disableSelect=false,
  ~buttonText="",
  ~maxHeight=?,
  ~searchable=?,
  ~searchInputPlaceHolder=?,
  ~dropdownCustomWidth=?,
  ~customSearchStyle="bg-jp-gray-100 dark:bg-jp-gray-950 p-2",
  ~customLabelStyle=?,
  ~customMarginStyle="mx-3 py-2 gap-2",
  ~customStyle="",
  ~wrapBasis="",
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <SelectBox
    input
    options
    optionSize
    isSelectedStateMinus
    disableSelect
    allowMultiSelect=true
    isDropDown=false
    showSelectAll=false
    buttonText
    isHorizontal
    ?maxHeight
    ?searchable
    ?searchInputPlaceHolder
    ?dropdownCustomWidth
    customSearchStyle
    ?customLabelStyle
    customMarginStyle
    customStyle
    wrapBasis
  />
}

let boolInput = (
  ~isDisabled,
  ~isCheckBox=false,
  ~boolCustomClass="",
  ~toggleEnableColor="bg-green-950",
) => (~input: ReactFinalForm.fieldRenderPropsInput, ~placeholder as _) => {
  <BoolInput input isDisabled isCheckBox boolCustomClass toggleEnableColor />
}

let switchInput = (~isDisabled) => (
  ~input: ReactFinalForm.fieldRenderPropsInput,
  ~placeholder as _,
) => {
  let boolInput = input->BoolInput.ffInputToBoolInput
  let boolValue: JSON.t = boolInput.value
  let isSelected = switch boolValue->JSON.Classify.classify {
  | Bool(true) => true
  | String(value) => value === "true"
  | _ => false
  }

  <SwitchAdapter isSelected setIsSelected=boolInput.onChange isDisabled />
}

let colorPickerInput = (~defaultValue=?, ~showErrorWhenEmpty=true) => (
  ~input: ReactFinalForm.fieldRenderPropsInput,
  ~placeholder as _,
) => {
  <ColorPickerInput input ?defaultValue showErrorWhenEmpty />
}
