# Only these files belong to Pages. Never copy the repository or its submodules.
export def main []: record<apply: bool> -> nothing {
    let opts = $in
    let files = [index.html site.css sprout.svg hello-world/index.html hello-world/night.png]
    let missing = $files | where {|file| ($file | path type) != file }
    if ($missing | is-not-empty) { error make {msg: $'Missing: ($missing | str join ", ")'} }

    let home = open --raw index.html
    let hello = open --raw hello-world/index.html
    if 'data="https://iam-pager.kindkitchen.deno.net/nik"' not-in $home or 'href="/hello-world/"' not-in $home {
        error make {msg: 'Home must show the résumé and link to /hello-world/.'}
    }
    if 'href="https://kindkitchen.github.io/genv/"' not-in $hello {
        error make {msg: 'Missing genv link on /hello-world/.'}
    }

    print $'Pages: ($files | str join ", ") → dist/'
    if not $opts.apply { return }
    mkdir dist/hello-world
    for file in $files { cp $file (['dist' $file] | path join) }
}

export def repl []: record<apply: bool> -> record<apply: bool> {
    let opts = $in
    if (input $'apply = ($opts.apply). Keep it? [Y/n] ') =~ '(?i)^n' {
        return {apply: (not $opts.apply)}
    }
    $opts
}
