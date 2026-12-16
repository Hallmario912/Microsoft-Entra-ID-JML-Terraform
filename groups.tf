resource "azuread_group" "lab" {
  for_each = {
    support    = "P18-Support"
    operations = "P18-Operations"
    licensing  = "P18-License-Ready"
  }

  display_name     = each.value
  security_enabled = true
}

resource "azuread_group_member" "jordan" {
  for_each = toset([])

  group_object_id  = azuread_group.lab[each.key].object_id
  member_object_id = azuread_user.jordan.object_id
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
