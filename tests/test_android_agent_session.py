"""Host-only ownership regressions. All lock files here are isolated test files."""
from pathlib import Path
import json
import os
import subprocess
import sys
import tempfile
import threading
import time
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'tools'))
import agent_session as session
import android_device_qa as device_qa

(session.ROOT/'.tools').mkdir(exist_ok=True)


class AgentSessionTests(unittest.TestCase):
    def owner(self):
        return {'agent':'codex', 'workspace':str(session.ROOT), 'session_id':'test-capability'}

    def test_real_os_lock_excludes_another_process(self):
        with tempfile.TemporaryDirectory(dir=session.ROOT/'.tools', prefix='session-test-') as temp:
            folder=Path(temp).resolve();self.assertTrue(folder.is_relative_to(session.ROOT/'.tools'))
            lock=folder/'exclusive.lock'
            code="import sys;sys.path.insert(0,sys.argv[1]);from agent_session import FileLease;lease=FileLease(sys.argv[2]).acquire();lease.close()"
            with session.FileLease(lock):
                child=subprocess.run([sys.executable,'-c',code,str(session.ROOT/'tools'),str(lock)],capture_output=True,text=True)
                self.assertNotEqual(child.returncode,0)
                self.assertIn('LockBusy',child.stderr)
            child=subprocess.run([sys.executable,'-c',code,str(session.ROOT/'tools'),str(lock)],capture_output=True,text=True)
            self.assertEqual(child.returncode,0,child.stderr)

    def test_stale_metadata_is_not_an_active_owner(self):
        with tempfile.TemporaryDirectory(dir=session.ROOT/'.tools', prefix='session-test-') as temp:
            folder=Path(temp).resolve();self.assertTrue(folder.is_relative_to(session.ROOT/'.tools'))
            (folder/'exclusive.lock').write_bytes(b'0')
            (folder/'owner.json').write_text(json.dumps(self.owner()),encoding='utf-8')
            with patch.object(session,'SESSION_DIR',folder):
                self.assertFalse(session.status()['held'])
                with self.assertRaisesRegex(RuntimeError,'No exclusive session'):
                    session.owned('codex')

    def test_holder_release_request_and_stale_capability_lifecycle(self):
        with tempfile.TemporaryDirectory(dir=session.ROOT/'.tools', prefix='session-test-') as temp:
            folder=Path(temp).resolve();self.assertTrue(folder.is_relative_to(session.ROOT/'.tools'))
            stop=threading.Event()
            with patch.object(session,'SESSION_DIR',folder), patch.object(session,'DEVICE_DIR',folder/'device'), patch.object(session,'check_checkout',return_value='fixture'):
                worker=threading.Thread(target=session.hold,args=('codex',stop),daemon=True)
                worker.start()
                try:
                    owner={}
                    for _ in range(100):
                        result=session.status();owner=result['owner']
                        if result['held'] and owner.get('session_id'):break
                        time.sleep(.01)
                    self.assertTrue(result['held'])
                    with patch.dict(os.environ,{'MOONBURROW_AGENT':'codex','MOONBURROW_AGENT_SESSION':owner['session_id']}):
                        self.assertEqual(session.assert_active()['agent'],'codex')
                        session.write_record('release-request.json',{'agent':'codex','session_id':owner['session_id']})
                        worker.join(3)
                        self.assertFalse(worker.is_alive())
                        self.assertFalse(session.status()['held'])
                        with self.assertRaisesRegex(RuntimeError,'No exclusive session'):session.assert_active()
                finally:
                    stop.set();worker.join(3)
                    self.assertFalse(worker.is_alive(),'test holder must release before temporary-directory cleanup')

    def test_active_owner_and_capability_are_required(self):
        with patch.object(session,'status',return_value={'held':True,'owner':self.owner()}), patch.object(session,'check_checkout'):
            with patch.dict(os.environ,{'MOONBURROW_AGENT':'codex','MOONBURROW_AGENT_SESSION':'test-capability'}):
                self.assertEqual(session.assert_active()['agent'],'codex')
            with patch.dict(os.environ,{'MOONBURROW_AGENT':'codex','MOONBURROW_AGENT_SESSION':'stale'}):
                with self.assertRaisesRegex(RuntimeError,'capability'):session.assert_active()

    def test_other_agent_and_checkout_are_refused(self):
        with patch.object(session,'status',return_value={'held':True,'owner':self.owner()}):
            with self.assertRaisesRegex(RuntimeError,'No exclusive session'):session.owned('claude')
        owner=self.owner();owner['workspace']=str(session.ROOT/'.tools/other-checkout')
        with patch.object(session,'status',return_value={'held':True,'owner':owner}):
            with self.assertRaisesRegex(RuntimeError,'another checkout'):session.owned('codex')

    def test_releasing_owner_is_not_authority(self):
        owner=dict(self.owner(),released_utc='fixture')
        with patch.object(session,'status',return_value={'held':True,'owner':owner}):
            with self.assertRaisesRegex(RuntimeError,'releasing'):session.owned('codex')

    def test_missing_agent_cannot_reach_adb(self):
        with patch.dict(os.environ,{},clear=True), patch.object(device_qa.subprocess,'run',side_effect=AssertionError('ADB contacted')):
            with self.assertRaisesRegex(RuntimeError,'agent_session.py run'):device_qa.host('devices')

    def test_direct_pid_path_also_checks_ownership(self):
        device=object.__new__(device_qa.Device)
        device.serial='fixture';device.package=device_qa.PACKAGE
        with patch.dict(os.environ,{},clear=True), patch.object(device_qa.subprocess,'run',side_effect=AssertionError('ADB contacted')):
            with self.assertRaisesRegex(RuntimeError,'agent_session.py run'):device.pid()

    def test_current_main_is_not_a_resume_branch(self):
        with patch.object(session,'branch',return_value='main'):
            with self.assertRaisesRegex(RuntimeError,'not the active development branch'):session.check_checkout()

    def test_checkout_repair_lease_does_not_authorize_main_builds(self):
        with tempfile.TemporaryDirectory(dir=session.ROOT/'.tools', prefix='session-test-') as temp:
            folder=Path(temp).resolve();self.assertTrue(folder.is_relative_to(session.ROOT/'.tools'))
            stop=threading.Event()
            with patch.object(session,'SESSION_DIR',folder), patch.object(session,'DEVICE_DIR',folder/'device'), patch.object(session,'branch',return_value='main') as current:
                worker=threading.Thread(target=session.hold,args=('codex',stop,True),daemon=True)
                worker.start()
                try:
                    owner={}
                    for _ in range(100):
                        result=session.status();owner=result['owner']
                        if result['held'] and owner.get('session_id'):break
                        time.sleep(.01)
                    self.assertTrue(owner.get('checkout_only_at_acquisition'))
                    with patch.dict(os.environ,{'MOONBURROW_AGENT':'codex','MOONBURROW_AGENT_SESSION':owner['session_id']}):
                        with self.assertRaisesRegex(RuntimeError,'not the active development branch'):session.assert_active()
                        self.assertEqual(session.assert_active(validate_checkout=False)['agent'],'codex','releasing ownership must remain possible on a recovery checkout')
                        current.return_value='feat/keepers-atelier'
                        self.assertEqual(session.assert_active()['agent'],'codex')
                finally:
                    stop.set();worker.join(3)
                    self.assertFalse(worker.is_alive())

    def wait_owner(self, folder):
        for _ in range(200):
            result=session.lease_status(folder)
            if result['held'] and result['owner'].get('session_id'):return result['owner']
            time.sleep(.01)
        self.fail('hold did not start')

    def test_parallel_worktrees_share_one_device_lease(self):
        with tempfile.TemporaryDirectory(dir=session.ROOT/'.tools', prefix='session-test-') as temp:
            folder=Path(temp).resolve();device=folder/'device'
            stops=[threading.Event(),threading.Event()];workers=[]
            try:
                with patch.object(session,'DEVICE_DIR',device), patch.object(session,'check_checkout',return_value='fixture'):
                    # Two worktrees hold their own workspace leases at the same time.
                    with patch.object(session,'SESSION_DIR',folder/'app'):
                        workers.append(threading.Thread(target=session.hold,args=('claude',stops[0],False,True),daemon=True));workers[0].start()
                        app=self.wait_owner(folder/'app')
                    with patch.object(session,'SESSION_DIR',folder/'art'):
                        workers.append(threading.Thread(target=session.hold,args=('codex',stops[1]),daemon=True));workers[1].start()
                        art=self.wait_owner(folder/'art')
                        self.assertFalse(art['device'])
                        # The art session cannot reach ADB; the device lease is the app session's.
                        with patch.dict(os.environ,{'MOONBURROW_AGENT':'codex','MOONBURROW_AGENT_SESSION':art['session_id']}):
                            self.assertEqual(session.assert_active()['agent'],'codex')
                            with self.assertRaisesRegex(RuntimeError,'device lease'):session.assert_active(device=True)
                        # A second device holder is refused while the first holds it.
                        with patch.object(session,'SESSION_DIR',folder/'third'):
                            with self.assertRaisesRegex(session.LockBusy,'device lease'):session.hold('manual',threading.Event(),False,True)
                    with patch.object(session,'SESSION_DIR',folder/'app'):
                        with patch.dict(os.environ,{'MOONBURROW_AGENT':'claude','MOONBURROW_AGENT_SESSION':app['session_id']}):
                            self.assertEqual(session.assert_active(device=True)['agent'],'claude')
                    self.assertTrue(session.device_status()['held'])
                    stops[0].set();workers[0].join(3)
                    self.assertFalse(session.device_status()['held'],'device lease ends with its holder')
            finally:
                for stop in stops: stop.set()
                for worker in workers: worker.join(3)

    def test_lease_files_live_in_shared_git_directory(self):
        common=subprocess.check_output(['git','rev-parse','--path-format=absolute','--git-common-dir'],cwd=session.ROOT,text=True).strip()
        self.assertTrue(session.SESSION_DIR.is_relative_to(Path(common)),'MSIX apps share the git directory, not LOCALAPPDATA')
        self.assertTrue(session.DEVICE_DIR.is_relative_to(Path(common)))
        self.assertNotEqual(session.workspace_key(Path('C:/a/moonburrow')),session.workspace_key(Path('C:/a/Moonburrow-Art')))


if __name__=='__main__':unittest.main()
