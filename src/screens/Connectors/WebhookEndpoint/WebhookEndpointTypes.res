type urlSource = Created | Generated | Rotated | Cloned

type endpointState =
  | NoSecureUrl
  | AwaitingMaskedUrl
  | Secure({current: string, previous: option<string>})

type revealedUrl = {
  url: string,
  source: urlSource,
}
