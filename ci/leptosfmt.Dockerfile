# Custom Woodpecker CI image with leptosfmt preinstalled.
#
# Build:  docker build -t woodpecker-rust-leptosfmt:latest -f ci/leptosfmt.Dockerfile .
# Push:   docker push woodpecker-rust-leptosfmt:latest
# Update: bump the pin hash and re-push.
#
# Uses the same Rust digest as the other CI steps for reproducibility.
FROM rust:1.100-bookworm@sha256:49b7b30d7c9511319995d1d5f6ad7a1859588064d6d8cb67dac487c548d71d86 AS compiler
WORKDIR /build
COPY rust-toolchain.toml ./
RUN rustup show

FROM compiler AS build

# Install leptosfmt into a global cargo bin dir so the runtime layer can COPY it.
RUN cargo install leptosfmt --locked

# Reuse the installed native compiler without the formatter build cache.
FROM compiler
COPY --from=build /usr/local/cargo/bin/leptosfmt /usr/local/bin/leptosfmt
