variable "users" {
  description = "Users to create, keyed by unique sign-in alias."
  type = map(object({
    display_name    = string
    given_name      = string
    surname         = string
    account_enabled = optional(bool, true)
  }))
  default = {
    "corey.clark" = {
      display_name = "Corey Clark"
      given_name   = "Corey"
      surname      = "Clark"
    }
    "dania.jackson" = {
      display_name = "Dania Jackson"
      given_name   = "Dania"
      surname      = "Jackson"
    }
    "shelly.long" = {
      display_name = "Shelly Long"
      given_name   = "Shelly"
      surname      = "Long"
    }
    "britney.spears" = {
      display_name = "Britney Spears"
      given_name   = "Britney"
      surname      = "Spears"
    }
    "justin.timberlake" = {
      display_name = "Justin Timberlake"
      given_name   = "Justin"
      surname      = "Timberlake"
    }
    "paula.patton" = {
      display_name = "Paula Patton"
      given_name   = "Paula"
      surname      = "Patton"
    }
    "michael.jordan" = {
      display_name    = "Michael Jordan"
      given_name      = "Michael"
      surname         = "Jordan"
      account_enabled = false
    }
    "jason.statham" = {
      display_name    = "Jason Statham"
      given_name      = "Jason"
      surname         = "Statham"
      account_enabled = false
    }
    "steve.rogers" = {
      display_name = "Steve Rogers"
      given_name   = "Steve"
      surname      = "Rogers"
    }
    "tony.stark" = {
      display_name = "Tony Stark"
      given_name   = "Tony"
      surname      = "Stark"
    }
    "marcus.hall" = {
      display_name = "Marcus Hall"
      given_name   = "Marcus"
      surname      = "Hall"
    }
    "desirae.jackson" = {
      display_name = "Desirae Jackson"
      given_name   = "Desirae"
      surname      = "Jackson"
    }
  }
}

variable "provision_users" {
  description = "Set true to create these users; false removes them on apply."
  type        = bool
  default     = false
}

locals {
  managed_users = var.provision_users ? var.users : {}
}

resource "random_password" "initial" {
  for_each = local.managed_users

  length           = 24
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
  min_upper        = 1
  override_special = "!#%*+-_"
}

resource "azuread_user" "user" {
  for_each = local.managed_users

  user_principal_name   = "${each.key}@${var.tenant_domain}"
  display_name          = each.value.display_name
  mail_nickname         = each.key
  given_name            = each.value.given_name
  surname               = each.value.surname
  password              = random_password.initial[each.key].result
  force_password_change = true
  account_enabled       = each.value.account_enabled
}

output "initial_passwords" {
  description = "Generated initial passwords. Distribute securely; these values are stored in Terraform state."
  value       = { for alias, password in random_password.initial : alias => password.result }
  sensitive   = true
}

output "created_user_principal_names" {
  description = "Sign-in names of the created users."
  value       = { for alias, user in azuread_user.user : alias => user.user_principal_name }
}
