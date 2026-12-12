import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest


SCRIPT = (
    Path(__file__).resolve().parents[1]
    / "home/dot_local/bin/executable_dotfiles-sweep"
)


class SweepTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        root = Path(self.temp.name)
        self.home = root / "home"
        self.home.mkdir()
        self.source = root / "source"
        self.source.mkdir()
        config = root / "chezmoi.toml"
        config.write_text('[data]\nlabel = "managed"\n')
        self.bases = {
            ".zshrc": b"# managed\n",
            ".zshenv": b"# managed environment\n",
            ".gitconfig": (
                b"[user]\n    name = Managed\n"
                b"[include]\n    path = ~/.gitconfig.local\n"
            ),
        }
        for name, contents in self.bases.items():
            if name == ".zshrc":
                (self.source / "dot_zshrc.tmpl").write_text("# {{ .label }}\n")
            else:
                (self.source / ("dot_" + name[1:])).write_bytes(contents)
            (self.home / name).write_bytes(contents)
        bin_dir = root / "bin"
        bin_dir.mkdir()
        chezmoi = shutil.which("chezmoi")
        self.assertIsNotNone(chezmoi, "tests require chezmoi")
        wrapper = bin_dir / "chezmoi"
        wrapper.write_text(
            "#!/bin/sh\nexec "
            + shlex.join(
                [
                    chezmoi,
                    "--source", str(self.source),
                    "--destination", str(self.home),
                    "--config", str(config),
                ]
            )
            + ' "$@"\n'
        )
        wrapper.chmod(0o755)
        self.env = {
            **os.environ,
            "HOME": str(self.home),
            "XDG_STATE_HOME": str(self.home / ".local/state"),
            "PATH": str(bin_dir) + os.pathsep + os.environ["PATH"],
        }

    def run_sweep(self, *args, status=0):
        result = subprocess.run(
            [sys.executable, str(SCRIPT), *map(str, args)],
            env=self.env,
            capture_output=True,
            text=True,
        )
        self.assertEqual(result.returncode, status, result.stdout + result.stderr)
        return result

    def test_shell_append_preserves_bytes_permissions_and_backups(self):
        target = self.home / ".zshrc"
        local = self.home / ".zshrc.local"
        suffix = b'\nexport TOOL="spaces and \xc3\xa9"\n# no final newline'
        original_local = b"# existing local without final newline"
        target.write_bytes(self.bases[".zshrc"] + suffix)
        target.chmod(0o640)
        local.write_bytes(original_local)
        local.chmod(0o600)

        self.run_sweep()

        self.assertEqual(target.read_bytes(), self.bases[".zshrc"])
        self.assertEqual(local.read_bytes(), original_local + b"\n" + suffix)
        self.assertEqual(target.stat().st_mode & 0o777, 0o640)
        self.assertEqual(local.stat().st_mode & 0o777, 0o600)
        backups = list((self.home / ".local/state").glob("dotfiles-sweep.*"))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].stat().st_mode & 0o777, 0o700)
        self.assertEqual(
            (backups[0] / ".zshrc").read_bytes(), self.bases[".zshrc"] + suffix
        )
        self.assertEqual((backups[0] / ".zshrc.local").read_bytes(), original_local)
        self.run_sweep()
        self.assertEqual(local.read_bytes(), original_local + b"\n" + suffix)

    def test_git_credential_block_moves_and_remains_effective(self):
        target = self.home / ".gitconfig"
        suffix = (
            b'\n[credential "azrepos:org/example"]\n'
            b"    azureAuthority = https://login.microsoftonline.com/example\n"
        )
        target.write_bytes(self.bases[".gitconfig"] + suffix)
        self.run_sweep(target)
        local = self.home / ".gitconfig.local"
        self.assertEqual(target.read_bytes(), self.bases[".gitconfig"])
        self.assertEqual(local.read_bytes(), suffix)
        self.assertEqual(local.stat().st_mode & 0o777, 0o600)
        result = subprocess.run(
            [
                "git", "config", "--file", str(target), "--includes",
                "--get", "credential.azrepos:org/example.azureAuthority",
            ],
            env=self.env, capture_output=True, text=True, check=True,
        )
        self.assertEqual(
            result.stdout.strip(), "https://login.microsoftonline.com/example"
        )

    def test_non_append_edits_stay_visible_while_other_files_are_swept(self):
        target = self.home / ".gitconfig"
        edited = self.bases[".gitconfig"].replace(b"Managed", b"Edited")
        edited += b'\n[credential "example"]\n    helper = example\n'
        target.write_bytes(edited)
        shell = self.home / ".zshenv"
        shell.write_bytes(self.bases[".zshenv"] + b"export TOOL=1\n")
        self.run_sweep(status=1)
        self.assertEqual(target.read_bytes(), edited)
        self.assertFalse((self.home / ".gitconfig.local").exists())
        self.assertEqual(shell.read_bytes(), self.bases[".zshenv"])
        self.assertEqual(
            (self.home / ".zshenv.local").read_bytes(), b"export TOOL=1\n"
        )

    def test_dry_run_changes_nothing(self):
        target = self.home / ".zshrc"
        contents = self.bases[".zshrc"] + b"export TOOL=1\n"
        target.write_bytes(contents)
        result = self.run_sweep("--dry-run")
        self.assertIn("would move", result.stdout)
        self.assertEqual(target.read_bytes(), contents)
        self.assertFalse((self.home / ".zshrc.local").exists())
        self.assertFalse((self.home / ".local").exists())

    def test_git_bare_key_append_is_refused(self):
        target = self.home / ".gitconfig"
        contents = self.bases[".gitconfig"] + b"    path = ~/another-config\n"
        target.write_bytes(contents)
        self.run_sweep(target, status=1)
        self.assertEqual(target.read_bytes(), contents)
        self.assertFalse((self.home / ".gitconfig.local").exists())

    def test_invalid_existing_git_local_is_not_overwritten(self):
        target = self.home / ".gitconfig"
        contents = self.bases[".gitconfig"] + b"[credential]\n    helper = test\n"
        target.write_bytes(contents)
        local = self.home / ".gitconfig.local"
        local.write_bytes(b"not valid config\n")
        self.run_sweep(target, status=1)
        self.assertEqual(target.read_bytes(), contents)
        self.assertEqual(local.read_bytes(), b"not valid config\n")

    def test_symlinks_are_refused(self):
        for name in (".zshrc", ".zshrc.local"):
            with self.subTest(name=name):
                target = self.home / ".zshrc"
                target.unlink()
                target.write_bytes(self.bases[".zshrc"] + b"export TOOL=1\n")
                referent = self.home / "referent"
                referent.write_bytes(b"do not touch\n")
                link = self.home / name
                link.unlink(missing_ok=True)
                link.symlink_to(referent)
                self.run_sweep(target, status=1)
                self.assertEqual(referent.read_bytes(), b"do not touch\n")
                self.assertTrue(link.is_symlink())

    def test_missing_and_unchanged_files_need_no_backups(self):
        (self.home / ".zshenv").unlink()
        self.run_sweep()
        self.assertFalse((self.home / ".zshenv").exists())
        self.assertFalse((self.home / ".local").exists())

    def test_incomplete_baseline_line_is_not_split(self):
        (self.source / "dot_zshrc.tmpl").write_bytes(b"# managed")
        target = self.home / ".zshrc"
        target.write_bytes(b"# managed appended to same line\n")
        self.run_sweep(target, status=1)
        self.assertEqual(target.read_bytes(), b"# managed appended to same line\n")
        self.assertFalse((self.home / ".zshrc.local").exists())

    def test_truncation_is_not_treated_as_an_append(self):
        target = self.home / ".zshrc"
        target.write_bytes(b"# man")
        self.run_sweep(target, status=1)
        self.assertEqual(target.read_bytes(), b"# man")
        self.assertFalse((self.home / ".zshrc.local").exists())

    def test_unrelated_target_is_rejected_before_any_writes(self):
        target = self.home / ".zshrc"
        contents = self.bases[".zshrc"] + b"export TOOL=1\n"
        target.write_bytes(contents)
        self.run_sweep(target, self.home / ".other", status=1)
        self.assertEqual(target.read_bytes(), contents)
        self.assertFalse((self.home / ".zshrc.local").exists())


if __name__ == "__main__":
    unittest.main()
