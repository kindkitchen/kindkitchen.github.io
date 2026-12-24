# Publishing content

GitHub Pages publishes the files explicitly selected by the existing site builder, plus regular files under `publications/` (mirrored at the site root). No routing table or frontend SPA is required.

| Requested URL | Commit to this repository |
| --- | --- |
| `/example/` | `publications/example/index.html` |
| `/cv/2/` | `publications/cv/2/index.html` and `publications/cv/2/resume.pdf` |
| `/example/image.png` | `publications/example/image.png` |

Use relative asset links. The directory's index is served by Pages; it may redirect a URL without trailing slash. Commit only content intended to be public. Hidden paths, symlinks, the existing site files and the reserved `/genv/` project route cannot be overwritten by this tree. Existing homepage and `/cv` remain unchanged.
 
Run `nu -n scripts/main.nu build site` for validation, or add `--apply` to produce `dist/` (Python 3 is used by the publication copier). Push to main to start Pages deployment. Pull requests build without deploying.

PDFs from the private `find-job-2026` repository are generated and transferred by that repository's publish workflow. Do not commit its private source or credentials here.
