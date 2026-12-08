"""Host-only redaction/failure-log regression; never opens signing material/ADB."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


@unittest.skipUnless(os.name == 'nt', 'Windows PowerShell signing wrapper')
class SigningLogTests(unittest.TestCase):
    def exercise(self, exit_code):
        # Extract only the native-program helper AST, not the private-store CLI.
        source = Path(__file__).resolve().parents[1]/'tools/release_signing.ps1'
        def quote(value): return "'"+str(value).replace("'", "''")+"'"
        temp_root = Path(tempfile.gettempdir()).resolve()
        with tempfile.TemporaryDirectory(prefix='moonburrow-signing-log-test-') as folder:
            root = Path(folder).resolve()
            self.assertTrue(root.is_relative_to(temp_root) and root.name.startswith('moonburrow-signing-log-test-'))
            native = root/'fake_native.py'
            native.write_text("import sys\nprint('synthetic-password-value synthetic-backup-value')\nsys.exit(%d)\n" % exit_code, encoding='utf-8')
            log = root/'redacted.log'
            harness = root/'check.ps1'
            harness.write_text('''$ErrorActionPreference='Stop'
$moonPassword='synthetic-password-value'
$moonBackupText='synthetic-backup-value'
$ast=[Management.Automation.Language.Parser]::ParseFile(SOURCE,[ref]$null,[ref]$null)
$fn=$ast.Find({param($node) $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Invoke-PrivateProgram'},$true)
Invoke-Expression $fn.Extent.Text
try {Invoke-PrivateProgram PYTHON @(NATIVE) LOG; exit 0}
catch {Write-Output $_.Exception.Message; exit 7}
'''.replace('SOURCE', quote(source)).replace('PYTHON', quote(sys.executable)).replace('NATIVE', quote(native)).replace('LOG', quote(log)), encoding='utf-8')
            result = subprocess.run(['powershell','-NoProfile','-File',str(harness)],capture_output=True,text=True)
            self.assertTrue(log.exists(), result.stdout+result.stderr)
            saved = log.read_text(encoding='utf-8')
            for secret in ['synthetic-password-value','synthetic-backup-value']:
                self.assertNotIn(secret,saved)
                self.assertNotIn(secret,result.stdout+result.stderr)
            self.assertEqual(saved.count('[redacted]'),2)
            self.assertEqual(result.returncode,0 if exit_code == 0 else 7)
            if exit_code:
                self.assertIn('redacted log:',result.stdout)
                self.assertNotIn('[redacted]',result.stdout)  # Concise failure, not a dump of the tool stream.

    def test_failed_native_output_is_preserved_redacted_before_throw(self):
        self.exercise(9)

    def test_successful_native_output_is_redacted_in_log_and_return(self):
        self.exercise(0)
