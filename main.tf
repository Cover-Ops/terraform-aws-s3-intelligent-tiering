# CoverOps Marketplace kit: S3 Intelligent-Tiering for existing buckets.
# A lifecycle rule moves objects over 128 KB to S3 Intelligent-Tiering, which lowers the price of
# objects nobody reads (about 40% after 30 days, 68% after 90) with no retrieval fee. Optional
# Archive and Deep Archive tiers go further for data you rarely need. A bucket has one lifecycle
# configuration, so the rule is written only with replace_lifecycle_rules = true; until then the
# kit outputs what it would write. Apache 2.0.

locals {
  tags = merge(var.extra_tags, {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    CostCentre  = var.cost_centre
    ManagedBy   = "terraform"
    Kit         = "coverops/aws-s3-intelligent-tiering"
  })
  archive = var.archive_access_days != null || var.deep_archive_access_days != null

  preview = {
    rules = [
      { id = "to-intelligent-tiering", filter = "objects over 128 KB", transition = "INTELLIGENT_TIERING after ${var.transition_days} days" },
      { id = "abort-unfinished-uploads", after_days = 7 },
      { id = "delete-old-versions", noncurrent_days = var.noncurrent_version_days == 0 ? "kept" : tostring(var.noncurrent_version_days) },
    ]
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  for_each = var.replace_lifecycle_rules ? toset(var.bucket_names) : toset([])
  bucket   = each.value

  rule {
    id     = "to-intelligent-tiering"
    status = "Enabled"
    # Objects under 128 KB never tier and would only add the per-object monitoring fee.
    filter {
      object_size_greater_than = 131072
    }
    transition {
      days          = var.transition_days
      storage_class = "INTELLIGENT_TIERING"
    }
  }

  rule {
    id     = "abort-unfinished-uploads"
    status = "Enabled"
    filter {}
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  dynamic "rule" {
    for_each = var.noncurrent_version_days > 0 ? [1] : []
    content {
      id     = "delete-old-versions"
      status = "Enabled"
      filter {}
      noncurrent_version_expiration {
        noncurrent_days = var.noncurrent_version_days
      }
    }
  }
}

# Archive tiers: objects not read for this long move to tiers that need a restore before reading.
# A separate, named configuration: it does not replace anything already on the bucket.
resource "aws_s3_bucket_intelligent_tiering_configuration" "archive" {
  for_each = local.archive ? toset(var.bucket_names) : toset([])
  bucket   = each.value
  name     = "coverops-archive"
  status   = "Enabled"

  dynamic "filter" {
    for_each = var.archive_prefix == "" ? [] : [1]
    content {
      prefix = var.archive_prefix
    }
  }

  dynamic "tiering" {
    for_each = var.archive_access_days == null ? [] : [1]
    content {
      access_tier = "ARCHIVE_ACCESS"
      days        = var.archive_access_days
    }
  }

  dynamic "tiering" {
    for_each = var.deep_archive_access_days == null ? [] : [1]
    content {
      access_tier = "DEEP_ARCHIVE_ACCESS"
      days        = var.deep_archive_access_days
    }
  }
}
