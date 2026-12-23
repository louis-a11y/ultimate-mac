# Ultimate Mac — System Functions
**Technical Documentation**

- **Project:** Ultimate Mac
- **Category:** System
- **Version:** 0.1
- **Language:** Bash
- **Platform:** macOS
- **Status:** Initial implementation

---

## 1. Purpose

The System category provides reusable functions for performing general system-level file operations used by Ultimate Mac.

Its current implementation focuses on file management, including creating, reading, editing, and deleting files.

These functions are intended to be used by the installer, utilities, configuration interfaces, and other automated workflows.

### Design principles

1. **Controlled file operations.** File modifications should follow explicit rules.
2. **No accidental overwrites.** Existing files should not be replaced without an intentional operation.
3. **Input validation.** File paths and operation arguments should be checked before use.
4. **Minimal side effects.** Operations should modify only their intended targets.
5. **Permission awareness.** File operations must respect the permissions available to the current process.
6. **Reusable interfaces.** Functions should be usable by other Ultimate Mac components.
7. **Failure reporting.** Operations must report failures through their return statuses.

## 2. File inventory

The System category currently contains one public function.

| File | Public function | Purpose |
|---|---|---|
| `filemanager.sh` | `filemanager` | Performs basic file-management operations |

The file defines a function and should be loaded with `source` rather than executed as a standalone program.

## 3. Standard exit-code convention

The `filemanager` function uses return statuses to communicate the result of its operations.

| Exit code | Meaning |
|---:|---|
| `0` | Operation completed successfully |
| `1` | Operation failed |
| `2` | Invalid arguments or unsupported operation |

**Important:** The exact result also depends on the underlying filesystem commands. Callers should not assume an operation succeeded merely because it was attempted.

## 4. Function reference

### 4.1 `filemanager`

**File:** `filemanager.sh`

**Description:**

Provides a command-based interface for performing file-management operations.

The current implementation supports:

- Displaying usage information.
- Creating files.
- Reading files.
- Editing configuration-style files.
- Deleting files with confirmation.

**Supported commands:**

| Command | Syntax | Purpose |
|---|---|---|
| `help` | `filemanager help` | Displays usage information |
| `create` | `filemanager create <file>` | Creates an empty file |
| `read` | `filemanager read <file>` | Displays file contents |
| `edit` | `filemanager edit <file> <key> <value>` | Updates a configuration entry |
| `delete` | `filemanager delete <file> [yes\|no]` | Deletes a file |

The `--help` and `-h` options also display usage information.

---

### 4.2 `create`

**Syntax:**

```bash
filemanager create <file>
```

**Description:**

Creates an empty file at the specified path.

The implementation uses restrictive file-creation settings and prevents accidental overwriting of an existing file.

**Example:**

```bash
filemanager create "$STATE_FILE"
```

**Behavior:**

- Creates a new empty file.
- Does not overwrite an existing file.
- Uses a restrictive `umask` of `077`.
- Uses shell noclobber protection during creation.

**Limitations:**

- Parent directories must already exist.
- Existing files cannot be replaced using this command.
- The resulting permissions are subject to the creation environment and filesystem behavior.

---

### 4.3 `read`

**Syntax:**

```bash
filemanager read <file>
```

**Description:**

Displays the contents of a specified regular file.

**Example:**

```bash
filemanager read "$STATE_FILE"
```

**Validation:**

- The target must be a regular file.
- The file must be readable by the current process.

**Limitations:**

- Directories are not supported.
- The function does not modify the file.
- The function does not currently provide pagination or selective reading.

---

### 4.4 `edit`

**Syntax:**

```bash
filemanager edit <file> <key> <value>
```

**Description:**

Updates a configuration entry in a file using a `KEY=VALUE` format.

The current implementation uses `awk` to process the file and update the specified key.

**Arguments:**

| Argument | Description |
|---|---|
| `file` | Configuration file to modify |
| `key` | Configuration key to update |
| `value` | New value assigned to the key |

**Example:**

```bash
filemanager edit "$CONFIG_FILE" "LOG_LEVEL" "DEBUG"
```

**Current behavior:**

- Updates the first matching key.
- Removes duplicate entries for that key.
- Preserves unrelated configuration entries.
- Rejects invalid key syntax.
- Rejects values containing newlines.
- Uses a temporary file during modification.
- Preserves the original file's permission mode using macOS `stat`.
- Replaces the original file with the processed temporary file.

**Limitations:**

- This implementation is designed for configuration-style files, not arbitrary text editing.
- It does not currently provide an interface for inserting, deleting, or replacing arbitrary sections of text.
- It does not preserve all filesystem metadata, such as ownership, ACLs, or extended attributes.
- Replacing the original file may have implications for hard links and other filesystem relationships.
- The operation depends on the availability of temporary storage and the ability to replace the original file.

**Future direction:**

The function is intended to evolve into a more general-purpose file-management interface capable of editing files in different ways.

That expansion should be designed separately rather than silently changing the behavior of the existing configuration-editing operation.

---

### 4.5 `delete`

**Syntax:**

```bash
filemanager delete <file> [yes|no]
```

**Description:**

Deletes a specified regular file after checking the target and obtaining confirmation.

**Arguments:**

| Argument | Description |
|---|---|
| `file` | File to delete |
| `yes` | Confirms deletion without an additional prompt |
| `no` | Declines deletion |

If no confirmation argument is supplied, the function requests confirmation through the terminal.

**Examples:**

Interactive deletion:

```bash
filemanager delete "$TEMP_FILE"
```

Confirmed deletion:

```bash
filemanager delete "$TEMP_FILE" yes
```

Declined deletion:

```bash
filemanager delete "$TEMP_FILE" no
```

**Validation:**

- The target must be a regular file.
- Symbolic links are rejected.
- The current process must have sufficient permissions to perform the deletion.

**Limitations:**

- Directories are not supported.
- Symbolic links are explicitly rejected.
- Interactive confirmation requires access to `/dev/tty`.
- Deletion is not reversible through this function.
- The function does not currently provide a backup or recovery mechanism.

---

## 5. Loading and dependencies

The System category currently requires the `filemanager` function to be loaded before it can be called.

Example:

```bash
source "$FUNCTIONS_DIR/system/filemanager.sh"
```

The implementation uses standard shell functionality and macOS command-line utilities, including:

- `awk`
- `mktemp`
- `stat`
- `mv`
- `rm`
- `cat`

These utilities must be available in the execution environment.

A dedicated dependency-management system is planned for a future implementation.

## 6. Automated workflows

The `filemanager` function can be used by other Ultimate Mac functions to manage configuration files and temporary files.

### Creating a state file

```bash
if filemanager create "$STATE_FILE"; then
    log "$LOG_SUCCESS" "$LOG_STATE" "State file created"
else
    log "$LOG_ERROR" "$LOG_STATE" "Unable to create state file"
    return 1
fi
```

### Reading configuration

```bash
if filemanager read "$CONFIG_FILE"; then
    log "$LOG_SUCCESS" "$LOG_CONFIG" "Configuration read successfully"
else
    log "$LOG_ERROR" "$LOG_CONFIG" "Unable to read configuration"
    return 1
fi
```

### Updating configuration

```bash
if filemanager edit "$CONFIG_FILE" "INSTALL_MODE" "BALANCED"; then
    log "$LOG_SUCCESS" "$LOG_CONFIG" "Installation mode updated"
else
    log "$LOG_ERROR" "$LOG_CONFIG" "Unable to update installation mode"
    return 1
fi
```

### Deleting temporary files

```bash
if filemanager delete "$TEMP_FILE" yes; then
    log "$LOG_SUCCESS" "$LOG_SYSTEM" "Temporary file deleted"
else
    log "$LOG_ERROR" "$LOG_SYSTEM" "Unable to delete temporary file"
    return 1
fi
```

**Important:** Automated workflows should validate their target paths before performing destructive operations. Confirmation should not be treated as a substitute for validating that the intended file is actually the correct target.

## 7. Testing checklist

Before integrating the category into the installer or other workflows, test the following:

### General

- [ ] The function can be loaded using `source`.
- [ ] The help options display the supported commands.
- [ ] Unknown commands are rejected.
- [ ] Missing arguments are handled correctly.
- [ ] Invalid paths do not produce false success.

### `create`

- [ ] A new file is created successfully.
- [ ] Existing files are not overwritten.
- [ ] Missing parent directories are handled correctly.
- [ ] Creation respects the intended restrictive permissions.

### `read`

- [ ] Readable regular files can be displayed.
- [ ] Missing files are rejected.
- [ ] Unreadable files are rejected.
- [ ] Directories are rejected.

### `edit`

- [ ] Existing configuration keys are updated.
- [ ] Missing keys are handled according to the implementation.
- [ ] Duplicate keys are removed.
- [ ] Unrelated entries remain unchanged.
- [ ] Invalid keys are rejected.
- [ ] Multiline values are rejected.
- [ ] Original file permissions are preserved.
- [ ] Failed edits do not leave the original file partially modified.
- [ ] Temporary files are cleaned up appropriately.

### `delete`

- [ ] Existing regular files can be deleted.
- [ ] Missing files are rejected.
- [ ] Symbolic links are rejected.
- [ ] Interactive confirmation works.
- [ ] Explicit confirmation works.
- [ ] Explicit rejection leaves the file untouched.
- [ ] Unavailable terminal input is handled correctly.

### Permissions and edge cases

- [ ] Read-only files are handled correctly.
- [ ] Unwritable parent directories are handled correctly.
- [ ] Files owned by another user are handled correctly.
- [ ] Paths containing spaces are supported.
- [ ] Special characters in filenames are handled safely.
- [ ] Temporary-file failures do not corrupt the original file.

Tests should use disposable files and directories rather than important system or user data.

## 8. Known limitations and future work

The current implementation provides basic file management, but it is not yet a complete system-management framework.

Potential future improvements include:

1. General-purpose file editing.
2. More comprehensive filesystem metadata preservation.
3. Better handling of ownership and permissions.
4. Optional file backup before modification.
5. Safer replacement procedures.
6. Directory-management operations.
7. File copying and moving.
8. Improved error reporting.
9. Better handling of concurrent modifications.
10. Integration with the Permission and Logging categories.
11. More comprehensive path validation.
12. Improved support for files that cannot be accessed by the current Ultimate Mac process.

### Permission and ownership considerations

Ultimate Mac must account for files that are inaccessible to the process running its utilities.

A future implementation should distinguish between:

- Files that can be accessed normally.
- Files requiring administrator authorization.
- Files restricted by macOS privacy permissions.
- Files protected by System Integrity Protection or other system restrictions.
- Files owned by another user account.

A possible future architecture could introduce a dedicated service account for selected background operations.

Such an architecture would require careful consideration of ownership, authorization, isolation, and access boundaries. It should not rely on making protected files globally writable or bypassing macOS security mechanisms.

## 9. Compatibility and maintenance

Changes to `filemanager` command syntax or behavior may affect every function that uses it.

New operations should be introduced without unexpectedly changing existing commands.

Changes to file replacement, permission handling, and metadata preservation should be tested carefully because they can affect important user data.

New System functions should follow the same principles: explicit arguments, predictable behavior, controlled side effects, and reliable failure reporting.

**Core rule:** System functions must operate only on their intended targets, respect the permissions available to Ultimate Mac, and never report success when a file operation has failed.
