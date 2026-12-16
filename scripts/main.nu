use build-site.nu
cd ($env.FILE_PWD | path dirname)

# Show the site commands.
def main [] { help main.nu }

# Show what can be built.
def --wrapped "main build" [...rest] { help main.nu build }

# Show commands for the website.
def --wrapped "main site" [...rest] { help main.nu build site }

# Check both routes. With --apply, copy the public files into dist/.
def "main build site" [
    --apply  # Write the site.
    --repl   # Confirm or change the options.
] {
    {apply: $apply} | if $repl { build-site repl } else { $in } | build-site
}
