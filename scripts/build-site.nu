# Only these files belong to Pages. Never copy the repository or its submodules.
export def main []: record<apply: bool> -> nothing {
    let opts = $in
    let resumes = glob 'cv-*-nik-moiseienko.pdf' | path basename
    if ($resumes | length) != 1 { error make {msg: 'Expected one cv-<role>-nik-moiseienko.pdf.'} }
    let resume = $resumes.0
    let files = [index.html site.css sprout.svg favicon.ico $resume cv/index.html hello-world/index.html hello-world/night.png]
    let missing = $files | where {|file| ($file | path type) != file }
    if ($missing | is-not-empty) { error make {msg: $'Missing: ($missing | str join ", ")'} }

    let home = open --raw index.html
    let hello = open --raw hello-world/index.html
    if not (open --raw $resume | bytes starts-with 0x[25 50 44 46 2D]) {
        error make {msg: $'($resume) must start with the %PDF- signature.'}
    }
    let redirect = open --raw cv/index.html
    if $'url=/($resume)"' not-in $redirect or $'data="/($resume)"' not-in $home or $'href="/($resume)"' not-in $home {
        error make {msg: 'Home and /cv must use the same local résumé.'}
    }
    if 'href="/cv"' not-in $home or 'href="/cv"' not-in $hello or 'href="/hello-world/"' not-in $home {
        error make {msg: 'Missing navigation link to /cv or /hello-world/.'}
    }
    if 'href="https://kindkitchen.github.io/genv/"' not-in $hello {
        error make {msg: 'Missing genv link on /hello-world/.'}
    }

    print $'Pages: ($files | str join ", ") → dist/'
    if not $opts.apply {
        ^python3 scripts/build-publications.py ...$files
        return
    }
    # Validate the extra publication tree before writing any files.
    ^python3 scripts/build-publications.py ...$files
    mkdir dist/cv dist/hello-world
    for file in $files { cp $file (['dist' $file] | path join) }
    ^python3 scripts/build-publications.py --apply ...$files
}

export def repl []: record<apply: bool> -> record<apply: bool> {
    let opts = $in
    if (input $'apply = ($opts.apply). Keep it? [Y/n] ') =~ '(?i)^n' {
        return {apply: (not $opts.apply)}
    }
    $opts
}
