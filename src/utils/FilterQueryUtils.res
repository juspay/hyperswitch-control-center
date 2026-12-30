open LogicUtils

// Filters use browser wall-clock time; existing entry timestamps must not be converted again.
let formatFilterTime = (~convertToLocal=true, value) =>
  convertToLocal && value->isNonEmptyString ? value->dateFormat("YYYY-MM-DDTHH:mm:ss[Z]") : value

let buildQueryStringFromFilters = (~filterValueJson: Dict.t<JSON.t>, ~convertToLocal=true) => {
  let queryParts = []
  let formatTime = value => value->formatFilterTime(~convertToLocal)

  filterValueJson
  ->Dict.toArray
  ->Array.forEach(((key, value)) => {
    let (apiKey, formatValue) = switch key {
    | "startTime" => ("start_time", formatTime)
    | "endTime" => ("end_time", formatTime)
    | _ => (key, v => v)
    }

    switch value->JSON.Classify.classify {
    | String(str) =>
      if str->isNonEmptyString {
        queryParts->Array.push(`${apiKey}=${str->formatValue}`)
      }
    | Number(num) => queryParts->Array.push(`${apiKey}=${num->Float.toString}`)
    | Array(arr) => {
        let arrayValues = arr->Array.map(item => item->getStringFromJson(""))->Array.joinWith(",")
        if arrayValues->isNonEmptyString {
          queryParts->Array.push(`${apiKey}=${arrayValues}`)
        }
      }
    | Bool(bool) => queryParts->Array.push(`${apiKey}=${bool->getStringFromBool}`)
    | _ => ()
    }
  })

  queryParts->Array.joinWith("&")
}
