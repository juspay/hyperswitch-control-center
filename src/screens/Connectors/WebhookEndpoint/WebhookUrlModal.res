@react.component
let make = (~url, ~source: WebhookEndpointTypes.urlSource, ~connectorLabel, ~onClose) => {
  open Typography

  let downloadUrl = _ =>
    DownloadUtils.download(
      ~fileName=`${connectorLabel}_webhook_url.txt`,
      ~content=url,
      ~fileType="text/plain",
    )

  <Modal
    modalHeading="Secure Webhook URL"
    showModal=true
    setShowModal={_ => onClose()}
    closeOnOutsideClick=false
    modalClass="w-full max-w-2xl m-auto !bg-white dark:!bg-jp-gray-lightgray_background"
    childClass="p-6">
    <div className="flex flex-col gap-5">
      <div className="rounded-lg bg-nd_gray-50 p-4">
        <HelperComponents.CopyTextCustomComp
          displayValue={Some(url)}
          customTextCss={`break-all ${body.md.semibold} text-nd_gray-600`}
          customParentClass="flex items-center justify-between gap-5"
        />
      </div>
      <AlertV2Binding
        alertType=Primary
        slot={{slot: <Icon name="nd-toast-info" size=20 className="text-nd_primary_blue-450" />}}
        description={source->WebhookEndpointUtils.getPopupDescription}
      />
      <div className="flex justify-end">
        <Button
          text="Download the URL"
          leftIcon={CustomIcon(<Icon name="nd-download-down" size=16 className="text-white" />)}
          buttonType=Primary
          buttonSize=Medium
          onClick=downloadUrl
        />
      </div>
    </div>
  </Modal>
}
