# Ultimate Mac — Directory Structure & Configuration

## 1. Purpose

This document describes the directory structure of Ultimate Mac, the relationship between the GitHub repository and the installed system, and the configuration files currently used by the installer.

Ultimate Mac is designed as a modular utility manager. Its repository contains the installer, shared functions, configuration files and preinstalled utilities.

**Current implementation note:** The configuration files currently contain settings used by the installer, rather than the complete configuration of the Ultimate Mac system itself. This will be expanded and reorganized in the future.

## 2. Repository and installation structure

### 2.1 GitHub repository

The repository contains the files required to install and operate Ultimate Mac.

Known directory structure:

```text
Ultimate Mac/
├── installers/
│   └── bootstrap.sh
├── .ultimatemac/
│   ├── paths
│   └── variables
├── functions/
│   ├── logging/
│   ├── menus/
│   ├── permissions/
│   └── system/
└── utilities/
    ├── Guardiano MenuBar.app
    ├── iCloud Fixer.app
    └── UMVE/
        └── Compressor/
```

The structure above identifies the currently known components; individual files and additional subdirectories are documented separately as the repository evolves.

### 2.2 Installed system

The installation directory is:

```text
/Library/Application Support/Ultimate Mac/
```

The installer creates and uses directories within this location.

Known installed paths include:

```text
Ultimate Mac/
├── logs/
├── utilities/
└── [other downloaded repository files]
```

Temporary installer files are stored separately:

```text
/tmp/UltimateMacInstaller/
├── installer.log
└── [temporary installer files]
```

The installation state file is located at:

```text
/tmp/ultimatemac.install.state
```

### 2.3 Repository-to-installation relationship

During installation:

- Repository files, including shared functions and `.ultimatemac` configuration files, are downloaded locally.
- Preinstalled utilities are downloaded as part of the installation.
- Other utilities available through the Store are downloaded separately when selected by the user.

This allows the core system to be installed independently of optional Store utilities.

## 3. Configuration files

Configuration files are stored in the repository under:

```text
.ultimatemac/
├── paths
└── variables
```

Both files are downloaded locally during installation.

Their current purpose is primarily to provide configuration values to the installer.

### 3.1 `paths`

**Purpose:** Defines filesystem locations used by the installer.

Current contents:

```bash
ULTIMATE_MAC_DIR="/Library/Application Support/Ultimate Mac"
LOG_DIR="$ULTIMATE_MAC_DIR/logs"
PERM_LOG_FILE="$LOG_DIR/ultimatemac.log"
UTILITIES="$ULTIMATE_MAC_DIR/utilities"
TEMP_DIR="/tmp/UltimateMacInstaller"
TEMP_LOG_FILE="$TEMP_DIR/installer.log"
LOG_FILE="$TEMP_LOG_FILE"
STATE_FILE="/tmp/ultimatemac.install.state"
```

| Variable | Purpose |
|---|---|
| `ULTIMATE_MAC_DIR` | Main Ultimate Mac installation directory |
| `LOG_DIR` | Permanent log directory |
| `PERM_LOG_FILE` | Permanent log file |
| `UTILITIES` | Installed utilities directory |
| `TEMP_DIR` | Temporary installer directory |
| `TEMP_LOG_FILE` | Temporary installer log |
| `LOG_FILE` | Current log destination, initially the temporary log |
| `STATE_FILE` | Installer state file |

### 3.2 `variables`

**Purpose:** Defines general installer settings and configuration values.

Current contents:

```bash
VERSION="0.1"
MIN_MACOS="10.15"
LOG_FILE="/Library/Application Support/Ultimate Mac/logs/ultimatemac.log"
BALANCED_LOG_SIZE=10485760
MAX_LOG_SIZE=$BALANCED_LOG_SIZE
POWERUSER_LOG_SIZE=52428800
LOWSTORAGE_LOG_SIZE=2097152
INTERNET_ENDPOINTS=(
    "https://apple.com"
    "https://cloudflare.com"
    "https://google.com"
    "https://microsoft.com"
)
INSTALL_STATE="NOT_STARTED"
```

| Variable | Value | Purpose |
|---|---|---|
| `VERSION` | `0.1` | Current installer version |
| `MIN_MACOS` | `10.15` | Minimum supported macOS version |
| `LOG_FILE` | Permanent log path | Default log destination defined here |
| `BALANCED_LOG_SIZE` | `10485760` | Balanced logging limit (10 MiB) |
| `MAX_LOG_SIZE` | `$BALANCED_LOG_SIZE` | Default maximum log size |
| `POWERUSER_LOG_SIZE` | `52428800` | Power User logging limit (50 MiB) |
| `LOWSTORAGE_LOG_SIZE` | `2097152` | Low Storage logging limit (2 MiB) |
| `INTERNET_ENDPOINTS` | Four URLs | Endpoints used for internet connectivity checks |
| `INSTALL_STATE` | `NOT_STARTED` | Initial installer state |

### 3.3 Configuration considerations

**Duplicate `LOG_FILE` definition**

Both configuration files define `LOG_FILE`, but with different destinations:

- `paths` assigns the temporary installer log.
- `variables` assigns the permanent Ultimate Mac log.

The effective value depends on the order in which the configuration assignments are applied. The intended distinction between temporary and permanent logging should be preserved when this is reorganized.

**Installer-specific configuration**

At present, these files are primarily installer configuration. They do not yet represent all settings required by the installed Ultimate Mac system.

Future versions should expand the configuration system to support the actual system, utilities and modules.

## 4. Installation requirements

The repository README currently specifies:

- A Mac running macOS 10.15 Catalina or newer.
- An internet connection for initial installation.
- An internet connection when downloading utilities or modules from the Store.

Other functionality is intended to work offline unless a particular feature explicitly requires an internet connection.

## 5. Installation command

The current command documented in the repository README is:

```bash
wget -qO /tmp/bootstrap.sh https://raw.githubusercontent.com/louis-a11y/ultimate-mac/refs/heads/main/installers/bootstrap.sh && chmod +x /tmp/bootstrap.sh && /tmp/bootstrap.sh
```

The command downloads the bootstrap script to `/tmp`, makes it executable and runs it.

The bootstrap script then handles the next installation stage.

## 6. Future development

Planned improvements include:

- Expanding configuration files beyond installer-specific settings.
- Defining the actual Ultimate Mac system configuration.
- Establishing clearer separation between installer, system, utility and module settings.
- Resolving duplicate or conflicting configuration assignments.
- Documenting all installed files and their responsibilities.
- Ensuring configuration changes remain compatible with updates and modular installation.

## 7. Maintenance

Whenever a directory, configuration file, variable or installation path changes, this document should be updated.

The repository structure and installed structure should always be documented separately to avoid confusion between files stored on GitHub, files downloaded during installation and files created locally at runtime.
