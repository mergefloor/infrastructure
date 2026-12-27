# MergeFloor infrastructure

All infrastructure of [MergeFloor](https://github.com/mergefloor/mergefloor), in [OpenTofu](https://opentofu.org). Do not change it by hand.

| File | What it holds |
|---|---|
| `github.tf` | The repositories, their settings and their merge rules |
| `cloudflare.tf` | The domains of the site and of the hosted app, DNS records, and the bucket for the state |

## How a change works

1. Open a pull request. CI checks the format and the code. It has no keys.
2. After the merge, the **Apply** workflow changes the infrastructure. It also runs each week, to undo changes that someone made by hand.

The keys are in the `production` environment of this repository. Only jobs on `main` can read them.

## What OpenTofu cannot do

These steps have no API, so a person did them once: the organization, the GitHub Apps `mergefloor` and `mergefloor-gitops`, the purchase of the domain, the Cloudflare token, and the R2 plan.

## License

[FSL-1.1-ALv2](LICENSE.md). You can use and change this code, but not to offer a competing product. Each version becomes Apache 2.0 after two years.
