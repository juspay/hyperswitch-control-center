@react.component
let make = () => {
  let tabList: array<Tabs.tab> = [
    {
      title: "Users",
      renderContent: () => <ListUsers />,
    },
    {
      title: "Roles",
      renderContent: () => <ListRolesV2 />,
    },
  ]

  <div className="flex flex-col">
    <div className="flex justify-between items-center">
      <PageUtils.PageHeading title={"Team management"} />
    </div>
    <div className="relative">
      <Tabs tabs=tabList />
    </div>
  </div>
}
