type functionType = (~eventName: string=?, ~email: string=?, ~description: option<string>=?) => unit

let getMixpanelBody = body =>
  `data=${body->JSON.stringifyAny->Option.getOr("")->encodeURIComponent}`

let getSanitizedUrl = () => `${Window.Location.origin}${Window.Location.pathName}`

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
  let {name, email: authInfoEmail, roleId, version} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getResolvedUserInfo()

  let deviceId = switch LocalStorage.getItem("deviceId")->Nullable.toOption {
  | Some(id) => id
  | None => authInfoEmail
  }

  let parseEmail = email => {
    email->String.length == 0 ? authInfoEmail : email
  }

  let featureFlagDetails = HyperswitchAtom.featureFlagAtom->Recoil.useRecoilValueFromAtom
  let {clientCountry, browserName, browserVersion} = HSwitchUtils.getBrowserDetails()
  let country = clientCountry.isoAlpha2->CountryUtils.getCountryCodeStringFromVariant
  let dashboardVersion = switch version {
  | UserInfoTypes.V1 => "v1"
  | V2 => "v2"
  }

  let environment = GlobalVars.hostType->getEnvironment
  let theme = ThemeProvider.useTheme()->ThemeProvider.themeToString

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
        "section": section,
        "metadata": metadata,
        "token": mixpanel_token,
        "distinct_id": deviceId,
        "$device_id": deviceId->String.split(":")->Array.get(1),
        "$screen_height": Screen.screenHeight,
        "$screen_width": Screen.screenWidth,
        "name": email,
        "merchantName": name,
        "email": email,
        "mp_lib": "restapi",
        "merchantId": merchantId,
        "orgId": orgId,
        "profileId": profileId,
        "roleId": roleId,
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
        "theme": theme,
      },
    }

    await sendMixpanelRequest(~endpoint="track", ~bodyStr=body->getMixpanelBody)
  }

  (~eventName, ~email="", ~description=None, ~section="", ~metadata=JSON.Encode.null) => {
    let section = section->LogicUtils.isNonEmptyString ? section : getUrlEndpoint()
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
  let {name, email, roleId, version} = React.useContext(
    UserInfoProvider.defaultContext,
  ).getResolvedUserInfo()

  let environment = GlobalVars.hostType->getEnvironment
  let theme = ThemeProvider.useTheme()->ThemeProvider.themeToString
  let {clientCountry, browserName, browserVersion} = HSwitchUtils.getBrowserDetails()
  let country = clientCountry.isoAlpha2->CountryUtils.getCountryCodeStringFromVariant
  let dashboardVersion = switch version {
  | UserInfoTypes.V1 => "v1"
  | V2 => "v2"
  }
  async (~path) => {
    let mixpanel_token = Window.env.mixpanelToken
    let body = {
      "event": "page_view",
      "properties": {
        "token": mixpanel_token,
        "distinct_id": email,
        "$device_id": email->String.split(":")->Array.get(1),
        "$screen_height": Screen.screenHeight,
        "$screen_width": Screen.screenWidth,
        "name": email,
        "merchantName": name,
        "email": email,
        "mp_lib": "restapi",
        "merchantId": merchantId,
        "orgId": orgId,
        "profileId": profileId,
        "roleId": roleId,
        "dashboardVersion": dashboardVersion,
        "appVersion": GlobalVars.appVersion,
        "environment": environment,
        "lang": Navigator.browserLanguage,
        "$os": Navigator.platform,
        "$browser": browserName,
        "$browser_version": browserVersion,
        "$current_url": getSanitizedUrl(),
        "mp_country_code": country,
        "theme": theme,
        "page": path,
      },
    }

    await sendMixpanelRequest(~endpoint="track", ~bodyStr=body->getMixpanelBody)
  }
}

let useSetIdentity = () => {
  let sendMixpanelRequest = useMixpanelRequest()
  let mixpanel_token = Window.env.mixpanelToken

  async (~distinctId) => {
    let name = distinctId->LogicUtils.getNameFromEmail
    let body = {
      "event": `$identify`,
      "properties": {
        "distinct_id": distinctId,
        "token": mixpanel_token,
      },
    }
    let peopleProperties = {
      "$token": mixpanel_token,
      "$distinct_id": distinctId,
      "$set": {
        "$email": distinctId,
        "$first_name": name,
      },
    }

    await sendMixpanelRequest(~endpoint="track", ~bodyStr=body->getMixpanelBody)
    await sendMixpanelRequest(~endpoint="engage", ~bodyStr=peopleProperties->getMixpanelBody)
  }
}
