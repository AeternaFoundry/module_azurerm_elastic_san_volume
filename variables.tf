variable "elastic_san_volumes" {
  description = <<EOT
Map of elastic_san_volumes, attributes below
Required:
    - name
    - size_in_gib
    - volume_group_id
Optional:
    - create_source (block):
        - source_id (required)
        - source_type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name            = string
    size_in_gib     = number
    volume_group_id = string
    create_source = optional(object({
      source_id   = string
      source_type = string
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
      for k, v in var.elastic_san_volumes : (
        can(regex("^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$", v.name))
      )
    ])
    error_message = "[from validate.ElasticSanVolumeName: must match ^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volumes : (
        !can(regex("^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$", v.name))
      )
    ])
    error_message = "[from validate.ElasticSanVolumeName: must not match ^[a-z0-9][a-z0-9_-]{1,61}[a-z0-9]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volumes : (
        v.size_in_gib >= 1 && v.size_in_gib <= 65536
      )
    ])
    error_message = "must be between 1 and 65536"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volumes : (
        v.create_source == null || ((can(regex("^(/[^/]+/[^/]+)+$", v.create_source.source_id))) || (can(regex("^(/[^/]+/[^/]+)+$", v.create_source.source_id))) || (can(regex("^(/[^/]+/[^/]+)+$", v.create_source.source_id))) || (can(regex("^(/[^/]+/[^/]+)+$", v.create_source.source_id))))
      )
    ])
    error_message = "any of: must be a valid Azure resource ID; must be a valid Azure resource ID; must be a valid Azure resource ID; must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_san_volumes : (
        v.create_source == null || (contains(["Disk", "DiskRestorePoint", "DiskSnapshot", "VolumeSnapshot"], v.create_source.source_type))
      )
    ])
    error_message = "must be one of: \"Disk\", \"DiskRestorePoint\", \"DiskSnapshot\", \"VolumeSnapshot\""
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

