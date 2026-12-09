# Frankenstein, an illustrated reading edition

Open the EPUB on a phone, the PDF for the typeset A5 pages, or the Markdown
to work with the text. All three are in `dist/`. The pictures and the
novel can be read offline. Links to the collections are optional.

## Rebuild on Arch Linux

From inside the extracted project directory, install the programs once.

```bash
sudo pacman -S --needed pandoc-cli python-weasyprint poppler
```

Then run the build from any Bash or Zsh prompt.

```bash
./build.sh --help
./build.sh all
```

For a single output, run `./build.sh epub`, `./build.sh pdf`, or
`./build.sh md`. The EPUB build only needs Pandoc. The Markdown build uses
the Python 3 standard library. The PDF uses Pandoc and WeasyPrint. Cover
generation also uses Poppler’s `pdftoppm`. The project supplies its own
print typeface. No TeX installation or network connection is needed after
the programs have been installed.

## Which files to edit

| Path | Purpose |
| --- | --- |
| `raw/frankenstein-original.md` | Exact copy of the supplied file, including its original line endings, contents list and license. Keep it as a reference. |
| `frankenstein.md` | Edit the book here. It contains the front matter, all four letters and twenty-four chapters, the closing correspondence, credits and license. |
| `assets/` | Three historical reproductions plus the EPUB cover. Keep the directory beside the editable Markdown. |
| `styles/` | Separate styles for reflowable EPUB, A5 print and the typographic ebook cover. The print fonts and their license are in `styles/fonts/`. |
| `scripts/portable.py` | Embeds the three local pictures in a standalone copy of the Markdown. |
| `build.sh` | Builds the requested formats into `dist/`. An existing output is replaced after its new rendering succeeds. |
| `dist/` | Generated copies for reading or sharing. Changes here will be overwritten by the next build. |
| `SOURCES.md` | Historical records, image provenance and source links. |

If you keep the project in Git, the root Markdown and local JPEGs make changes
easy to review. Commit the sources and assets. You can also commit the reading
copies, or attach them to a release.

## How a plate works

Near the top of the editable book, an image has a description for readers who
cannot see it. Beneath it is a separate, visible historical caption. The short
label in square brackets resolves to a relative file path at the end of the
document.

```markdown
![Mary Shelley seated in a dark dress.][portrait]

*Mary Shelley in later life. Richard Rothwell, circa 1831–1840.*

[portrait]: assets/mary-shelley-rothwell.jpg
```

Replace the JPEG or update the reference to change a plate. Keep a replacement
image’s attribution, date and caption in step with the image. A separate cover
can be refreshed from the title and author with `./build.sh cover`.

## Reading and editing Markdown

The short, editable root file and its adjacent `assets/` directory are the
usual choice for a Markdown editor, a repository or a VS Code preview. The
standalone Markdown in `dist/` instead contains the JPEGs as data URLs in
reference definitions after the text. Pandoc displays them offline. Some
Markdown viewers suppress data URLs. In those viewers, open the root file
from the extracted project. EPUB and PDF embed their pictures directly.

## About the text

This is a reading edition of the supplied eBook no. 84 narrative. Its Chapter 1
identifies Elizabeth as the daughter of a Milanese nobleman, as in the 1831
revision. It does not contain Shelley’s 1831 introduction. The back matter
links to transcriptions of both historical editions and retains the supplied
full source license.

The narrative wording is preserved, including Walton’s return at the end of
Chapter 24. The edited master replaces the old contents list, marks verse
line breaks explicitly, and gives Walton’s closing section a navigation
heading. The plate captions, biographical notes and edition note are editorial.

## Verification

The supplied PDF and EPUB were checked against the entire narrative in
`raw/`. The EPUB has a native navigation menu, three labelled historical
images, and a separate typographic cover. The PDF has clickable contents and
chapter bookmarks. To repeat the standard EPUB validation with EPUBCheck
installed, run the following command.

```bash
epubcheck dist/frankenstein-illustrated.epub
```

To check an untouched copy of the project after downloading or transferring
it, run `sha256sum --check --quiet SHA256SUMS` from the project directory.
This manifest describes the distributed files. Editing or rebuilding can
change their checksums.
