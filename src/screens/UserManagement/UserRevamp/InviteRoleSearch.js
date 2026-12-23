import React from "react";

// Keep pointer hover from moving focus out of an active role search.
export function preserveSearchFocus(event) {
  const menu = event.target.closest?.('[data-dropdown="dropdown"]');
  const active = event.target.ownerDocument?.activeElement;
  if (menu && active?.tagName === "INPUT" && menu.contains(active)) {
    event.preventDefault();
    event.stopPropagation();
  }
}

export function RoleSearch({ children }) {
  return React.createElement(
    "div",
    {
      onPointerMoveCapture: preserveSearchFocus,
      onPointerOutCapture: preserveSearchFocus,
    },
    children,
  );
}
