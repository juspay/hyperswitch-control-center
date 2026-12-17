open Typography
open LogicUtils

module InvitationRow = {
  @react.component
  let make = (~invite: PreLoginTypes.invitationResponseType, ~isAccepted, ~onAccept) => {
    let hasEntityName = invite.entityName->isNonEmptyString

    <div
      className="flex items-center justify-between gap-4 px-4 py-3 border-b border-nd_gray-150 last:border-b-0">
      <div className="flex items-center gap-3 min-w-0">
        <div
          className={`${body.sm.semibold} bg-nd_primary_blue-50 text-nd_primary_blue-600 shrink-0 w-9 h-9 rounded-lg flex items-center justify-center`}>
          {(invite.entityType :> string)->String.charAt(0)->React.string}
        </div>
        <div className="flex flex-col gap-1 min-w-0">
          <RenderIf condition={hasEntityName}>
            <p className={`${body.md.semibold} text-nd_gray-800 break-words`}>
              {invite.entityName->React.string}
            </p>
            <p className={`${body.sm.regular} text-nd_gray-500 break-all`}>
              {invite.entityId->React.string}
            </p>
          </RenderIf>
          <RenderIf condition={!hasEntityName}>
            <p className={`${body.md.semibold} text-nd_gray-800 break-all`}>
              {invite.entityId->React.string}
            </p>
          </RenderIf>
          <span
            className={`${body.xs.medium} w-fit px-2 py-0.5 rounded-md bg-nd_gray-50 text-nd_gray-600 break-all`}>
            {invite.roleId->snakeToTitle->React.string}
          </span>
        </div>
      </div>
      <RenderIf condition={isAccepted}>
        <div
          className={`${body.sm.medium} flex items-center gap-1 shrink-0 text-green-accepted_green_800`}>
          <Icon name="green-tick-without-background" />
          {"Accepted"->React.string}
        </div>
      </RenderIf>
      <RenderIf condition={!isAccepted}>
        <div className="shrink-0">
          <Button
            text="Accept"
            buttonType={Secondary}
            buttonSize={Small}
            customButtonStyle="!w-fit !h-9 !px-4"
            onClick={_ => onAccept()}
          />
        </div>
      </RenderIf>
    </div>
  }
}
