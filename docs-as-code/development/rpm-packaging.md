# RPM Packaging

RPM (RPM Package Manager) is a package management system used by Fedora, RHEL, Rocky Linux, AlmaLinux, and other Linux distributions.

An RPM package contains files, metadata, dependencies, permissions, ownership information, and optional transaction scripts.

## Tools

| Tool | Purpose |
|---|---|
| `rpm` | Install, remove, query, and verify packages |
| `rpmbuild` | Build RPM packages |
| `rpmdevtools` | RPM development utilities |
| `rpmspec` | Parse and query SPEC files |
| `rpmlint` | Check packaging quality and conventions |
| `mock` | Build RPMs in isolated environments |
| `rpmsign` | Cryptographically sign packages |
| `rpm2cpio` | Convert RPM payloads into CPIO archives |
| `createrepo_c` | Generate repository metadata |
| `dnf` | Manage packages and resolve dependencies |

## Environment Setup

Install development tools:

```bash
sudo dnf install rpm-build rpmdevtools rpmlint
```

Initialize the build environment:

```bash
rpmdev-setuptree
```

Typical directory structure:

```text
~/rpmbuild/
├── BUILD/
├── BUILDROOT/
├── RPMS/
├── SOURCES/
├── SPECS/
└── SRPMS/
```

| Directory | Purpose |
|---|---|
| BUILD | Temporary build workspace |
| BUILDROOT | Temporary installation filesystem |
| RPMS | Generated binary packages |
| SOURCES | Source archives, patches, and input files |
| SPECS | SPEC files |
| SRPMS | Generated source packages |

Temporary directory layouts may differ between RPM versions.

Build packages as an unprivileged user.

## Package Types

| Type | Description |
|---|---|
| Binary RPM | Installable package containing software or other files |
| Source RPM (SRPM) | Sources, patches, and SPEC file used to rebuild a package |
| Debuginfo | Debugging symbols |
| Debugsource | Source files associated with debugging information |
| Subpackage | Additional package generated from the same SPEC file |

A binary RPM does not necessarily contain compiled software.

## Package Naming

RPM filenames generally follow:

```text
NAME-VERSION-RELEASE.ARCH.rpm
```

RPM package identity is commonly referred to as NEVRA:

| Component | Description |
|---|---|
| Name | Package name |
| Epoch | Overrides normal version ordering |
| Version | Software version |
| Release | Packaging revision |
| Architecture | Target architecture |

Common architectures:

| Architecture | Description |
|---|---|
| x86_64 | 64-bit x86 |
| aarch64 | 64-bit ARM |
| noarch | Architecture independent |
| src | Source package |

Increment `Version` when software changes.
Increment `Release` when packaging changes without a new software version.

Avoid using `Epoch` unless necessary.

## Build Process

```text
Source files + SPEC file
          |
          v
        %prep
          |
          v
        %build
          |
          v
       %install
          |
          v
        %check
          |
          v
        %files
          |
          v
      RPM packages
```

RPM packaging does not require compilation. Existing executables, scripts, configuration files, documentation, and data can also be packaged.

## SPEC File

A SPEC file defines package metadata, dependencies, build instructions, file ownership, and transaction behavior.

### General Template

```spec
Name:           example
Version:        1.0.0
Release:        1%{?dist}
Summary:        Brief package description
License:        LICENSE-IDENTIFIER
URL:            https://example.com
Source0:        %{name}-%{version}.tar.gz

# BuildArch:
# BuildRequires:
# Requires:

%description
Detailed package description.

%prep
%autosetup

%build
# Compile or generate software.

%install
# Stage files inside %{buildroot}.

%check
# Execute tests.

%files
# Declare packaged files.

%changelog
* Sun Dec 13 2026 Maintainer - 1.0.0-1
- Initial release
```

This is a skeleton. Replace placeholder metadata and implement the appropriate build instructions.

### Metadata Directives

| Directive | Purpose |
|---|---|
| Name | Package name |
| Version | Software version |
| Release | Packaging revision |
| Epoch | Version ordering override |
| Summary | Brief description |
| License | Software license identifier |
| URL | Upstream project URL |
| Source0 | Primary source file |
| SourceN | Additional source files |
| PatchN | Source patches |
| BuildArch | Package architecture |
| ExclusiveArch | Allowed architectures |
| ExcludeArch | Excluded architectures |
| BuildRequires | Build-time dependencies |
| Requires | Mandatory runtime dependencies |
| Recommends | Recommended dependencies |
| Suggests | Optional dependencies |
| Provides | Package capabilities |
| Conflicts | Incompatible packages |
| Obsoletes | Packages superseded by this package |

### SPEC Sections

| Section | Purpose |
|---|---|
| `%description` | Detailed package description |
| `%prep` | Extract and prepare sources |
| `%build` | Compile or generate software |
| `%install` | Stage files in the buildroot |
| `%check` | Execute tests |
| `%files` | Declare packaged files |
| `%package` | Define a subpackage |
| `%changelog` | Record packaging changes |
| `%clean` | Legacy cleanup section |

The `%prep`, `%build`, `%install`, and `%check` sections generally contain shell commands.

Only include sections relevant to the package.

## Sources and Patches

Source files typically reside in `~/rpmbuild/SOURCES/`.

Create a source archive:

```bash
tar -czf package-1.0.0.tar.gz package-1.0.0/
```

Declare sources:

```spec
Source0: %{name}-%{version}.tar.gz
Source1: configuration.conf
Source2: application.service
Patch0:  correction.patch
```

Reference source paths:

```spec
%{SOURCE0}
%{SOURCE1}
%{SOURCE2}
%{PATCH0}
```

Source declarations may contain URLs, but `rpmbuild` normally expects the corresponding source files to already be available locally.

### Source Preparation Macros

| Macro | Purpose |
|---|---|
| `%setup` | Extract source archives |
| `%autosetup` | Extract sources and apply patches |
| `%autopatch` | Apply declared patches |

Example:

```spec
%prep
%autosetup
```

Specify a different extracted directory:

```spec
%autosetup -n directory-name
```

## RPM Macros

Macros provide reusable values, commands, and conditional behavior.

### Common Macros

| Macro | Typical Value |
|---|---|
| `%{name}` | Package name |
| `%{version}` | Package version |
| `%{release}` | Package release |
| `%{?dist}` | Distribution suffix |
| `%{_arch}` | Architecture |
| `%{_target_cpu}` | Target CPU |
| `%{_topdir}` | ~/rpmbuild |
| `%{_builddir}` | Build directory |
| `%{_sourcedir}` | Sources directory |
| `%{_specdir}` | SPEC directory |
| `%{_rpmdir}` | Binary RPM output directory |
| `%{_srcrpmdir}` | Source RPM output directory |
| `%{buildroot}` | Temporary installation root |
| `%{_prefix}` | /usr |
| `%{_bindir}` | /usr/bin |
| `%{_sbindir}` | /usr/sbin |
| `%{_libdir}` | /usr/lib64 or /usr/lib |
| `%{_libexecdir}` | /usr/libexec |
| `%{_sysconfdir}` | /etc |
| `%{_datadir}` | /usr/share |
| `%{_includedir}` | /usr/include |
| `%{_localstatedir}` | /var |
| `%{_sharedstatedir}` | /var/lib |
| `%{_unitdir}` | /usr/lib/systemd/system |
| `%{_mandir}` | /usr/share/man |

Macro availability and values depend on the build environment.

### Custom Macros

```spec
%global custom_value example
%define custom_path /opt/example
```

Reference a macro:

```spec
%{custom_value}
```

| Syntax | Description |
|---|---|
| `%global` | Define a global macro, expanding its body immediately |
| `%define` | Define a macro, generally expanding its body when referenced |
| `%{macro}` | Expand a macro |
| `%{?macro}` | Expand a macro if defined |
| `%{?macro:value}` | Expand value if the macro is defined |
| `%{!?macro:value}` | Expand value if the macro is undefined |
| `%{nil}` | Empty value |
| `%%` | Literal percent character |
| `%(command)` | Expand shell command output |

### Conditional Syntax

```spec
%if 0%{?rhel} == 9
# RHEL 9 instructions
%endif
```

```spec
%if 0%{?fedora}
# Fedora instructions
%else
# Other distributions
%endif
```

```spec
%ifarch x86_64
# Architecture-specific instructions
%endif
```

### Inspect Macros

```bash
rpm --eval '%{_bindir}'
rpm --eval '%{_topdir}'
rpm --eval '%{?dist}'
rpm --showrc
```

Override a macro at build time:

```bash
rpmbuild -ba \
    --define "_topdir $(pwd)/rpmbuild" \
    package.spec
```

## Buildroot

The buildroot is a temporary filesystem representing the destination system's filesystem.

The `%install` section stages files in the buildroot rather than installing them on the build machine.

```text
Buildroot                       Destination
---------                       -----------
BUILDROOT/usr/bin/application   /usr/bin/application
BUILDROOT/etc/application.conf  /etc/application.conf
BUILDROOT/usr/share/application /usr/share/application
```

Example:

```spec
%install
install -Dm755 application \
    %{buildroot}%{_bindir}/application

install -Dm644 configuration.conf \
    %{buildroot}%{_sysconfdir}/application.conf
```

### DESTDIR

`DESTDIR` is a convention supported by many build systems for redirecting installation into a temporary filesystem.

```spec
%install
make install DESTDIR=%{buildroot}
```

`DESTDIR` and the installation prefix are different concepts.

- DESTDIR: Temporary installation root.
- Prefix: Permanent installation location, typically `/usr`.

Never install directly into the host filesystem during an RPM build.

## File Manifest

The `%files` section declares which files and directories belong to the package.

```spec
%files
%{_bindir}/application
%{_sysconfdir}/application.conf
```

Do not include `%{buildroot}` in `%files` paths.

### File Directives

| Directive | Purpose |
|---|---|
| `%config` | Mark a configuration file |
| `%config(noreplace)` | Preserve modified configuration files during upgrades |
| `%doc` | Include documentation |
| `%license` | Include license files |
| `%dir` | Own a directory without recursively including contents |
| `%attr` | Specify file permissions and ownership |
| `%defattr` | Specify default file attributes |
| `%ghost` | Track a file without including its contents |
| `%exclude` | Exclude a file from the manifest |

Example:

```spec
%files
%license LICENSE
%doc README.md

%{_bindir}/application

%config(noreplace) %{_sysconfdir}/application.conf

%dir %{_datadir}/application
%{_datadir}/application/*

%attr(0755,root,root) %{_sbindir}/utility
```

File attributes follow:

```spec
%attr(MODE,USER,GROUP)
```

### Configuration Files

- `.rpmnew`: New configuration saved separately while preserving an existing modified configuration.
- `.rpmsave`: Previous configuration preserved when RPM replaces or removes it under applicable conditions.

Use `%config(noreplace)` for administrator-managed configuration files.

## Dependencies

```spec
BuildRequires: build-dependency
Requires: runtime-dependency >= 1.0
Recommends: recommended-dependency
```

- BuildRequires: Required to build the package.
- Requires: Required to install or operate the package.
- Provides: Declares capabilities satisfied by the package.

Comparison operators:

```text
=
<
>
<=
>=
```

RPM can automatically generate many dependencies by examining packaged files, including executable interpreters and shared libraries.

Install declared build dependencies:

```bash
sudo dnf builddep package.spec
```

The `builddep` command may require additional DNF plugins.

## Scriptlets

Scriptlets execute on the target system during package transactions.

They are distinct from the build stages.

| Scriptlet | Execution Time |
|---|---|
| `%pretrans` | Before the transaction |
| `%pre` | Before package installation |
| `%post` | After package installation |
| `%preun` | Before package removal |
| `%postun` | After package removal |
| `%posttrans` | After the transaction |

Example:

```spec
%post
# Post-installation commands.

%preun
# Pre-removal commands.
```

Scriptlets also execute during upgrades.

For ordinary install/remove scriptlets, `$1` represents the number of installed instances of the package expected after the relevant operation.

For example:

```spec
%preun
if [ "$1" -eq 0 ]; then
    # Final removal rather than an upgrade.
fi
```

Prefer distribution-provided macros and triggers over manually implementing transaction behavior.

Common uses include:

- Systemd integration
- Cache regeneration
- User and group management
- Application registration

Keep scriptlets minimal and idempotent.

## Subpackages

Multiple RPM packages can be generated from one SPEC file.

```spec
%package tools
Summary: Additional utilities
Requires: %{name} = %{version}-%{release}

%description tools
Additional utilities.

%files tools
%{_bindir}/utility
```

This generates an additional package named `NAME-tools`.

Common subpackages include:

- Development headers
- Shared libraries
- Documentation
- Optional utilities
- Debugging information

## Debug Packages

RPM may automatically generate:

- `debuginfo`: Debugging symbols.
- `debugsource`: Source files associated with debugging symbols.

Disable debugsource generation:

```spec
%global _debugsource_packages 0
```

Disable automatic debug package generation:

```spec
%global debug_package %{nil}
```

Prefer preserving debugging information when practical.

## Changelog

Changelog entries are ordered newest first.

```spec
%changelog
* Sun Dec 13 2026 Maintainer - 1.0.0-2
- Corrected packaging

* Sat Dec 12 2026 Maintainer - 1.0.0-1
- Initial release
```

### SOURCE_DATE_EPOCH

A standardized Unix timestamp used to improve build reproducibility.

Some RPM configurations derive this timestamp from the latest changelog entry.

Disable changelog-based timestamp generation if necessary:

```spec
%global source_date_epoch_from_changelog 0
```

Prefer maintaining a valid changelog.

## Building Packages

```bash
rpmbuild -ba package.spec
```

### rpmbuild Options

| Short Option | Long Option | Description |
|---|---|---|
| `-ba` | | Build binary and source RPMs |
| `-bb` | | Build binary RPMs |
| `-bs` | | Build source RPM |
| `-bp` | | Execute preparation stage |
| `-bc` | | Execute through compilation stage |
| `-bi` | | Execute through installation staging |
| `-bl` | | Check file manifest |
| | `--rebuild` | Build from a source RPM |
| | `--define` | Define or override a macro |
| | `--target` | Specify target platform |
| | `--nodeps` | Skip build dependency checks |
| | `--nocheck` | Skip test stage |
| | `--noclean` | Preserve build files |
| | `--nobuild` | Parse without executing build stages |

Changing `--target` does not automatically cross-compile software.

Rebuild a source RPM:

```bash
rpmbuild --rebuild package.src.rpm
```

Locate generated packages:

```bash
find ~/rpmbuild/RPMS ~/rpmbuild/SRPMS -name '*.rpm'
```

## SPEC File Inspection

Display expanded SPEC file:

```bash
rpmspec -P package.spec
```

Query packages generated by a SPEC file:

```bash
rpmspec -q --rpms package.spec
```

## Package Inspection

```bash
rpm -qip package.rpm
rpm -qlp package.rpm
rpm -qRp package.rpm
rpm -qp --provides package.rpm
rpm -qp --scripts package.rpm
rpm -qp --changelog package.rpm
```

### RPM Query Options

| Short Option | Long Option | Description |
|---|---|---|
| `-q` | `--query` | Query packages |
| `-p` | `--package` | Query an RPM file |
| `-i` | `--info` | Display metadata in query mode |
| `-l` | `--list` | List files |
| `-R` | `--requires` | List dependencies |
| `-f` | `--file` | Query package owning a file |
| `-a` | `--all` | Query all installed packages |
| `-V` | `--verify` | Verify installed package files |
| | `--provides` | List provided capabilities |
| | `--scripts` | Display scriptlets |
| | `--changelog` | Display changelog |

Extract package contents into an empty temporary directory:

```bash
rpm2cpio package.rpm | cpio -idmv
```

## Package Validation

```bash
rpmlint package.spec
rpmlint package.rpm
rpmlint package.src.rpm
```

Test packages in a clean environment.

Validate:

- Installation
- Functionality
- Dependencies
- Permissions and ownership
- Configuration preservation
- Upgrades
- Removal
- Scriptlet behavior

## Package Management

Prefer DNF for package installation because it resolves dependencies.

```bash
sudo dnf install ./package.rpm
sudo dnf upgrade ./package.rpm
sudo dnf reinstall ./package.rpm
sudo dnf remove package
```

Inspect installed packages:

```bash
rpm -q package
rpm -qi package
rpm -ql package
rpm -qR package
rpm -V package
```

Identify the package owning a file:

```bash
rpm -qf /path/to/file
```

## Isolated Builds

Mock builds RPM packages in isolated, distribution-specific environments.

Benefits:

- Clean build environments
- Build dependency validation
- Improved reproducibility
- Multiple distribution targets
- Reduced host environment interference

```bash
sudo dnf install mock
```

List available configurations:

```bash
mock --list-chroots
```

Build a source RPM:

```bash
mock -r CONFIGURATION --buildsrpm \
    --spec package.spec \
    --sources SOURCES/
```

Build binary packages:

```bash
mock -r CONFIGURATION --rebuild package.src.rpm
```

Configure Mock permissions according to the distribution documentation.

## Package Signing

RPM packages support OpenPGP signatures for verifying authenticity and integrity.

Sign a package:

```bash
rpmsign --addsign package.rpm
```

Verify signatures and digests:

```bash
rpm --checksig package.rpm
```

Import a trusted public key:

```bash
sudo rpm --import RPM-GPG-KEY
```

Signing requires an appropriately configured private signing key.

## RPM Repositories

An RPM repository contains packages and associated metadata.

Generate repository metadata:

```bash
createrepo_c /path/to/repository
```

Update repository metadata:

```bash
createrepo_c --update /path/to/repository
```

Repository structure:

```text
repository/
├── package-1.0.0-1.x86_64.rpm
├── package-1.1.0-1.x86_64.rpm
└── repodata/
```

Repositories can be served over HTTP, HTTPS, or local filesystems.

Repository configuration directory:

```text
/etc/yum.repos.d/
```

Example repository configuration:

```ini
[custom]
name=Custom RPM Repository
baseurl=https://repo.example.com/rpms/
enabled=1
gpgcheck=1
gpgkey=https://repo.example.com/RPM-GPG-KEY
```

Package signing and repository metadata signing are separate mechanisms.

## Common Errors

### File Not Found

A file declared in `%files` does not exist in the buildroot.

Verify installation paths and the `%install` section.

### Installed but Unpackaged Files

Files exist in the buildroot but are not declared in `%files`.

Declare the files or remove unwanted files during `%install`.

### Empty debugsourcefiles.list

RPM could not locate source files associated with debugging information.

Inspect compiler flags, source paths, and debug packaging configuration.

Disable debugsource generation only when appropriate.

### Missing Build Dependencies

Install the dependencies declared by `BuildRequires`.

```bash
sudo dnf builddep package.spec
```

### SOURCE_DATE_EPOCH Changelog Warning

RPM cannot derive a timestamp because the changelog is empty.

Add a valid `%changelog` entry.

### Architecture Mismatch

The package contains files incompatible with its declared architecture.

Verify executable architectures and the `BuildArch`, `ExclusiveArch`, and target settings.

## Recommended Practices

- Build packages as an unprivileged user.
- Prefer source-based builds when practical.
- Use RPM macros instead of hardcoded filesystem paths.
- Declare build and runtime dependencies explicitly where necessary.
- Preserve administrator-modified configuration files.
- Minimize installation and removal scriptlets.
- Preserve debugging information when practical.
- Use isolated build environments.
- Maintain accurate version and release numbers.
- Test installation, upgrades, and removal.
- Sign distributed packages.
- Store SPEC files in version control.
- Automate packaging through CI/CD pipelines.
- Build and test against the intended target distribution.

## General Release Lifecycle

```text
Develop
   |
   v
Test
   |
   v
Prepare source archive
   |
   v
Build RPM
   |
   v
Validate RPM
   |
   v
Test installation and upgrade
   |
   v
Sign RPM
   |
   v
Publish to repository
   |
   v
Deploy
```

## References

### Manual Pages

```bash
man rpm
man rpmbuild
man rpmspec
man rpmlint
man rpmsign
man mock
man createrepo_c
```

### Official Documentation

- RPM Documentation:
  https://rpm.org/docs/

- Fedora Packaging Guidelines:
  https://docs.fedoraproject.org/en-US/packaging-guidelines/

- Fedora Packaging Committee:
  https://docs.fedoraproject.org/en-US/packaging-committee/

- Red Hat RPM Packaging and Distributing Software:
  https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/packaging_and_distributing_software/

- Mock Documentation:
  https://rpm-software-management.github.io/mock/

- Reproducible Builds:
  https://reproducible-builds.org/docs/source-date-epoch/
