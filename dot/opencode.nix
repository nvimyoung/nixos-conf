{ pkgs, ... }:
let
  # Skills are assembled from pinned upstream sources, so this repository does
  # not carry a skills/ directory or any other vendored skill files.
  cliAnythingSrc = pkgs.fetchFromGitHub {
    owner = "HKUDS";
    repo = "CLI-Anything";
    rev = "34f519533bc175d2fe287ab8316b0dd99bb9cc43";
    hash = "sha256-7l0VNER4czrpTk3aocmvzHM5XPnSf9Bz7RSrcw97ank=";
  };

  ffmpegSkillSrc = pkgs.fetchFromGitHub {
    owner = "kajisho5";
    repo = "ffmpeg-skill";
    rev = "e95e3b11ef057eb6533495ffb92de332f12a5379";
    hash = "sha256-cnoEJj37QxbfYUG/pD0a5GnOJxWeAO8ugen4t6QjIIw=";
  };

  watermarksSrc = pkgs.fetchFromGitHub {
    owner = "guillaumemeyer";
    repo = "watermarks-remover";
    rev = "5a62be6338d2812372b1da440e55c82922f97d53";
    hash = "sha256-SBpttTS5eY7iYA4UdSbCmQKtoHYqP6Uw3uO8nqza1tc=";
  };

  # Upstream's remove-ai-marks skill does not mention the service copy that is
  # bundled with this OpenCode installation; put that hint back.
  watermarksHint = pkgs.writeText "watermarks-hint.md" ''
    never fall back to local
    cleaning.

    A local copy of the service is bundled with this OpenCode installation at
    `~/.local/share/opencode/watermarks-remover`. Start it from that directory when
    no service answers:

    ```bash
    cd ~/.local/share/opencode/watermarks-remover
    nohup python3 service/scripts/server.py --host 127.0.0.1 --port 8765 \
      >/tmp/watermarks-remover.log 2>&1 &
    ```

    Start with the bundled `config/` as the working directory: `/clean` reads
    `config/clean_strategy.json`. Image and container metadata cleaning works out
    of the box; text Layer B additionally needs a configured rewrite backend (use
    the self-contained `clean-user-facing-text` skill for text-only work).
  '';

  patchRemoveAiMarks = pkgs.writeText "patch-remove-ai-marks.py" ''
    import os
    from pathlib import Path

    p = Path(os.environ["out"]) / "SKILL.md"
    s = p.read_text()
    old = "never fall back to local" + chr(10) + "cleaning:"
    new = Path(os.environ["HINT"]).read_text()
    assert old in s, "unexpected remove-ai-marks SKILL.md"
    p.write_text(s.replace(old, new, 1))
  '';

  removeAiMarksSkill = pkgs.runCommand "remove-ai-marks-skill" { } ''
    cp -R ${watermarksSrc}/skills/remove-ai-marks $out
    chmod -R u+w $out
    HINT=${watermarksHint} ${pkgs.python3}/bin/python3 ${patchRemoveAiMarks}
  '';

  # The upstream CLI-Anything repo ships a Codex-flavoured skill plus the
  # methodology resources as separate files. Assemble the same self-contained
  # layout that its installer produces and retarget it to OpenCode.
  cliAnythingSkill = pkgs.runCommand "cli-anything-skill" { } ''
    mkdir -p $out/references/commands $out/references/docs $out/references/guides $out/scripts/templates
    cp -R ${cliAnythingSrc}/codex-skill/. $out/
    cp ${cliAnythingSrc}/cli-anything-plugin/HARNESS.md $out/references/HARNESS.md
    cp ${cliAnythingSrc}/cli-anything-plugin/commands/*.md $out/references/commands/
    cp ${cliAnythingSrc}/cli-anything-plugin/guides/*.md $out/references/guides/
    cp ${cliAnythingSrc}/cli-anything-plugin/repl_skin.py $out/scripts/repl_skin.py
    cp ${cliAnythingSrc}/cli-anything-plugin/preview_bundle.py $out/scripts/preview_bundle.py
    cp ${cliAnythingSrc}/cli-anything-plugin/skill_generator.py $out/scripts/skill_generator.py
    cp ${cliAnythingSrc}/cli-anything-plugin/templates/* $out/scripts/templates/
    cp ${cliAnythingSrc}/docs/PREVIEW_PROTOCOL.md $out/references/docs/PREVIEW_PROTOCOL.md
    substituteInPlace $out/SKILL.md --replace-fail Codex OpenCode
  '';

  # The ffmpeg repository root is the skill itself; keep only runtime assets.
  ffmpegSkill = pkgs.runCommand "ffmpeg-skill" { } ''
    mkdir -p $out
    cp -R ${ffmpegSkillSrc}/SKILL.md ${ffmpegSkillSrc}/LICENSE \
      ${ffmpegSkillSrc}/docs ${ffmpegSkillSrc}/references \
      ${ffmpegSkillSrc}/scripts ${ffmpegSkillSrc}/templates $out/
  '';

  # youtube-watch has small local helper scripts and no upstream repository, so
  # its files are embedded here as base64 to keep the repository file-free.
  youtubeWatchSkill = pkgs.runCommand "youtube-watch-skill" { } ''
        mkdir -p $out/scripts
        base64 -d > $out/SKILL.md <<'EOF'
    LS0tCm5hbWU6IHlvdXR1YmUtd2F0Y2gKZGVzY3JpcHRpb246IFdhdGNoIGFuZCB1bmRlcnN0YW5k
    IGEgWW91VHViZSB2aWRlbyAob3IgcGxheWxpc3QsIFNob3J0LCBsaXZlIFZPRCkgd2l0aG91dCBh
    IGJyb3dzZXI6IHB1bGwgbWV0YWRhdGEsIGNoYXB0ZXJzIGFuZCB0aGUgZnVsbCB0cmFuc2NyaXB0
    LCB0aGVuIGxvb2sgYXQgc2FtcGxlZCBmcmFtZXMgd2l0aCBpbWFnZSByZWFkaW5nLiBVc2Ugd2hl
    biB0aGUgdXNlciBzaGFyZXMgYSBZb3VUdWJlL1lvdVR1YmUgTXVzaWMgbGluayBvciBhc2tzIHdo
    YXQgYSB2aWRlbyBzYXlzLCBzaG93cywgb3IgaXMgYWJvdXQsIG9yIGFza3MgdG8gc3VtbWFyaXpl
    LCBxdW90ZSwgdGltZXN0YW1wLCBvciBjb21wYXJlIHZpZGVvcy4gTmVlZHMgZmZtcGVnOyB5dC1k
    bHAgYW5kIGRlbm8gY29tZSBmcm9tIG5peC4KLS0tCgojIHlvdXR1YmUtd2F0Y2gKCllvdSBjYW5u
    b3QgcGxheSB2aWRlbywgYnV0IHlvdSBjYW4gcmVhZDogdHJhbnNjcmlwdHMgZ2l2ZSB0aGUgd29y
    ZHMsIHNhbXBsZWQgZnJhbWVzCmdpdmUgdGhlIHBpY3R1cmUsIGFuZCBjaGFwdGVyIGRhdGEgZ2l2
    ZXMgdGhlIHN0cnVjdHVyZS4gRG8gYm90aCB1bmxlc3MgdGhlIHVzZXIgb25seQphc2tzIGFib3V0
    IHNwZWVjaCAodGhlbiB0cmFuc2NyaXB0IGFsb25lIGlzIGVub3VnaCkgb3Igb25seSBhYm91dCB2
    aXN1YWxzIChmcmFtZXMgb25seSkuCgpBbGwgcGF0aHMgYmVsb3cgYXJlIHJlbGF0aXZlIHRvIHRo
    aXMgc2tpbGwncyBkaXJlY3RvcnkuCgojIyAwLiBDaGVjayB0aGUgdG9vbGNoYWluIChvbmNlIHBl
    ciBzZXNzaW9uKQoKYGBgYmFzaApTS0lMTD1+Ly5jb25maWcvb3BlbmNvZGUvc2tpbGxzL3lvdXR1
    YmUtd2F0Y2gKIiRTS0lMTC9zY3JpcHRzL3l0IiAtLXZlcnNpb24gICAgIyBwcmludHMgeXQtZGxw
    IHZlcnNpb247IGZpcnN0IHJ1biBtYXkgYnVpbGQgZnJvbSBuaXgKYGBgCgpJZiBpdCBmYWlscywg
    cmVwb3J0IGl0IGFuZCBzdG9wIOKAlCBkbyBub3Qgc2lsZW50bHkgZmFsbCBiYWNrIHRvIGd1ZXNz
    aW5nIHRoZSBjb250ZW50LgoKIyMgMS4gTWV0YWRhdGEgZmlyc3QKCmBgYGJhc2gKJFNLSUxML3Nj
    cmlwdHMveXQgLS1uby13YXJuaW5ncyAtLXNraXAtZG93bmxvYWQgXAogIC0tcHJpbnQgIiUodGl0
    bGUpcyB8ICUoY2hhbm5lbClzIHwgJShkdXJhdGlvbl9zdHJpbmcpcyB8ICUodXBsb2FkX2RhdGUp
    cyB8ICUodmlld19jb3VudClzIHZpZXdzIiBVUkwKYGBgCgpDaGFwdGVycyBhcmUgdGhlIGNoZWFw
    ZXN0IG91dGxpbmUgYW5kIG1ha2UgbGF0ZXIgdGltZXN0YW1wcyBhY2N1cmF0ZToKCmBgYGJhc2gK
    JFNLSUxML3NjcmlwdHMveXQgLS1uby13YXJuaW5ncyAtLXNraXAtZG93bmxvYWQgLS1wcmludCAi
    JShjaGFwdGVycylqIiBVUkwKYGBgCgpGb3IgYSBwbGF5bGlzdCwgYWRkIGAtLWZsYXQtcGxheWxp
    c3QgLS1wcmludCAiJShwbGF5bGlzdF9pbmRleClzICUodGl0bGUpcyJgIGZpcnN0OyBoYW5kbGUK
    b25lIHZpZGVvIGF0IGEgdGltZSB1bmxlc3MgdGhlIHVzZXIgYXNrZWQgYWJvdXQgdGhlIHdob2xl
    IGxpc3QuCgojIyAyLiBUcmFuc2NyaXB0IOKAlCB0aGUgd29yZHMKClByZWZlciBleGlzdGluZyBj
    YXB0aW9ucyBvdmVyIHNwZWVjaCByZWNvZ25pdGlvbjogdGhleSBhcmUgZmFzdGVyLCBmcmVlIGFu
    ZCB1c3VhbGx5CmJldHRlci4gTWFudWFsIGNhcHRpb25zIGJlYXQgYXV0by1nZW5lcmF0ZWQgb25l
    czsgZWl0aGVyIGJlYXRzIEFTUi4KCmBgYGJhc2gKIyB3aGF0IGlzIGF2YWlsYWJsZSAobWFudWFs
    IGZpcnN0LCB0aGVuICJhdXRvLWdlbmVyYXRlZCIgc2VjdGlvbikKJFNLSUxML3NjcmlwdHMveXQg
    LS1uby13YXJuaW5ncyAtLWxpc3Qtc3VicyBVUkwgfCB0YWlsIC00MApgYGAKCllvdVR1YmUgZXhw
    b3NlcyBhdXRvLXRyYW5zbGF0ZWQgdHJhY2tzIGZvciBtb3N0IGxhbmd1YWdlcywgc28gYHJ1YCBv
    ZnRlbiBleGlzdHMgZXZlbgp3aGVuIHRoZSB1cGxvYWRlciBvbmx5IHdyb3RlIEVuZ2xpc2gg4oCU
    IGJ1dCB0cmFuc2xhdGVkIHRyYWNrcyBhcmUgdGhlIG9uZXMgbW9zdCBvZnRlbgpyYXRlLWxpbWl0
    ZWQgKEhUVFAgNDI5KS4gUGljayB0aGUgc3Bva2VuIGxhbmd1YWdlIHdoZW4gaXQgZXhpc3RzIGFu
    ZCB0cmFuc2xhdGUgaW4geW91cgpvd24gYW5zd2VyIGlmIHRoZSB1c2VyIG5lZWRzIGFub3RoZXIg
    bGFuZ3VhZ2UuCgpgYGBiYXNoCm1rZGlyIC1wIC90bXAvb3BlbmNvZGUveXQgJiYgY2QgL3RtcC9v
    cGVuY29kZS95dAokU0tJTEwvc2NyaXB0cy95dCAtLW5vLXdhcm5pbmdzIC0tc2tpcC1kb3dubG9h
    ZCAtLXdyaXRlLXN1YnMgLS13cml0ZS1hdXRvLXN1YnMgXAogIC0tc3ViLWxhbmdzICJlbixlbi1V
    Uyxlbi1vcmlnLHJ1IiAtLXN1Yi1mb3JtYXQgdnR0IC0tY29udmVydC1zdWJzIHZ0dCBcCiAgLW8g
    IiUoaWQpcy4lKGV4dClzIiBVUkwKcHl0aG9uMyAiJFNLSUxML3NjcmlwdHMvc3ViczJ0ZXh0LnB5
    IiAqLmVuLnZ0dCAgICAgICAgICAjIGRlLWR1cGxpY2F0ZWQsIHRpbWVzdGFtcGVkCmBgYAoKTmFt
    ZSBsYW5ndWFnZXMgZXhhY3RseSAoYGVuYCwgYHJ1YCkuIGAtLXN1Yi1sYW5ncyAiZW4uKiJgIGFs
    c28gZG93bmxvYWRzIGV2ZXJ5CmF1dG8tdHJhbnNsYXRpb24sIHdoaWNoIGludml0ZXMgSFRUUCA0
    Mjk7IHdpZGVuIG9ubHkgaWYgdGhlIGV4YWN0IGNvZGVzIG1pc3MuCmBzdWJzMnRleHQucHlgIG9u
    bHkgcmVhZHMgVlRULCBzbyBrZWVwIGAtLXN1Yi1mb3JtYXQgdnR0YC4KCmBzdWJzMnRleHQucHlg
    IG1hcmtlcnMgYXJlIGBbbW06c3NdYCBldmVyeSAxNSBzIGJ5IGRlZmF1bHQgKGAtLXRpbWVzdGFt
    cHMgMzBgLCBgMGAgdG8gbXV0ZSkuClF1b3RlIHRob3NlIG1hcmtlcnMgd2hlbiBjaXRpbmcgYSBt
    b21lbnQ7IHRoZXkgbXVzdCBtYXRjaCB0aGUgdmlkZW8sIHNvIG5ldmVyIGludmVudCB0aGVtLgoK
    TG9uZyB2aWRlb3M6IHJlYWQgdGhlIHRyYW5zY3JpcHQgaW4gc2xpY2VzIGFyb3VuZCB0aGUgaW50
    ZXJlc3RpbmcgY2hhcHRlcnMgaW5zdGVhZCBvZgpkdW1waW5nIGFuIGhvdXIgb2YgdGV4dC4gQSAx
    MC1taW51dGUgdGFsayBpcyB+MS41IGsgd29yZHMg4oCUIGZpbmUgdG8gcmVhZCB3aG9sZS4KCiMj
    IDMuIEZyYW1lcyDigJQgdGhlIHBpY3R1cmUKCmBgYGJhc2gKJFNLSUxML3NjcmlwdHMvc25hcHNo
    b3Quc2ggVVJMIDAwOjAxOjMwIDAwOjAyOjAwIDYgNDgwCmBgYAoKU2l4IEpQRUdzLCB+MzAgcyBh
    cGFydCwgNDgwcCwgaW4gYSB0ZW1wIGRpcjsgZWFjaCBsaW5lIGlzIGBwYXRoICBAIHNlY29uZHNg
    LiBSZWFkIHRoZW0Kd2l0aCB0aGUgaW1hZ2UtcmVhZGluZyB0b29sIChub3QgYGNhdGApLiBBc2sg
    eW91cnNlbGYgcGVyIGZyYW1lOiB3aGF0IGlzIG9uIHNjcmVlbiDigJQKc2xpZGUgdGV4dCwgY2hh
    cnQsIGRlbW8gVUksIGEgcGVyc29uLCBhIHBsYWNlLCBjb2RlLCBhIHByb2R1Y3Q/CgpSdWxlcyBv
    ZiB0aHVtYjoKLSAxIGZyYW1lIHBlciAyMOKAkzMwIHMgZm9yIHRhbGtpbmcgaGVhZHMsIDEgcGVy
    IDXigJMxMCBzIGZvciBkZW1vcywgc2xpZGVzLCBjb2RlIG9yIGVkaXRzLgotIFpvb20gaW4gd2hl
    biB0ZXh0IG1hdHRlcnM6IGBmZm1wZWcgLWkgZnJhbWUuanBnIC12ZiAiY3JvcD1pdy8yOmloLzI6
    MDowLHNjYWxlPWl3KjI6LTEiIG91dC5qcGdgLgotIEdpdmUgdGltZXN0YW1wcyBhcyBgW21tOnNz
    XWAgaW4gdGhlIGFuc3dlciBzbyB0aGUgdXNlciBjYW4ganVtcCB0aGVyZS4KLSBOZXZlciBkZXNj
    cmliZSBhbnl0aGluZyB5b3UgZGlkIG5vdCBzZWUgaW4gYSBmcmFtZSBvciByZWFkIGluIGEgdHJh
    bnNjcmlwdC4KCiMjIDQuIE5vIGNhcHRpb25zPyBUcmFuc2NyaWJlIHRoZSBhdWRpbwoKYGBgYmFz
    aAokU0tJTEwvc2NyaXB0cy95dCAtcSAtLW5vLXdhcm5pbmdzIC1mICJiYS9iIiAtLWRvd25sb2Fk
    LXNlY3Rpb25zICIqU1RBUlQtRU5EIiAtbyAiY2xpcC4lKGV4dClzIiBVUkwKZmZtcGVnIC12IGVy
    cm9yIC15IC1pIGNsaXAuKiAtYXIgMTYwMDAgLWFjIDEgY2xpcC53YXYKbml4IHNoZWxsIG5peHBr
    Z3Mjd2hpc3Blci1jdHJhbnNsYXRlMiAtYyB3aGlzcGVyLWN0cmFuc2xhdGUyIGNsaXAud2F2IFwK
    ICAtLW1vZGVsIHNtYWxsIC0tbGFuZ3VhZ2UgYXV0byAtLW91dHB1dF9mb3JtYXQgdHh0IC0tb3V0
    cHV0X2RpciAuCmBgYAoKTW9kZWwgYHNtYWxsYCBpcyB0aGUgc3dlZXQgc3BvdDsgYHRpbnlgIGZv
    ciBhIHF1aWNrIGdpc3QsIGBtZWRpdW1gIGZvciBhY2NlbnRzIG9yIGphcmdvbi4KYC0tb3V0cHV0
    X2Zvcm1hdCB2dHRgIGdpdmVzIGN1ZSB0aW1lcyB5b3UgY2FuIHF1b3RlOyBgLS10YXNrIHRyYW5z
    bGF0ZWAgb3V0cHV0cyBFbmdsaXNoCmZyb20gYW55IGxhbmd1YWdlLiBPbmx5IHRyYW5zY3JpYmUg
    dGhlIHNlY3Rpb25zIHRoYXQgbWF0dGVyIOKAlCBhIHdob2xlIGhvdXIgb25seSBpZiBhc2tlZC4K
    Rmlyc3QgcnVuIGRvd25sb2FkcyB0aGUgbW9kZWwgZnJvbSBIdWdnaW5nIEZhY2UgKH43NSBNQiB0
    aW55LCB+NDgwIE1CIHNtYWxsKSBpbnRvCmB+Ly5jYWNoZS93aGlzcGVyYDsgdGhlICJ1bmF1dGhl
    bnRpY2F0ZWQgcmVxdWVzdHMiIHdhcm5pbmcgaXMgaGFybWxlc3MuCgojIyA1LiBBbnN3ZXIgc2hh
    cGUKCkxlYWQgd2l0aCBhIDLigJM0IHNlbnRlbmNlIGFuc3dlciB0byB3aGF0IHdhcyBhY3R1YWxs
    eSBhc2tlZCwgdGhlbiB0aGUgZXZpZGVuY2U6CmtleSBwb2ludHMgd2l0aCBgW21tOnNzXWAsIHF1
    b3RlcyBrZXB0IHZlcmJhdGltIGFuZCBzaG9ydCwgYW5kIHdoYXQgdGhlIHZpc3VhbHMgc2hvdy4K
    U2F5IHBsYWlubHkgd2hlbiBzb21ldGhpbmcgd2FzIG5vdCB2aXNpYmxlIG9yIG5vdCBzYWlkLiBJ
    ZiB0aGUgdXNlciB3YW50cyB0aGUgZnVsbAp0cmFuc2NyaXB0LCBzYXZlIGl0IHRvIGEgZmlsZSBh
    bmQgZ2l2ZSB0aGUgcGF0aCBpbnN0ZWFkIG9mIHBhc3RpbmcgdGhvdXNhbmRzIG9mIHdvcmRzLgoK
    IyMgVHJvdWJsZXNob290aW5nCgp8IFN5bXB0b20gfCBGaXggfAp8LS0tfC0tLXwKfCBgU2lnbiBp
    biB0byBjb25maXJtIHlvdSdyZSBub3QgYSBib3RgIHwgUmV0cnkgb25jZTsgdGhlbiBhZGQgYC0t
    Y29va2llcy1mcm9tLWJyb3dzZXIgZmlyZWZveGAgKG9yIGNocm9tZSkgfAp8IGBuIGNoYWxsZW5n
    ZSBzb2x2aW5nIGZhaWxlZGAsIGZvcm1hdHMgbWlzc2luZyB8IGAkU0tJTEwvc2NyaXB0cy95dGAg
    bXVzdCBydW4gd2l0aCBkZW5vIHByZXNlbnQg4oCUIG5ldmVyIGNhbGwgcGxhaW4gYHl0LWRscGAg
    fAp8IGBSZXF1ZXN0ZWQgZm9ybWF0IGlzIG5vdCBhdmFpbGFibGVgIHwgRHJvcCB0aGUgYC1mYCBm
    aWx0ZXIsIG9yIHVzZSBgLWYgImJ2KltoZWlnaHQ8PTQ4MF0vYiJgIHwKfCBBZ2UtcmVzdHJpY3Rl
    ZCAvIG1lbWJlcnMtb25seSB8IE5lZWRzIGNvb2tpZXMgZnJvbSBhIHNpZ25lZC1pbiBicm93c2Vy
    OyB0ZWxsIHRoZSB1c2VyLCBkb24ndCBndWVzcyB8CnwgTGl2ZSBzdHJlYW0sIG5vdCBhIFZPRCB8
    IE9ubHkgdGhlIGVsYXBzZWQgcGFydCBleGlzdHM7IHVzZSBgLS1saXZlLWZyb20tc3RhcnRgIGZv
    ciBEVlIgfAp8IE5vIHN1YnMgYXQgYWxsIHwgU2VjdGlvbiA0LCBBU1Igb24gdGhlIGludGVyZXN0
    aW5nIG1pbnV0ZXMgfAp8IGBIVFRQIEVycm9yIDQyOWAgb24gc3VidGl0bGVzIHwgVHJhbnNsYXRl
    ZCB0cmFja3MgZ2V0IHRocm90dGxlZDsgZmV0Y2ggdGhlIHNwb2tlbiBsYW5ndWFnZSBhbmQgdHJh
    bnNsYXRlIGluIHlvdXIgYW5zd2VyLCBvciB1c2UgQVNSIHwKfCBQbGF5bGlzdCBsaW5rIHwgYC0t
    ZmxhdC1wbGF5bGlzdGAgdG8gbGlzdCwgdGhlbiB3b3JrIHBlciB2aWRlbyB8CnwgSHVnZSBmaWxl
    IC8gc2xvdyBkb3dubG9hZCB8IGAtLWRvd25sb2FkLXNlY3Rpb25zICIqU1RBUlQtRU5EImAgYW5k
    IGAtZiAiYnYqW2hlaWdodDw9NDgwXSJgIHwK
    EOF
        base64 -d > $out/scripts/yt <<'EOF'
    IyEvdXNyL2Jpbi9lbnYgYmFzaAojIHl0LWRscCB3aXRoIGEgSlMgcnVudGltZSAoZGVubykgc28g
    WW91VHViZSBmb3JtYXRzIHN0YXkgdW5sb2NrZWQuCiMgVXNlcyBhIGxvY2FsIHl0LWRscC9kZW5v
    IHdoZW4gcHJlc2VudCwgb3RoZXJ3aXNlIHJ1bnMgdGhlbSBmcm9tIG5peHBrZ3MuCnNldCAtZXVv
    IHBpcGVmYWlsCgppZiBjb21tYW5kIC12IHl0LWRscCA+L2Rldi9udWxsIDI+JjEgJiYgY29tbWFu
    ZCAtdiBkZW5vID4vZGV2L251bGwgMj4mMTsgdGhlbgogIGV4ZWMgeXQtZGxwICIkQCIKZmkKCmlm
    ICEgY29tbWFuZCAtdiBuaXggPi9kZXYvbnVsbCAyPiYxOyB0aGVuCiAgZWNobyAieXQ6IG5lZWQg
    eXQtZGxwK2Rlbm8sIG9yIG5peCB0byBmZXRjaCB0aGVtIiA+JjIKICBleGl0IDEyNwpmaQoKZXhl
    YyBuaXggc2hlbGwgbml4cGtncyN5dC1kbHAgbml4cGtncyNkZW5vIC0tY29tbWFuZCB5dC1kbHAg
    IiRAIgo=
    EOF
        base64 -d > $out/scripts/snapshot.sh <<'EOF'
    IyEvdXNyL2Jpbi9lbnYgYmFzaAojIERvd25sb2FkIGEgc2xpY2Ugb2YgYSB2aWRlbyBhbmQgZXh0
    cmFjdCBldmVubHkgc3BhY2VkIGZyYW1lcyBhcyBKUEVHcy4KIyB1c2FnZTogc25hcHNob3Quc2gg
    VVJMIFNUQVJUIEVORCBbRlJBTUVTXSBbSEVJR0hUXQojICAgU1RBUlQvRU5EIGFjY2VwdCBzZWNv
    bmRzIG9yIEhIOk1NOlNTIChFTkQgZGVmYXVsdHMgdG8gU1RBUlQrMTApCiMgICBGUkFNRVMgZGVm
    YXVsdCA0LCBIRUlHSFQgZGVmYXVsdCA0ODAgKGtlZXAgc21hbGw6IGZyYW1lcyBhcmUgcmVhZCBh
    cyBpbWFnZXMpCiMgUHJpbnRzIG9uZSAiPHBhdGg+ICBAIDxzZWNvbmRzPiIgbGluZSBwZXIgZnJh
    bWUuCnNldCAtZXVvIHBpcGVmYWlsCgp1cmw9JHsxOj91c2FnZTogc25hcHNob3Quc2ggVVJMIFNU
    QVJUIEVORCBbRlJBTUVTXSBbSEVJR0hUXX0Kc3RhcnQ9JHsyOj9taXNzaW5nIFNUQVJUfQplbmQ9
    JHszOi19CmZyYW1lcz0kezQ6LTR9CmhlaWdodD0kezU6LTQ4MH0KCnRvX3NlYygpIHsKICBhd2sg
    LXYgdD0iJDEiICdCRUdJTnsKICAgIG49c3BsaXQodCxwLCI6Iik7IHM9MAogICAgZm9yKGk9MTtp
    PD1uO2krKykgcz1zKjYwK3BbaV0KICAgIHByaW50ZiAiJWQiLCBzCiAgfScKfQoKcz0kKHRvX3Nl
    YyAiJHN0YXJ0IikKaWYgWyAteiAiJGVuZCIgXTsgdGhlbiBlPSQoKHMgKyAxMCkpOyBlbHNlIGU9
    JCh0b19zZWMgIiRlbmQiKTsgZmkKWyAiJGUiIC1ndCAiJHMiIF0gfHwgeyBlY2hvICJzbmFwc2hv
    dDogRU5EIG11c3QgYmUgYWZ0ZXIgU1RBUlQiID4mMjsgZXhpdCAyOyB9CgpoZXJlPSQoY2QgIiQo
    ZGlybmFtZSAiJDAiKSIgJiYgcHdkKQp3b3JrPSQobWt0ZW1wIC1kICIke1RNUERJUjotL3RtcH0v
    b3BlbmNvZGUveXQtc25hcC1YWFhYWFgiKQoKZG93bmxvYWQoKSB7CiAgIiRoZXJlL3l0IiAtcSAt
    LW5vLXdhcm5pbmdzIFwKICAgIC1mICJidipbaGVpZ2h0PD0ke2hlaWdodH1dW2V4dD1tcDRdL2J2
    KltoZWlnaHQ8PSR7aGVpZ2h0fV0vYltoZWlnaHQ8PSR7aGVpZ2h0fV0iIFwKICAgIC0tZG93bmxv
    YWQtc2VjdGlvbnMgIioke3N9LSR7ZX0iIFwKICAgIC1vICIkd29yay9zbGljZS4lKGV4dClzIiAi
    JHVybCIgPi9kZXYvbnVsbAp9CgojIFNlY3Rpb24gZG93bmxvYWRzIG9jY2FzaW9uYWxseSBmYWls
    IG9uIGEgdGhyb3R0bGVkIHNlZ21lbnQ7IG9uZSByZXRyeSBpcyBlbm91Z2guCmRvd25sb2FkIHx8
    IHsgcm0gLWYgIiR3b3JrIi9zbGljZS4qOyBzbGVlcCAyOyBkb3dubG9hZDsgfQoKc3JjPSQobHMg
    IiR3b3JrIi9zbGljZS4qIDI+L2Rldi9udWxsIHwgaGVhZCAtMSkKWyAtbiAiJHNyYyIgXSB8fCB7
    IGVjaG8gInNuYXBzaG90OiBkb3dubG9hZCBwcm9kdWNlZCBubyBmaWxlIiA+JjI7IGV4aXQgMzsg
    fQoKZHVyPSQoKGUgLSBzKSkKY29tbWFuZCAtdiBmZm1wZWcgPi9kZXYvbnVsbCB8fCB7IGVjaG8g
    InNuYXBzaG90OiBmZm1wZWcgbm90IGZvdW5kIiA+JjI7IGV4aXQgMTI3OyB9CmZmbXBlZyAtdiBl
    cnJvciAteSAtaSAiJHNyYyIgXAogIC12ZiAiZnBzPSR7ZnJhbWVzfS8ke2R1cn0sc2NhbGU9LTI6
    JHtoZWlnaHR9IiAtcTp2IDMgXAogICIkd29yay9mXyUwMmQuanBnIgoKaT0xCmZvciBmIGluICIk
    d29yayIvZl8qLmpwZzsgZG8KICB0PSQoYXdrIC12IHM9IiRzIiAtdiBkPSIkZHVyIiAtdiBpPSIk
    aSIgLXYgbj0iJGZyYW1lcyIgJ0JFR0lOe3ByaW50ZiAiJS4xZiIsIHMgKyAoaS0wLjUpKmQvbn0n
    KQogIHByaW50ZiAnJXMgIEAgJXNcbicgIiRmIiAiJHQiCiAgaT0kKChpICsgMSkpCmRvbmUK
    EOF
        base64 -d > $out/scripts/subs2text.py <<'EOF'
    IyEvdXNyL2Jpbi9lbnYgcHl0aG9uMwoiIiJUdXJuIGEgV2ViVlRUIHRyYW5zY3JpcHQgKFlvdVR1
    YmUgbWFudWFsIG9yIGF1dG8gY2FwdGlvbnMpIGludG8gY2xlYW4gdGV4dC4KCkF1dG8gY2FwdGlv
    bnMgcmVwZWF0IHRoZW1zZWx2ZXMgd2hpbGUgc2Nyb2xsaW5nLCBzbyBjdWVzIGFyZSBkaWZmZWQg
    YWdhaW5zdCB0aGUKcHJldmlvdXMgY3VlIGluc3RlYWQgb2YgY29uY2F0ZW5hdGVkLiBPdXRwdXQg
    aXMgb25lIHBhcmFncmFwaCBwZXIgcGF1c2Uvc2VudGVuY2UKYm91bmRhcnksIHByZWZpeGVkIHdp
    dGggdGhlIHN0YXJ0IHRpbWUgb2YgaXRzIGZpcnN0IGN1ZS4KCnVzYWdlOiBzdWJzMnRleHQucHkg
    RklMRS52dHQgWy0tcmF3XSBbLS10aW1lc3RhbXBzIDBdIFstLWdhcCAyLjBdCiAgLS1yYXcgICAg
    ICAgICAga2VlcCBldmVyeSBjdWUsIG5vIGRlLWR1cGxpY2F0aW9uCiAgLS10aW1lc3RhbXBzIE4g
    cHJpbnQgYSBbbW06c3NdIG1hcmtlciBldmVyeSBOIHNlY29uZHMgKGRlZmF1bHQgMTUsIDAgPSBu
    ZXZlcikKICAtLWdhcCBTICAgICAgICBzdGFydCBhIG5ldyBwYXJhZ3JhcGggYWZ0ZXIgUyBzZWNv
    bmRzIG9mIHNpbGVuY2UgKGRlZmF1bHQgMTApCiIiIgppbXBvcnQgYXJncGFyc2UKaW1wb3J0IHJl
    CmltcG9ydCBzeXMKCkNVRV9USU1FID0gcmUuY29tcGlsZSgKICAgIHIiXihcZHsxLDJ9Oik/KFxk
    ezEsMn0pOihcZHsyfSlbLixdKFxkezN9KVxzKi0tPlxzKihcZHsxLDJ9Oik/KFxkezEsMn0pOihc
    ZHsyfSlbLixdKFxkezN9KSIKKQpUQUdTID0gcmUuY29tcGlsZShyIjxbXj5dKj4iKQpJTkxJTkVf
    VFMgPSByZS5jb21waWxlKHIiPFxkezEsMn06XGR7Mn1bOi5dXGR7M30+IikKCgpkZWYgc2Vjb25k
    cyhncm91cHMpOgogICAgaCwgbSwgcywgbXMgPSBncm91cHMKICAgIHRvdGFsID0gaW50KG0pICog
    NjAgKyBpbnQocykgKyBpbnQobXMpIC8gMTAwMC4wCiAgICBpZiBoIGlzIG5vdCBOb25lOgogICAg
    ICAgIHRvdGFsICs9IGludChoLnJzdHJpcCgiOiIpKSAqIDM2MDAKICAgIHJldHVybiB0b3RhbAoK
    CmRlZiBwYXJzZShwYXRoKToKICAgIHJhdyA9IG9wZW4ocGF0aCwgZW5jb2Rpbmc9InV0Zi04Iiwg
    ZXJyb3JzPSJyZXBsYWNlIikucmVhZCgpCiAgICByYXcgPSByYXcucmVwbGFjZSgiXHJcbiIsICJc
    biIpLnJlcGxhY2UoIlxyIiwgIlxuIikKICAgIGN1ZXMgPSBbXQogICAgZm9yIGJsb2NrIGluIHJl
    LnNwbGl0KHIiXG57Mix9IiwgcmF3KToKICAgICAgICBsaW5lcyA9IFtsbiBmb3IgbG4gaW4gYmxv
    Y2suc3BsaXQoIlxuIikgaWYgbG4uc3RyaXAoKV0KICAgICAgICBpZiBub3QgbGluZXMgb3IgbGlu
    ZXNbMF0uc3RhcnRzd2l0aCgoIldFQlZUVCIsICJOT1RFIiwgIktpbmQ6IiwgIkxhbmd1YWdlOiIp
    KToKICAgICAgICAgICAgY29udGludWUKICAgICAgICBtID0gTm9uZQogICAgICAgIGlkeCA9IDAK
    ICAgICAgICBmb3IgaSwgbG4gaW4gZW51bWVyYXRlKGxpbmVzKToKICAgICAgICAgICAgbSA9IENV
    RV9USU1FLm1hdGNoKGxuLnN0cmlwKCkpCiAgICAgICAgICAgIGlmIG06CiAgICAgICAgICAgICAg
    ICBpZHggPSBpICsgMQogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICBpZiBub3QgbToKICAg
    ICAgICAgICAgY29udGludWUKICAgICAgICBzdGFydCA9IHNlY29uZHMobS5ncm91cHMoKVswOjRd
    KQogICAgICAgIHRleHRfbGluZXMgPSBbXQogICAgICAgIGZvciBsbiBpbiBsaW5lc1tpZHg6XToK
    ICAgICAgICAgICAgbG4gPSBJTkxJTkVfVFMuc3ViKCIiLCBUQUdTLnN1YigiIiwgbG4pKQogICAg
    ICAgICAgICBsbiA9IHJlLnN1YihyIlxzKyIsICIgIiwgbG4pLnN0cmlwKCkKICAgICAgICAgICAg
    aWYgbG46CiAgICAgICAgICAgICAgICB0ZXh0X2xpbmVzLmFwcGVuZChsbikKICAgICAgICBpZiB0
    ZXh0X2xpbmVzOgogICAgICAgICAgICBjdWVzLmFwcGVuZCgoc3RhcnQsIHRleHRfbGluZXMpKQog
    ICAgcmV0dXJuIGN1ZXMKCgpkZWYgZGVkdXBlKGN1ZXMpOgogICAgIiIiQ29sbGFwc2UgWW91VHVi
    ZSdzIHJvbGxpbmcgY2FwdGlvbnMuCgogICAgQXV0byBjYXB0aW9ucyBzaG93IGEgdHdvLWxpbmUg
    d2luZG93IHRoYXQgc2xpZGVzOiBjdWUgTiBpcyAiQSAvIEIiLCBjdWUgTisxIGlzCiAgICAiQiAv
    IEMiLiBMaW5lcyBhbHJlYWR5IHNob3duIGJ5IHRoZSBwcmV2aW91cyBjdWUgYXJlIGRyb3BwZWQs
    IHRoZSByZXN0IGtlcHQuCiAgICBNYW51YWwgY2FwdGlvbnMgbmV2ZXIgcmVwZWF0LCBzbyBub3Ro
    aW5nIGlzIGxvc3QgdGhlcmUuCiAgICAiIiIKICAgIHByZXYsIG91dCA9IFtdLCBbXQogICAgZm9y
    IHN0YXJ0LCBsaW5lcyBpbiBjdWVzOgogICAgICAgIG5ldyA9IFtsbiBmb3IgbG4gaW4gbGluZXMg
    aWYgbG4gbm90IGluIHByZXZdCiAgICAgICAgcHJldiA9IGxpbmVzCiAgICAgICAgaWYgbmV3Ogog
    ICAgICAgICAgICBvdXQuYXBwZW5kKChzdGFydCwgIiAiLmpvaW4obmV3KS5zdHJpcCgpKSkKICAg
    IHJldHVybiBvdXQKCgpkZWYgbW1zcyh0KToKICAgIHQgPSBpbnQodCkKICAgIHJldHVybiBmInt0
    IC8vIDYwOjAyZH06e3QgJSA2MDowMmR9IgoKCmRlZiByZW5kZXIoY3VlcywgZXZlcnk9MTUuMCwg
    Z2FwPTEwLjApOgogICAgIiIiR3JvdXAgY3VlcyBpbnRvIHBhcmFncmFwaHM6IHNlbnRlbmNlIGVu
    ZHMsIHJlYWwgcGF1c2VzLCBvciBsb25nIHJ1bnMuIiIiCiAgICBjaHVua3MsIGJ1ZiwgYnVmX3N0
    YXJ0LCBsYXN0X2VuZCA9IFtdLCBbXSwgMC4wLCAwLjAKICAgIGZvciBzdGFydCwgdGV4dCBpbiBj
    dWVzOgogICAgICAgIGlmIGJ1ZjoKICAgICAgICAgICAgcGF1c2UgPSBzdGFydCAtIGxhc3RfZW5k
    CiAgICAgICAgICAgIGRvbmUgPSBidWZbLTFdLnJzdHJpcCgpWy0xOl0gaW4gIi4hPyIKICAgICAg
    ICAgICAgaWYgKGRvbmUgYW5kIGxlbigiICIuam9pbihidWYpKSA+IDQwKSBvciAocGF1c2UgPiBn
    YXApIG9yIFwKICAgICAgICAgICAgICAgICAgICBsZW4oIiAiLmpvaW4oYnVmKSkgPiA5MDA6CiAg
    ICAgICAgICAgICAgICBjaHVua3MuYXBwZW5kKChidWZfc3RhcnQsICIgIi5qb2luKGJ1ZikpKQog
    ICAgICAgICAgICAgICAgYnVmID0gW10KICAgICAgICBpZiBub3QgYnVmOgogICAgICAgICAgICBi
    dWZfc3RhcnQsIGJ1ZiwgbGFzdF9lbmQgPSBzdGFydCwgW3RleHRdLCBzdGFydAogICAgICAgICAg
    ICBjb250aW51ZQogICAgICAgIGJ1Zi5hcHBlbmQodGV4dCkKICAgICAgICBsYXN0X2VuZCA9IHN0
    YXJ0CiAgICBpZiBidWY6CiAgICAgICAgY2h1bmtzLmFwcGVuZCgoYnVmX3N0YXJ0LCAiICIuam9p
    bihidWYpKSkKCiAgICBvdXQsIG5leHRfbWFyayA9IFtdLCAwLjAKICAgIGZvciBzdGFydCwgdGV4
    dCBpbiBjaHVua3M6CiAgICAgICAgaWYgZXZlcnkgPiAwIGFuZCBzdGFydCA+PSBuZXh0X21hcms6
    CiAgICAgICAgICAgIG91dC5hcHBlbmQoZiJbe21tc3Moc3RhcnQpfV0ge3RleHR9IikKICAgICAg
    ICAgICAgbmV4dF9tYXJrID0gc3RhcnQgKyBldmVyeQogICAgICAgIGVsc2U6CiAgICAgICAgICAg
    IG91dC5hcHBlbmQodGV4dCkKICAgIHJldHVybiAiXG5cbiIuam9pbihvdXQpCgoKZGVmIG1haW4o
    KToKICAgIGFwID0gYXJncGFyc2UuQXJndW1lbnRQYXJzZXIoKQogICAgYXAuYWRkX2FyZ3VtZW50
    KCJmaWxlIikKICAgIGFwLmFkZF9hcmd1bWVudCgiLS1yYXciLCBhY3Rpb249InN0b3JlX3RydWUi
    KQogICAgYXAuYWRkX2FyZ3VtZW50KCItLXRpbWVzdGFtcHMiLCB0eXBlPWZsb2F0LCBkZWZhdWx0
    PTE1LjApCiAgICBhcC5hZGRfYXJndW1lbnQoIi0tZ2FwIiwgdHlwZT1mbG9hdCwgZGVmYXVsdD0x
    MC4wKQogICAgYSA9IGFwLnBhcnNlX2FyZ3MoKQogICAgY3VlcyA9IHBhcnNlKGEuZmlsZSkKICAg
    IGlmIGEucmF3OgogICAgICAgIGN1ZXMgPSBbKHQsICIgIi5qb2luKGxpbmVzKSkgZm9yIHQsIGxp
    bmVzIGluIGN1ZXNdCiAgICBlbHNlOgogICAgICAgIGN1ZXMgPSBkZWR1cGUoY3VlcykKICAgIHRl
    eHQgPSByZW5kZXIoY3VlcywgYS50aW1lc3RhbXBzLCBhLmdhcCkKICAgIGlmIG5vdCB0ZXh0Ogog
    ICAgICAgIHByaW50KCJzdWJzMnRleHQ6IG5vIGN1ZXMgcGFyc2VkIiwgZmlsZT1zeXMuc3RkZXJy
    KQogICAgICAgIHJldHVybiAxCiAgICBwcmludCh0ZXh0KQogICAgcmV0dXJuIDAKCgppZiBfX25h
    bWVfXyA9PSAiX19tYWluX18iOgogICAgc3lzLmV4aXQobWFpbigpKQo=
    EOF
        chmod +x $out/scripts/yt $out/scripts/snapshot.sh
  '';

in
{
  # OpenCode terminal client.
  programs.opencode = {
    enable = true;

    # OpenCode rewrites cli.json from the TUI, so keep mutable settings and
    # put declarative values in a separate home-manager-cli.json layer.
    mutableSettings = true;

    # One directory per skill, assembled from the pinned sources above.
    skills = {
      cli-anything = "${cliAnythingSkill}";
      cli-anything-anygen = "${cliAnythingSrc}/skills/cli-anything-anygen";
      cli-anything-blender = "${cliAnythingSrc}/skills/cli-anything-blender";
      cli-anything-drawio = "${cliAnythingSrc}/skills/cli-anything-drawio";
      cli-anything-gimp = "${cliAnythingSrc}/skills/cli-anything-gimp";
      cli-anything-godot = "${cliAnythingSrc}/skills/cli-anything-godot";
      cli-anything-libreoffice = "${cliAnythingSrc}/skills/cli-anything-libreoffice";
      cli-anything-ollama = "${cliAnythingSrc}/skills/cli-anything-ollama";
      clean-user-facing-text = "${watermarksSrc}/skills/clean-user-facing-text";
      ffmpeg-skill = "${ffmpegSkill}";
      remove-ai-marks = "${removeAiMarksSkill}";
      youtube-watch = "${youtubeWatchSkill}";
    };

    cli.theme = {
      name = "system";
      mode = "system";
    };
  };
}
