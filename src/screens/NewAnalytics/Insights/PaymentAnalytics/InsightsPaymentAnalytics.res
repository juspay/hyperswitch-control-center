@react.component
let make = () => {
  open InsightsPaymentAnalyticsEntity

  <div className="flex flex-col gap-14 mt-5 pt-7">
    <div className="flex gap-2">
      <InsightsHelper.SmartRetryToggle />
      <InsightsAnalyticsFilters domain={#payments} entityName={V1(ANALYTICS_PAYMENTS)} />
    </div>
    <InsightsPaymentsOverviewSection entity={overviewSectionEntity} />
    <PaymentsLifeCycle
      entity={paymentsLifeCycleEntity} chartEntity={paymentsLifeCycleChartEntity}
    />
    <PaymentsProcessed
      entity={paymentsProcessedEntity} chartEntity={paymentsProcessedChartEntity}
    />
    <PaymentsSuccessRate
      entity={paymentsSuccessRateEntity} chartEntity={paymentsSuccessRateChartEntity}
    />
    <SuccessfulPaymentsDistribution
      entity={successfulPaymentsDistributionEntity}
      chartEntity={successfulPaymentsDistributionChartEntity}
    />
    <FailedPaymentsDistribution
      entity={failedPaymentsDistributionEntity} chartEntity={failedPaymentsDistributionChartEntity}
    />
    <FailureReasonsPayments entity={failureReasonsEntity} />
  </div>
}
