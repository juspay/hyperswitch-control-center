open ConnectorTypes
open LogicUtils

type data = {code?: string, message?: string, type_?: string}
@scope("JSON") @val
external parseIntoMyData: string => data = "parse"

let payoutStepsArr = [IntegFields, PaymentMethods, SummaryAndTest]

let getStepName = step => {
  switch step {
  | IntegFields => "Credentials"
  | PaymentMethods => "Payment Methods"
  | SummaryAndTest => "Summary"
  | Preview => "Preview"
  | CustomMetadata => "Metadata"
  | AutomaticFlow => "AutomaticFlow"
  | WebhookRegistration => "Register Webhook"
  }
}
// Any connector added to these lists must also be added to the matching
// connector_list_for_live key in the env config otherwise it won't appear
// once the config-driven list takes over. These lists remain the fallback used
// when a category is missing from the config.

let payoutConnectorList: array<connectorTypes> = [
  PayoutProcessor(ADYEN),
  PayoutProcessor(ADYENPLATFORM),
  PayoutProcessor(CHECKOUT),
  PayoutProcessor(CYBERSOURCE),
  PayoutProcessor(EBANX),
  PayoutProcessor(ITAUBANK),
  PayoutProcessor(PAYPAL),
  PayoutProcessor(STRIPE),
  PayoutProcessor(WISE),
  PayoutProcessor(NOMUPAY),
  PayoutProcessor(NUVEI),
  PayoutProcessor(GIGADAT),
  PayoutProcessor(LOONIO),
  PayoutProcessor(WORLDPAY),
  PayoutProcessor(WORLDPAYXML),
  PayoutProcessor(TRUELAYER),
  PayoutProcessor(ENVOY),
  PayoutProcessor(TRUSTLY),
  PayoutProcessor(SANTANDER),
  PayoutProcessor(DEUTSCHEBANK),
  PayoutProcessor(GOTYME),
  PayoutProcessor(MIFINITY),
]

let payoutConnectorListForLive: array<connectorTypes> = [
  PayoutProcessor(ADYEN),
  PayoutProcessor(ADYENPLATFORM),
  PayoutProcessor(CYBERSOURCE),
  PayoutProcessor(EBANX),
  PayoutProcessor(PAYPAL),
  PayoutProcessor(STRIPE),
  PayoutProcessor(WISE),
  PayoutProcessor(NOMUPAY),
  PayoutProcessor(NUVEI),
  PayoutProcessor(GIGADAT),
  PayoutProcessor(LOONIO),
  PayoutProcessor(WORLDPAY),
  PayoutProcessor(WORLDPAYXML),
]

let threedsAuthenticatorList: array<connectorTypes> = [
  ThreeDsAuthenticator(THREEDSECUREIO),
  ThreeDsAuthenticator(NETCETERA),
  ThreeDsAuthenticator(CLICK_TO_PAY_MASTERCARD),
  ThreeDsAuthenticator(JUSPAYTHREEDSSERVER),
  ThreeDsAuthenticator(CLICK_TO_PAY_VISA),
  ThreeDsAuthenticator(CARDINAL),
]

let threedsAuthenticatorListForLive: array<connectorTypes> = [
  ThreeDsAuthenticator(NETCETERA),
  ThreeDsAuthenticator(JUSPAYTHREEDSSERVER),
  ThreeDsAuthenticator(CLICK_TO_PAY_VISA),
]

let pmAuthenticationConnectorList: array<connectorTypes> = [PMAuthenticationProcessor(PLAID)]

let taxProcessorList: array<connectorTypes> = [TaxProcessor(TAXJAR)]

let billingProcessorList: array<connectorTypes> = [BillingProcessor(CHARGEBEE)]

let vaultProcessorList: array<connectorTypes> = [
  VaultProcessor(VGS),
  VaultProcessor(HYPERSWITCH_VAULT),
]

let surchargeProcessorList: array<connectorTypes> = [SurchargeProcessor(INTERPAYMENTS)]

// Connectors whose outgoing endpoints must be whitelisted before configuring them
let urlWhitelistingRequiredConnectorList: array<connectorTypes> = [
  Processors(ADYEN),
  Processors(KLARNA),
  Processors(NOON),
  PayoutProcessor(ADYEN),
  PayoutProcessor(ADYENPLATFORM),
  ThreeDsAuthenticator(NETCETERA),
  BillingProcessor(CHARGEBEE),
  VaultProcessor(VGS),
]

let connectorList: array<connectorTypes> = [
  Processors(STRIPE),
  Processors(PAYPAL),
  Processors(ACI),
  Processors(ADYEN),
  Processors(AFFIRM),
  Processors(AIRWALLEX),
  Processors(AUTHORIZEDOTNET),
  Processors(BANKOFAMERICA),
  Processors(BAMBORA),
  Processors(BILLWERK),
  Processors(BITPAY),
  Processors(BLACKHAWKNETWORK),
  Processors(BLUESNAP),
  Processors(BRAINTREE),
  Processors(CASHTOCODE),
  Processors(CHECKBOOK),
  Processors(CHECKOUT),
  Processors(COINBASE),
  Processors(COINGATE),
  Processors(CRYPTOPAY),
  Processors(CYBERSOURCE),
  Processors(DATATRANS),
  Processors(DLOCAL),
  Processors(DWOLLA),
  Processors(ELAVON),
  Processors(FISERV),
  Processors(FISERVIPG),
  Processors(FORTE),
  Processors(GLOBALPAY),
  Processors(GLOBEPAY),
  Processors(GOCARDLESS),
  Processors(HELCIM),
  Processors(IATAPAY),
  Processors(KLARNA),
  Processors(MIFINITY),
  Processors(MOLLIE),
  Processors(MULTISAFEPAY),
  Processors(NEXINETS),
  Processors(NMI),
  Processors(NOON),
  Processors(NUVEI),
  Processors(OPENNODE),
  Processors(PAYJUSTNOW),
  Processors(PAYME),
  Processors(PAYU),
  Processors(PEACHPAYMENTS),
  Processors(POWERTRANZ),
  Processors(PROPHETPAY),
  Processors(RAPYD),
  Processors(SHIFT4),
  Processors(STAX),
  Processors(TRUSTPAY),
  Processors(TSYS),
  Processors(VOLT),
  Processors(WORLDLINE),
  Processors(WORLDPAY),
  Processors(WORLDPAYXML),
  Processors(ZEN),
  Processors(ZSL),
  Processors(PLACETOPAY),
  Processors(RAZORPAY),
  Processors(BAMBORA_APAC),
  Processors(ITAUBANK),
  Processors(PLAID),
  Processors(SQUARE),
  Processors(PAYBOX),
  Processors(FIUU),
  Processors(WELLSFARGO),
  Processors(NOVALNET),
  Processors(DEUTSCHEBANK),
  Processors(NEXIXPAY),
  Processors(NORDEA),
  Processors(JPMORGAN),
  Processors(XENDIT),
  Processors(INESPAY),
  Processors(MONERIS),
  Processors(REDSYS),
  Processors(HIPAY),
  Processors(PAYSTACK),
  Processors(FACILITAPAY),
  Processors(ARCHIPEL),
  Processors(AUTHIPAY),
  Processors(WORLDPAYVANTIV),
  Processors(BARCLAYCARD),
  Processors(SILVERFLOW),
  Processors(TOKENIO),
  Processors(PAYLOAD),
  Processors(PAYTM),
  Processors(PHONEPE),
  Processors(FLEXITI),
  Processors(BREADPAY),
  Processors(CALIDA),
  Processors(PAYSAFE),
  Processors(GIGADAT),
  Processors(LOONIO),
  Processors(TESOURO),
  Processors(FINIX),
  Processors(ZIFT),
  Processors(PAYJUSTNOWINSTORE),
  Processors(FISERVCOMMERCEHUB),
  Processors(AMAZONPAY),
  Processors(WORLDPAYMODULAR),
  Processors(SANTANDER),
  Processors(REVOLV3),
  Processors(TRUELAYER),
  Processors(TRUSTLY),
  Processors(IMERCHANTSOLUTIONS),
  Processors(PAYCONEX),
  Processors(TSYSTRANSIT),
  Processors(GIVEPAYMENTS),
  Processors(CITIGATE),
  Processors(ILIXIUM),
  Processors(WORLDPAYRAFT),
  Processors(ETISALAT),
  Processors(MERCHANTE),
  Processors(SAFERPAY),
  Processors(JPMORGAN_ORBITAL),
  Processors(D24),
  Processors(PAYNEARME),
  Processors(PAYDOTCOM),
  Processors(ELAVON_PG),
  Processors(GLOBALPAYMENTS_HEARTLAND),
  Processors(PAYHOUND),
  Processors(IPAY),
]

let connectorListForLive: array<connectorTypes> = [
  Processors(ADYEN),
  Processors(AUTHORIZEDOTNET),
  Processors(ARCHIPEL),
  Processors(AIRWALLEX),
  Processors(BANKOFAMERICA),
  Processors(BLUESNAP),
  Processors(BAMBORA),
  Processors(BRAINTREE),
  Processors(CALIDA),
  Processors(CHECKOUT),
  Processors(CRYPTOPAY),
  Processors(CASHTOCODE),
  Processors(CYBERSOURCE),
  Processors(COINGATE),
  Processors(DATATRANS),
  Processors(FINIX),
  Processors(FIUU),
  Processors(GIGADAT),
  Processors(IATAPAY),
  Processors(KLARNA),
  Processors(LOONIO),
  Processors(MIFINITY),
  Processors(MOLLIE),
  Processors(NEXIXPAY),
  Processors(NMI),
  Processors(NOVALNET),
  Processors(NUVEI),
  Processors(PAYPAL),
  Processors(PAYBOX),
  Processors(PAYLOAD),
  Processors(PAYME),
  Processors(PEACHPAYMENTS),
  Processors(REDSYS),
  Processors(STRIPE),
  Processors(TRUSTPAY),
  Processors(VOLT),
  Processors(WORLDPAY),
  Processors(WORLDPAYXML),
  Processors(ZIFT),
  Processors(ZSL),
  Processors(ZEN),
  Processors(WORLDPAYMODULAR),
  Processors(PAYJUSTNOW),
  Processors(PAYJUSTNOWINSTORE),
]

let connectorListWithAutomaticFlow = [PAYPAL]

let getPaymentMethodFromString = paymentMethod => {
  switch paymentMethod->String.toLowerCase {
  | "card" => Card
  | "debit" | "credit" => Card
  | "pay_later" => PayLater
  | "wallet" => Wallet
  | "bank_redirect" => BankRedirect
  | "bank_transfer" => BankTransfer
  | "crypto" => Crypto
  | "bank_debit" => BankDebit
  | "network_token" => NetworkToken
  | "voucher" => Voucher
  | _ => UnknownPaymentMethod(paymentMethod)
  }
}

let getPaymentMethodTypeFromString = paymentMethodType => {
  switch paymentMethodType->String.toLowerCase {
  | "credit" => Credit
  | "debit" => Debit
  | "google_pay" => GooglePay
  | "apple_pay" => ApplePay
  | "paypal" => PayPal
  | "pix" => Pix
  | "pix_emv" => PixEmv
  | "pix_qr" => PixQr
  | "pix_automatico_qr" => PixAutomaticoQr
  | "pix_automatico_push" => PixAutomaticoPush
  | "boleto" => Boleto
  | "klarna" => Klarna
  | "open_banking_pis" => OpenBankingPIS
  | "samsung_pay" => SamsungPay
  | "paze" => Paze
  | "alipay" => AliPay
  | "wechatpay" => WeChatPay
  | "directcarrierbilling" => DirectCarrierBilling
  | "amazon_pay" => AmazonPay
  | "network_token" => NetworkToken
  | "ideal" => Ideal
  | _ => UnknownPaymentMethodType(paymentMethodType)
  }
}

let dummyConnectorList = isTestProcessorsEnabled =>
  isTestProcessorsEnabled
    ? [
        Processors(STRIPE_TEST),
        Processors(PAYPAL_TEST),
        Processors(FAUXPAY),
        Processors(PRETENDPAY),
      ]
    : []

let checkIsDummyConnector = (connectorName, isTestProcessorsEnabled) =>
  if isTestProcessorsEnabled {
    switch connectorName {
    | Processors(STRIPE_TEST)
    | Processors(PAYPAL_TEST)
    | Processors(FAUXPAY)
    | Processors(PRETENDPAY) => true
    | _ => false
    }
  } else {
    false
  }

let stripeInfo = {
  description: "Versatile processor supporting credit cards, digital wallets, and bank transfers.",
  validate: [
    {
      name: "connector_account_details.api_key",
      liveValidationRegex: "^sk_live_(.+)$",
      testValidationRegex: "^sk_test_(.+)$",
      liveExpectedFormat: "Secret key should have the prefix sk_live_",
      testExpectedFormat: "Secret key should have the prefix sk_test_",
    },
  ],
}

let goCardLessInfo = {
  description: "Simplify payment collection with a single, hassle-free integration across 30+ countries for Direct Debit payments.",
}

let adyenInfo = {
  description: "Global processor accepting major credit cards, e-wallets, and local payment methods.",
}

let adyenPlatformInfo = {
  description: "Send payout to third parties with Adyen's Balance Platform!",
}

let checkoutInfo = {
  description: "Streamlined processor offering multiple payment options for a seamless checkout experience.",
  validate: [
    {
      name: "connector_account_details.api_key",
      liveValidationRegex: "^pk(?!_sbox).*",
      testValidationRegex: "^pk(_sbox)?_(.+)$",
      liveExpectedFormat: "API public key should begin with pk_ and not begin with pk_sbox_",
      testExpectedFormat: "API public key should begin with pk_",
    },
    {
      name: "connector_account_details.api_secret",
      liveValidationRegex: "^sk(?!_sbox).*",
      testValidationRegex: "^sk(_sbox)?_(.+)$",
      liveExpectedFormat: "API secret key should begin with sk_ and not begin with sk_sbox_",
      testExpectedFormat: "API secret key should begin with sk_",
    },
    {
      name: "connector_account_details.key1",
      liveValidationRegex: "^pc_(.+)$",
      testValidationRegex: "^pc_(.+)$",
      liveExpectedFormat: "Processing Channel ID should have the prefix pc_",
      testExpectedFormat: "Processing Channel ID should have the prefix pc_",
    },
    {
      name: "metadata.connector_client_id",
      liveValidationRegex: "^cli_(.+)$",
      testValidationRegex: "^cli_(.+)$",
      liveExpectedFormat: "Checkout Client ID should have the prefix cli_",
      testExpectedFormat: "Checkout Client ID should have the prefix cli_",
      isRequired: false,
    },
    {
      name: "metadata.connector_currency_account_id",
      liveValidationRegex: "^ca_(.+)$",
      testValidationRegex: "^ca_(.+)$",
      liveExpectedFormat: "Connector Currency Account ID should have the prefix ca_",
      testExpectedFormat: "Connector Currency Account ID should have the prefix ca_",
      isRequired: false,
    },
  ],
}
let braintreeInfo = {
  description: "Trusted processor supporting credit cards, e-checks, and mobile payments for secure online transactions.",
}

let klarnaInfo = {
  description: "Flexible processor offering buy now, pay later options, and seamless checkout experiences for shoppers.",
  inputFieldDescription: `Please enter API Key in this format: Basic {API Key}\n
Ex: If your API key is UE4wO please enter Basic UE4wO`,
}

let authorizedotnetInfo = {
  description: "Trusted processor supporting credit cards, e-checks, and mobile payments for secure online transactions.",
}

let globalpayInfo = {
  description: "Comprehensive processor providing global payment solutions for businesses of all sizes.",
}

let bluesnapInfo = {
  description: "All-in-one processor supporting global payment methods, subscription billing, and built-in fraud prevention.",
}

let airwallexInfo = {
  description: "Innovative processor enabling businesses to manage cross-border payments and foreign exchange seamlessly.",
}

let worldpayInfo = {
  description: "Leading processor facilitating secure online and in-person payments with global coverage and a range of payment options.",
}

let worldpayxmlInfo = {
  description: "Worldpay XML connector enables payment processing through Worldpay’s XML API, allowing seamless transaction requests and responses using structured XML messages.",
}

let cybersourceInfo = {
  description: "Reliable processor providing fraud management tools, secure payment processing, and a variety of payment methods.",
}

let coingateInfo = {
  description: "CoinGate is a cryptocurrency payment gateway that enables businesses to accept Bitcoin, Ethereum, and other cryptocurrencies as payment. It provides APIs, plugins, and point-of-sale solutions for merchants, supporting features like automatic conversion to fiat, payouts, and payment processing for various blockchain networks.",
}

let ebanxInfo = {
  description: "Ebanx enables global organizations to grow exponentially in Rising Markets by leveraging a platform of end-to-end localized payment and financial solutions.",
}

let elavonInfo = {
  description: "Elavon is a global payment processing company that provides businesses with secure and reliable payment solutions. As a subsidiary of U.S. Bank, Elavon serves merchants in various industries, offering services such as credit card processing, mobile payments, e-commerce solutions, and fraud prevention tools.",
}

let aciInfo = {
  description: "Trusted processor offering a wide range of payment solutions, including cards, digital wallets, and real-time bank transfers.",
}

let worldlineInfo = {
  description: "Comprehensive processor supporting secure payment acceptance across various channels and devices with advanced security features.",
}

let fiservInfo = {
  description: "Full-service processor offering secure payment solutions and innovative banking technologies for businesses of all sizes.",
}

let fiservIPGInfo = {
  description: "Internet Payment Gateway(IPG) is an application from Fiserv which offers Internet payment services in Europe, Middle East and Africa.",
}

let shift4Info = {
  description: "Integrated processor providing secure payment processing, advanced fraud prevention, and comprehensive reporting and analytics.",
}

let rapydInfo = {
  description: "Flexible processor enabling businesses to accept and disburse payments globally with a wide range of payment methods.",
}

let payuInfo = {
  description: "Reliable processor offering easy integration, multiple payment methods, and localized solutions for global businesses.",
}

let nuveiInfo = {
  description: "Payment technology company providing flexible, scalable, and secure payment solutions for businesses across various industries.",
}

let dlocalInfo = {
  description: "Cross-border payment processor enabling businesses to accept and send payments in emerging markets worldwide.",
}

let multisafepayInfo = {
  description: "Versatile processor supporting a wide range of payment methods, including credit cards, e-wallets, and online banking.",
}

let bamboraInfo = {
  description: "Comprehensive processor offering secure payment solutions and advanced features for businesses in various industries.",
}

let zenInfo = {
  description: "Modern processor providing seamless payment solutions with a focus on simplicity, security, and user experience.",
}

let mollieInfo = {
  description: "Developer-friendly processor providing simple and customizable payment solutions for businesses of all sizes.",
}

let trustpayInfo = {
  description: "Reliable processor offering secure online payment solutions, including credit cards, bank transfers, and e-wallets.",
}

let paypalInfo = {
  description: "Well-known processor enabling individuals and businesses to send, receive, and manage online payments securely.",
}

let coinbaseInfo = {
  description: "Cryptocurrency processor allowing businesses to accept digital currencies like Bitcoin, Ethereum, and more.",
}

let openNodeInfo = {
  description: "Bitcoin payment processor enabling businesses to accept Bitcoin payments and settle in their local currency.",
}

let nmiInfo = {
  description: "Versatile payment processor supporting various payment methods and offering advanced customization and integration capabilities.",
}

let iataPayInfo = {
  description: "IATA Pay is an alternative method for travelers to pay for air tickets purchased online by directly debiting their bank account. It improves speed and security of payments, while reducing payment costs.",
}

let bitPayInfo = {
  description: "BitPay is a payment service provider that allows businesses and individuals to accept and process payments in Bitcoin and other cryptocurrencies securely and conveniently.",
}

let nexinetsInfo = {
  description: "Leading Italian payment processor providing a wide range of payment solutions for businesses of all sizes.",
}

let forteInfo = {
  description: "Payment processor specializing in secure and reliable payment solutions for various industries like healthcare.",
}

let cryptopayInfo = {
  description: "Secure cryptocurrency payment solution. Simplify transactions with digital currencies. Convenient and reliable.",
}

let cashToCodeInfo = {
  description: "Secure cash-based payment solution. Generate barcode, pay with cash at retail. Convenient alternative for cash transactions online.",
}

let powertranzInfo = {
  description: "Versatile processor empowering businesses with flexible payment solutions for online and mobile transactions.",
}

let paymeInfo = {
  description: "Convenient and secure mobile payment solution for quick transactions anytime, anywhere.",
}

let globepayInfo = {
  description: "Global gateway for seamless cross-border payments, ensuring efficient transactions worldwide.",
}

let tsysInfo = {
  description: "Trusted provider offering reliable payment processing services to businesses of all sizes across the globe.",
}

let noonInfo = {
  description: "A leading fintech company revolutionizing payments with innovative, secure, and convenient solutions for seamless financial transactions.",
}
let jpmorganInfo = {
  description: "JPMorgan Connector is a payment integration module that supports businesses in regions like the United States (US), United Kingdom (UK), European Union (EU), and Canada (CA). It streamlines payment operations by enabling seamless processing of authorizations, captures, and refunds through JPMorgan’s payment gateway. This robust solution helps businesses manage transactions efficiently, ensuring secure and compliant payment processing across these regions.",
}

let xenditInfo = {
  description: "Xendit is a financial technology company that provides payment infrastructure across Southeast Asia. Its platform enables businesses to accept payments, disburse funds, manage accounts, and streamline financial operations",
}

let inespayInfo = {
  description: "Inespay is an online bank transfer payment gateway that operates in three simple steps without the need for prior registration. It is registered as a payment institution authorized by the Bank of Spain with number 6902. Specializing in integrating bank transfer as an online payment method on all kinds of web platforms, especially in B2B environments. It collaborates with leaders in various economic sectors, offering a real-time bank transfer income service and automatic reconciliation.",
}
let monerisInfo = {
  description: "Unify your retail operations with the combined power of Moneris and Wix, in an all-in-one omnichannel POS solution.",
}

let redsysInfo = {
  description: "Redsys is a Spanish payment gateway offering secure and innovative payment solutions for merchants and banks.",
}
let hipayInfo = {
  description: "HiPay is a global payment service provider offering a range of solutions for online, mobile, and in-store payments. It supports multiple payment methods, including credit cards, e-wallets, and local payment options, with a focus on fraud prevention and data-driven insights.",
}

let paystackInfo = {
  description: "Paystack is a technology company solving payments problems for ambitious businesses. Paystack builds technology to help Africa's best businesses grow - from new startups, to market leaders launching new business models.",
}

let facilitapayInfo = {
  description: "Facilitapay is a payment provider for international businesses.Their all-in-one payment hub encompasses all payment methods,pay-ins and pay-outs.",
}

let barclaycardInfo = {
  description: "Barclaycard, part of Barclays Bank UK PLC, is a leading global payment business that helps consumers, retailers and businesses to make and take payments flexibly, and to access short-term credit and point of sale finance.",
}
let tokenioInfo = {
  description: "Token.io is a fintech company that provides open banking-based, account-to-account (A2A) payment infrastructure—essentially enabling “Pay by Bank” solutions for banks, fintechs, platforms, and payment service providers.",
}

let payloadInfo = {
  description: "Payload is an embedded finance solution for modern platforms and businesses, automating inbound and outbound payments with an industry-leading platform and driving innovation into the future.",
}

let paysafeInfo = {
  description: "Paysafe gives ambitious businesses a launchpad with safe, secure online payment solutions, and gives consumers the ability to turn their transactions into meaningful experiences.",
}

// Dummy Connector Info
let pretendpayInfo = {
  description: "Don't be fooled by the name - PretendPay is the real deal when it comes to testing your payments.",
}

let fauxpayInfo = {
  description: "Don't worry, it's not really fake - it's just FauxPay! Use it to simulate payments and refunds.",
}

let phonypayInfo = {
  description: "Don't want to use real money to test your payment flow? - PhonyPay lets you simulate payments and refunds",
}

let stripeTestInfo = {
  description: "A stripe test processor to test payments and refunds without real world consequences.",
}

let paypalTestInfo = {
  description: "A paypal test processor to simulate payment flows and experience hyperswitch checkout.",
}

let wiseInfo = {
  description: "Get your money moving internationally. Save up to 3.9x when you send with Wise.",
}

let staxInfo = {
  description: "Empowering businesses with effortless payment solutions for truly seamless transactions",
}

let voltInfo = {
  description: "A secure and versatile payment processor that facilitates seamless electronic transactions for businesses and individuals, offering a wide range of payment options and robust fraud protection.",
}
let prophetpayInfo = {
  description: "A secure, affordable, and easy-to-use credit card processing platform for any business.",
}

let helcimInfo = {
  description: "Helcim is the easy and affordable solution for small businesses accepting credit card payments.",
}

let threedsecuredotioInfo = {
  description: "A secure, affordable and easy to connect 3DS authentication platform. Improve the user experience during checkout, enhance the conversion rates and stay compliant with the regulations with 3dsecure.io",
}
let netceteraInfo = {
  description: "Cost-effective 3DS authentication platform ensuring security. Elevate checkout experience, boost conversion rates, and maintain regulatory compliance with Netcetera",
}

let clickToPayInfo = {
  description: "Secure online payment method that allows customers to make purchases without manually entering their card details or reaching for their card",
}
let clickToPayVisaInfo = {
  description: "Secure online payment method that allows customers to make purchases without manually entering their card details or reaching for their card",
}
let cardinalInfo = {
  description: "Cost-effective 3DS authentication platform ensuring security. Elevate checkout experience, boost conversion rates, and maintain regulatory compliance with Cardinal.",
}
let juspayThreeDsServerInfo = {
  description: "Juspay's cost-effective 3DS platform, ensures security, compliance, and seamless checkout—reducing fraud, boosting conversions, and enhancing customer trust with frictionless authentication.",
}

let unknownConnectorInfo = {
  description: "Unknown connector",
}

let bankOfAmericaInfo = {
  description: "A top financial firm offering banking, investing, and risk solutions to individuals and businesses.",
}

let placetopayInfo = {
  description: "Reliable payment processor facilitating secure transactions online for businesses, ensuring seamless transactions.",
}

let billwerkInfo = {
  description: "Billwerk+ Pay is an acquirer independent payment gateway that helps you get the best acquirer rates, select a wide variety of payment methods.",
}
let mifinityInfo = {
  description: "Empowering you to pay online, receive funds, and send money globally, the MiFinity eWallet supports super-low fees, offering infinite possibilities to do more of the things you love.",
}

let zslInfo = {
  description: "It is a payment processor that enables businesses to accept payments securely through local bank transfers.",
}

let razorpayInfo = {
  description: "Razorpay helps you accept online payments from customers across Desktop, Mobile web, Android & iOS. Additionally by using Razorpay Payment Links, you can collect payments across multiple channels like SMS, Email, Whatsapp, Chatbots & Messenger.",
}

let bamboraApacInfo = {
  description: "Bambora offers the ability to securely and efficiently process online, real-time transactions via an API, our user-friendly interface. The API web service accepts and processes SOAP requests from a remote location over TCP/IP. Transaction results are returned in real-time via the API.",
}

let itauBankInfo = {
  description: "The Banking as a Service (BaaS) solution allows non-financial companies to offer services with the ecosystem that banking institutions have. Itaú as a Service (IaaS) is the ideal tool for your company to improve your customers' experience, offering a whole new portfolio of products, with Itaú's technology and security.",
}
let dataTransInfo = {
  description: "Datatrans is a Swiss payment service provider offering secure online, mobile, and in-store payment processing. Key features include support for multiple payment methods, fraud prevention, multi-currency transactions, and integration options for websites and apps.",
}

let plaidInfo = {
  description: "Plaid Link makes it easy for users to connect their financial accounts securely and quickly, giving you the best growth for your business.",
}

let squareInfo = {
  description: "Powering all the ways you do business. Work smarter, automate for efficiency, and open up new revenue streams on the software and hardware platform millions of businesses trust.",
}

let payboxInfo = {
  description: "Paybox, operated by Verifone, offers secure online payment solutions for e-commerce businesses. It supports a wide range of payment methods and provides features like one-click payments, recurring payments, and omnichannel payment processing. Their services cater to merchants, web agencies, integrators, and financial institutions, helping them accept various forms of payment",
}

let wellsfargoInfo = {
  description: "WellsFargo is a leading American financial services company providing a comprehensive range of banking, investment, and mortgage products. With a focus on personal, small business, and commercial banking, Wells Fargo offers services such as checking and savings accounts, loans, credit cards, wealth management, and payment processing solutions.",
}

let fiuuInfo = {
  description: "Fiuu has been the premier merchant service provider in Southeast Asia since 2005, connecting international brands to consumers across the region. The company helps its clients establish a foothold in Southeast Asia's market by offering a full range of alternative payment methods, such as online banking, cash at 7-Eleven (Fiuu Cash), e-wallets, and more. Fiuu provides comprehensive payment solutions to facilitate market entry and expansion for businesses looking to reach Southeast Asian consumers.",
}

let novalnetInfo = {
  description: "Novalnet is a global payment service provider and financial technology company based in Germany. It offers a wide range of payment processing solutions and services to merchants and businesses, enabling them to accept various forms of payments online, in-store, or through mobile platforms.",
}

let deutscheBankInfo = {
  description: "Deutsche Bank is a German multinational investment bank and financial services company.",
}

let taxJarInfo = {
  description: "TaxJar is reimagining how businesses manage sales tax compliance. Its cloud-based platform automates the entire sales tax life cycle across all sales channels — from calculations and nexus tracking to reporting and filing.",
}

let chargebeeInfo = {
  description: "Chargebee is a subscription management and billing platform that integrates with multiple payment gateways, allowing businesses to accept payments across various geographies and currencies.",
}

let stripeBillingInfo = {
  description: "Stripe Billing connector enables automated subscription management, invoicing, and recurring payments using Stripe's billing infrastructure.",
}

let recurlyInfo = {
  description: "Recurly is a subscription management and billing platform that automates recurring billing, invoicing, and payment recovery for subscription businesses.",
}

let customBillingInfo = {
  description: "Custom Billing lets you connect your own in-house billing system for subscription management and invoicing, without needing credentials from a third-party billing platform.",
}

let nexixpayInfo = {
  description: "Nexi's latest generation virtual POS is designed for those who, through a website, want to sell goods or services by managing payments online.",
}

let nordeaInfo = {
  description: "Nordea is a leading Nordic universal bank - we are a strong and personal financial partner with financial solutions that best meet your needs so you can achieve your goals and realise your dreams.",
}

let authipayInfo = {
  description: "Authipay is a convenient and cost-effective way to process payments online. It combines a payment gateway with merchant account services in one handy service. Request your demo today.",
}

let silverflowInfo = {
  description: "Silverflow provides a direct connection to the card networks that is always up to date. Enabling PSPs, payfacs, merchants and acquirers to innovate.",
}

let checkbookInfo = {
  description: "Checkbook offers businesses a versatile and embeddable way to scale their payouts. As a leading provider of both paper and digital options, we're uniquely positioned to enable the speed, flexibility, and cost savings of modern payments, with the familiarity and simplicity of paper checks.",
}

let affirmInfo = {
  description: "Affirm connector is a payment gateway integration that processes Affirm's buy now, pay later financing by managing payment authorization, capture, refunds, and transaction sync via Affirm's API.",
}
let nomupayInfo = {
  description: "A payment processing and software provider, that offers solutions such as e-commerce solutions, subscription billing services, payment gateways, and merchant accounts, to businesses of all sizes.",
}

let imerchantsolutionsInfo = {
  description: "iMerchant Solutions is a modern payment processing platform that empowers businesses to accept payments globally with fast and low-friction onboarding.",
}

let payconexInfo = {
  description: "PayConex is Bluefin's payment gateway platform, offering secure card payment processing with PCI-validated point-to-point encryption and tokenization.",
}

let tsystransitInfo = {
  description: "TransIT is a RESTful payment gateway for processing transactions and value-added services with real-time reporting.",
}

let givepaymentsInfo = {
  description: "GivePayments connects providers, merchants, and customers through a fully integrated ecosystem of payment tools and services with built-in chargeback prevention, automated underwriting, and PCI DSS 4.0-level security.",
}

let citigateInfo = {
  description: "Citigate is a multi-interface payment gateway for card transactions and post-authorisation operations, with 3D Secure support and standardised bank response codes.",
}

let ilixiumInfo = {
  description: "Ilixium is a secure payment platform for processing card transactions and transaction operations, with tokenisation to ease PCI compliance and native 3D Secure authentication.",
}

let worldpayraftInfo = {
  description: "Native RAFT is Worldpay's RESTful API for direct access to their core authorization processing platform, supporting credit, debit, gift card, and alternate payment methods for enterprise merchants in the USA.",
}

let etisalatInfo = {
  description: "Etisalat Payment Gateway (EPG) REST is Etisalat's JSON/REST API for UAE merchants, supporting 3DS and non-3DS card payments, capture, reversal, refund, tokenization, and UAE Central Bank processing.",
}

let merchanteInfo = {
  description: "MerchantE Payment Gateway is a REST API for credit card processing — authorization, capture, settlement, refunds, voids, and AVS/CVV verification — with tokenized Card-on-File (CIT/MIT) recurring payments and Apple Pay/Google Pay support.",
}

let saferpayInfo = {
  description: "Saferpay is a secure e-commerce payment gateway supporting domestic and international online payments.",
}

let jpmorganOrbitalInfo = {
  description: "J.P. Morgan Orbital is a payment gateway for securely processing online card payments.",
}

let d24Info = {
  description: "D24 is a payment platform for accepting deposits and issuing cashouts through local payment methods.",
}

let paynearmeInfo = {
  description: "PayNearMe is a US payments platform for bill pay and iGaming, offering card, ACH and cash payments.",
}

let paydotcomInfo = {
  description: "Pay.com is a REST-based payment gateway supporting card charges, holds, refunds and 3DS authentication.",
}

let elavonPgInfo = {
  description: "Elavon Payment Gateway provides REST APIs for online, in-app and in-person payments and transaction management.",
}

let globalpaymentsHeartlandInfo = {
  description: "Global Payments Heartland uses the Portico gateway API to process card and other payment transactions.",
}

let payhoundInfo = {
  description: "Crypto payment processor offering secure, compliant crypto payment acceptance for modern businesses.",
}

let ipayInfo = {
  description: "iPay is the official online payment gateway and e-commerce acquiring division of Banca Transilvania, Romania's largest financial group.",
}

let signifydInfo = {
  description: "One platform to protect the entire shopper journey end-to-end",
  validate: [
    {
      placeholder: "Enter API Key",
      label: "API Key",
      name: "connector_account_details.api_key",
      isRequired: true,
      encodeToBase64: false,
    },
  ],
}

let sanlamPayshieldInfo = {
  description: "Fraud and risk management with Sanlam Payshield",
  validate: [
    {
      placeholder: "Enter API Key",
      label: "API Key",
      name: "connector_account_details.api_key",
      isRequired: true,
      encodeToBase64: false,
    },
  ],
}

let riskifyedInfo = {
  description: "Frictionless fraud management for eCommerce",
  validate: [
    {
      placeholder: "Enter Secret token",
      label: "Secret token",
      name: "connector_account_details.api_key",
      isRequired: true,
      encodeToBase64: false,
    },
    {
      placeholder: "Enter Domain name",
      label: "Domain name",
      name: "connector_account_details.key1",
      isRequired: true,
      encodeToBase64: false,
    },
  ],
}

let cyberSourceDecisionManagerInfo = {
  description: "Comprehensive fraud management solution for businesses to detect and prevent fraudulent transactions in real-time.",
  validate: [
    {
      placeholder: "Enter Api key",
      label: "Api key",
      name: "connector_account_details.api_key",
      isRequired: true,
      encodeToBase64: false,
    },
    {
      placeholder: "Enter Merchant Id",
      label: "Merchant Id",
      name: "connector_account_details.key1",
      isRequired: true,
      encodeToBase64: false,
    },
    {
      placeholder: "Enter Shared Secret",
      label: "Shared Secret",
      name: "connector_account_details.api_secret",
      isRequired: true,
      encodeToBase64: false,
    },
  ],
}
let archipelInfo = {
  description: "Full-service processor offering secure payment solutions and innovative banking technologies for businesses of all sizes.",
}

let worldpayVantivInfo = {
  description: "Worldpay Vantiv, also known as the Worldpay CNP API, is a robust XML-based interface used to process online (card-not-present) transactions such as e-commerce purchases, subscription billing, and digital payments.",
}
let paytmInfo = {
  description: "Paytm is an Indian multinational fintech company specializing in digital payments and financial services. Initially known for its mobile wallet, it has expanded to include a payment bank, e-commerce, ticketing, and wealth management services.",
}

let phonepeInfo = {
  description: "PhonePe is a digital payments and financial services platform built on the UPI system. It allows users to make instant payments, recharge mobiles, pay bills, and access financial services like investments and insurance.",
}

let flexitiInfo = {
  description: "Flexiti is a comprehensive point-of-sale financing platform for modern retailers and businesses, automating consumer credit applications and payment processing with an industry-leading omni-channel solution and driving innovation into the future of retail financing.",
}

let breadpayInfo = {
  description: "Bread Pay is an intuitive, omni-channel Pay Over Time lending platform from a financial partner you can count on, offering flexible installment loans and SplitPay solutions with real-time credit decisions and transparent terms.",
}

let calidaInfo = {
  description: "Calida Financial is a licensed e-money institution based in Malta and they provide customized financial infrastructure and payment solutions across the EU and EEA. As part of The Payments Group, it focuses on embedded finance, prepaid services, and next-generation digital payment products.",
}

let blackhawknetworkInfo = {
  description: "Blackhawk Network Holdings, Inc. is an American financial technology company that specializes in branded payments, prepaid cards, gift cards, and incentive solutions.",
}

let dwollaInfo = {
  description: "Dwolla offers a white labeled product experience powered by an API that enables you to embed account-to-account payments into a web or mobile application.",
}

let peachpaymentsInfo = {
  description: "The secure African payment gateway with easy integrations, 365-day support, and advanced orchestration.",
}

let gigadatInfo = {
  description: "Gigadat Solutions Inc. is a Canadian fintech leader specializing in secure, real-time online banking payment solutions tailored for the evolving needs of e-merchants, consumers, and financial institutions.",
}

let loonioInfo = {
  description: "Loonio is a payment processing platform that provides APIs for deposits and payouts via methods like Interac, PIX, EFT, and credit cards, with webhook support and transaction sync for real-time and manual status tracking.",
}
let tesouroInfo = {
  description: "Tesouro is a Miami-based fintech company that provides a cloud-native payment gateway platform, offering APIs and streamlined data inflows to connect software companies, banks, and payment facilitators for seamless payment processing.",
}

let finixInfo = {
  description: "Discover reliable, end-to-end payments technology for businesses of all types, industries, and sizes. With a single integration for omnichannel payments acceptance Finix offers hundreds of configurable ways for you to create the best payments solution for your business.",
}

let payjustnowInfo = {
  description: "PayJustNow is a South African payment connector that enables customers to split online purchases into three interest-free monthly installments.",
}

let ziftInfo = {
  description: "Zift is a modern payment technology provider offering embedded and integrated payment solutions for SaaS platforms, POS systems, and businesses of all sizes. With its Payments-as-a-Service (PaaS) model, Zift enables seamless onboarding, transaction processing, and API-driven integrations—helping companies deliver smooth, secure, and scalable payment experiences.",
}

let vgsInfo = {
  description: "Very Good Security (VGS) is a data security platform that helps businesses protect sensitive information such as payment card data, personally identifiable information (PII), and other confidential data. VGS provides solutions for data tokenization, encryption, and secure data storage, allowing businesses to reduce their compliance scope and mitigate the risks associated with handling sensitive data.",
}

let hyperswitchVaultInfo = {
  description: "Juspay Hosted Vault enables self-hosted Hyperswitch merchants to securely store and tokenize payment card data in Juspay's hosted vault. It keeps sensitive card data out of your infrastructure, helping defer PCI DSS compliance to Juspay's hosted vault.",
}

let interPaymentsInfo = {
  description: "InterPayments is a managed surcharge provider that handles surcharge compliance while integrating seamlessly with your existing payment systems.",
}

let payjustnowInStoreInfo = {
  description: "PayJustNow In-Store provides a BNPL solution for online and in-store payments, enabling customers to pay in three interest-free installments while merchants get paid upfront.",
}

let amazonpayinfo = {
  description: "Amazon Pay is an Alternative Payment Method (APM) connector that allows merchants to accept payments using customers' stored Amazon account details, providing a seamless checkout experience.",
}

let worldpayModularInfo = {
  description: "Worldpaymodular is a payment gateway and PSP enabling secure online transactions, It utilizes modular API's of WorldPay.",
}

let santanderInfo = {
  description: "Banco Santander is a Spanish multinational financial services group founded in 1857, with a global retail and commercial banking presence across Europe and the Americas, serving millions of customers with banking, credit, investment, and payment services.",
}

let revolv3Info = {
  description: "Revolv3 is a specialized, AI-driven payment orchestration platform designed to maximize subscription billing approval rates and reduce involuntary churn for e-commerce merchant.",
}

let truelayerInfo = {
  description: "A leading open banking payments and financial data platform that enables secure, real-time bank-to-bank payments, identity verification and direct access to bank account data via authorised APIs.",
}

let envoyInfo = {
  description: "Envoy, specialized in providing single-point access to over 200 local payment methods worldwide, enhancing Worldpay's ability to handle international online and mobile transactions. ",
}
let fiservcommercehubInfo = {
  description: "Fiservcommercehub is a developer-friendly, flexible communication standards, unified APIs, and pre-certified integrations, Commerce Hub reduces development time and accelerates speed to market.",
}

let trustlyInfo = {
  description: "Trustly provides a secure, efficient, and cost-effective payment solution for your businesses to offer customers a convenient and hassle-free payment experience.",
}

let absaInfo = {
  description: "Absa Bank is a leading African financial services provider offering a wide range of banking and payment solutions.",
}

let gotymeInfo = {
  description: "GoTyme enables fast, secure, real-time payouts to customers and businesses across South Africa through PayShap, with immediate processing and payment status updates.",
}

let getConnectorNameString = (connector: processorTypes) =>
  switch connector {
  | ABSA => "absa_sanlam"
  | ADYEN => "adyen"
  | AFFIRM => "affirm"
  | CHECKOUT => "checkout"
  | BRAINTREE => "braintree"
  | AUTHORIZEDOTNET => "authorizedotnet"
  | STRIPE => "stripe"
  | KLARNA => "klarna"
  | GLOBALPAY => "globalpay"
  | BLUESNAP => "bluesnap"
  | AIRWALLEX => "airwallex"
  | WORLDPAY => "worldpay"
  | WORLDPAYXML => "worldpayxml"
  | CYBERSOURCE => "cybersource"
  | COINGATE => "coingate"
  | ELAVON => "elavon"
  | ACI => "aci"
  | WORLDLINE => "worldline"
  | FISERV => "fiserv"
  | SHIFT4 => "shift4"
  | RAPYD => "rapyd"
  | PAYU => "payu"
  | NUVEI => "nuvei"
  | MULTISAFEPAY => "multisafepay"
  | DLOCAL => "dlocal"
  | BAMBORA => "bambora"
  | MOLLIE => "mollie"
  | TRUSTPAY => "trustpay"
  | ZEN => "zen"
  | PAYPAL => "paypal"
  | COINBASE => "coinbase"
  | OPENNODE => "opennode"
  | NMI => "nmi"
  | FORTE => "forte"
  | NEXINETS => "nexinets"
  | IATAPAY => "iatapay"
  | BITPAY => "bitpay"
  | PHONYPAY => "phonypay"
  | FAUXPAY => "fauxpay"
  | PRETENDPAY => "pretendpay"
  | CRYPTOPAY => "cryptopay"
  | CASHTOCODE => "cashtocode"
  | CHECKBOOK => "checkbook"
  | PAYME => "payme"
  | GLOBEPAY => "globepay"
  | POWERTRANZ => "powertranz"
  | TSYS => "tsys"
  | NOON => "noon"
  | STRIPE_TEST => "stripe_test"
  | PAYPAL_TEST => "paypal_test"
  | STAX => "stax"
  | GOCARDLESS => "gocardless"
  | VOLT => "volt"
  | PROPHETPAY => "prophetpay"
  | BANKOFAMERICA => "bankofamerica"
  | HELCIM => "helcim"
  | PLACETOPAY => "placetopay"
  | BILLWERK => "billwerk"
  | MIFINITY => "mifinity"
  | ZSL => "zsl"
  | RAZORPAY => "razorpay"
  | BAMBORA_APAC => "bamboraapac"
  | ITAUBANK => "itaubank"
  | DATATRANS => "datatrans"
  | PLAID => "plaid"
  | SQUARE => "square"
  | PAYBOX => "paybox"
  | WELLSFARGO => "wellsfargo"
  | FISERVIPG => "fiservemea"
  | FIUU => "fiuu"
  | NOVALNET => "novalnet"
  | DEUTSCHEBANK => "deutschebank"
  | NEXIXPAY => "nexixpay"
  | NORDEA => "nordea"
  | JPMORGAN => "jpmorgan"
  | XENDIT => "xendit"
  | INESPAY => "inespay"
  | MONERIS => "moneris"
  | REDSYS => "redsys"
  | HIPAY => "hipay"
  | PAYSTACK => "paystack"
  | FACILITAPAY => "facilitapay"
  | ARCHIPEL => "archipel"
  | AUTHIPAY => "authipay"
  | WORLDPAYVANTIV => "worldpayvantiv"
  | BARCLAYCARD => "barclaycard"
  | SILVERFLOW => "silverflow"
  | TOKENIO => "tokenio"
  | PAYLOAD => "payload"
  | PAYTM => "paytm"
  | PHONEPE => "phonepe"
  | FLEXITI => "flexiti"
  | BREADPAY => "breadpay"
  | CALIDA => "calida"
  | BLACKHAWKNETWORK => "blackhawknetwork"
  | DWOLLA => "dwolla"
  | PAYSAFE => "paysafe"
  | PEACHPAYMENTS => "peachpayments"
  | GIGADAT => "gigadat"
  | LOONIO => "loonio"
  | TESOURO => "tesouro"
  | FINIX => "finix"
  | PAYJUSTNOW => "payjustnow"
  | ZIFT => "zift"
  | PAYJUSTNOWINSTORE => "payjustnowinstore"
  | AMAZONPAY => "amazonpay"
  | WORLDPAYMODULAR => "worldpaymodular"
  | SANTANDER => "santander"
  | REVOLV3 => "revolv3"
  | TRUELAYER => "truelayer"
  | FISERVCOMMERCEHUB => "fiservcommercehub"
  | TRUSTLY => "trustly"
  | IMERCHANTSOLUTIONS => "imerchantsolutions"
  | PAYCONEX => "payconex"
  | TSYSTRANSIT => "tsys_transit"
  | GIVEPAYMENTS => "givepayments"
  | CITIGATE => "citigate"
  | ILIXIUM => "ilixium"
  | WORLDPAYRAFT => "worldpayraft"
  | ETISALAT => "etisalat"
  | MERCHANTE => "merchante"
  | SAFERPAY => "saferpay"
  | JPMORGAN_ORBITAL => "jpmorgan_orbital"
  | D24 => "d24"
  | PAYNEARME => "paynearme"
  | PAYDOTCOM => "paydotcom"
  | ELAVON_PG => "elavon_pg"
  | GLOBALPAYMENTS_HEARTLAND => "globalpayments_heartland"
  | PAYHOUND => "payhound"
  | IPAY => "ipay"
  }

let getPayoutProcessorNameString = (payoutProcessor: payoutProcessorTypes) =>
  switch payoutProcessor {
  | ADYEN => "adyen"
  | ADYENPLATFORM => "adyenplatform"
  | CHECKOUT => "checkout"
  | CYBERSOURCE => "cybersource"
  | EBANX => "ebanx"
  | ITAUBANK => "itaubank"
  | PAYPAL => "paypal"
  | STRIPE => "stripe"
  | WISE => "wise"
  | NOMUPAY => "nomupay"
  | NUVEI => "nuvei"
  | GIGADAT => "gigadat"
  | LOONIO => "loonio"
  | WORLDPAY => "worldpay"
  | WORLDPAYXML => "worldpayxml"
  | TRUELAYER => "truelayer"
  | ENVOY => "envoy"
  | TRUSTLY => "trustly"
  | SANTANDER => "santander"
  | DEUTSCHEBANK => "deutschebank"
  | GOTYME => "gotyme_sanlam"
  | MIFINITY => "mifinity"
  }

let getThreeDsAuthenticatorNameString = (threeDsAuthenticator: threeDsAuthenticatorTypes) =>
  switch threeDsAuthenticator {
  | THREEDSECUREIO => "threedsecureio"
  | NETCETERA => "netcetera"
  | CLICK_TO_PAY_MASTERCARD => "ctp_mastercard"
  | JUSPAYTHREEDSSERVER => "juspaythreedsserver"
  | CLICK_TO_PAY_VISA => "ctp_visa"
  | CARDINAL => "cardinal"
  }

let getFRMNameString = (frm: frmTypes) => {
  switch frm {
  | Signifyd => "signifyd"
  | Riskifyed => "riskified"
  | CybersourceDecisionManager => "cybersourcedecisionmanager"
  | SanlamPayshield => "sanlam_payshield"
  }
}

let getPMAuthenticationConnectorNameString = (
  pmAuthenticationConnector: pmAuthenticationProcessorTypes,
) => {
  switch pmAuthenticationConnector {
  | PLAID => "plaid"
  }
}

let getTaxProcessorNameString = (taxProcessor: taxProcessorTypes) => {
  switch taxProcessor {
  | TAXJAR => "taxjar"
  }
}

let getBillingProcessorNameString = (billingProcessor: billingProcessorTypes) => {
  switch billingProcessor {
  | CHARGEBEE => "chargebee"
  | STRIPE_BILLING => "stripebilling"
  | RECURLY => "recurly"
  | CUSTOMBILLING => "custombilling"
  }
}

let getVaultProcessorNameString = (vaultProcessor: vaultProcessorTypes) => {
  switch vaultProcessor {
  | VGS => "vgs"
  | HYPERSWITCH_VAULT => "hyperswitch_vault"
  }
}

let getSurchargeProcessorNameString = (surchargeProcessor: surchargeProcessorTypes) => {
  switch surchargeProcessor {
  | INTERPAYMENTS => "interpayments"
  }
}

let getConnectorNameString = (connector: connectorTypes) => {
  switch connector {
  | Processors(connector) => connector->getConnectorNameString
  | PayoutProcessor(connector) => connector->getPayoutProcessorNameString
  | ThreeDsAuthenticator(threeDsAuthenticator) =>
    threeDsAuthenticator->getThreeDsAuthenticatorNameString
  | FRM(frmConnector) => frmConnector->getFRMNameString
  | PMAuthenticationProcessor(pmAuthenticationConnector) =>
    pmAuthenticationConnector->getPMAuthenticationConnectorNameString
  | TaxProcessor(taxProcessor) => taxProcessor->getTaxProcessorNameString
  | BillingProcessor(billingProcessor) => billingProcessor->getBillingProcessorNameString
  | VaultProcessor(vaultProcessor) => vaultProcessor->getVaultProcessorNameString
  | SurchargeProcessor(surchargeProcessor) => surchargeProcessor->getSurchargeProcessorNameString
  | UnknownConnector(str) => str
  }
}

let getConnectorNameTypeFromString = (connector, ~connectorType=ConnectorTypes.Processor) => {
  switch connectorType {
  | Processor =>
    switch connector {
    | "absa_sanlam" => Processors(ABSA)
    | "adyen" => Processors(ADYEN)
    | "affirm" => Processors(AFFIRM)
    | "checkout" => Processors(CHECKOUT)
    | "braintree" => Processors(BRAINTREE)
    | "authorizedotnet" => Processors(AUTHORIZEDOTNET)
    | "stripe" => Processors(STRIPE)
    | "klarna" => Processors(KLARNA)
    | "globalpay" => Processors(GLOBALPAY)
    | "bluesnap" => Processors(BLUESNAP)
    | "airwallex" => Processors(AIRWALLEX)
    | "worldpay" => Processors(WORLDPAY)
    | "worldpayxml" => Processors(WORLDPAYXML)
    | "cybersource" => Processors(CYBERSOURCE)
    | "elavon" => Processors(ELAVON)
    | "coingate" => Processors(COINGATE)
    | "aci" => Processors(ACI)
    | "worldline" => Processors(WORLDLINE)
    | "fiserv" => Processors(FISERV)
    | "fiservemea" => Processors(FISERVIPG)
    | "shift4" => Processors(SHIFT4)
    | "rapyd" => Processors(RAPYD)
    | "payu" => Processors(PAYU)
    | "nuvei" => Processors(NUVEI)
    | "multisafepay" => Processors(MULTISAFEPAY)
    | "dlocal" => Processors(DLOCAL)
    | "bambora" => Processors(BAMBORA)
    | "mollie" => Processors(MOLLIE)
    | "trustpay" => Processors(TRUSTPAY)
    | "zen" => Processors(ZEN)
    | "paypal" => Processors(PAYPAL)
    | "coinbase" => Processors(COINBASE)
    | "opennode" => Processors(OPENNODE)
    | "nmi" => Processors(NMI)
    | "forte" => Processors(FORTE)
    | "nexinets" => Processors(NEXINETS)
    | "iatapay" => Processors(IATAPAY)
    | "bitpay" => Processors(BITPAY)
    | "phonypay" => Processors(PHONYPAY)
    | "fauxpay" => Processors(FAUXPAY)
    | "pretendpay" => Processors(PRETENDPAY)
    | "stripe_test" => Processors(STRIPE_TEST)
    | "paypal_test" => Processors(PAYPAL_TEST)
    | "cashtocode" => Processors(CASHTOCODE)
    | "checkbook" => Processors(CHECKBOOK)
    | "payme" => Processors(PAYME)
    | "globepay" => Processors(GLOBEPAY)
    | "powertranz" => Processors(POWERTRANZ)
    | "tsys" => Processors(TSYS)
    | "noon" => Processors(NOON)
    | "stax" => Processors(STAX)
    | "cryptopay" => Processors(CRYPTOPAY)
    | "gocardless" => Processors(GOCARDLESS)
    | "volt" => Processors(VOLT)
    | "bankofamerica" => Processors(BANKOFAMERICA)
    | "prophetpay" => Processors(PROPHETPAY)
    | "helcim" => Processors(HELCIM)
    | "placetopay" => Processors(PLACETOPAY)
    | "billwerk" => Processors(BILLWERK)
    | "mifinity" => Processors(MIFINITY)
    | "zsl" => Processors(ZSL)
    | "razorpay" => Processors(RAZORPAY)
    | "bamboraapac" => Processors(BAMBORA_APAC)
    | "itaubank" => Processors(ITAUBANK)
    | "datatrans" => Processors(DATATRANS)
    | "plaid" => Processors(PLAID)
    | "square" => Processors(SQUARE)
    | "paybox" => Processors(PAYBOX)
    | "wellsfargo" => Processors(WELLSFARGO)
    | "fiuu" => Processors(FIUU)
    | "novalnet" => Processors(NOVALNET)
    | "deutschebank" => Processors(DEUTSCHEBANK)
    | "nexixpay" => Processors(NEXIXPAY)
    | "nordea" => Processors(NORDEA)
    | "jpmorgan" => Processors(JPMORGAN)
    | "xendit" => Processors(XENDIT)
    | "inespay" => Processors(INESPAY)
    | "moneris" => Processors(MONERIS)
    | "redsys" => Processors(REDSYS)
    | "hipay" => Processors(HIPAY)
    | "paystack" => Processors(PAYSTACK)
    | "facilitapay" => Processors(FACILITAPAY)
    | "archipel" => Processors(ARCHIPEL)
    | "authipay" => Processors(AUTHIPAY)
    | "worldpayvantiv" => Processors(WORLDPAYVANTIV)
    | "barclaycard" => Processors(BARCLAYCARD)
    | "silverflow" => Processors(SILVERFLOW)
    | "tokenio" => Processors(TOKENIO)
    | "payload" => Processors(PAYLOAD)
    | "paytm" => Processors(PAYTM)
    | "phonepe" => Processors(PHONEPE)
    | "flexiti" => Processors(FLEXITI)
    | "breadpay" => Processors(BREADPAY)
    | "calida" => Processors(CALIDA)
    | "blackhawknetwork" => Processors(BLACKHAWKNETWORK)
    | "dwolla" => Processors(DWOLLA)
    | "paysafe" => Processors(PAYSAFE)
    | "peachpayments" => Processors(PEACHPAYMENTS)
    | "payjustnow" => Processors(PAYJUSTNOW)
    | "gigadat" => Processors(GIGADAT)
    | "loonio" => Processors(LOONIO)
    | "tesouro" => Processors(TESOURO)
    | "finix" => Processors(FINIX)
    | "zift" => Processors(ZIFT)
    | "payjustnowinstore" => Processors(PAYJUSTNOWINSTORE)
    | "amazonpay" => Processors(AMAZONPAY)
    | "worldpaymodular" => Processors(WORLDPAYMODULAR)
    | "santander" => Processors(SANTANDER)
    | "revolv3" => Processors(REVOLV3)
    | "truelayer" => Processors(TRUELAYER)
    | "fiservcommercehub" => Processors(FISERVCOMMERCEHUB)
    | "trustly" => Processors(TRUSTLY)
    | "imerchantsolutions" => Processors(IMERCHANTSOLUTIONS)
    | "payconex" => Processors(PAYCONEX)
    | "tsys_transit" => Processors(TSYSTRANSIT)
    | "givepayments" => Processors(GIVEPAYMENTS)
    | "citigate" => Processors(CITIGATE)
    | "ilixium" => Processors(ILIXIUM)
    | "worldpayraft" => Processors(WORLDPAYRAFT)
    | "etisalat" => Processors(ETISALAT)
    | "merchante" => Processors(MERCHANTE)
    | "saferpay" => Processors(SAFERPAY)
    | "jpmorgan_orbital" => Processors(JPMORGAN_ORBITAL)
    | "d24" => Processors(D24)
    | "paynearme" => Processors(PAYNEARME)
    | "paydotcom" => Processors(PAYDOTCOM)
    | "elavon_pg" => Processors(ELAVON_PG)
    | "globalpayments_heartland" => Processors(GLOBALPAYMENTS_HEARTLAND)
    | "payhound" => Processors(PAYHOUND)
    | "ipay" => Processors(IPAY)
    | _ => UnknownConnector("Not known")
    }
  | PayoutProcessor =>
    switch connector {
    | "adyen" => PayoutProcessor(ADYEN)
    | "adyenplatform" => PayoutProcessor(ADYENPLATFORM)
    | "checkout" => PayoutProcessor(CHECKOUT)
    | "cybersource" => PayoutProcessor(CYBERSOURCE)
    | "ebanx" => PayoutProcessor(EBANX)
    | "itaubank" => PayoutProcessor(ITAUBANK)
    | "paypal" => PayoutProcessor(PAYPAL)
    | "stripe" => PayoutProcessor(STRIPE)
    | "wise" => PayoutProcessor(WISE)
    | "nomupay" => PayoutProcessor(NOMUPAY)
    | "nuvei" => PayoutProcessor(NUVEI)
    | "gigadat" => PayoutProcessor(GIGADAT)
    | "loonio" => PayoutProcessor(LOONIO)
    | "worldpay" => PayoutProcessor(WORLDPAY)
    | "worldpayxml" => PayoutProcessor(WORLDPAYXML)
    | "truelayer" => PayoutProcessor(TRUELAYER)
    | "envoy" => PayoutProcessor(ENVOY)
    | "trustly" => PayoutProcessor(TRUSTLY)
    | "santander" => PayoutProcessor(SANTANDER)
    | "deutschebank" => PayoutProcessor(DEUTSCHEBANK)
    | "gotyme_sanlam" => PayoutProcessor(GOTYME)
    | "mifinity" => PayoutProcessor(MIFINITY)
    | _ => UnknownConnector("Not known")
    }
  | ThreeDsAuthenticator =>
    switch connector {
    | "threedsecureio" => ThreeDsAuthenticator(THREEDSECUREIO)
    | "netcetera" => ThreeDsAuthenticator(NETCETERA)
    | "ctp_mastercard" => ThreeDsAuthenticator(CLICK_TO_PAY_MASTERCARD)
    | "juspaythreedsserver" => ThreeDsAuthenticator(JUSPAYTHREEDSSERVER)
    | "ctp_visa" => ThreeDsAuthenticator(CLICK_TO_PAY_VISA)
    | "cardinal" => ThreeDsAuthenticator(CARDINAL)
    | _ => UnknownConnector("Not known")
    }
  | FRMPlayer =>
    switch connector {
    | "riskified" => FRM(Riskifyed)
    | "signifyd" => FRM(Signifyd)
    | "sanlam_payshield" => FRM(SanlamPayshield)
    | "cybersourcedecisionmanager" => FRM(CybersourceDecisionManager)
    | _ => UnknownConnector("Not known")
    }
  | PMAuthenticationProcessor =>
    switch connector {
    | "plaid" => PMAuthenticationProcessor(PLAID)
    | _ => UnknownConnector("Not known")
    }
  | TaxProcessor =>
    switch connector {
    | "taxjar" => TaxProcessor(TAXJAR)
    | _ => UnknownConnector("Not known")
    }
  | BillingProcessor =>
    switch connector {
    | "chargebee" => BillingProcessor(CHARGEBEE)
    | "stripebilling" => BillingProcessor(STRIPE_BILLING)
    | "recurly" => BillingProcessor(RECURLY)
    | "custombilling" => BillingProcessor(CUSTOMBILLING)
    | _ => UnknownConnector("Not known")
    }
  | VaultProcessor =>
    switch connector {
    | "vgs" => VaultProcessor(VGS)
    | "hyperswitch_vault" => VaultProcessor(HYPERSWITCH_VAULT)
    | _ => UnknownConnector("Not known")
    }
  | SurchargeProcessor =>
    switch connector {
    | "interpayments" => SurchargeProcessor(INTERPAYMENTS)
    | _ => UnknownConnector("Not known")
    }
  }
}

let getProcessorInfo = (connector: ConnectorTypes.processorTypes) => {
  switch connector {
  | ABSA => absaInfo
  | STRIPE => stripeInfo
  | ADYEN => adyenInfo
  | AFFIRM => affirmInfo
  | GOCARDLESS => goCardLessInfo
  | CHECKOUT => checkoutInfo
  | BRAINTREE => braintreeInfo
  | AUTHORIZEDOTNET => authorizedotnetInfo
  | KLARNA => klarnaInfo
  | GLOBALPAY => globalpayInfo
  | BLUESNAP => bluesnapInfo
  | AIRWALLEX => airwallexInfo
  | WORLDPAY => worldpayInfo
  | WORLDPAYXML => worldpayxmlInfo
  | CYBERSOURCE => cybersourceInfo
  | COINGATE => coingateInfo
  | ELAVON => elavonInfo
  | ACI => aciInfo
  | WORLDLINE => worldlineInfo
  | FISERV => fiservInfo
  | FISERVIPG => fiservInfo
  | SHIFT4 => shift4Info
  | RAPYD => rapydInfo
  | PAYU => payuInfo
  | NUVEI => nuveiInfo
  | DLOCAL => dlocalInfo
  | MULTISAFEPAY => multisafepayInfo
  | BAMBORA => bamboraInfo
  | MOLLIE => mollieInfo
  | TRUSTPAY => trustpayInfo
  | ZEN => zenInfo
  | PAYPAL => paypalInfo
  | COINBASE => coinbaseInfo
  | OPENNODE => openNodeInfo
  | NEXINETS => nexinetsInfo
  | FORTE => forteInfo
  | NMI => nmiInfo
  | IATAPAY => iataPayInfo
  | BITPAY => bitPayInfo
  | CRYPTOPAY => cryptopayInfo
  | CASHTOCODE => cashToCodeInfo
  | CHECKBOOK => checkbookInfo
  | PHONYPAY => phonypayInfo
  | FAUXPAY => fauxpayInfo
  | PRETENDPAY => pretendpayInfo
  | PAYME => paymeInfo
  | GLOBEPAY => globepayInfo
  | POWERTRANZ => powertranzInfo
  | TSYS => tsysInfo
  | NOON => noonInfo
  | STRIPE_TEST => stripeTestInfo
  | PAYPAL_TEST => paypalTestInfo
  | STAX => staxInfo
  | VOLT => voltInfo
  | PROPHETPAY => prophetpayInfo
  | BANKOFAMERICA => bankOfAmericaInfo
  | HELCIM => helcimInfo
  | PLACETOPAY => placetopayInfo
  | BILLWERK => billwerkInfo
  | MIFINITY => mifinityInfo
  | ZSL => zslInfo
  | RAZORPAY => razorpayInfo
  | BAMBORA_APAC => bamboraApacInfo
  | ITAUBANK => itauBankInfo
  | DATATRANS => dataTransInfo
  | PLAID => plaidInfo
  | SQUARE => squareInfo
  | PAYBOX => payboxInfo
  | WELLSFARGO => wellsfargoInfo
  | FIUU => fiuuInfo
  | NOVALNET => novalnetInfo
  | DEUTSCHEBANK => deutscheBankInfo
  | NEXIXPAY => nexixpayInfo
  | NORDEA => nordeaInfo
  | JPMORGAN => jpmorganInfo
  | XENDIT => xenditInfo
  | INESPAY => inespayInfo
  | MONERIS => monerisInfo
  | REDSYS => redsysInfo
  | HIPAY => hipayInfo
  | PAYSTACK => paystackInfo
  | FACILITAPAY => facilitapayInfo
  | ARCHIPEL => archipelInfo
  | AUTHIPAY => authipayInfo
  | WORLDPAYVANTIV => worldpayVantivInfo
  | BARCLAYCARD => barclaycardInfo
  | SILVERFLOW => silverflowInfo
  | PAYLOAD => payloadInfo
  | TOKENIO => tokenioInfo
  | PAYTM => paytmInfo
  | PHONEPE => phonepeInfo
  | FLEXITI => flexitiInfo
  | BREADPAY => breadpayInfo
  | CALIDA => calidaInfo
  | BLACKHAWKNETWORK => blackhawknetworkInfo
  | DWOLLA => dwollaInfo
  | PAYSAFE => paysafeInfo
  | PEACHPAYMENTS => peachpaymentsInfo
  | GIGADAT => gigadatInfo
  | LOONIO => loonioInfo
  | TESOURO => tesouroInfo
  | FINIX => finixInfo
  | PAYJUSTNOW => payjustnowInfo
  | ZIFT => ziftInfo
  | PAYJUSTNOWINSTORE => payjustnowInStoreInfo
  | AMAZONPAY => amazonpayinfo
  | WORLDPAYMODULAR => worldpayModularInfo
  | SANTANDER => santanderInfo
  | REVOLV3 => revolv3Info
  | TRUELAYER => truelayerInfo
  | FISERVCOMMERCEHUB => fiservcommercehubInfo
  | TRUSTLY => trustlyInfo
  | IMERCHANTSOLUTIONS => imerchantsolutionsInfo
  | PAYCONEX => payconexInfo
  | TSYSTRANSIT => tsystransitInfo
  | GIVEPAYMENTS => givepaymentsInfo
  | CITIGATE => citigateInfo
  | ILIXIUM => ilixiumInfo
  | WORLDPAYRAFT => worldpayraftInfo
  | ETISALAT => etisalatInfo
  | MERCHANTE => merchanteInfo
  | SAFERPAY => saferpayInfo
  | JPMORGAN_ORBITAL => jpmorganOrbitalInfo
  | D24 => d24Info
  | PAYNEARME => paynearmeInfo
  | PAYDOTCOM => paydotcomInfo
  | ELAVON_PG => elavonPgInfo
  | GLOBALPAYMENTS_HEARTLAND => globalpaymentsHeartlandInfo
  | PAYHOUND => payhoundInfo
  | IPAY => ipayInfo
  }
}

let getPayoutProcessorInfo = (payoutconnector: ConnectorTypes.payoutProcessorTypes) => {
  switch payoutconnector {
  | ADYEN => adyenInfo
  | ADYENPLATFORM => adyenPlatformInfo
  | CHECKOUT => checkoutInfo
  | CYBERSOURCE => cybersourceInfo
  | EBANX => ebanxInfo
  | ITAUBANK => itauBankInfo
  | PAYPAL => paypalInfo
  | STRIPE => stripeInfo
  | WISE => wiseInfo
  | NOMUPAY => nomupayInfo
  | NUVEI => nuveiInfo
  | GIGADAT => gigadatInfo
  | LOONIO => loonioInfo
  | WORLDPAY => worldpayInfo
  | WORLDPAYXML => worldpayxmlInfo
  | TRUELAYER => truelayerInfo
  | ENVOY => envoyInfo
  | TRUSTLY => trustlyInfo
  | SANTANDER => santanderInfo
  | DEUTSCHEBANK => deutscheBankInfo
  | GOTYME => gotymeInfo
  | MIFINITY => mifinityInfo
  }
}

let getThreedsAuthenticatorInfo = threeDsAuthenticator =>
  switch threeDsAuthenticator {
  | THREEDSECUREIO => threedsecuredotioInfo
  | NETCETERA => netceteraInfo
  | CLICK_TO_PAY_MASTERCARD => clickToPayInfo
  | JUSPAYTHREEDSSERVER => juspayThreeDsServerInfo
  | CLICK_TO_PAY_VISA => clickToPayVisaInfo
  | CARDINAL => cardinalInfo
  }
let getFrmInfo = frm =>
  switch frm {
  | Signifyd => signifydInfo
  | SanlamPayshield => sanlamPayshieldInfo
  | Riskifyed => riskifyedInfo
  | CybersourceDecisionManager => cyberSourceDecisionManagerInfo
  }

let getOpenBankingProcessorInfo = (
  pmAuthenticationConnector: ConnectorTypes.pmAuthenticationProcessorTypes,
) => {
  switch pmAuthenticationConnector {
  | PLAID => plaidInfo
  }
}

let getTaxProcessorInfo = (taxProcessor: ConnectorTypes.taxProcessorTypes) => {
  switch taxProcessor {
  | TAXJAR => taxJarInfo
  }
}

let getBillingProcessorInfo = (billingProcessor: ConnectorTypes.billingProcessorTypes) => {
  switch billingProcessor {
  | CHARGEBEE => chargebeeInfo
  | STRIPE_BILLING => stripeBillingInfo
  | RECURLY => recurlyInfo
  | CUSTOMBILLING => customBillingInfo
  }
}

let getVaultProcessorInfo = (vaultProcessor: ConnectorTypes.vaultProcessorTypes) => {
  switch vaultProcessor {
  | VGS => vgsInfo
  | HYPERSWITCH_VAULT => hyperswitchVaultInfo
  }
}

let getSurchargeProcessorInfo = (surchargeProcessor: ConnectorTypes.surchargeProcessorTypes) => {
  switch surchargeProcessor {
  | INTERPAYMENTS => interPaymentsInfo
  }
}

let getConnectorInfo = connector => {
  switch connector {
  | Processors(connector) => connector->getProcessorInfo
  | PayoutProcessor(connector) => connector->getPayoutProcessorInfo
  | ThreeDsAuthenticator(threeDsAuthenticator) => threeDsAuthenticator->getThreedsAuthenticatorInfo
  | FRM(frm) => frm->getFrmInfo
  | PMAuthenticationProcessor(pmAuthenticationConnector) =>
    pmAuthenticationConnector->getOpenBankingProcessorInfo
  | TaxProcessor(taxProcessor) => taxProcessor->getTaxProcessorInfo
  | BillingProcessor(billingProcessor) => billingProcessor->getBillingProcessorInfo
  | VaultProcessor(vaultProcessor) => vaultProcessor->getVaultProcessorInfo
  | SurchargeProcessor(surchargeProcessor) => surchargeProcessor->getSurchargeProcessorInfo
  | UnknownConnector(_) => unknownConnectorInfo
  }
}

let acceptedValues = dict => {
  let values = {
    type_: dict->getString("type", "enable_only"),
    list: dict->getStrArray("list"),
  }
  values.list->Array.length > 0 ? Some(values) : None
}

let itemProviderMapper: dict<JSON.t> => ConnectorTypes.paymentMethodConfigType = dict => {
  {
    payment_method_type: dict->getString("payment_method_type", ""),
    accepted_countries: dict->getDictfromDict("accepted_countries")->acceptedValues,
    accepted_currencies: dict->getDictfromDict("accepted_currencies")->acceptedValues,
    minimum_amount: dict->getOptionInt("minimum_amount"),
    maximum_amount: dict->getOptionInt("maximum_amount"),
    recurring_enabled: dict->getOptionBool("recurring_enabled"),
    installment_payment_enabled: dict->getOptionBool("installment_payment_enabled"),
    payment_experience: dict->getOptionString("payment_experience"),
    card_networks: dict->getStrArrayFromDict("card_networks", []),
    pay_via_single_use_token: ?dict->getOptionString("pay_via_single_use_token"),
  }
}

let getPaymentMethodMapper: JSON.t => array<paymentMethodConfigType> = json => {
  getArrayDataFromJson(json, itemProviderMapper)
}

let getPaymentMethodDisplayName = (paymentMethodType: string) => {
  switch paymentMethodType->getPaymentMethodTypeFromString {
  | Ideal => "iDEAL | Wero"
  | PixQr => "PIX QR Code"
  | PixEmv => "PIX EMV"
  | PixAutomaticoQr => "PIX Automático QR"
  | PixAutomaticoPush => "PIX Automático Push"
  | _ => paymentMethodType->snakeToTitle
  }
}

let itemToObjMapper = dict => {
  {
    payment_method: dict->getString("payment_method", ""),
    payment_method_type: dict->getString("payment_method_type", ""),
    provider: dict->getArrayFromDict("provider", [])->JSON.Encode.array->getPaymentMethodMapper,
    card_provider: dict
    ->getArrayFromDict("card_provider", [])
    ->JSON.Encode.array
    ->getPaymentMethodMapper,
  }
}

let getPaymentMethodEnabled: JSON.t => array<paymentMethodEnabled> = json => {
  getArrayDataFromJson(json, itemToObjMapper)
}

let connectorIgnoredField = [
  "business_country",
  "business_label",
  "business_sub_label",
  "merchant_connector_id",
  "connector_name",
  "profile_id",
  "applepay_verified_domains",
  "connector_account_details",
]

let configKeysToIgnore = [
  "connector_auth",
  "is_verifiable",
  "metadata",
  "connector_webhook_details",
  "additional_merchant_data",
  "connector_wallets_details",
  "connector_webhook_register_details",
  "pay_via_single_use_token",
  "webhook_url_type",
]

let getPayViaSingleUseTokenConfig = connectorConfig =>
  connectorConfig->getJsonObjectFromDict("pay_via_single_use_token")->convertMapObjectToDict

let getPayViaSingleUseTokenEntry = (payViaSingleUseTokenConfig, ~paymentMethodType) =>
  payViaSingleUseTokenConfig->Dict.get(paymentMethodType)->Option.map(convertMapObjectToDict)

let isPayViaSingleUseTokenFlow = (entry, walletFlow: walletFlow) =>
  entry->getStrArrayFromDict("flows", [])->Array.includes((walletFlow :> string))

let isPayViaSingleUseTokenInDecryptFlow = (
  connectorConfig,
  ~paymentMethodType: payViaSingleUseTokenWallet,
) =>
  connectorConfig
  ->getPayViaSingleUseTokenConfig
  ->getPayViaSingleUseTokenEntry(~paymentMethodType=(paymentMethodType :> string))
  ->mapOptionOrDefault(false, entry => entry->isPayViaSingleUseTokenFlow(Decrypt))

let verifyConnectorIgnoreField = [
  "business_country",
  "business_label",
  "business_sub_label",
  "merchant_connector_id",
  "applepay_verified_domains",
]

let ignoreFields = (json, id, fields) => {
  if id->String.length <= 0 || id === "new" {
    json
  } else {
    json
    ->getDictFromJsonObject
    ->Dict.toArray
    ->Array.filter(entry => {
      let (key, _val) = entry
      !(fields->Array.includes(key))
    })
    ->getJsonFromArrayOfJson
  }
}

let mapAuthType = (authType: string) => {
  switch authType->String.toLowerCase {
  | "bodykey" => #BodyKey
  | "headerkey" => #HeaderKey
  | "signaturekey" => #SignatureKey
  | "multiauthkey" => #MultiAuthKey
  | "currencyauthkey" => #CurrencyAuthKey
  | "temporaryauth" => #TemporaryAuth
  | _ => #Nokey
  }
}

let getConnectorType = (connector: ConnectorTypes.connectorTypes) => {
  switch connector {
  | Processors(_) => "payment_processor"
  | PayoutProcessor(_) => "payout_processor"
  | ThreeDsAuthenticator(_) => "authentication_processor"
  | PMAuthenticationProcessor(_) => "payment_method_auth"
  | TaxProcessor(_) => "tax_processor"
  | FRM(_) => "payment_vas"
  | BillingProcessor(_) => "billing_processor"
  | VaultProcessor(_) => "vault_processor"
  | SurchargeProcessor(_) => "surcharge_processor"
  | UnknownConnector(str) => str
  }
}

let getSelectedPaymentObj = (paymentMethodsEnabled: array<paymentMethodEnabled>, paymentMethod) => {
  paymentMethodsEnabled
  ->Array.find(item =>
    item.payment_method_type->String.toLowerCase == paymentMethod->String.toLowerCase
  )
  ->Option.getOr({
    payment_method: "unknown",
    payment_method_type: "unknown",
  })
}

let addMethod = (paymentMethodsEnabled, paymentMethod, method) => {
  let pmts = paymentMethodsEnabled->Array.copy
  switch paymentMethod->getPaymentMethodFromString {
  | Card =>
    pmts->Array.forEach((val: paymentMethodEnabled) => {
      if val.payment_method_type->String.toLowerCase === paymentMethod->String.toLowerCase {
        val.card_provider
        ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
        ->Array.push(method)
      }
    })
  | _ =>
    pmts->Array.forEach((val: paymentMethodEnabled) => {
      if val.payment_method_type->String.toLowerCase === paymentMethod->String.toLowerCase {
        let providers = val.provider->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
        let isAlreadyAdded =
          providers->Array.some(provider =>
            provider.payment_method_type === method.payment_method_type &&
              provider.payment_experience === method.payment_experience
          )
        if !isAlreadyAdded {
          providers->Array.push(method)
        }
      }
    })
  }
  pmts
}

let removeMethod = (
  paymentMethodsEnabled,
  paymentMethod,
  method: paymentMethodConfigType,
  connector,
) => {
  let pmts = paymentMethodsEnabled->Array.copy
  switch (
    method.payment_method_type->getPaymentMethodTypeFromString,
    paymentMethod->getPaymentMethodFromString,
    connector->getConnectorNameTypeFromString,
  ) {
  | (PayPal, Wallet, Processors(PAYPAL)) =>
    pmts->Array.forEach((val: paymentMethodEnabled) => {
      if val.payment_method_type->String.toLowerCase === paymentMethod->String.toLowerCase {
        let indexOfRemovalItem =
          val.provider
          ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
          ->Array.map(ele => ele.payment_experience)
          ->Array.indexOf(method.payment_experience)
        val.provider
        ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
        ->Array.splice(
          ~start=indexOfRemovalItem,
          ~remove=1,
          ~insert=[]->JSON.Encode.array->getPaymentMethodMapper,
        )
      }
    })
  | (_, Card, _) =>
    pmts->Array.forEach((val: paymentMethodEnabled) => {
      if val.payment_method_type->String.toLowerCase === paymentMethod->String.toLowerCase {
        let indexOfRemovalItem =
          val.card_provider
          ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
          ->Array.map(ele => ele.payment_method_type)
          ->Array.indexOf(method.payment_method_type)

        val.card_provider
        ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
        ->Array.splice(
          ~start=indexOfRemovalItem,
          ~remove=1,
          ~insert=[]->JSON.Encode.array->getPaymentMethodMapper,
        )
      }
    })

  | _ =>
    pmts->Array.forEach((val: paymentMethodEnabled) => {
      if val.payment_method_type->String.toLowerCase === paymentMethod->String.toLowerCase {
        let indexOfRemovalItem =
          val.provider
          ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
          ->Array.map(ele => ele.payment_method_type)
          ->Array.indexOf(method.payment_method_type)
        val.provider
        ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
        ->Array.splice(
          ~start=indexOfRemovalItem,
          ~remove=1,
          ~insert=[]->JSON.Encode.array->getPaymentMethodMapper,
        )
      }
    })
  }

  pmts
}

let generateInitialValuesDict = (
  ~values,
  ~connector: string,
  ~bodyType,
  ~isLiveMode=false,
  ~connectorType: ConnectorTypes.connector=ConnectorTypes.Processor,
) => {
  let dict = values->getDictFromJsonObject

  let connectorAccountDetails =
    dict->getJsonObjectFromDict("connector_account_details")->getDictFromJsonObject

  connectorAccountDetails->Dict.set("auth_type", bodyType->JSON.Encode.string)

  dict->Dict.set("connector_account_details", connectorAccountDetails->JSON.Encode.object)

  dict->Dict.set("connector_name", connector->JSON.Encode.string)
  dict->Dict.set(
    "connector_type",
    getConnectorType(connector->getConnectorNameTypeFromString(~connectorType))->JSON.Encode.string,
  )
  dict->Dict.set("disabled", dict->getBool("disabled", false)->JSON.Encode.bool)
  dict->Dict.set("test_mode", (isLiveMode ? false : true)->JSON.Encode.bool)
  dict->Dict.set("connector_label", dict->getString("connector_label", "")->JSON.Encode.string)

  let connectorWebHookDetails =
    dict->getJsonObjectFromDict("connector_webhook_details")->getDictFromJsonObject
  let hasMerchantSecret = connectorWebHookDetails->getOptionString("merchant_secret")->Option.isSome
  let hasAdditionalSecret =
    connectorWebHookDetails->getOptionString("additional_secret")->Option.isSome
  let connectorWebhookDict = switch (hasMerchantSecret, hasAdditionalSecret) {
  | (true, _) => connectorWebHookDetails->JSON.Encode.object
  | (false, true) => {
      connectorWebHookDetails->Dict.set("merchant_secret", ""->JSON.Encode.string)
      connectorWebHookDetails->JSON.Encode.object
    }
  | _ => JSON.Encode.null
  }
  dict->Dict.set("connector_webhook_details", connectorWebhookDict)
  dict->JSON.Encode.object
}

let getDisableConnectorPayload = (connectorType, previousConnectorState) => {
  [
    ("connector_type", connectorType->JSON.Encode.string),
    ("disabled", !previousConnectorState->JSON.Encode.bool),
  ]->getJsonFromArrayOfJson
}

let getDisableConnectorPayloadV2 = (connectorType, previousConnectorState, merchantId) => {
  [
    ("connector_type", connectorType->JSON.Encode.string),
    ("disabled", !previousConnectorState->JSON.Encode.bool),
    ("merchant_id", merchantId->JSON.Encode.string),
  ]->getJsonFromArrayOfJson
}

let getWebHookRequiredFields = (connector: connectorTypes, fieldName: string) => {
  switch (connector, fieldName) {
  | (Processors(ADYEN), "merchant_secret") => true
  | (
      BillingProcessor(CHARGEBEE) | BillingProcessor(STRIPE_BILLING) | BillingProcessor(RECURLY),
      "merchant_secret",
    ) => true
  | (BillingProcessor(CHARGEBEE), "additional_secret") => true
  | _ => false
  }
}

let checkAuthKeyMapRequiredFields = (connector: connectorTypes, fieldName) => {
  switch (connector, fieldName) {
  | (Processors(PAYLOAD), "processing_account_id") => false
  | _ => true
  }
}

let checkIsPemField = (connector: connectorTypes, fieldName: string) => {
  switch (connector, fieldName) {
  | (PayoutProcessor(DEUTSCHEBANK), "api_secret" | "key2") => true
  | _ => false
  }
}

let getAuthKeyMapFromConnectorAccountFields = connectorAccountFields => {
  let authKeyMap =
    connectorAccountFields
    ->getDictfromDict("auth_key_map")
    ->JSON.Encode.object
    ->Identity.jsonToAnyType
  convertMapObjectToDict(authKeyMap)
}
let checkCashtoCodeFields = (dict, valuesFlattenJson) => {
  let countries = dict->Dict.keysToArray
  // 0: has partially filled country (invalid)
  // 1: has fully filled country (valid)
  let flags = Js.Vector.make(2, false)

  countries->Array.forEach(country => {
    let methods = dict->getDictfromDict(country)->Dict.keysToArray

    methods->Array.forEach(method => {
      let keys = dict->getDictfromDict(country)->getDictfromDict(method)->Dict.keysToArray

      let isAnyFieldFilledInMethod = keys->Array.some(
        field => {
          let key = `connector_account_details.auth_key_map.${country}.${field}`
          let value = valuesFlattenJson->getString(key, "")
          value->String.trim->isNonEmptyString
        },
      )

      let isMethodFullyFilled = keys->Array.every(
        field => {
          let key = `connector_account_details.auth_key_map.${country}.${field}`
          let value = valuesFlattenJson->getString(key, "")
          value->String.trim->isNonEmptyString
        },
      )

      if isAnyFieldFilledInMethod && !isMethodFullyFilled {
        flags->Js.Vector.set(0, true) // Invalid state: partially filled method
      }

      if isMethodFullyFilled {
        flags->Js.Vector.set(1, true) // Valid state: at least one method fully filled
      }
    })
  })

  !(flags->Js.Vector.get(0)) && flags->Js.Vector.get(1)
}

let checkPayloadFields = (dict, valuesFlattenJson) => {
  let countries = dict->Dict.keysToArray
  // 0: has non required filled but required not filled
  // 1: has required filled
  let flags = Js.Vector.make(2, false)

  countries->Array.forEach(country => {
    let fields =
      dict
      ->getDictfromDict(country)
      ->Dict.keysToArray

    let requiredFields =
      fields->Array.filter(field => checkAuthKeyMapRequiredFields(Processors(PAYLOAD), field))

    let nonRequiredFields =
      fields->Array.filter(field => !checkAuthKeyMapRequiredFields(Processors(PAYLOAD), field))

    let hasAnyRequiredFieldFilled = requiredFields->Array.some(field => {
      let key = `connector_account_details.auth_key_map.${country}.${field}`
      let value = valuesFlattenJson->getString(key, "")
      value->String.trim->isNonEmptyString
    })

    let hasNonRequiredFieldFilled = nonRequiredFields->Array.some(field => {
      let key = `connector_account_details.auth_key_map.${country}.${field}`
      let value = valuesFlattenJson->getString(key, "")
      value->String.trim->isNonEmptyString
    })

    if hasNonRequiredFieldFilled && !hasAnyRequiredFieldFilled {
      flags->Js.Vector.set(0, true)
    }

    if hasAnyRequiredFieldFilled {
      flags->Js.Vector.set(1, true)
    }
  })

  !(flags->Js.Vector.get(0)) && flags->Js.Vector.get(1)
}

let validateConnectorRequiredFields = (
  ~metaDataInputKeysToIgnore=ConnectorMetaDataUtils.metaDataInputKeysToIgnore,
  connector: connectorTypes,
  valuesFlattenJson,
  connectorAccountFields,
  connectorMetaDataFields,
  connectorWebHookDetails,
  connectorLabelDetailField,
  errors,
) => {
  let newDict = getDictFromJsonObject(errors)
  switch connector {
  | Processors(CASHTOCODE) => {
      let dict = connectorAccountFields->getAuthKeyMapFromConnectorAccountFields
      let isValid = checkCashtoCodeFields(dict, valuesFlattenJson)

      if !isValid {
        Dict.set(newDict, "Currency", `Please enter currency`->JSON.Encode.string)
      }
    }

  | Processors(PAYLOAD) => {
      let dict = connectorAccountFields->getAuthKeyMapFromConnectorAccountFields
      let isValid = checkPayloadFields(dict, valuesFlattenJson)

      if !isValid {
        Dict.set(newDict, "Currency", `Please enter currency`->JSON.Encode.string)
      }
    }
  | _ =>
    connectorAccountFields
    ->Dict.keysToArray
    ->Array.forEach(value => {
      let key = `connector_account_details.${value}`
      let errorKey = connectorAccountFields->getString(value, "")
      let value = valuesFlattenJson->getString(`connector_account_details.${value}`, "")
      if value->String.length === 0 {
        Dict.set(newDict, key, `Please enter ${errorKey}`->JSON.Encode.string)
      }
    })
  }

  {
    connectorMetaDataFields
    ->ConnectorMetaDataUtils.getMetadataInputFields(~keysToIgnore=metaDataInputKeysToIgnore)
    ->Array.forEach(({\"type", name, required, label}) => {
      let key = `metadata.${name}`
      let value = switch \"type" {
      | Text | Select => valuesFlattenJson->getString(`${key}`, "")
      | Toggle => valuesFlattenJson->getBool(`${key}`, false)->getStringFromBool
      | _ => ""
      }

      let multiSelectValue = switch \"type" {
      | MultiSelect => valuesFlattenJson->getArrayFromDict(key, [])
      | _ => []
      }

      switch \"type" {
      | Text | Select | Toggle =>
        if value->isEmptyString && required {
          Dict.set(newDict, key, `Please enter ${label}`->JSON.Encode.string)
        }
      | MultiSelect =>
        if multiSelectValue->Array.length === 0 && required {
          Dict.set(newDict, key, `Please enter ${label}`->JSON.Encode.string)
        }
      | _ => ()
      }
    })
  }

  ConnectorMetaDataUtils.validateMetadataGroups(
    ~connectorMetaDataFields,
    ~valuesFlattenJson,
    ~keysToIgnore=metaDataInputKeysToIgnore,
  )
  ->Dict.toArray
  ->Array.forEach(((key, error)) => newDict->Dict.set(key, error))

  connectorWebHookDetails
  ->Dict.keysToArray
  ->Array.forEach(fieldName => {
    let key = `connector_webhook_details.${fieldName}`
    let errorKey = connectorWebHookDetails->getString(fieldName, "")
    let value = valuesFlattenJson->getString(key, "")
    if value->String.length === 0 && connector->getWebHookRequiredFields(fieldName) {
      Dict.set(newDict, key, `Please enter ${errorKey}`->JSON.Encode.string)
    }
  })
  connectorLabelDetailField
  ->Dict.keysToArray
  ->Array.forEach(fieldName => {
    let errorKey = connectorLabelDetailField->getString(fieldName, "")
    let value = valuesFlattenJson->getString(fieldName, "")
    if value->String.length === 0 {
      Dict.set(newDict, fieldName, `Please enter ${errorKey}`->JSON.Encode.string)
    }
  })
  newDict->JSON.Encode.object
}

let getPlaceHolder = label => {
  `Enter ${label->snakeToTitle}`
}

let connectorLabelDetailField = Dict.fromArray([
  ("connector_label", "Connector label"->JSON.Encode.string),
])
let getConnectorFields = connectorDetails => {
  let connectorAccountDict =
    connectorDetails->getDictFromJsonObject->getJsonObjectFromDict("connector_auth")
  let bodyType = switch connectorAccountDict->JSON.Classify.classify {
  | Object(dict) => dict->Dict.keysToArray->getValueFromArray(0, "NoKey")
  | String(_) => "NoKey"
  | _ => ""
  }
  let connectorAccountFields = switch bodyType {
  | "NoKey" => Dict.make()
  | _ => connectorAccountDict->getDictFromJsonObject->getDictfromDict(bodyType)
  }
  let connectorMetaDataFields = connectorDetails->getDictFromJsonObject->getDictfromDict("metadata")
  let isVerifyConnector = connectorDetails->getDictFromJsonObject->getBool("is_verifiable", false)
  let connectorWebHookDetails =
    connectorDetails->getDictFromJsonObject->getDictfromDict("connector_webhook_details")
  let connectorAdditionalMerchantData =
    connectorDetails
    ->getDictFromJsonObject
    ->getDictfromDict("additional_merchant_data")

  {
    bodyType,
    connectorAccountFields,
    connectorMetaDataFields,
    isVerifyConnector,
    connectorWebHookDetails,
    connectorLabelDetailField,
    connectorAdditionalMerchantData,
  }
}

let validateRequiredFiled = (valuesFlattenJson, dict, fieldName, errors) => {
  let newDict = getDictFromJsonObject(errors)
  dict
  ->Dict.keysToArray
  ->Array.forEach(_value => {
    let lastItem = fieldName->String.split(".")->Array.pop->Option.getOr("")
    let errorKey = dict->getString(lastItem, "")
    let value = valuesFlattenJson->getString(`${fieldName}`, "")
    if value->String.length === 0 {
      Dict.set(newDict, fieldName, `Please enter ${errorKey}`->JSON.Encode.string)
    }
  })
  newDict->JSON.Encode.object
}

let validate = (~selectedConnector, ~dict, ~fieldName, ~isLiveMode) => values => {
  let errors = Dict.make()
  let valuesFlattenJson = values->JsonFlattenUtils.flattenObject(true)
  let labelArr = dict->Dict.valuesToArray
  selectedConnector.validate
  ->Option.getOr([])
  ->Array.forEachWithIndex((field, index) => {
    let key = field.name
    let value =
      valuesFlattenJson
      ->Dict.get(key)
      ->Option.getOr(""->JSON.Encode.string)
      ->getStringFromJson("")
    let regexToUse = isLiveMode ? field.liveValidationRegex : field.testValidationRegex
    let validationResult = switch regexToUse {
    | Some(regex) => regex->RegExp.fromString->RegExp.test(value)
    | None => true
    }
    if field.isRequired->Option.getOr(true) && value->String.length === 0 {
      let errorLabel =
        labelArr
        ->Array.get(index)
        ->Option.getOr(""->JSON.Encode.string)
        ->getStringFromJson("")
      Dict.set(errors, key, `Please enter ${errorLabel}`->JSON.Encode.string)
    } else if !validationResult && value->String.length !== 0 {
      let expectedFormat = isLiveMode ? field.liveExpectedFormat : field.testExpectedFormat
      let warningMessage = expectedFormat->Option.getOr("")
      Dict.set(errors, key, warningMessage->JSON.Encode.string)
    }
  })

  let profileId = valuesFlattenJson->getString("profile_id", "")
  if profileId->String.length === 0 {
    Dict.set(errors, "Profile Id", `Please select your business profile`->JSON.Encode.string)
  }
  validateRequiredFiled(valuesFlattenJson, dict, fieldName, errors->JSON.Encode.object)
}

let getSuggestedAction = (~verifyErrorMessage, ~connector) => {
  let (suggestedAction, suggestedActionExists) = {
    open SuggestedActionHelper
    let msg = verifyErrorMessage->Option.getOr("")
    switch connector->getConnectorNameTypeFromString {
    | Processors(STRIPE) => (
        {
          if msg->String.includes("Sending credit card numbers directly") {
            <StripSendingCreditCard />
          } else if msg->String.includes("Invalid API Key") {
            <StripeInvalidAPIKey />
          } else {
            React.null
          }
        },
        true,
      )
    | Processors(PAYPAL) => (
        {
          if msg->String.includes("Client Authentication failed") {
            <PaypalClientAuthenticationFailed />
          } else {
            React.null
          }
        },
        true,
      )
    | _ => (React.null, false)
    }
  }
  (suggestedAction, suggestedActionExists)
}

let onSubmit = async (
  ~values,
  ~onSubmitVerify,
  ~onSubmitMain,
  ~setVerifyDone,
  ~verifyDone,
  ~isVerifyConnector,
) => {
  setVerifyDone(_ => Loading)
  if verifyDone === NoAttempt && isVerifyConnector {
    onSubmitVerify(values)->ignore
  } else {
    onSubmitMain(values)->ignore
  }
  Nullable.null
}

let getWebhookUrlTypeFromString = webhookUrlType =>
  switch webhookUrlType {
  | "mtls" => Mtls
  | _ => NonMtls
  }

// mTLS connectors receive webhooks on a separate host, addressed by merchant connector id
let getWebhooksUrl = (~connectorName, ~merchantId, ~merchantConnectorId, ~webhookUrlType) => {
  let {apiBaseUrl, mtlsApiUrl} = Window.env
  switch (webhookUrlType, mtlsApiUrl) {
  | (Mtls, Some(mtlsApiUrl)) => `${mtlsApiUrl}/webhooks/${merchantId}/${merchantConnectorId}`
  | _ => `${apiBaseUrl}/webhooks/${merchantId}/${connectorName}`
  }
}

let itemToPMAuthMapper = dict => {
  {
    payment_method: dict->getString("payment_method", ""),
    payment_method_type: dict->getString("payment_method_type", ""),
    connector_name: dict->getString("connector_name", ""),
    mca_id: dict->getString("mca_id", ""),
  }
}

let constructConnectorRequestBody = (wasmRequest: wasmRequest, payload: JSON.t) => {
  let dict = payload->getDictFromJsonObject
  let connectorAccountDetails =
    dict->getDictfromDict("connector_account_details")->JSON.Encode.object
  let connectorAdditionalMerchantData = dict->getDictfromDict("additional_merchant_data")
  let payLoadDetails: wasmExtraPayload = {
    connector_account_details: connectorAccountDetails,
    connector_webhook_details: dict->getDictfromDict("connector_webhook_details")->isEmptyDict
      ? None
      : Some(dict->getDictfromDict("connector_webhook_details")->JSON.Encode.object),
    connector_type: dict->getString("connector_type", ""),
    connector_name: dict->getString("connector_name", ""),
    profile_id: dict->getString("profile_id", ""),
    disabled: dict->getBool("disabled", false),
    test_mode: dict->getBool("test_mode", false),
  }
  let values = Window.getRequestPayload(wasmRequest, payLoadDetails)
  let dict = Dict.fromArray([
    ("connector_account_details", connectorAccountDetails),
    (
      "additional_merchant_data",
      connectorAdditionalMerchantData->isEmptyDict
        ? JSON.Encode.null
        : connectorAdditionalMerchantData->JSON.Encode.object,
    ),
    ("connector_label", dict->getString("connector_label", "")->JSON.Encode.string),
    ("disabled", dict->getBool("disabled", false)->JSON.Encode.bool),
    ("status", dict->getString("status", "active")->JSON.Encode.string),
    (
      "pm_auth_config",
      dict->getDictfromDict("pm_auth_config")->isEmptyDict
        ? JSON.Encode.null
        : dict->getDictfromDict("pm_auth_config")->JSON.Encode.object,
    ),
    (
      "connector_wallets_details",
      dict->getDictfromDict("connector_wallets_details")->isEmptyDict
        ? JSON.Encode.null
        : dict->getDictfromDict("connector_wallets_details")->JSON.Encode.object,
    ),
    (
      "metadata",
      dict->getDictfromDict("metadata")->isEmptyDict
        ? Dict.make()->JSON.Encode.object
        : dict->getDictfromDict("metadata")->JSON.Encode.object,
    ),
  ])

  values
  ->getDictFromJsonObject
  ->Dict.toArray
  ->Array.concat(dict->Dict.toArray)
  ->Dict.fromArray
  ->JSON.Encode.object
}

let defaultSelectAllCards = (
  pmts: array<paymentMethodEnabled>,
  isUpdateFlow,
  isPayoutFlow,
  connector,
  updateDetails,
) => {
  if !isUpdateFlow {
    let config =
      (
        isPayoutFlow
          ? Window.getPayoutConnectorConfig(connector)
          : Window.getConnectorConfig(connector)
      )->getDictFromJsonObject
    pmts->Array.forEach(val => {
      switch val.payment_method->getPaymentMethodFromString {
      | Card => {
          let arr =
            config
            ->getArrayFromDict(val.payment_method_type, [])
            ->JSON.Encode.array
            ->getPaymentMethodMapper

          let length =
            val.card_provider
            ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
            ->Array.length
          val.card_provider
          ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
          ->Array.splice(~start=0, ~remove=length, ~insert=arr)
        }
      | BankRedirect => {
          let arr =
            config
            ->getArrayFromDict(val.payment_method_type, [])
            ->JSON.Encode.array
            ->getPaymentMethodMapper

          let length =
            val.provider->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)->Array.length
          val.provider
          ->Option.getOr([]->JSON.Encode.array->getPaymentMethodMapper)
          ->Array.splice(~start=0, ~remove=length, ~insert=arr)
        }
      | _ => ()
      }
    })
    updateDetails(pmts)
  }
}

let connectorTypeToListMapper = connector => {
  switch connector {
  | Processor => connectorList
  | ThreeDsAuthenticator => threedsAuthenticatorList
  | PayoutProcessor => payoutConnectorList
  | TaxProcessor => taxProcessorList
  | PMAuthenticationProcessor => pmAuthenticationConnectorList
  | _ => []
  }
}

let getConnectorPaymentMethodDetails = async (
  ~initialValues,
  ~setPaymentMethods,
  ~setMetaData,
  ~isUpdateFlow,
  ~isPayoutFlow,
  ~connector,
  ~updateDetails,
) => {
  try {
    let json = Window.getResponsePayload(initialValues)
    let metaData = initialValues->getDictFromJsonObject->getJsonObjectFromDict("metadata")
    let paymentMethodEnabled =
      json
      ->getDictFromJsonObject
      ->getJsonObjectFromDict("payment_methods_enabled")
      ->getPaymentMethodEnabled
    setPaymentMethods(_ => paymentMethodEnabled)
    setMetaData(_ => metaData)
    defaultSelectAllCards(
      paymentMethodEnabled,
      isUpdateFlow,
      isPayoutFlow,
      connector,
      updateDetails,
    )
  } catch {
  | Exn.Error(e) => {
      let err = Exn.message(e)->Option.getOr("Something went wrong")
      Exn.raiseError(err)
    }
  }
}

let getDisplayNameForProcessor = (connector: ConnectorTypes.processorTypes) =>
  switch connector {
  | ABSA => "Absa"
  | ADYEN => "Adyen"
  | AFFIRM => "Affirm"
  | CHECKOUT => "Checkout"
  | BRAINTREE => "Braintree"
  | BILLWERK => "Billwerk"
  | AUTHORIZEDOTNET => "Authorize.net"
  | STRIPE => "Stripe"
  | KLARNA => "Klarna"
  | GLOBALPAY => "Global Payments"
  | BLUESNAP => "Bluesnap"
  | AIRWALLEX => "Airwallex"
  | WORLDPAY => "Worldpay"
  | WORLDPAYXML => "Worldpay WPG"
  | CYBERSOURCE => "Cybersource"
  | COINGATE => "CoinGate"
  | ELAVON => "Elavon"
  | ACI => "ACI Worldwide"
  | WORLDLINE => "Worldline"
  | FISERV => "Fiserv IPG"
  | SHIFT4 => "Shift4"
  | RAPYD => "Rapyd"
  | PAYU => "PayU"
  | NUVEI => "Nuvei"
  | MULTISAFEPAY => "MultiSafepay"
  | DLOCAL => "dLocal"
  | BAMBORA => "Bambora"
  | MOLLIE => "Mollie"
  | TRUSTPAY => "TrustPay"
  | ZEN => "Zen"
  | PAYPAL => "PayPal"
  | COINBASE => "Coinbase"
  | OPENNODE => "Opennode"
  | NMI => "NMI"
  | FORTE => "Forte"
  | NEXINETS => "Nexinets"
  | IATAPAY => "IATA Pay"
  | BITPAY => "Bitpay"
  | PHONYPAY => "Phony Pay"
  | FAUXPAY => "Fauxpay"
  | PRETENDPAY => "Pretendpay"
  | CRYPTOPAY => "Cryptopay"
  | CASHTOCODE => "CashtoCode"
  | CHECKBOOK => "Checkbook"
  | PAYME => "PayMe"
  | GLOBEPAY => "GlobePay"
  | POWERTRANZ => "Powertranz"
  | TSYS => "TSYS"
  | NOON => "Noon"
  | STRIPE_TEST => "Stripe Dummy"
  | PAYPAL_TEST => "Paypal Dummy"
  | STAX => "Stax"
  | GOCARDLESS => "GoCardless"
  | VOLT => "Volt"
  | PROPHETPAY => "Prophet Pay"
  | BANKOFAMERICA => "Bank of America"
  | HELCIM => "Helcim"
  | PLACETOPAY => "Placetopay"
  | MIFINITY => "MiFinity"
  | ZSL => "ZSL"
  | RAZORPAY => "Razorpay"
  | BAMBORA_APAC => "Bambora Apac"
  | ITAUBANK => "Itaubank"
  | DATATRANS => "Datatrans"
  | PLAID => "Plaid"
  | SQUARE => "Square"
  | PAYBOX => "Paybox"
  | WELLSFARGO => "Wells Fargo"
  | FISERVIPG => "Fiserv IPG (EMEA)"
  | FIUU => "Fiuu"
  | NOVALNET => "Novalnet"
  | DEUTSCHEBANK => "Deutsche Bank"
  | NEXIXPAY => "Nexixpay"
  | NORDEA => "Nordea"
  | JPMORGAN => "JP Morgan"
  | XENDIT => "Xendit"
  | INESPAY => "Inespay"
  | MONERIS => "Moneris"
  | REDSYS => "Redsys"
  | HIPAY => "HiPay"
  | PAYSTACK => "Paystack"
  | FACILITAPAY => "Facilitapay"
  | ARCHIPEL => "ArchiPEL"
  | AUTHIPAY => "Authipay"
  | WORLDPAYVANTIV => "Worldpay Vantiv"
  | BARCLAYCARD => "BarclayCard SmartPay Fuse"
  | SILVERFLOW => "Silverflow"
  | PAYLOAD => "Payload"
  | TOKENIO => "Token.io"
  | PAYTM => "Paytm"
  | PHONEPE => "PhonePe"
  | FLEXITI => "Flexiti"
  | BREADPAY => "Breadpay"
  | CALIDA => "Calida Financial"
  | BLACKHAWKNETWORK => "BlackhawkNetwork"
  | DWOLLA => "Dwolla"
  | PAYSAFE => "Paysafe"
  | PEACHPAYMENTS => "Peach Payments"
  | GIGADAT => "Gigadat"
  | LOONIO => "Loonio"
  | TESOURO => "Tesouro"
  | FINIX => "Finix"
  | PAYJUSTNOW => "PayJustNow"
  | PAYJUSTNOWINSTORE => "PayJustNow In-Store"
  | ZIFT => "Zift"
  | AMAZONPAY => "Amazon Pay"
  | WORLDPAYMODULAR => "Worldpay Modular"
  | SANTANDER => "Santander"
  | REVOLV3 => "Revolv3"
  | TRUELAYER => "Truelayer"
  | FISERVCOMMERCEHUB => "Fiserv Commerce Hub"
  | TRUSTLY => "Trustly"
  | IMERCHANTSOLUTIONS => "iMerchant Solutions"
  | PAYCONEX => "PayConex"
  | TSYSTRANSIT => "TSYS Transit"
  | GIVEPAYMENTS => "GivePayments"
  | CITIGATE => "Citigate"
  | ILIXIUM => "Ilixium"
  | WORLDPAYRAFT => "Worldpay Raft"
  | ETISALAT => "Etisalat"
  | MERCHANTE => "MerchantE"
  | SAFERPAY => "Saferpay"
  | JPMORGAN_ORBITAL => "JP Morgan Orbital"
  | D24 => "D24"
  | PAYNEARME => "PayNearMe"
  | PAYDOTCOM => "Pay.com"
  | ELAVON_PG => "Elavon Payment Gateway (EPG)"
  | GLOBALPAYMENTS_HEARTLAND => "Global Payments (Heartland)"
  | PAYHOUND => "Payhound"
  | IPAY => "iPay"
  }

let getDisplayNameForPayoutProcessor = (payoutProcessor: ConnectorTypes.payoutProcessorTypes) =>
  switch payoutProcessor {
  | ADYEN => "Adyen"
  | ADYENPLATFORM => "Adyen Platform"
  | CHECKOUT => "Checkout"
  | CYBERSOURCE => "Cybersource"
  | EBANX => "Ebanx"
  | ITAUBANK => "Itaubank"
  | PAYPAL => "PayPal"
  | STRIPE => "Stripe"
  | WISE => "Wise"
  | NOMUPAY => "Nomupay"
  | NUVEI => "Nuvei"
  | GIGADAT => "Gigadat"
  | LOONIO => "Loonio"
  | WORLDPAY => "Worldpay"
  | WORLDPAYXML => "Worldpay WPG"
  | TRUELAYER => "Truelayer"
  | ENVOY => "Worldpay Envoy"
  | TRUSTLY => "Trustly"
  | SANTANDER => "Santander"
  | DEUTSCHEBANK => "Deutsche Bank"
  | GOTYME => "GoTyme"
  | MIFINITY => "MiFinity"
  }

let getDisplayNameForThreedsAuthenticator = threeDsAuthenticator =>
  switch threeDsAuthenticator {
  | THREEDSECUREIO => "3dsecure.io"
  | NETCETERA => "Netcetera"
  | CLICK_TO_PAY_MASTERCARD => "Mastercard Unified Click to Pay"
  | JUSPAYTHREEDSSERVER => "Juspay 3DS Server"
  | CLICK_TO_PAY_VISA => "Visa Unified Click to Pay"
  | CARDINAL => "Cardinal"
  }

let getDisplayNameForFRMConnector = frmConnector =>
  switch frmConnector {
  | Signifyd => "Signifyd"
  | SanlamPayshield => "Sanlam Payshield"
  | Riskifyed => "Riskified"
  | CybersourceDecisionManager => "Cybersource Decision Manager"
  }

let getDisplayNameForOpenBankingProcessor = pmAuthenticationConnector => {
  switch pmAuthenticationConnector {
  | PLAID => "Plaid"
  }
}

let getDisplayNameForTaxProcessor = taxProcessor => {
  switch taxProcessor {
  | TAXJAR => "Tax Jar"
  }
}

let getDisplayNameForBillingProcessor = billingProcessor => {
  switch billingProcessor {
  | CHARGEBEE => "Chargebee"
  | STRIPE_BILLING => "Stripe Billing"
  | RECURLY => "Recurly"
  | CUSTOMBILLING => "Custom Billing"
  }
}

let getDisplayNameForVaultProcessor = vaultProcessor => {
  switch vaultProcessor {
  | VGS => "VGS"
  | HYPERSWITCH_VAULT => "Juspay Hosted Vault"
  }
}

let getDisplayNameForSurchargeProcessor = surchargeProcessor => {
  switch surchargeProcessor {
  | INTERPAYMENTS => "InterPayments"
  }
}

let getDisplayNameForConnector = (~connectorType=ConnectorTypes.Processor, connector) => {
  let connectorType = connector->String.toLowerCase->getConnectorNameTypeFromString(~connectorType)
  switch connectorType {
  | Processors(connector) => connector->getDisplayNameForProcessor
  | PayoutProcessor(payoutProcessor) => payoutProcessor->getDisplayNameForPayoutProcessor
  | ThreeDsAuthenticator(threeDsAuthenticator) =>
    threeDsAuthenticator->getDisplayNameForThreedsAuthenticator
  | FRM(frmConnector) => frmConnector->getDisplayNameForFRMConnector
  | PMAuthenticationProcessor(pmAuthenticationConnector) =>
    pmAuthenticationConnector->getDisplayNameForOpenBankingProcessor
  | TaxProcessor(taxProcessor) => taxProcessor->getDisplayNameForTaxProcessor
  | BillingProcessor(billingProcessor) => billingProcessor->getDisplayNameForBillingProcessor
  | VaultProcessor(vaultProcessor) => vaultProcessor->getDisplayNameForVaultProcessor
  | SurchargeProcessor(surchargeProcessor) =>
    surchargeProcessor->getDisplayNameForSurchargeProcessor
  | UnknownConnector(str) => str
  }
}

let getConnectorCategory = (connector: connectorTypes): option<connector> =>
  switch connector {
  | Processors(_) => Some(Processor)
  | PayoutProcessor(_) => Some(PayoutProcessor)
  | ThreeDsAuthenticator(_) => Some(ThreeDsAuthenticator)
  | FRM(_) => Some(FRMPlayer)
  | PMAuthenticationProcessor(_) => Some(PMAuthenticationProcessor)
  | TaxProcessor(_) => Some(TaxProcessor)
  | BillingProcessor(_) => Some(BillingProcessor)
  | VaultProcessor(_) => Some(VaultProcessor)
  | SurchargeProcessor(_) => Some(SurchargeProcessor)
  | UnknownConnector(_) => None
  }

let getDisplayNameFromConnectorType = (connector: connectorTypes) => {
  let connectorName = connector->getConnectorNameString
  connector
  ->getConnectorCategory
  ->mapOptionOrDefault(connectorName, connectorType =>
    connectorName->getDisplayNameForConnector(~connectorType)
  )
}

let matchesConnectorTypeSearch = (connector: connectorTypes, searchText) => {
  let connectorName = connector->getConnectorNameString
  let displayName = connector->getDisplayNameFromConnectorType

  [connectorName, displayName]->Array.some(value => isContainingStringLowercase(value, searchText))
}

let matchesConnectorSearch = (
  ~connectorType=ConnectorTypes.Processor,
  connector: connectorPayloadCommonType,
  searchText,
) => {
  let displayName = connector.connector_name->getDisplayNameForConnector(~connectorType)

  [
    connector.connector_name,
    displayName,
    connector.id,
    connector.connector_label,
  ]->Array.some(value => isContainingStringLowercase(value, searchText))
}

let getConnectorFilterOptions = (
  ~connectorType=ConnectorTypes.Processor,
  values: array<string>,
): array<FilterSelectBox.dropdownOption> => {
  values->Array.filterMap(str => {
    switch str->String.toLowerCase->getConnectorNameTypeFromString(~connectorType) {
    | UnknownConnector(_) => None
    | _ =>
      Some(
        (
          {
            label: getDisplayNameForConnector(~connectorType, str),
            value: str,
          }: FilterSelectBox.dropdownOption
        ),
      )
    }
  })
}

// Need to remove connector and merge connector and connectorTypeVariants
let connectorTypeTuple = connectorType => {
  switch connectorType {
  | "payment_processor" => (PaymentProcessor, Processor)
  | "payment_vas" => (PaymentVas, FRMPlayer)
  | "payout_processor" => (PayoutProcessor, PayoutProcessor)
  | "authentication_processor" => (AuthenticationProcessor, ThreeDsAuthenticator)
  | "payment_method_auth" => (PMAuthProcessor, PMAuthenticationProcessor)
  | "tax_processor" => (TaxProcessor, TaxProcessor)
  | "billing_processor" => (BillingProcessor, BillingProcessor)
  | "vault_processor" => (VaultProcessor, VaultProcessor)
  | "surcharge_processor" => (SurchargeProcessor, SurchargeProcessor)
  | _ => (PaymentProcessor, Processor)
  }
}

let connectorTypeStringToTypeMapper = connector_type => {
  switch connector_type {
  | "payment_vas" => PaymentVas
  | "payout_processor" => PayoutProcessor
  | "authentication_processor" => AuthenticationProcessor
  | "payment_method_auth" => PMAuthProcessor
  | "tax_processor" => TaxProcessor
  | "billing_processor" => BillingProcessor
  | "vault_processor" => VaultProcessor
  | "surcharge_processor" => SurchargeProcessor
  | "payment_processor"
  | _ =>
    PaymentProcessor
  }
}

let connectorTypeTypedValueToStringMapper = val => {
  switch val {
  | PaymentVas => "payment_vas"
  | PayoutProcessor => "payout_processor"
  | AuthenticationProcessor => "authentication_processor"
  | PMAuthProcessor => "payment_method_auth"
  | TaxProcessor => "tax_processor"
  | PaymentProcessor => "payment_processor"
  | BillingProcessor => "billing_processor"
  | VaultProcessor => "vault_processor"
  | SurchargeProcessor => "surcharge_processor"
  }
}

let sortByName = (c1, c2) => {
  compareLogic(c2->getConnectorNameString, c1->getConnectorNameString)
}

let existsInArray = (element, connectorList) => {
  open ConnectorTypes
  connectorList->Array.some(e =>
    switch (e, element) {
    | (Processors(p1), Processors(p2)) => p1 == p2
    | (_, _) => false
    }
  )
}

// Need to refactor

let updateMetaData = (~metaData) => {
  let applePayCombined = metaData->getDictFromJsonObject->getDictfromDict("apple_pay_combined")
  let manual = applePayCombined->getDictfromDict("manual")
  switch manual->Dict.keysToArray->Array.length > 0 {
  | true => {
      let applepay =
        manual
        ->getDictfromDict("session_token_data")
        ->JSON.Encode.object
        ->Identity.jsonToAnyType
        ->convertMapObjectToDict
      manual->Dict.set("session_token_data", applepay->JSON.Encode.object)
    }
  | false => ()
  }
}

let sortByDisableField = (arr: array<'a>, getDisabledStatus: 'a => bool) => {
  arr->Array.sort((a, b) =>
    numericArraySortComparator(getDisabledStatus(a) ? 1.0 : 0.0, getDisabledStatus(b) ? 1.0 : 0.0)
  )
}

let connectorTypeFromConnectorName: string => connector = connectorName =>
  switch connectorName {
  | "juspaythreedsserver"
  | "threedsecureio" =>
    ThreeDsAuthenticator
  | _ => Processor
  }

let stepsArr = (~connector) => {
  switch connector->getConnectorNameTypeFromString {
  | Processors(PAYSAFE)
  | Processors(JPMORGAN) => [IntegFields, PaymentMethods, CustomMetadata, SummaryAndTest]
  // TODO: Gate webhook details on the WASM value. Blocked: useGetFilterDictFromUrl is initially empty when the WASM value is called.
  | Processors(SANTANDER) => [IntegFields, PaymentMethods, WebhookRegistration, SummaryAndTest]
  | _ => [IntegFields, PaymentMethods, SummaryAndTest]
  }
}

let checkIfPredecryptFlowEnabledForApplePay = connector => {
  switch connector->getConnectorNameTypeFromString {
  | Processors(FISERVCOMMERCEHUB)
  | Processors(NUVEI)
  | Processors(ADYEN)
  | Processors(CHECKOUT)
  | Processors(WORLDPAYVANTIV)
  | Processors(NMI)
  | Processors(STRIPE)
  | Processors(WORLDPAYXML)
  | Processors(IMERCHANTSOLUTIONS)
  | Processors(REVOLV3)
  | Processors(MONERIS)
  | Processors(WORLDPAYRAFT) => true
  | _ => false
  }
}

let checkIfPredecryptFlowEnabledForGooglePay = connector => {
  switch connector->getConnectorNameTypeFromString {
  | Processors(FISERVCOMMERCEHUB)
  | Processors(NUVEI)
  | Processors(ADYEN)
  | Processors(CHECKOUT)
  | Processors(WORLDPAYVANTIV)
  | Processors(NMI)
  | Processors(STRIPE)
  | Processors(WORLDPAYXML)
  | Processors(IMERCHANTSOLUTIONS)
  | Processors(REVOLV3)
  | Processors(MONERIS)
  | Processors(WORLDPAYRAFT) => true
  | _ => false
  }
}

let threeDsMetadataFieldDefaults: array<(string, JSON.t)> = [
  ("pull_mechanism_for_external_3ds_enabled", true->JSON.Encode.bool),
]

let getStaticDefaultValuesForThreeDs = (initialValuesDict: dict<JSON.t>) => {
  initialValuesDict->Dict.set(
    "metadata",
    Dict.fromArray(threeDsMetadataFieldDefaults)->JSON.Encode.object,
  )
  initialValuesDict->JSON.Encode.object
}
