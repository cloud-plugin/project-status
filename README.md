# Project Status sample provider and manifest for Spitzli Cloud

![Plugin icon](assets/icon.svg)

> Greenfield example with a pinned Protobuf descriptor and project-scoped read. Local Core tests and the example SDK bundle cover the current extension contract. A catalog release is pending.

This repository contains the standalone provider source for Spitzli Cloud Greenfield. The workspace pins the shared Provider SDK to a Git revision.

```sh
cargo build --locked --workspace
```

See the [Spitzli Cloud documentation](https://docs.spitzli.cloud/) for the Core runtime and plugin configuration.

The [manifest](manifest.yml), [pinned descriptor](descriptor.bin), and [Protobuf source](example/projectstatus/v1/project_status.proto) accompany the provider.


## Core Protobuf dependency

This plugin pins the public `buf.build/spitzli/cloud` schema with `buf.yaml`
and `buf.lock`. The plugin descriptor contains only the plugin contract.
The [Buf CLI](https://buf.build/docs/cli/installation/) resolves the locked
schemas for Rust code generation and descriptor checks during development.


```sh
buf build --path example/projectstatus/v1/project_status.proto \
  --as-file-descriptor-set --exclude-imports --exclude-source-info -o descriptor.bin
sha256sum descriptor.bin
```

Record the resulting checksum in `manifest.yml` when the descriptor changes.
