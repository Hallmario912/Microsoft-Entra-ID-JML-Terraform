variable "tenant_domain" {
  type = string
}

# Retire the standalone identity from the earlier lab without deleting it
# if it is still managed by an existing Terraform state.
removed {
  from = azuread_user.jordan

  lifecycle {
    destroy = false
  }
}

removed {
  from = random_password.jordan

  lifecycle {
    destroy = false
  }
}
