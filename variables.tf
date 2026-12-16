variable "search_services" {
  description = <<EOT
Map of search_services, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku
Optional:
    - allowed_ips
    - authentication_failure_mode
    - customer_managed_key_enforcement_enabled
    - hosting_mode
    - local_authentication_enabled
    - network_rule_bypass_option
    - partition_count
    - public_network_access_enabled
    - replica_count
    - semantic_search_sku
    - tags
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                                 = string
    name                                     = string
    resource_group_name                      = string
    sku                                      = string
    allowed_ips                              = optional(set(string))
    authentication_failure_mode              = optional(string)
    customer_managed_key_enforcement_enabled = optional(bool)
    hosting_mode                             = optional(string)
    local_authentication_enabled             = optional(bool)
    network_rule_bypass_option               = optional(string)
    partition_count                          = optional(number)
    public_network_access_enabled            = optional(bool)
    replica_count                            = optional(number)
    semantic_search_sku                      = optional(string)
    tags                                     = optional(map(string))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        contains(["basic", "free", "standard", "standard3", "standard2", "storage_optimized_l1", "storage_optimized_l2"], v.sku)
      )
    ])
    error_message = "must be one of: \"basic\", \"free\", \"standard\", \"standard3\", \"standard2\", \"storage_optimized_l1\", \"storage_optimized_l2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.replica_count == null || (v.replica_count >= 1 && v.replica_count <= 12)
      )
    ])
    error_message = "must be between 1 and 12"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.partition_count == null || (contains([1, 2, 3, 4, 6, 12], v.partition_count))
      )
    ])
    error_message = "must be one of: 1, 2, 3, 4, 6, 12"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.authentication_failure_mode == null || (contains(["http401WithBearerChallenge", "http403"], v.authentication_failure_mode))
      )
    ])
    error_message = "must be one of: \"http401WithBearerChallenge\", \"http403\""
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.hosting_mode == null || (contains([for v in ["Default", "HighDensity"] : lower(v)], lower(v.hosting_mode)))
      )
    ])
    error_message = "must be one of: \"Default\", \"HighDensity\""
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.semantic_search_sku == null || (contains(["free", "standard"], v.semantic_search_sku))
      )
    ])
    error_message = "must be one of: \"free\", \"standard\""
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.network_rule_bypass_option == null || (contains(["AzureServices", "None"], v.network_rule_bypass_option))
      )
    ])
    error_message = "must be one of: \"AzureServices\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.search_services : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

