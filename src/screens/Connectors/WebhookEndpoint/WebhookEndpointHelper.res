open Typography

module UrlText = {
  @react.component
  let make = (~url, ~label=?) =>
    <div className="flex flex-col md:flex-row gap-1 md:gap-4">
      {label->LogicUtils.mapOptionOrDefault(React.null, label =>
        <span className={`w-20 shrink-0 ${body.md.medium} text-nd_gray-500`}>
          {label->React.string}
        </span>
      )}
      <span className={`${body.lg.semibold} text-grey-700 opacity-70 break-all`}>
        {url->React.string}
      </span>
    </div>
}
