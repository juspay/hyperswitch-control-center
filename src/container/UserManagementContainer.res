@react.component
let make = () => {
  open HSwitchUtils

  let url = RescriptReactRouter.useUrl()
  let {userHasAccess} = GroupACLHooks.useUserGroupACLHook()

  switch url.path->urlPath {
  // User Management modules
  | list{"users", "invite-users"} =>
    <AccessControl authorization={userHasAccess(~groupAccess=UsersManage)}>
      <InviteMember />
    </AccessControl>
  | list{"users", "create-custom-role"} =>
    <AccessControl authorization={userHasAccess(~groupAccess=UsersManage)}>
      <CreateCustomRoleV2 />
    </AccessControl>
  | list{"users", ...remainingPath} =>
    <AccessControl authorization={userHasAccess(~groupAccess=UsersView)}>
      <EntityScaffold
        entityName="UserManagement"
        remainingPath
        renderList={_ => <UserManagementLanding />}
        renderShow={(_, _) => <UserInfo />}
      />
    </AccessControl>
  | list{"unauthorized"} => <UnauthorizedPage />
  | _ => <NotFoundPage />
  }
}
