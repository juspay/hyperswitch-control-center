@react.component
let make = (~value: string, ~setValue: (string => string) => unit, ~hasError: bool=false) => {
  <div className="flex justify-center">
    <OTPInputBinding value onChange={str => setValue(_ => str)} error=hasError length=6 />
  </div>
}
