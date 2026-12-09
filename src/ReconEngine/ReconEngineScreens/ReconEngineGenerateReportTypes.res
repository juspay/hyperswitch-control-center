type flowConfig = {
  flow_config_id: string,
  name: string,
}

type reportConfig = {
  endpoint: APIUtilsTypes.hyperswitchReconType,
  dateRangeLimit: int,
  predefinedDays: array<DateRangeUtils.customDateRange>,
  description: string,
}
