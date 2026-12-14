# gig

A gitignore file generator using zig.  
Depends on a fork of the `github/gitignore` directory. 

## tech 

language : zig (0.16.0)

## Releases

Download the archive for your operating system and CPU from [GitHub Releases](https://github.com/Shorotshishir/gigzig/releases). Extract it to get `gig` or `gig.exe`.

To publish, tag the desired commit on Codeberg with the version from `build.zig.zon` (for example, `v0.1.2`). Once that tag appears on GitHub, open [Actions → Release gig](https://github.com/Shorotshishir/gigzig/actions/workflows/release.yml), select **Run workflow**, and enter the tag. The workflow publishes the Linux, macOS, and Windows archives under the release’s **Assets**.
