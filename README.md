# Android Debloater

A script designed to uninstall a list of Android packages over ADB, and improve the overall 
Android experience.
Works for the main user only (`pm uninstall --user 0`) and no root is needed to run the script.

> **Warning:** removing certain system packages can break your phone. Therefore, use this script at your own risk
> and back up your data first.

## Requirements

- `adb` (Android SDK Platform Tools)
- USB debugging enabled and the computer authorized on the phone

## Usage

```sh
./debloat.sh -n -f packages.txt            # preview
./debloat.sh -f packages.txt               # uninstall from a file
./debloat.sh com.example.one com.example.two
ADB=/path/to/adb ./debloat.sh -f packages.txt
```

`packages.txt` takes one package per line. `#` starts a comment.

An [example file](example.txt) with a list of removable packages is provided.

The dry run checks names against the format rules and protected list. It doesn't
connect to the phone or check that packages are installed.

The script exits with status 1 if any uninstall fails or on a setup error such as
no device, and 2 on incorrect usage. Skipped packages don't cause a failure.

## Restoring a package

```sh
adb shell cmd package install-existing PACKAGE_NAME
```

This only works if the app's package is still on the phone.
