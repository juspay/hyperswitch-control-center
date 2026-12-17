@react.component
let make = () => {
  open HyperswitchAtom

  let url = RescriptReactRouter.useUrl()
  let featureFlagDetails = featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {
    isFeatureEnabledForDenyListMerchant,
    merchantSpecificConfig,
  } = MerchantSpecificConfigHook.useMerchantSpecificConfig()
  let {userHasAccess, hasAnyGroupAccess} = GroupACLHooks.useUserGroupACLHook()
  let userContext = React.useContext(UserInfoProvider.defaultContext)
  let {checkUserEntity} = userContext
  let {isCurrentMerchantPlatform, isCurrentMerchantConnected} = OMPSwitchHooks.useOMPType()
  let {offerEngineCredentialSource} = userContext.getResolvedUserInfo()

  {
    switch url.path->HSwitchUtils.urlPath {
    | list{"home", ..._} => <MerchantAccountContainer />
    | list{"connectors", ..._}
    | list{"payoutconnectors", ..._}
    | list{"3ds-authenticators", ..._}
    | list{"pm-authentication-processor", ..._}
    | list{"tax-processor", ..._}
    | list{"billing-processor", ..._}
    | list{"surcharge-processor", ..._}
    | list{"fraud-risk-management", ..._}
    | list{"configure-pmts", ..._}
    | list{"payment-link-theme", ..._}
    | list{"routing", ..._}
    | list{"routing-workspace", ..._}
    | list{"payoutrouting", ..._}
    | list{"sdk"}
    | list{"vault-onboarding", ..._}
    | list{"vault-customers-tokens", ..._} =>
      <AccessControl authorization={isCurrentMerchantPlatform ? NoAccess : Access}>
        <ConnectorContainer />
      </AccessControl>
    | list{"vault-processor", ..._} =>
      <AccessControl authorization={isCurrentMerchantConnected ? NoAccess : Access}>
        <ConnectorContainer />
      </AccessControl>
    | list{"payment-settings", ..._} => <ConnectorContainer />
    | list{"webhooks", ...remainingPath} =>
      <AccessControl authorization=Access>
        <FilterContext key="webhooks" index="webhooks">
          <EntityScaffold
            entityName="Webhooks"
            remainingPath
            access=Access
            renderList={() => <Webhooks />}
            renderShow={(id, _) => <WebhooksDetails id />}
          />
        </FilterContext>
      </AccessControl>
    | list{"apm"} => <APMContainer />
    | list{"payments", ..._}
    | list{"refunds", ..._}
    | list{"disputes", ..._}
    | list{"payouts", ..._}
    | list{"payment-links", ..._} =>
      <AccessControl authorization={isCurrentMerchantPlatform ? NoAccess : Access}>
        <TransactionContainer />
      </AccessControl>
    | list{"alerts-business-insights", ..._} =>
      <AccessControl
        isEnabled={featureFlagDetails.devAlerts}
        authorization={userHasAccess(~groupAccess=AlertsView)}>
        <AlertsContainer />
      </AccessControl>
    | list{"alerts-rules", ..._} =>
      <AccessControl
        isEnabled={featureFlagDetails.devAlerts && featureFlagDetails.devAlertRules}
        authorization={userHasAccess(~groupAccess=AlertsView)}>
        <AlertRulesContainer />
      </AccessControl>
    | list{"alerts-occurrences", ...remainingPath} =>
      <AccessControl
        isEnabled={featureFlagDetails.devAlerts && featureFlagDetails.devAlertRules}
        authorization={userHasAccess(~groupAccess=AlertsView)}>
        <EntityScaffold
          entityName="AlertOccurrences"
          remainingPath
          renderList={() => <AlertOccurrences />}
          renderShow={(id, _) => <ShowAlertOccurrence id={id->decodeURIComponent} />}
        />
      </AccessControl>
    | list{"monitoring", ..._} =>
      <AccessControl
        isEnabled={featureFlagDetails.devAlerts}
        authorization={userHasAccess(~groupAccess=MonitoringView)}>
        <MonitoringContainer />
      </AccessControl>
    | list{"analytics-explorer"} =>
      <AccessControl
        isEnabled={featureFlagDetails.devAnalyticsExplorer}
        authorization={userHasAccess(~groupAccess=AnalyticsView)}>
        <AnalyticsContainer />
      </AccessControl>
    | list{"analytics-payments"}
    | list{"analytics-refunds"}
    | list{"analytics-disputes"}
    | list{"analytics-authentication"}
    | list{"analytics-routing", ..._} =>
      <AnalyticsContainer />

    | list{"new-analytics"}
    | list{"new-analytics", "payment"}
    | list{"new-analytics", "refund"}
    | list{"new-analytics", "smart-retry"} =>
      <AccessControl
        isEnabled={featureFlagDetails.newAnalytics &&
        isFeatureEnabledForDenyListMerchant(merchantSpecificConfig.newAnalytics)}
        authorization={userHasAccess(~groupAccess=AnalyticsView)}>
        <FilterContext key="NewAnalytics" index="NewAnalytics">
          <InsightsAnalyticsContainer />
        </FilterContext>
      </AccessControl>
    | list{"customers", ...remainingPath} =>
      <AccessControl
        authorization={userHasAccess(~groupAccess=OperationsView)}
        isEnabled={[#Tenant, #Organization, #Merchant]->checkUserEntity}>
        <FilterContext key="Customers" index="Customers">
          <EntityScaffold
            entityName="Customers"
            remainingPath
            access=Access
            renderList={() => <CustomerV2 />}
            renderShow={(id, _) => <ShowCustomers id />}
          />
        </FilterContext>
      </AccessControl>
    | list{"offers", ...remainingPath} =>
      <AccessControl authorization={userHasAccess(~groupAccess=OffersView)}>
        <FilterContext key="Offers" index="Offers">
          <EntityScaffold
            entityName="Offers"
            remainingPath
            access=Access
            renderList={() =>
              offerEngineCredentialSource->OffersUtils.isOfferEngineEnabled
                ? <OffersList />
                : <OffersHelpers.DemoLanding />}
            renderNewForm={() => <CreateOffer />}
            renderShow={(id, _) =>
              offerEngineCredentialSource->OffersUtils.isOfferEngineEnabled
                ? <ShowOffer id />
                : <OffersHelpers.DemoLanding />}
          />
        </FilterContext>
      </AccessControl>
    | list{"users", ..._} =>
      <AccessControl authorization={userHasAccess(~groupAccess=UsersView)}>
        <UserManagementContainer />
      </AccessControl>
    | list{"developer-api-keys"} =>
      <AccessControl
        // TODO: Remove `MerchantDetailsView` permission in future
        authorization={hasAnyGroupAccess(
          userHasAccess(~groupAccess=MerchantDetailsView),
          userHasAccess(~groupAccess=AccountView),
        )}
        isEnabled={!checkUserEntity([#Profile])}>
        <KeyManagement />
      </AccessControl>
    | list{"compliance"} =>
      <AccessControl isEnabled=featureFlagDetails.complianceCertificate authorization=Access>
        <Compliance />
      </AccessControl>
    | list{"hierarchical-configurations"} =>
      <AccessControl
        isEnabled=featureFlagDetails.hierarchicalConfigurations
        authorization={userHasAccess(~groupAccess=ConnectorsManage)}>
        <HierarchicalConfigurations />
      </AccessControl>
    | list{"3ds"} =>
      <AccessControl authorization={userHasAccess(~groupAccess=WorkflowsView)}>
        <HSwitchThreeDS />
      </AccessControl>
    | list{"surcharge"} =>
      <AccessControl
        isEnabled={featureFlagDetails.surcharge}
        authorization={userHasAccess(~groupAccess=WorkflowsView)}>
        <Surcharge />
      </AccessControl>
    | list{"3ds-exemption"} =>
      <AccessControl
        isEnabled={featureFlagDetails.threedsExemptionRules}
        authorization={userHasAccess(~groupAccess=WorkflowsView)}>
        <HSwitchThreeDsExemption />
      </AccessControl>
    | list{"account-settings"} =>
      <AccessControl
        isEnabled=featureFlagDetails.sampleData
        // TODO: Remove `MerchantDetailsManage` permission in future
        authorization={hasAnyGroupAccess(
          userHasAccess(~groupAccess=MerchantDetailsManage),
          userHasAccess(~groupAccess=AccountManage),
        )}>
        <HSwitchSettings />
      </AccessControl>
    | list{"organization-settings"} =>
      <AccessControl
        authorization={userHasAccess(~groupAccess=AccountManage)}
        isEnabled={checkUserEntity([#Organization])}>
        <OrganizationSettings />
      </AccessControl>
    | list{"search"} => <SearchResultsPage />
    | list{"payment-attempts"} =>
      <AccessControl
        isEnabled={featureFlagDetails.globalSearch}
        authorization={userHasAccess(~groupAccess=OperationsView)}>
        <PaymentAttemptTable />
      </AccessControl>
    | list{"payment-intents"} =>
      <AccessControl
        isEnabled={featureFlagDetails.globalSearch}
        authorization={userHasAccess(~groupAccess=OperationsView)}>
        <PaymentIntentTable />
      </AccessControl>
    | list{"payouts-global"} =>
      <AccessControl
        isEnabled={featureFlagDetails.globalSearch}
        authorization={userHasAccess(~groupAccess=OperationsView)}>
        <PayoutTable key={url.search} />
      </AccessControl>
    | list{"payout-attempts"} =>
      <AccessControl
        isEnabled={featureFlagDetails.globalSearch}
        authorization={userHasAccess(~groupAccess=OperationsView)}>
        <PayoutAttemptTable key={url.search} />
      </AccessControl>
    | list{"refunds-global"} =>
      <AccessControl
        isEnabled={featureFlagDetails.globalSearch}
        authorization={userHasAccess(~groupAccess=OperationsView)}>
        <RefundsTable />
      </AccessControl>
    | list{"dispute-global"} =>
      <AccessControl
        isEnabled={featureFlagDetails.globalSearch}
        authorization={userHasAccess(~groupAccess=OperationsView)}>
        <DisputeTable />
      </AccessControl>
    | list{"unauthorized"} => <UnauthorizedPage />
    | list{"configuration-management-default-config"}
    | list{"configuration-management-overrides"}
    | list{"configuration-management-dimensions"}
    | list{"configuration-management-audit"} =>
      <AccessControl
        isEnabled={featureFlagDetails.devSuperposition}
        authorization={userHasAccess(~groupAccess=ConfigurationsView)}>
        <SuperpositionContainer />
      </AccessControl>
    | _ => <EmptyPage path="/home" />
    }
  }
}
