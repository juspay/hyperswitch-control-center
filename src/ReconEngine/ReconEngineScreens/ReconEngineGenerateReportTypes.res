type reportVariant = Transactions | Exceptions

type transactionReportType = TransactionReport | LinkedReport

type flowConfig = {
  flow_config_id: string,
  name: string,
  is_active: bool,
}

type reportConfig = {
  modalHeading: string,
  endpoint: APIUtilsTypes.hyperswitchReconType,
  dateRangeLimit: int,
  predefinedDays: array<DateRangeUtils.customDateRange>,
  description: string,
}
