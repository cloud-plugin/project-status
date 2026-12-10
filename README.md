# Project Status sample provider and manifest for Spitzli Cloud

This repository contains the standalone provider source for Spitzli Cloud Greenfield. The workspace pins the shared Provider SDK to a Git revision.

```sh
cargo build --locked --workspace
```

See the [Spitzli Cloud documentation](https://docs.spitzli.cloud/) for the Core runtime and plugin configuration.

The [manifest](manifest.yml), [pinned descriptor](descriptor.bin), and [Protobuf source](example/projectstatus/v1/project_status.proto) accompany the provider.
