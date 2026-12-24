# NEXUS App Manager

NEXUS App Manager 0.1.0 includes a command-line backend named `nexus-apps` and a basic SDL2 interface named `nexus-app-manager-ui`, accessible from the NEXUS launcher tile **Aplikacje**.

## Current capabilities

- Read multiple HTTPS JSON package indexes.
- Add and remove user-defined NEXUS-format indexes.
- Refresh and validate indexes.
- Search packages across enabled indexes.
- Download `.nexus` archives and verify the archive SHA-256 from the index.
- Validate the package manifest and every payload file hash.
- Reject absolute paths, parent traversal, symbolic links, hard links, device nodes and unexpected archive members.
- Install applications only below `/userdata/apps/<id>`.
- List, run and remove installed applications.
- Replace an existing app directory atomically, retaining the old directory until the new payload is in place.

The manager does not modify the base root filesystem, kernel, bootloader or system libraries. The GUI currently lists and installs packages; adding a new custom index is done with the CLI.

## Commands

```sh
nexus-apps --version
nexus-apps repo list
nexus-apps repo refresh
nexus-apps repo add community "Community NEXUS Index" https://example.org/nexus/index.json
nexus-apps repo remove community
nexus-apps search game
nexus-apps install package-id
nexus-apps list
nexus-apps run package-id
nexus-apps remove-app package-id
```

The official index is:
`https://raw.githubusercontent.com/solaris156/nexus-os/main/repository/index.json`

It is intentionally empty until the project publishes packages that have been built and tested for the target device. The separate `configs/repositories.json` is a discovery/reference catalog; its entries are not all installable package feeds.

## NEXUS index schema

An index is UTF-8 JSON with `schema_version: 1` and a `packages` array. Every package record contains:

- `id`: unique lowercase package identifier.
- `name`, `version`, `description`.
- `arch`: `aarch64` or `all`.
- `url`: HTTPS URL to a `.nexus` archive.
- `sha256`: 64-character SHA-256 digest of the complete archive.
- `entrypoint`: relative path to the executable inside the app payload.
- Optional `categories` array.

Example:

```json
{
  "schema_version": 1,
  "packages": [
    {
      "id": "sample-tool",
      "name": "Sample Tool",
      "version": "1.0.0",
      "arch": "aarch64",
      "description": "Example application",
      "url": "https://downloads.example.org/sample-tool-1.0.0.nexus",
      "sha256": "REPLACE_WITH_64_HEX_CHARACTERS",
      "entrypoint": "bin/sample-tool",
      "categories": ["utilities"]
    }
  ]
}
```

## .nexus archive format

A `.nexus` file is a gzip-compressed tar archive containing exactly one `manifest.json` and a `payload/` directory.

```text
sample-tool.nexus
├── manifest.json
└── payload/
    └── bin/
        └── sample-tool
```

Manifest example:

```json
{
  "id": "sample-tool",
  "name": "Sample Tool",
  "version": "1.0.0",
  "entrypoint": "bin/sample-tool",
  "files": {
    "bin/sample-tool": "SHA256_OF_THE_EXECUTABLE"
  }
}
```

Every regular file below `payload/` must appear in `files`, with its SHA-256 digest. The entrypoint must be listed. The package index and manifest identifiers, versions and entrypoint must match.

## Building a package

Use the host-side packager to create the archive and print the index record:

```sh
python3 scripts/make-nexus-package.py \\
  --id sample-tool --name "Sample Tool" --version 1.0.0 \\
  --description "Example application" --arch aarch64 \\
  --entrypoint bin/sample-tool --payload-dir ./sample-payload \\
  --url https://downloads.example.org/sample-tool-1.0.0.nexus \\
  --output ./dist/sample-tool-1.0.0.nexus
```

Upload the generated archive to the HTTPS URL, then add the printed record to the `packages` array in the package index. Do not publish a package until it has been built for the target ABI and tested on the device.

## Trust and security limitations

- HTTPS and SHA-256 protect transport and detect archive mismatch, but an unsigned index is not a cryptographic publisher identity. A compromised index could replace both URL and digest.
- Signature verification and key management are not implemented in version 0.1.0. Do not treat community indexes as trusted merely because they use HTTPS.
- The manager only accepts the NEXUS JSON index format today. PortMaster, muOS, KNULLI, ROCKNIX and Batocera are catalogued as upstream/reference sources; their native package formats are not yet imported.
- Applications execute with the permissions of the user launching them. Do not install packages from sources you do not trust. A restricted application user and graphical permission model remain future work.
- Package installation requires sufficient free space on the writable `NEXUSDATA` partition.
- The official index currently contains no packages. The graphical screen is a basic first version; category filtering, package details, adding repositories from the UI and external-source adapters remain future work.

## Storage

- Installed apps: `/userdata/apps/<id>/`
- Repository configuration: `/userdata/system/nexus/repositories.json`
- Installed manifest: `/userdata/apps/<id>/.nexus-manifest.json`

For host-side tests, `NEXUS_DATA_ROOT=/tmp/nexus-test-data` redirects persistent storage to a temporary directory.


## Powiązanie z katalogiem źródeł

`configs/repositories.json` zawiera źródła projektów i ich sposób integracji. `configs/software-matrix.json` opisuje status poszczególnych programów na RG40XX H. Żaden z tych plików nie jest indeksem instalacyjnym. Interfejs App Manager 0.1.0 nie przegląda jeszcze macierzy ani nie instaluje bezpośrednio projektów z tych źródeł; do instalacji nadal potrzebny jest indeks HTTPS w formacie NEXUS i przygotowana paczka `.nexus`. Zobacz [SOFTWARE_MATRIX.md](SOFTWARE_MATRIX.md).
