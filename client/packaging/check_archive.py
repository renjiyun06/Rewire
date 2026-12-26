"""Exercise the release workflow against a built pair, entirely in a scratch folder."""
from pathlib import Path
import sys
import tempfile
import unittest

import release


class ArchiveTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.version = release.version()
        cls.source = Path(sys.argv[1]).resolve()
        cls.temp = tempfile.TemporaryDirectory(prefix="rewire archive ")
        cls.addClassCleanup(cls.temp.cleanup)
        cls.root = Path(cls.temp.name)

    def setUp(self):
        self.bundle = self.root / self._testMethodName
        release.archive(self.source, self.bundle, self.version)

    def test_archive_preserves_binaries_and_rejects_overwrite(self):
        release.check(self.bundle, self.version)
        with self.assertRaisesRegex(ValueError, "already exists"):
            release.archive(self.source, self.bundle, self.version)
        for name in (*release.names(self.version), release.SUMS):
            self.assertEqual(release.sha(self.bundle / name), release.sha(self.source / name))

    def test_invalid_checksum_cannot_be_archived(self):
        (self.bundle / release.SUMS).write_text("bad checksum\n")
        dest = self.root / "should-not-exist"
        with self.assertRaisesRegex(ValueError, "SHA256SUMS"):
            release.archive(self.bundle, dest, self.version)
        self.assertFalse(dest.exists())

    def test_stale_page_and_missing_asset(self):
        page = self.bundle / "index.html"
        original = page.read_bytes()
        page.write_bytes(original + b"changed")
        with self.assertRaisesRegex(ValueError, "Download page"):
            release.check(self.bundle, self.version)
        page.write_bytes(original)
        (self.bundle / "wordmark.svg").unlink()
        with self.assertRaises(FileNotFoundError):
            release.check(self.bundle, self.version)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Pass an existing build directory")
    unittest.main(argv=[sys.argv[0]], verbosity=2)
