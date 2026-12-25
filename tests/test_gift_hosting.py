from pathlib import Path
import json
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import gift_hosting
import qr

SECRET = 'Wq3vY7nR0aLk2Pz9XcT5bJ1m'
URL = 'https://moonburrow-9f7a3.web.app/' + SECRET + '/'


class GiftHostingTest(unittest.TestCase):
    def test_the_address_is_the_approved_site_with_one_secret_part(self):
        self.assertEqual(gift_hosting.secret_of(URL), SECRET)
        for url in ['https://example.com/' + SECRET + '/', 'https://moonburrow-9f7a3.firebaseapp.com/' + SECRET + '/',
                    'https://moonburrow-9f7a3.web.app/', 'https://moonburrow-9f7a3.web.app/a/' + SECRET + '/',
                    'https://moonburrow-9f7a3.web.app/moonburrow' + SECRET + '/']:
            with self.assertRaises(SystemExit, msg=url):
                gift_hosting.secret_of(url)

    def test_the_template_hides_the_site_and_serves_the_apk_as_a_download(self):
        config = json.loads((gift_hosting.HOSTING / 'firebase.json').read_text(encoding='utf-8'))['hosting']
        everything = {h['key']: h['value'] for rule in config['headers'] if rule['source'] == '**' for h in rule['headers']}
        self.assertIn('noindex', everything['X-Robots-Tag'])
        self.assertEqual(everything['Referrer-Policy'], 'no-referrer')
        apk = {h['key']: h['value'] for rule in config['headers'] if rule['source'] == '**/*.apk' for h in rule['headers']}
        self.assertEqual(apk['Content-Type'], 'application/vnd.android.package-archive')
        self.assertEqual(apk['Content-Disposition'], 'attachment')
        self.assertEqual(set(config), {'public', 'ignore', 'cleanUrls', 'trailingSlash', 'headers'})  # hosting only: no functions, rewrites to services, or SDK
        self.assertEqual(json.loads((gift_hosting.HOSTING / '.firebaserc').read_text(encoding='utf-8')), {'projects': {'default': 'moonburrow-9f7a3'}})
        self.assertIn('Disallow: /', (gift_hosting.HOSTING / 'robots.txt').read_text(encoding='utf-8'))

    def page(self, root, extra=None):
        page = root / 'page'
        page.mkdir(parents=True)
        apk = b'final apk bytes'
        (page / 'Moonburrow-1.0.0.apk').write_bytes(apk)
        (page / 'Moonburrow-1.0.0.apk.sha256').write_text(__import__('hashlib').sha256(apk).hexdigest() + '  Moonburrow-1.0.0.apk\n', encoding='utf-8')
        (page / 'index.html').write_text('<a href="Moonburrow-1.0.0.apk" download>', encoding='utf-8')
        (root / 'card').mkdir()
        (root / 'card/qr.svg').write_text(qr.svg(URL), encoding='utf-8')
        if extra:
            (page / extra).write_text('x', encoding='utf-8')
        return page

    def test_only_a_clean_final_page_is_accepted(self):
        with tempfile.TemporaryDirectory() as folder:
            page = self.page(Path(folder) / 'ok')
            gift_hosting.check_page(page, URL)
            with self.assertRaises(SystemExit):
                gift_hosting.check_page(page, 'https://moonburrow-9f7a3.web.app/' + 'Z' * 30 + '/')  # the card is for another address
            for extra in ['checks.log', 'release.keystore', '.env', 'notes.md', 'password.dpapi', 'run.py']:
                with self.assertRaises(SystemExit, msg=extra):
                    gift_hosting.check_page(self.page(Path(folder) / extra.replace('.', '_'), extra), URL)
            (page / 'Moonburrow-1.0.0.apk').write_bytes(b'changed')
            with self.assertRaises(SystemExit):
                gift_hosting.check_page(page, URL)


if __name__ == '__main__':
    unittest.main()
