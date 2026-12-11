# Project Status for Spitzli Cloud

![Project Status icon](assets/icon.svg)

Publish an operator-managed status label, such as a maintenance notice, in
the project tools. Each provider instance serves its configured label after
Core checks the caller's project permission. The service reports the selected
label. It performs no workload health monitoring or automated status checks.

## Install on Greenfield Core

Use the release package for Linux x86_64. Verify the downloaded files with
`sha256sum -c SHA256SUMS` before deployment. An operator runs the provider on
the Core host, points an extension installation to the bundled
[manifest](manifest.yml), [descriptor](descriptor.bin), and loopback endpoint,
then enables the instance and grants
`example.projectstatus.v1.status.read` on the intended projects. See the
[Core extension guide](https://docs.spitzli.cloud/developers/plugins).

Set `PROVIDER_LISTEN` to a loopback address and provide `PROVIDER_TOKEN`
through the service's secret environment. Configure the matching token file
in Core. Set `status_label` in the operator settings. The optional
`PROVIDER_STATUS` environment variable sets the fallback label. The built-in
fallback is “No status configured”.

## Build from the release source

Install the [Buf CLI](https://buf.build/docs/cli/installation/) and the Rust
toolchain in `rust-toolchain.toml`, then run:

```sh
cargo build --locked --release --bin m5-project-status-provider
```

[Protobuf source](example/projectstatus/v1/project_status.proto) and
`buf.lock` define the wire contract. Rebuild the descriptor after a contract
change:

```sh
buf build --path example/projectstatus/v1/project_status.proto \
  --as-file-descriptor-set --exclude-imports --exclude-source-info -o descriptor.bin
sha256sum descriptor.bin
```

Update the manifest hash to match. The catalog descriptor named
`tabularium.json` describes release discovery. Core loads `manifest.yml`
and `descriptor.bin` for installation.
