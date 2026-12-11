# S3 Intelligent-Tiering

A CoverOps Marketplace kit. Most S3 data is written once and rarely read, yet stays in S3 Standard. **S3 Intelligent-Tiering** moves each object to a cheaper tier when nobody reads it (about 40% off after 30 days, 68% off after 90) and back when someone does, with **no retrieval fee**. This kit adds a lifecycle rule that moves objects over 128 KB there, and optionally the Archive tiers for data you rarely need. Nothing changes on your buckets until you switch it on. Terraform ≥ 1.6 or OpenTofu ≥ 1.6, AWS provider 6.x. Apache 2.0.

> Status: **v0.1.0, tested on 2026-12-11**: applied, re-planned with no changes and destroyed on a sandbox AWS account (ap-south-1), nothing left behind. Run `terraform plan` before you apply it to your account.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| `lifecycle_preview` output (always) | See the rules before they replace anything | Free |
| Lifecycle configuration per bucket, only with `replace_lifecycle_rules = true`: objects > 128 KB to Intelligent-Tiering, unfinished uploads removed after 7 days, old versions deleted (optional) | Cheaper storage with no retrieval fee | Free; transitions US$0.01 per 1,000 objects once |
| Intelligent-Tiering archive configuration per bucket, only if you set `archive_access_days` or `deep_archive_access_days` | Deeper savings for data you rarely read | Free |

**Estimated monthly cost: ₹0** (estimate, at AWS list prices). Intelligent-Tiering charges a monitoring fee of US$0.0025 per 1,000 objects a month (objects over 128 KB only). The saving: 1 TB in S3 Standard in Mumbai is about US$25 a month; after 90 days unread about US$8.

## Mandatory tags
Lifecycle and tiering configurations take no tags; the kit's `tags` output is `Project`, `Environment`, `Owner`, `CostCentre`, `ManagedBy` and `Kit`.

## Before you apply
1. Apply with `replace_lifecycle_rules = false` (the default) and read `terraform output lifecycle_preview`.
2. **A bucket has one lifecycle configuration: the kit replaces any rules already there** (for example from `aws-s3-lifecycle`, or expiry rules you set by hand). Check with `aws s3api get-bucket-lifecycle-configuration --bucket <name>`; if there are rules, add their equivalent elsewhere or leave that bucket out.
3. **The Archive tiers are not instant**: an object there needs a restore (3–5 hours, Deep Archive up to 12 hours) before it can be read. Use them only for backups and exports, scoped with `archive_prefix`.
4. Set `replace_lifecycle_rules = true` and apply again.

## Use

```hcl
module "s3_tiering" {
  source = "github.com/Cover-Ops/terraform-aws-s3-intelligent-tiering?ref=v0.1.0"

  project                 = "acme"
  environment             = "production"
  owner                   = "platform@acme.example"
  bucket_names            = ["acme-uploads"]
  replace_lifecycle_rules = true # after checking the preview
}
```

Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project` | Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens). | required |
| `environment` | Which environment this is: production, staging or development. | required |
| `owner` | Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag. | required |
| `cost_centre` | Cost centre or budget line for the CostCentre tag, e.g. engineering. | `engineering` |
| `bucket_names` | Existing buckets to tier, e.g. ["acme-uploads"]. | required |
| `replace_lifecycle_rules` | Write the lifecycle rules to the buckets. This REPLACES any lifecycle rules they already have. false only outputs the preview. | `false` |
| `transition_days` | Move objects to Intelligent-Tiering this many days after they are created. 0 moves them at once. | `0` |
| `noncurrent_version_days` | On versioned buckets, delete old versions this many days after they were replaced. 0 keeps them. | `0` |
| `archive_access_days` | Move objects not read for this many days (90-730) to the Archive Access tier, which needs a restore (3-5 hours) before reading. null leaves it off. | `null` |
| `deep_archive_access_days` | Move objects not read for this many days (180-730) to the Deep Archive Access tier (restore up to 12 hours). null leaves it off. | `null` |
| `archive_prefix` | Only objects under this prefix may go to the archive tiers, e.g. "backups/". "" means the whole bucket. | `` |
| `extra_tags` | More tags for the tags output (lifecycle and tiering configurations take no tags). | `{}` |

## Outputs
`tags`, `lifecycle_preview`, `managed_buckets`.

## Before you destroy
Destroy **deletes the buckets' lifecycle configuration** (all rules, including any you added later outside Terraform) and the archive configuration. Objects already in Intelligent-Tiering stay there; objects in the Archive tiers stay archived until restored.

## Good to know
- Objects smaller than 128 KB stay in their current class: Intelligent-Tiering would not lower their price.
- Objects stored less than 30 days in Intelligent-Tiering are billed for 30 days. Skip buckets of short-lived files.

## Support
Open an issue on GitHub. Want Coverops engineers to apply it for you? See the setup service on marketplace.coverops.dev.
