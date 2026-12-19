# Retire the earlier standalone lab groups and memberships without deleting
# any objects that might still exist in an older state.
removed {
  from = azuread_group_member.jordan

  lifecycle {
    destroy = false
  }
}

removed {
  from = azuread_group.lab

  lifecycle {
    destroy = false
  }
}

resource "azuread_group" "team" {
  for_each = {
    sales  = "Area813 sales"
    devops = "DevOps"
    it     = "IT"
  }

  display_name     = each.value
  security_enabled = true
}

locals {
  team_by_alias = {
    "steve.rogers"      = "sales"
    "tony.stark"        = "sales"
    "marcus.hall"       = "sales"
    "paula.patton"      = "devops"
    "justin.timberlake" = "devops"
    "shelly.long"       = "devops"
    "desirae.jackson"   = "it"
    "britney.spears"    = "it"
  }
}

resource "azuread_group_member" "team" {
  for_each = {
    for alias, team in local.team_by_alias : alias => team
    if contains(keys(local.managed_users), alias)
  }

  group_object_id  = azuread_group.team[each.value].object_id
  member_object_id = azuread_user.user[each.key].object_id
}
