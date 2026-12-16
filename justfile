set shell := ["nu", "-c"]

mod? wrapooncell

[default, private]
main:
    @just --list

# Check and build the public pages.
build *args:
    @nu -n scripts/main.nu build {{args}}

[private]
site *args:
    @nu -n scripts/main.nu site {{args}}
