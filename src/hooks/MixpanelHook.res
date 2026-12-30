open LogicUtils

let hashEmail = email => email->String.toLowerCase->sha256String

type functionType = (~eventName: string=?, ~email: string=?, ~description: option<string>=?) => unit

let getMixpanelBody = body =>
  `data=${body->JSON.stringifyAny->Option.getOr("")->encodeURIComponent}`

let getSanitizedUrl = () => `${Window.Location.origin}${Window.Location.pathName}`->sha256String

let useMixpanelRequest = () => {
  open GlobalVars
  let fetchApi = AuthHooks.useApiFetcher()
  let featureFlagDetails = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom

  async (~endpoint, ~bodyStr) => {
    try {
      if featureFlagDetails.mixpanel {
        let _ = await fetchApi(
          `${getHostUrl}/mixpanel/${endpoint}`,
          ~method_=Post,
          ~bodyStr,
          ~xFeatureRoute=featureFlagDetails.xFeatureRoute,
          ~forceCookies=featureFlagDetails.forceCookies,
          ~sendV1DummyApiKeyHeader=featureFlagDetails.sendV1DummyApiKeyHeader,
        )
      }
    } catch {
    | _ => ()
    }
  }
}

let useSendEvent = () => {
  open GlobalVars
  open Window
  let sendMixpanelRequest = useMixpanelRequest()
  let {orgId, profileId, merchantId} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getCommonSessionDetails()
  let {email: authInfoEmail, roleId, version} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getResolvedUserInfo()

  let deviceId = switch LocalStorage.getItem("deviceId")->Nullable.toOption {
  | Some(id) => id
  | None => authInfoEmail->hashEmail
  }

  let parseEmail = email => {
    email->isNonEmptyString ? email : authInfoEmail
  }

  let featureFlagDetails = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {clientCountry, browserName, browserVersion} = HSwitchUtils.getBrowserDetails()
  let country = clientCountry.isoAlpha2->CountryUtils.getCountryCodeStringFromVariant
  let dashboardVersion = switch version {
  | UserInfoTypes.V1 => "v1"
  | V2 => "v2"
  }

  let environment = GlobalVars.hostType->getEnvironment

  let url = RescriptReactRouter.useUrl()

  let getUrlEndpoint = () => {
    switch GlobalVars.dashboardBasePath {
    | Some(_) => url.path->List.toArray->Array.get(1)->Option.getOr("")
    | _ => url.path->List.toArray->Array.get(0)->Option.getOr("")
    }
  }

  let trackApi = async (
    ~email,
    ~merchantId,
    ~description,
    ~event,
    ~section,
    ~metadata=JSON.Encode.null,
  ) => {
    let mixpanel_token = Window.env.mixpanelToken

    let body = {
      "event": event,
      "properties": {
        "section": section->sha256String,
        "metadata": metadata,
        "token": mixpanel_token,
        "distinct_id": deviceId,
        "$device_id": deviceId->String.split(":")->Array.get(1),
        "$screen_height": Screen.screenHeight,
        "$screen_width": Screen.screenWidth,
        "email_hash": email->hashEmail,
        "mp_lib": "restapi",
        "merchantId": merchantId->sha256String,
        "orgId": orgId->sha256String,
        "profileId": profileId->sha256String,
        "roleId": roleId->sha256String,
        "dashboardVersion": dashboardVersion,
        "appVersion": GlobalVars.appVersion,
        "environment": environment,
        "description": description,
        "lang": Navigator.browserLanguage,
        "$os": Navigator.platform,
        "$browser": browserName,
        "$browser_version": browserVersion,
        "$current_url": getSanitizedUrl(),
        "mp_country_code": country,
      },
    }

    await sendMixpanelRequest(~endpoint="track", ~bodyStr=body->getMixpanelBody)
  }

  (~eventName, ~email="", ~description=None, ~section="", ~metadata=JSON.Encode.null) => {
    let section = section->isNonEmptyString ? section : getUrlEndpoint()
    let eventName = eventName->String.toLowerCase

    if featureFlagDetails.mixpanel {
      trackApi(
        ~email={email->parseEmail},
        ~merchantId,
        ~description,
        ~event={eventName},
        ~section,
        ~metadata,
      )->ignore
    }
  }
}

let usePageView = () => {
  open GlobalVars
  open Window
  let sendMixpanelRequest = useMixpanelRequest()
  let {orgId, profileId, merchantId} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getCommonSessionDetails()
  let {email, roleId, version} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getResolvedUserInfo()

  let environment = GlobalVars.hostType->getEnvironment
  let {clientCountry, browserName, browserVersion} = HSwitchUtils.getBrowserDetails()
  let country = clientCountry.isoAlpha2->CountryUtils.getCountryCodeStringFromVariant
  let dashboardVersion = switch version {
  | UserInfoTypes.V1 => "v1"
  | V2 => "v2"
  }
  async (~path) => {
    let emailHash = email->hashEmail
    let mixpanel_token = Window.env.mixpanelToken
    let body = {
      "event": "page_view",
      "properties": {
        "token": mixpanel_token,
        "distinct_id": emailHash,
        "$screen_height": Screen.screenHeight,
        "$screen_width": Screen.screenWidth,
        "email_hash": emailHash,
        "mp_lib": "restapi",
        "merchantId": merchantId->sha256String,
        "orgId": orgId->sha256String,
        "profileId": profileId->sha256String,
        "roleId": roleId->sha256String,
        "dashboardVersion": dashboardVersion,
        "appVersion": GlobalVars.appVersion,
        "environment": environment,
        "lang": Navigator.browserLanguage,
        "$os": Navigator.platform,
        "$browser": browserName,
        "$browser_version": browserVersion,
        "$current_url": getSanitizedUrl(),
        "mp_country_code": country,
        "page": path->sha256String,
      },
    }

    await sendMixpanelRequest(~endpoint="track", ~bodyStr=body->getMixpanelBody)
  }
}

let useSetIdentity = () => {
  let sendMixpanelRequest = useMixpanelRequest()
  let mixpanel_token = Window.env.mixpanelToken

  async (~distinctId) => {
    let emailHash = distinctId->hashEmail
    let body = {
      "event": `$identify`,
      "properties": {
        "distinct_id": emailHash,
        "token": mixpanel_token,
      },
    }
    let peopleProperties = {
      "$token": mixpanel_token,
      "$distinct_id": emailHash,
      "$set": {
        "email_hash": emailHash,
      },
    }

    await sendMixpanelRequest(~endpoint="track", ~bodyStr=body->getMixpanelBody)
    await sendMixpanelRequest(~endpoint="engage", ~bodyStr=peopleProperties->getMixpanelBody)
  }
}
