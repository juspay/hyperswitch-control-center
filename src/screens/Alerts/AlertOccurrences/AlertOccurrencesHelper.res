open AlertOccurrencesTypes
open AlertOccurrencesUtils
open LogicUtils
open Typography

module OccurrenceSummary = {
  @react.component
  let make = (~occurrence: alertOccurrence, ~rule: AlertRulesTypes.alertRule) => {
    open AlertsHelper
    let breachedPeriodStart =
      getBreachedPeriodStart(
        ~createdAt=occurrence.createdAt,
        ~endOffsetSeconds=rule.endOffsetSeconds,
        ~periodSeconds=rule.periodSeconds,
      )
      ->Date.fromTime
      ->Date.toISOString

    <Card title="Summary">
      <div className="h-96 overflow-y-auto">
        {[Reason, Value, Threshold]
        ->Array.map(colType =>
          <AlertDetailRow
            key={AlertOccurrencesEntity.getHeading(colType).title}
            label={AlertOccurrencesEntity.getHeading(colType).title}
            cell={occurrence->AlertOccurrencesEntity.getCell(colType)}
          />
        )
        ->React.array}
        <AlertDetailRow
          label="Breached period" cell={AlertRulesEntity.dateCell(breachedPeriodStart)}
        />
        <AlertDetailRow
          label="Last updated" cell={AlertRulesEntity.dateCell(occurrence.lastModifiedAt)}
        />
        {[AlertRulesTypes.Datasource, Region, Interval]
        ->Array.map(colType =>
          <AlertDetailRow
            key={AlertRulesEntity.getHeading(colType).title}
            label={AlertRulesEntity.getHeading(colType).title}
            cell={rule->AlertRulesEntity.getCell(colType)}
          />
        )
        ->React.array}
        <AlertDetailRow label="Description" cell={Text(occurrence.description)} />
      </div>
    </Card>
  }
}

module OccurrenceLabels = {
  @react.component
  let make = (~labels: array<AlertRulesTypes.dimension>) => {
    open AlertsHelper
    let errorLabels = labels->Array.filter(isErrorLabel)
    let generalLabels = labels->Array.filter(label => !isErrorLabel(label))
    let generalLabelRows =
      <div className="flex flex-col">
        {generalLabels
        ->Array.map(label =>
          <AlertDetailRow
            key=label.key
            label=label.key
            cell={CustomCell(
              <HelperComponents.CopyTextCustomComp
                displayValue=Some(label.value) customTextCss="break-all"
              />,
              label.value,
            )}
          />
        )
        ->React.array}
      </div>
    let tabs: array<Tabs.tab> = [
      {
        title: `General labels (${generalLabels->Array.length->Int.toString})`,
        renderContent: () => <div className="pt-4"> generalLabelRows </div>,
      },
      {
        title: `Error labels (${errorLabels->Array.length->Int.toString})`,
        renderContent: () =>
          <div className="flex flex-col gap-4 pt-4">
            {errorLabels
            ->Array.map(label =>
              <PrettyPrintJson key=label.key jsonToDisplay=label.value headerText=Some(label.key) />
            )
            ->React.array}
          </div>,
      },
    ]

    <Card title={`Labels (${labels->Array.length->Int.toString})`}>
      <div className="h-96 overflow-y-auto">
        <RenderIf condition={labels->isEmptyArray}>
          <NewAnalyticsHelper.NoData height="h-80" message="No labels on this occurrence" />
        </RenderIf>
        <RenderIf condition={labels->isNonEmptyArray && errorLabels->isEmptyArray}>
          generalLabelRows
        </RenderIf>
        <RenderIf condition={errorLabels->isNonEmptyArray}>
          <Tabs tabs variant=Underline size=Md />
        </RenderIf>
      </div>
    </Card>
  }
}

module OccurrenceMetricCard = {
  @react.component
  let make = (~occurrence: alertOccurrence, ~rule: AlertRulesTypes.alertRule) => {
    open AlertsHelper
    open AlertRulesUtils
    open APIUtils
    let getURL = useGetURL()
    let fetchDetails = useGetMethod(~showErrorToast=false)
    let isoStringToCustomTimeZone = TimeZoneHook.useIsoStringToCustomTimeZoneInFloat()
    let (screenState, setScreenState) = React.useState(_ => PageLoaderWrapper.Loading)
    let (chartData, setChartData) = React.useState(_ => defaultMetricChartData)
    let periodMilliseconds = rule.periodSeconds->getPeriodMilliseconds
    let breachedPeriodStart = getBreachedPeriodStart(
      ~createdAt=occurrence.createdAt,
      ~endOffsetSeconds=rule.endOffsetSeconds,
      ~periodSeconds=rule.periodSeconds,
    )

    let getMetric = async () => {
      setScreenState(_ => PageLoaderWrapper.Loading)
      let startTime = breachedPeriodStart -. periodMilliseconds
      let endTime = breachedPeriodStart +. periodMilliseconds
      try {
        let url = getURL(
          ~entityName=V1(ALERTS),
          ~methodType=Get,
          ~alertsType=#ALERT_RULE_DATAPOINTS,
          ~id=Some(rule.id),
          ~queryParameters=Some(getDatapointsQueryParams(~startTime, ~endTime)),
        )
        let response = await fetchDetails(url)
        setChartData(_ => {startTime, endTime, datapoints: response->ruleDatapointsMapper})
        setScreenState(_ => PageLoaderWrapper.Success)
      } catch {
      | Exn.Error(e) =>
        setScreenState(_ => PageLoaderWrapper.Error(
          e->getAlertRuleErrorMessage(~fallback="Failed to fetch the metric"),
        ))
      }
    }

    React.useEffect(() => {
      getMetric()->ignore
      None
    }, (occurrence.id, rule.id))

    let period = chartData.datapoints.periodSeconds
    let grid = chartData->getMetricGrid
    let series = chartData.datapoints.series
    let seriesValues = getSeriesValues(~grid, ~period, ~series)
    let hasMetricPoints = series->Array.some(metricSeries => metricSeries.points->isNonEmptyArray)
    let breachedPeriodIso = breachedPeriodStart->Date.fromTime->Date.toISOString
    let chartOptions = getMetricGraphOptions(
      ~rule={
        ...rule,
        severities: rule.severities->Array.filter(((severity, _)) =>
          severity === occurrence.severity
        ),
      },
      ~grid,
      ~seriesValues,
      ~formatDate=timestamp => {
        let label =
          timestamp->isoStringToCustomTimeZone->TimeZoneHook.formattedDateTimeFloat("hh:mm A")
        timestamp === breachedPeriodIso ? `${label} (breached)` : label
      },
    )

    <Card title="Metric at the breach">
      <PageLoaderWrapper
        screenState
        customLoader={<Shimmer styleClass="w-full h-80 rounded-xl" />}
        sectionHeight="h-80">
        <div className="flex flex-col gap-4">
          <span className={`${body.sm.regular} text-nd_gray-500`}>
            {`${rule->getRuleReadsText(~period)} · the breached period ± 1 period`->React.string}
          </span>
          <RenderIf condition={!hasMetricPoints}>
            <NewAnalyticsHelper.NoData height="h-80" message="No datapoints around this breach" />
          </RenderIf>
          <RenderIf condition=hasMetricPoints>
            <LineGraph options=chartOptions />
          </RenderIf>
        </div>
      </PageLoaderWrapper>
    </Card>
  }
}
