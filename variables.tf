variable "project" {
  description = "Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "Use 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Which environment this is: production, staging or development."
  type        = string
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Use production, staging or development."
  }
}

variable "owner" {
  description = "Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre or budget line for the CostCentre tag, e.g. engineering."
  type        = string
  default     = "engineering"
}

variable "bucket_names" {
  description = "Existing buckets to tier, e.g. [\"acme-uploads\"]."
  type        = list(string)
  validation {
    condition     = length(var.bucket_names) > 0
    error_message = "Name at least one bucket."
  }
}

variable "replace_lifecycle_rules" {
  description = "Write the lifecycle rules to the buckets. This REPLACES any lifecycle rules they already have. false only outputs the preview."
  type        = bool
  default     = false
}

variable "transition_days" {
  description = "Move objects to Intelligent-Tiering this many days after they are created. 0 moves them at once."
  type        = number
  default     = 0
  validation {
    condition     = var.transition_days >= 0
    error_message = "Use 0 or more days."
  }
}

variable "noncurrent_version_days" {
  description = "On versioned buckets, delete old versions this many days after they were replaced. 0 keeps them."
  type        = number
  default     = 0
  validation {
    condition     = var.noncurrent_version_days >= 0
    error_message = "Use 0 or more days."
  }
}

variable "archive_access_days" {
  description = "Move objects not read for this many days (90-730) to the Archive Access tier, which needs a restore (3-5 hours) before reading. null leaves it off."
  type        = number
  default     = null
  validation {
    condition     = var.archive_access_days == null ? true : var.archive_access_days >= 90 && var.archive_access_days <= 730
    error_message = "Use 90 to 730 days, or null."
  }
}

variable "deep_archive_access_days" {
  description = "Move objects not read for this many days (180-730) to the Deep Archive Access tier (restore up to 12 hours). null leaves it off."
  type        = number
  default     = null
  validation {
    condition     = var.deep_archive_access_days == null ? true : var.deep_archive_access_days >= 180 && var.deep_archive_access_days <= 730
    error_message = "Use 180 to 730 days, or null."
  }
}

variable "archive_prefix" {
  description = "Only objects under this prefix may go to the archive tiers, e.g. \"backups/\". \"\" means the whole bucket."
  type        = string
  default     = ""
}

variable "extra_tags" {
  description = "More tags for the tags output (lifecycle and tiering configurations take no tags)."
  type        = map(string)
  default     = {}
}
