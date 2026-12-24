open ExplorerTypes

let domains: array<domain> = [#payments, #refunds, #disputes]

let sources: array<source> = [#intent, #attempt, #refund, #dispute]

let defaultSource: source = #attempt

let defaultMeasure: measure = #success_rate

let views: array<view> = [#trend, #breakdown, #mix, #table]

let flows: array<flow> = [#all, #cit, #cit_saving, #mit]

let flowColumns: array<dimension> = [#off_session, #setup_future_usage]

let hasFlows = (source: source) => source == #intent

let sourceConfig = (source: source) =>
  switch source {
  | #intent => {
      domain: #payments,
      statusDimension: Some(#status),
      countMetric: #payment_intent_count,
      amountMetrics: [#payment_processed_amount],
      infoDomain: "payment_intents",
      dimensions: [#status, #currency, #profile_id, #merchant_id],
      measures: [
        #success_rate,
        #failure_rate,
        #not_completed_rate,
        #volume,
        #successful,
        #failed,
        #not_completed,
        #processed_amount,
      ],
    }
  | #attempt => {
      domain: #payments,
      statusDimension: Some(#status),
      countMetric: #payment_count,
      amountMetrics: [#payment_processed_amount],
      infoDomain: "payments",
      dimensions: [
        #connector,
        #payment_method,
        #payment_method_type,
        #card_network,
        #authentication_type,
        #status,
        #error_reason,
        #currency,
        #profile_id,
        #merchant_id,
        #routing_approach,
        #client_source,
        #client_version,
      ],
      measures: [
        #success_rate,
        #failure_rate,
        #authorization_rate,
        #authorization_failure_rate,
        #not_completed_rate,
        #volume,
        #successful,
        #failed,
        #not_completed,
        #processed_amount,
      ],
    }
  | #refund => {
      domain: #refunds,
      statusDimension: Some(#refund_status),
      countMetric: #refund_count,
      amountMetrics: [#refund_processed_amount],
      infoDomain: "refunds",
      dimensions: [
        #connector,
        #refund_status,
        #refund_type,
        #refund_reason,
        #refund_error_message,
        #currency,
        #profile_id,
      ],
      measures: [
        #success_rate,
        #failure_rate,
        #not_completed_rate,
        #volume,
        #successful,
        #failed,
        #not_completed,
        #processed_amount,
      ],
    }
  | #dispute => {
      domain: #disputes,
      statusDimension: None,
      countMetric: #dispute_status_metric,
      amountMetrics: [#total_amount_disputed, #total_dispute_lost_amount],
      infoDomain: "dispute",
      dimensions: [#connector, #dispute_stage, #currency],
      measures: [
        #success_rate,
        #failure_rate,
        #volume,
        #successful,
        #failed,
        #processed_amount,
        #lost_amount,
      ],
    }
  }

let getDomainSources = (domain: domain): array<source> =>
  sources->Array.filter(source => sourceConfig(source).domain == domain)

let intentStatuses: array<intentStatus> = [
  #succeeded,
  #failed,
  #cancelled,
  #cancelled_post_capture,
  #processing,
  #requires_customer_action,
  #requires_merchant_action,
  #requires_payment_method,
  #requires_confirmation,
  #requires_capture,
  #partially_captured,
  #partially_captured_and_capturable,
  #partially_authorized_and_requires_capture,
  #partially_captured_and_processing,
  #conflicted,
  #expired,
  #review,
]

let attemptStatuses: array<attemptStatus> = [
  #started,
  #authentication_failed,
  #router_declined,
  #authentication_pending,
  #authentication_successful,
  #authorized,
  #authorization_failed,
  #charged,
  #authorizing,
  #cod_initiated,
  #voided,
  #voided_post_charge,
  #void_initiated,
  #capture_initiated,
  #capture_failed,
  #void_failed,
  #auto_refunded,
  #partial_charged,
  #partially_authorized,
  #partial_charged_and_chargeable,
  #unresolved,
  #pending,
  #failure,
  #payment_method_awaited,
  #confirmation_awaited,
  #device_data_collection_pending,
  #integrity_failure,
  #expired,
  #capture_review,
]

let refundStatuses: array<refundStatus> = [
  #success,
  #failure,
  #transaction_failure,
  #pending,
  #manual_review,
]

let intentStatusOutcomes = (status: intentStatus) =>
  switch status {
  | #succeeded
  | #requires_capture
  | #partially_authorized_and_requires_capture
  | #partially_captured
  | #partially_captured_and_capturable
  | #partially_captured_and_processing
  | #cancelled_post_capture => [Success]
  | #failed | #expired => [Failed]
  | #requires_customer_action
  | #requires_payment_method
  | #requires_merchant_action
  | #requires_confirmation
  | #processing
  | #conflicted
  | #review
  | #cancelled => [Excluded]
  }

let attemptStatusOutcomes = (status: attemptStatus) =>
  switch status {
  | #charged
  | #partial_charged
  | #authorized
  | #partially_authorized
  | #partial_charged_and_chargeable
  | #capture_initiated
  | #capture_review
  | #capture_failed
  | #void_initiated
  | #void_failed
  | #voided_post_charge
  | #auto_refunded => [Success]
  | #failure | #authorization_failed | #router_declined | #expired => [Failed]
  | #authentication_failed => [Failed, AuthenticationFailed]
  | #payment_method_awaited
  | #confirmation_awaited
  | #started
  | #authentication_pending
  | #device_data_collection_pending
  | #authentication_successful
  | #authorizing
  | #pending
  | #unresolved
  | #integrity_failure
  | #cod_initiated
  | #voided => [Excluded]
  }

let refundStatusOutcomes = (status: refundStatus) =>
  switch status {
  | #success => [Success]
  | #failure | #transaction_failure => [Failed]
  | #pending | #manual_review => [Excluded]
  }

let outcomes = [Success, Failed, Excluded, Other]

let getMeasureFormula = (source: source, measure: measure) =>
  switch (measure, source) {
  | (#success_rate, _) => Rate(Success, DecidedRecords)
  | (#failure_rate, _) => Rate(Failed, DecidedRecords)
  | (#authorization_rate, _) => Rate(Success, AuthorizationRecords)
  | (#authorization_failure_rate, _) => Rate(AuthorizationFailed, AuthorizationRecords)
  | (#not_completed_rate, _) => Rate(Excluded, AllRecords)
  | (#volume, _) => Count(Total)
  | (#successful, _) => Count(Success)
  | (#failed, _) => Count(Failed)
  | (#not_completed, _) => Count(Excluded)
  | (#processed_amount, _) => TotalAmount(Processed)
  | (#lost_amount, _) => TotalAmount(Lost)
  }

let isLowerBetter = (measure: measure) =>
  switch measure {
  | #failure_rate
  | #failed
  | #authorization_failure_rate
  | #not_completed_rate
  | #not_completed
  | #lost_amount => true
  | #success_rate | #authorization_rate | #volume | #successful | #processed_amount => false
  }

let errorDimensions: array<dimension> = [#error_reason, #refund_error_message]

let statusDimensions = sources->Array.filterMap(source => sourceConfig(source).statusDimension)

let suggestedNext = (source: source, key: option<dimension>): array<dimension> =>
  switch (source, key) {
  | (#intent, Some(#flow)) => [#currency, #profile_id]
  | (#intent, Some(#status)) => [#flow, #currency]
  | (#intent, _) => [#flow, #currency, #status]
  | (#attempt, Some(#connector)) => [#payment_method_type, #error_reason]
  | (#attempt, Some(#payment_method)) => [#payment_method_type, #connector]
  | (#attempt, Some(#payment_method_type)) => [#connector, #card_network]
  | (#attempt, Some(#card_network)) => [#connector, #authentication_type]
  | (#attempt, Some(#error_reason)) => [#connector, #card_network]
  | (#attempt, Some(#status)) => [#error_reason, #connector]
  | (#attempt, _) => [#connector, #error_reason]
  | (#refund, Some(#connector)) => [#refund_error_message, #refund_type]
  | (#refund, Some(#refund_error_message)) => [#connector, #refund_type]
  | (#refund, _) => [#connector, #refund_error_message]
  | (#dispute, Some(#connector)) => [#dispute_stage, #currency]
  | (#dispute, _) => [#connector, #currency]
  }

let presets: array<preset> = [
  {
    title: "How do CIT and MIT payments compare?",
    source: #intent,
    measure: #success_rate,
    split: [#flow],
    view: #trend,
  },
  {
    title: "Are payments left unfinished?",
    source: #intent,
    measure: #not_completed_rate,
    split: [#flow],
    view: #breakdown,
  },
  {
    title: "Which connector underperforms?",
    source: #attempt,
    measure: #success_rate,
    split: [#connector],
    view: #breakdown,
  },
  {
    title: "Which errors are attempts failing with?",
    source: #attempt,
    measure: #failed,
    split: [#error_reason, #connector],
    view: #table,
  },
  {
    title: "When did failures start?",
    source: #attempt,
    measure: #failure_rate,
    split: [#connector],
    view: #trend,
  },
  {
    title: "Which card networks approve the least?",
    source: #attempt,
    measure: #authorization_rate,
    split: [#card_network],
    view: #breakdown,
  },
  {
    title: "Why do refunds fail?",
    source: #refund,
    measure: #failed,
    split: [#refund_error_message, #connector],
    view: #table,
  },
  {
    title: "Where are we losing disputes?",
    source: #dispute,
    measure: #failure_rate,
    split: [#connector],
    view: #breakdown,
  },
]
