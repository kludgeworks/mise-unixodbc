# mise-unixodbc

A [mise](https://mise.jdx.dev) tool plugin for [unixODBC](https://www.unixodbc.org/) - ODBC 3 connectivity for UNIX systems.

## About unixODBC

unixODBC is a project to provide ODBC (Open Database Connectivity) support for non-Windows platforms. It includes:
- Complete ODBC driver manager
- Command line utilities (`isql`, `odbcinst`)
- Development headers and libraries
- Support for ODBC 3.5+ specifications

## Installation

```bash
# Install the plugin
mise plugin add unixodbc https://github.com/kludgeworks/mise-unixodbc

# Install unixODBC
mise install unixodbc@latest
mise use unixodbc@latest

# Or install a specific version
mise install unixodbc@2.3.14
```

## Usage

After installation, unixODBC tools will be available in your PATH:

```bash
# Check ODBC configuration
odbcinst -j

# Interactive SQL client
isql -v DSN_NAME username password

# List available drivers
odbcinst -q -d

# List available data sources
odbcinst -q -s
```

## System Requirements

unixODBC builds from source and requires:
- **Build tools**: make, gcc/clang
- **libtool**: Required for compilation
- **autotools**: configure, automake, autoconf (usually pre-installed)

## Environment Variables

This plugin sets up the following environment variables:

- `UNIXODBC_HOME`: Points to the unixODBC installation directory
- `PATH`: Includes unixODBC binaries (`odbcinst`, `isql`, etc.)
- `LD_LIBRARY_PATH` (Linux) / `DYLD_LIBRARY_PATH` (macOS): Library search paths
- `PKG_CONFIG_PATH`: For development with unixODBC libraries

## Development

### Testing the Plugin

```bash
# Link plugin for development
mise plugin link --force unixodbc .

# Run tests
mise run test

# Run linting
mise run lint

# Run full CI suite
mise run ci
```

### Debugging

Enable debug output:
```bash
MISE_DEBUG=1 mise install unixodbc@latest
```
