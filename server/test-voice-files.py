"""Exercise voice storage on a disposable clean image, offline and without real recordings."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
INSTALL = """
| server |
(Smalltalk imageDirectory parent basename = 'sandbox' and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Sandbox only' ].
Rewire classPool at: #Sessions put: Dictionary new.
Rewire classPool at: #Client put: RwRelay new.
server := Smalltalk imageDirectory parent / 'server'.
#('remote-activity' 'remote-create' 'web-activity' 'executors' 'agent-reconnect'
  'session-archive' 'reply-files') do: [ :name |
    Smalltalk compiler evaluate: (server / ('install-', name, '.st')) contents ].
(Smalltalk compiler evaluate: (server / 'install-voice-files.st') contents)
    ifNotEmpty: [ self error: 'Non-idempotent voice installer' ].
"""


def main():
    with tempfile.TemporaryDirectory(prefix="rewire-voice-") as tmp:
        home = Path(tmp) / "sandbox"
        work = home / "workbench"
        work.mkdir(mode=0o700, parents=True)
        (home / "server").symlink_to(ROOT / "server", target_is_directory=True)
        source = ROOT / "workbench"
        for item in [source / "clean/Rewire.image", source / "clean/Rewire.changes",
                     *source.glob("*.sources")]:
            shutil.copyfile(item, work / item.name)

        def pharo(*args):
            subprocess.run([ROOT / "vm/pharo", "--headless", work / "Rewire.image", *args],
                           check=True, cwd=work, timeout=120,
                           env=dict(HOME=str(home), REWIRE_HOME=str(home), LANG="C.UTF-8", PATH=os.defpath))

        # Only the disposable VM is saved. No transport, upload or session in the live VM.
        setup = home / "prepare.st"
        setup.write_text(INSTALL, encoding="utf8")
        pharo("st", "--save", "--quit", setup)
        for name in ("test-web-media.st", "test-speech.st"):
            pharo("eval", f"Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / '{name}') contents")

        pharo("st", "--save", "--quit", ROOT / "server/test-voice-files.st")
        assert not list((work / "voice-files").glob("*.part"))
        assert b"W" * 4096 not in (work / "Rewire.image").read_bytes(), "Audio retained in snapshot"
        pharo("eval", """
            | session asset bytes |
            session := Rewire sessionAt: #voiceArchive.
            asset := ((session turns first at: 'parts') first at: 'id').
            bytes := session mediaBytes: asset.
            (session isArchived and: [ session migrateVoiceFiles = 0 and: [
                bytes size = 2400044 and: [ bytes last = 42 and: [ (bytes at: bytes size - 1) = 87 ] ] ] ])
                ifFalse: [ self error: 'Restart lost audio' ].
            'PASS migration, fallback, archived playback, snapshot exclusion and restart'
        """)


if __name__ == "__main__":
    main()
