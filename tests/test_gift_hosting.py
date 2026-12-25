from pathlib import Path
import json
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import gift_hosting
import gift_package
import qr

SECRET = 'Wq3vY7nR0aLk2Pz9XcT5bJ1m'
URL = 'https://christmas-keepsake.web.app/' + SECRET + '/'
DRIVE = 'https://drive.google.com/uc?export=download&amp;id=1AbCdEfGhIjKlMnOpQrStUvWxYz012345'


class GiftHostingTest(unittest.TestCase):
    def test_the_original_rule_still_refuses_the_word_christmas_in_the_address(self):
        # Kept as Eren asked ("preserve the original reveal-safe URL validation"). christmas-keepsake.web.app
        # names "christmas", so the final address is refused until Eren decides otherwise.
        with self.assertRaisesRegex(SystemExit, 'must not name'):
            gift_hosting.secret_of(URL)

    def test_the_address_is_the_site_with_one_secret_part(self):
        words = gift_package.TELLING
        gift_package.TELLING = tuple(word for word in words if word != 'christmas')  # the structure alone
        try:
            self.assertEqual(gift_hosting.secret_of(URL), SECRET)
            for url in ['https://example.com/' + SECRET + '/', 'https://christmas-keepsake.firebaseapp.com/' + SECRET + '/',
                        'https://christmas-keepsake.web.app/', 'https://christmas-keepsake.web.app/a/' + SECRET + '/',
                        'https://christmas-keepsake.web.app/moonburrow' + SECRET + '/', 'https://moonburrow-9f7a3.web.app/' + SECRET + '/']:
                with self.assertRaises(SystemExit, msg=url):
                    gift_hosting.secret_of(url)
        finally:
            gift_package.TELLING = words

    def test_the_template_hides_the_site_and_never_uploads_an_apk(self):
        config = json.loads((gift_hosting.HOSTING / 'firebase.json').read_text(encoding='utf-8'))['hosting']
        everything = {h['key']: h['value'] for rule in config['headers'] if rule['source'] == '**' for h in rule['headers']}
        self.assertIn('noindex', everything['X-Robots-Tag'])
        self.assertEqual(everything['Referrer-Policy'], 'no-referrer')
        self.assertIn('**/*.apk', config['ignore'])
        self.assertEqual(set(config), {'public', 'ignore', 'cleanUrls', 'trailingSlash', 'headers'})  # hosting only: no functions, rewrites to services, or SDK
        self.assertEqual(json.loads((gift_hosting.HOSTING / '.firebaserc').read_text(encoding='utf-8')), {'projects': {'default': 'christmas-keepsake'}})
        self.assertIn('Disallow: /', (gift_hosting.HOSTING / 'robots.txt').read_text(encoding='utf-8'))

    def page(self, root, extra=None, link=DRIVE):
        page = root / 'page'
        page.mkdir(parents=True)
        sha = 'ab' * 32
        (page / 'Moonburrow-1.0.0.apk.sha256').write_text(sha + '  Moonburrow-1.0.0.apk\n', encoding='utf-8')
        (page / 'index.html').write_text('<a class="get" href="%s" rel="noopener noreferrer">Download</a><code>%s</code>' % (link, sha), encoding='utf-8')
        (root / 'card').mkdir()
        (root / 'card/qr.svg').write_text(qr.svg(URL), encoding='utf-8')
        if extra:
            (page / extra).write_text('x', encoding='utf-8')
        return page

    def test_only_a_clean_final_page_linking_drive_is_accepted(self):
        with tempfile.TemporaryDirectory() as folder:
            page = self.page(Path(folder) / 'ok')
            self.assertEqual(gift_hosting.check_page(page, URL), (DRIVE.replace('&amp;', '&'), 'ab' * 32))
            with self.assertRaises(SystemExit):
                gift_hosting.check_page(page, 'https://christmas-keepsake.web.app/' + 'Z' * 30 + '/')  # the card is for another address
            for extra in ['Moonburrow-1.0.0.apk', 'checks.log', 'release.keystore', '.env', 'notes.md', 'password.dpapi', 'run.py']:
                with self.assertRaises(SystemExit, msg=extra):
                    gift_hosting.check_page(self.page(Path(folder) / extra.replace('.', '_'), extra), URL)
            for link in ['Moonburrow-1.0.0.apk', 'https://example.com/x.apk']:
                with self.assertRaises(SystemExit, msg=link):
                    gift_hosting.check_page(self.page(Path(folder) / ('l' + str(len(link))), link=link), URL)


if __name__ == '__main__':
    unittest.main()
