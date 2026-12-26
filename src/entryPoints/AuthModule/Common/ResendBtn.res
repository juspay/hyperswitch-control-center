open Typography

@react.component
let make = (~callBackFun) => {
  let (seconds, setSeconds) = React.useState(_ => 30)

  let isDisabled = seconds > 0

  let resendOTP = () => {
    callBackFun()
    setSeconds(_ => 30)
  }

  React.useEffect(() => {
    let intervalId = setInterval(() => setSeconds(p => p > 0 ? p - 1 : p), 1000)
    let cleanup = () => {
      clearInterval(intervalId)
    }
    Some(cleanup)
  }, [])

  <p className={`${body.md.regular} text-nd_gray-500 w-full text-center`}>
    {"Didn't receive the mail? "->React.string}
    <span
      className={isDisabled
        ? `${body.md.semibold} text-primary opacity-50 cursor-not-allowed`
        : `${body.md.semibold} text-primary cursor-pointer`}
      onClick={_ => {
        if !isDisabled {
          resendOTP()
        }
      }}>
      {"Send Again"->React.string}
    </span>
    <RenderIf condition={isDisabled}> {` (${seconds->Int.toString}s)`->React.string} </RenderIf>
  </p>
}
