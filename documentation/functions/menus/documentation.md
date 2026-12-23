# Ultimate Mac — Menu Functions
**Technical Documentation**

- **Project:** Ultimate Mac
- **Category:** Menus
- **Version:** 0.1
- **Language:** Bash
- **Platform:** macOS
- **Status:** Initial implementation

---

## 1. Purpose

The Menus category provides reusable functions for displaying interactive terminal menus and visual progress indicators.

These functions are intended to be used by the installer, utility managers, configuration interfaces, and other interactive Ultimate Mac workflows.

### Design principles

1. **Consistent interaction.** Menus should follow a predictable navigation model.
2. **Keyboard accessibility.** Users should be able to navigate menus using the keyboard.
3. **Clear feedback.** Progress indicators should communicate the current state of an operation.
4. **Reusable interfaces.** Functions should work independently of the workflow that calls them.
5. **Explicit return statuses.** Callers should determine success through exit codes and returned values.
6. **Minimal dependencies.** Functions should rely on standard Bash features and macOS command-line utilities.
7. **Controlled output.** Interactive elements should avoid interfering with unrelated terminal output.

## 2. File inventory

The Menus category currently contains two public functions.

| Function file | Public function | Purpose |
|---|---|---|
| `show_menu.sh` | `show_menu` | Displays an interactive selection menu |
| `progress_bar.sh` | `progress_bar` | Displays a terminal progress indicator |

These files define functions and should be loaded with `source` rather than executed as standalone programs.

## 3. Standard exit-code convention

The functions use return statuses to communicate success or failure.

| Exit code | Meaning |
|---:|---|
| `0` | The operation completed successfully |
| Nonzero | The operation failed or could not be completed |

The exact meaning of nonzero statuses depends on the function.

**Important:** `show_menu` communicates the selected option through standard output, not through its exit code. Callers must capture that output separately.

## 4. Function reference

### 4.1 `show_menu`

**File:** `show_menu.sh`

**Signature:**

```bash
show_menu <title> <options...>
```

**Description:**

Displays an interactive terminal menu containing a title and a list of selectable options.

The user navigates through the available options using the keyboard and confirms a selection using Enter.

**Arguments:**

| Argument | Description |
|---|---|
| `title` | Text displayed as the menu heading |
| `options` | One or more selectable menu entries |

**Navigation controls:**

| Key | Action |
|---|---|
| Up Arrow | Moves the selection upward |
| Down Arrow | Moves the selection downward |
| Enter | Confirms the currently selected option |

The selection wraps around when moving beyond the first or last option.

**Example:**

```bash
OPTIONS=(
    "Install"
    "Repair"
    "Uninstall"
    "Exit"
)

CHOICE=$(show_menu "Ultimate Mac Installer" "${OPTIONS[@]}")

echo "Selected option: $CHOICE"
```

**Output:**

The function prints the zero-based index of the selected option.

For the example above:

| Selection | Returned index |
|---|---:|
| Install | `0` |
| Repair | `1` |
| Uninstall | `2` |
| Exit | `3` |

**Return codes:**

- `0` — A selection was successfully confirmed.
- Nonzero — The selection could not be completed.

**Dependencies:**

- Bash with support for arrays and the `read` options used by the implementation.
- An interactive terminal.
- A valid list of menu options.
- A usable terminal input/output device.

**Limitations:**

- The current implementation uses terminal escape sequences for arrow-key navigation.
- It does not currently support mouse interaction.
- It does not provide a built-in cancellation mechanism.
- It does not currently implement a timeout.
- The function expects an interactive terminal and is not suitable for unattended workflows.
- Terminal input and output handling should be tested when the function is called from scripts that redirect standard input or output.
- The current implementation does not explicitly validate an empty options array.

---

### 4.2 `progress_bar`

**File:** `progress_bar.sh`

**Signature:**

```bash
progress_bar <current> <total> [message]
```

**Description:**

Displays a terminal progress indicator representing the completion of an operation.

The function calculates the completion percentage and displays a visual bar showing completed and remaining work.

**Arguments:**

| Argument | Description |
|---|---|
| `current` | Current progress value |
| `total` | Total amount of work |
| `message` | Optional descriptive text |

**Validation:**

The current implementation checks that:

- `total` is greater than zero.
- `current` is not negative.
- `current` does not exceed `total`.

Invalid values cause the function to return an error.

**Display characteristics:**

| Property | Current behavior |
|---|---|
| Bar width | 20 characters |
| Completed character | `█` |
| Remaining character | `░` |
| Percentage | Calculated from current and total |
| Position | Updated using terminal carriage-return control |
| Message | Optional descriptive text |

**Example:**

```bash
progress_bar 5 10 "Installing utilities"
```

Possible output:

```text
Installing utilities
[██████████░░░░░░░░░░] 50% (5/10)
```

**Return codes:**

- `0` — The progress indicator was displayed successfully.
- Nonzero — Invalid progress values or an output failure.

**Dependencies:**

- Bash.
- A terminal capable of displaying the selected characters and control sequences.

**Limitations:**

- The function displays progress but does not calculate the actual work being performed.
- The calling workflow is responsible for updating the current progress value.
- The current implementation uses a fixed bar width of 20 characters.
- It does not estimate remaining time.
- It does not automatically detect whether the underlying operation has failed.
- The current output behavior prints the message separately from the progress bar, which may result in repeated messages when updating progress.
- It does not currently support nested progress indicators.

## 5. Loading and dependencies

The functions can be loaded independently.

Example:

```bash
source "$FUNCTIONS_DIR/menus/show_menu.sh"
source "$FUNCTIONS_DIR/menus/progress_bar.sh"
```

Neither function currently requires the other.

A dedicated dependency-management system is planned for a future implementation.

## 6. Automated workflows

The Menus category is primarily intended for interactive workflows.

### Using `show_menu`

A calling script should interpret the returned index and decide which operation to execute.

**Example:**

```bash
OPTIONS=(
    "Install"
    "Repair"
    "Exit"
)

CHOICE=$(show_menu "Ultimate Mac" "${OPTIONS[@]}")

case "$CHOICE" in
    0)
        echo "Starting installation..."
        ;;
    1)
        echo "Starting repair..."
        ;;
    2)
        echo "Exiting..."
        ;;
    *)
        echo "Invalid selection."
        return 1
        ;;
esac
```

### Using `progress_bar`

The calling workflow is responsible for updating progress as operations complete.

**Example:**

```bash
TOTAL=5

for ((i = 1; i <= TOTAL; i++)); do
    # Perform one operation here.

    progress_bar "$i" "$TOTAL" "Processing files"
done
```

**Important:** The progress bar should only advance when the corresponding operation has actually completed successfully.

### Non-interactive workflows

Automated workflows should not depend on interactive menu navigation.

When running without a terminal, scripts should use predefined configuration, command-line arguments, or another non-interactive mechanism instead.

## 7. Testing checklist

Before integrating the category into the installer or other workflows, test the following:

### `show_menu`

- [ ] The function can be loaded using `source`.
- [ ] The title is displayed correctly.
- [ ] All supplied options are displayed.
- [ ] Up and Down Arrow navigation works.
- [ ] Selection wraps around at both ends.
- [ ] Enter returns the correct zero-based index.
- [ ] Menu output does not interfere with the returned selection.
- [ ] Empty option lists are handled appropriately.
- [ ] Terminal input and output redirection are handled correctly.
- [ ] Invalid or unavailable terminal input is handled without reporting false success.

### `progress_bar`

- [ ] The function can be loaded using `source`.
- [ ] A zero-progress value displays an empty bar.
- [ ] Halfway progress displays approximately 50%.
- [ ] Completed progress displays 100%.
- [ ] Invalid totals are rejected.
- [ ] Negative progress is rejected.
- [ ] Progress greater than the total is rejected.
- [ ] Optional messages are displayed correctly.
- [ ] Repeated updates do not produce unintended terminal output.
- [ ] Output failures do not report false success.

Tests should be performed using ordinary terminal sessions and temporary test scripts.

## 8. Known limitations and future work

The current implementation provides basic terminal interaction, but additional functionality may be useful as Ultimate Mac grows.

Potential future improvements include:

1. Menu cancellation and Back navigation.
2. Keyboard shortcuts for common actions.
3. Improved terminal input handling through `/dev/tty`.
4. Configurable menu appearance.
5. Support for disabled or unavailable options.
6. Optional confirmation prompts for destructive operations.
7. Configurable progress-bar width and characters.
8. Progress indicators with estimated remaining time.
9. Indeterminate progress indicators for operations with unknown duration.
10. Improved handling of terminal resizing.
11. Non-interactive alternatives for automated workflows.
12. More consistent handling of invalid arguments and terminal errors.

## 9. Compatibility and maintenance

Changes to the menu's navigation behavior, output format, or returned selection index may affect every workflow that calls it.

Changes to the progress-bar arguments or display behavior may also affect existing scripts.

New menu functions should follow the same principles: predictable inputs, clear output, explicit return statuses, and minimal dependencies.

**Core rule:** Menu functions should provide consistent and reliable user interaction without taking control away from the workflow that calls them.
