"""Host-only: the QR code, and what may go into the gift. No network, no ADB."""
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'tools'))
import gift_package
import qr

ADDRESS = 'https://example.com/Wq3vY7nR0aLk2Pz9XcT5bJ1m/'


def read(grid):
    """A reader written from the standard, not from the writer: finds the
    version by size, the mask from the format bits, walks the modules, undoes
    the interleaving and checks every block's syndromes."""
    size = len(grid)
    version = (size-17)//4
    word = 0
    for row, column in [(8, 0), (8, 1), (8, 2), (8, 3), (8, 4), (8, 5), (8, 7), (8, 8), (7, 8), (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (0, 8)]:
        word = word << 1 | grid[row][column]
    word ^= 0b101010000010010
    assert word >> 13 == 0, 'level M'
    mask = word >> 10 & 7

    def function(r, c):
        if (r < 9 and c < 9) or (r < 9 and c >= size-8) or (r >= size-8 and c < 9) or r == 6 or c == 6:
            return True
        return version > 1 and size-9 <= r <= size-5 and size-9 <= c <= size-5

    flip = [lambda i, j: (i+j) % 2, lambda i, j: i % 2, lambda i, j: j % 3, lambda i, j: (i+j) % 3, lambda i, j: (i//2+j//3) % 2,
            lambda i, j: (i*j) % 2+(i*j) % 3, lambda i, j: ((i*j) % 2+(i*j) % 3) % 2, lambda i, j: ((i+j) % 2+(i*j) % 3) % 2][mask]
    bits = []
    for pair, right in enumerate([c for c in range(size-1, 6, -2)]+[5, 3, 1]):
        rows = range(size-1, -1, -1) if pair % 2 == 0 else range(size)
        for r in rows:
            for c in (right, right-1):
                if not function(r, c):
                    bits.append(int(grid[r][c]) ^ (flip(r, c) == 0))
    words = [int(''.join(map(str, bits[i:i+8])), 2) for i in range(0, len(bits)//8*8, 8)]
    count, data, ec = {1: (1, 16, 10), 2: (1, 28, 16), 3: (1, 44, 26), 4: (2, 32, 18), 5: (2, 43, 24), 6: (4, 27, 16)}[version]
    blocks = [[words[i*count+b] for i in range(data)]+[words[data*count+i*count+b] for i in range(ec)] for b in range(count)]

    def times(a, b):
        total = 0
        while b:
            if b & 1:
                total ^= a
            a = a << 1 ^ (0x11d if a & 128 else 0)
            b >>= 1
        return total
    for block in blocks:
        root = 1
        for _ in range(ec):
            value = 0
            for item in block:
                value = times(value, root) ^ item
            assert value == 0, 'a block does not check'
            root = times(root, 2)
    stream = ''.join(format(item, '08b') for block in blocks for item in block[:data])
    assert stream[:4] == '0100'
    length = int(stream[4:12], 2)
    return bytes(int(stream[12+8*i:20+8*i], 2) for i in range(length)).decode()


class GiftTests(unittest.TestCase):
    def test_published_values(self):
        # The worked example every QR tutorial uses: "HELLO WORLD", 1-M.
        data = [32, 91, 11, 120, 209, 114, 220, 77, 67, 64, 236, 17, 236, 17, 236, 17]
        self.assertEqual(qr.correction(data, 10), [196, 35, 39, 119, 235, 215, 231, 226, 93, 23])
        self.assertEqual(format(qr.format_bits(0), '015b'), '101010000010010')
        self.assertEqual(format(qr.format_bits(5), '015b'), '100000011001110')

    def test_every_length_reads_back(self):
        for length in range(1, 107):
            text = ('https://example.com/'+'moon-burrow/'*9)[:length]
            self.assertEqual(read(qr.matrix(text)), text)
        with self.assertRaises(ValueError):
            qr.matrix('x'*107)

    def test_only_the_game_itself_is_a_gift(self):
        good = {'signer': gift_package.SIGNER, 'debuggable': False, 'permissions': ['android.permission.VIBRATE'], 'package': gift_package.PACKAGE}
        self.assertEqual(gift_package.problems(good, False), [])
        for change in [{'signer': 'other'}, {'debuggable': True}, {'permissions': ['android.permission.INTERNET', 'android.permission.VIBRATE']}, {'package': gift_package.PACKAGE+'.playtest'}]:
            self.assertEqual(len(gift_package.problems({**good, **change}, False)), 1)
        self.assertEqual(gift_package.problems({**good, 'package': gift_package.PACKAGE+'.playtest'}, True), [])

    def facts(self, folder):
        apk = Path(folder)/'game.apk'
        apk.write_bytes(b'not really')
        return apk, {'version': '1.0.0', 'code': 100, 'package': gift_package.PACKAGE, 'signer': gift_package.SIGNER, 'size': 67_000_000,
                     'sha': __import__('hashlib').sha256(b'not really').hexdigest()}

    def test_the_folder(self):
        with tempfile.TemporaryDirectory() as folder:
            apk, facts = self.facts(folder)
            out = Path(folder)/'gift'
            painted = {slot: gift_package.ROOT/'tools/gift/placeholder'/(slot+'.svg') for slot in gift_package.ART}
            real_art = gift_package.art
            gift_package.art = lambda: (painted, [])  # as if every painting had arrived
            try:
                with self.assertRaises(SystemExit):  # a final address must be unlisted
                    gift_package.build(apk, 'https://example.com/a', Path(folder)/'listed', False, facts)
                name = gift_package.build(apk, ADDRESS, out, False, facts)
            finally:
                gift_package.art = real_art
            page = (out/'page/index.html').read_text(encoding='utf-8')
            self.assertIn('href="%s" download>' % name, page)
            self.assertNotIn('Download anyway', page)
            self.assertIn(facts['sha'], page)
            self.assertIn('noindex', page)
            self.assertNotRegex(page, r'\{[A-Z_]+(-[a-z-]+)?\}')
            self.assertNotIn('DRAFT', page)
            self.assertNotIn('class="draft"', page)
            self.assertIn(facts['sha'], (out/'page'/(name+'.sha256')).read_text())
            for slot in gift_package.ART:
                self.assertTrue((out/('card' if slot == 'card-front' else 'page')/('art-'+slot+'.svg')).exists(), slot)
            card = (out/'card/card.html').read_text(encoding='utf-8')
            for text in [page, (out/'archive/ABOUT.txt').read_text(), card]:
                self.assertNotIn('Users', text)
            # The card in the parcel keeps the secret; the island card stays as an alternative.
            self.assertNotIn('Moonburrow', card)
            self.assertNotIn('island', card)
            self.assertFalse((out/'card/island.png').exists() or (out/'card/logo.png').exists())
            self.assertIn('For Daelyn', card)
            self.assertIn('Moonburrow', (out/'card-moonburrow/card.html').read_text(encoding='utf-8'))
            self.assertTrue((out/'card/qr.svg').exists() and (out/'card-moonburrow/qr.svg').exists())
            with self.assertRaises(SystemExit):
                gift_package.build(apk, 'https://example.com/a', out, False, facts)
            with self.assertRaises(SystemExit):
                gift_package.build(apk, 'http://example.com/a', Path(folder)/'other', False, facts)

    def test_the_apk_can_live_on_google_drive(self):
        drive = 'https://drive.google.com/uc?export=download&id=1AbCdEfGhIjKlMnOpQrStUvWxYz012345'
        with tempfile.TemporaryDirectory() as folder:
            apk, facts = self.facts(folder)
            painted = {slot: gift_package.ROOT/'tools/gift/placeholder'/(slot+'.svg') for slot in gift_package.ART}
            real_art = gift_package.art
            gift_package.art = lambda: (painted, [])
            try:
                for wrong in ['https://example.com/game.apk', 'http://drive.google.com/x', 'https://drive.google.com.example.com/x']:
                    with self.assertRaises(SystemExit, msg=wrong):  # the final gift links only Google Drive, over https
                        gift_package.build(apk, ADDRESS, Path(folder)/('no'+str(len(wrong))), False, facts, wrong)
                out = Path(folder)/'gift'
                name = gift_package.build(apk, ADDRESS, out, False, facts, drive)
                gift_package.build(apk, ADDRESS, Path(folder)/'draft', True, facts, 'https://example.invalid/placeholder')  # a draft may rehearse with a placeholder
            finally:
                gift_package.art = real_art
            page = (out/'page/index.html').read_text(encoding='utf-8')
            self.assertIn('<a class="get" href="https://drive.google.com/uc?export=download&amp;id=1AbCdEfGhIjKlMnOpQrStUvWxYz012345" rel="noopener noreferrer">', page)
            self.assertNotIn('href="%s"' % name, page)
            self.assertIn('Google Drive may say that this file is too large to scan for viruses. If you see that message, select <em>Download anyway</em> to continue downloading Moonburrow.', page)  # Eren's wording
            self.assertIn('version 1.0.0', page)                        # version, size and checksum are still shown
            self.assertIn('67 MB', page)
            self.assertIn(facts['sha'], page)
            self.assertIn('never uninstall it first', page)             # updates still go over the top
            self.assertFalse(list((out/'page').glob('*.apk')))          # nothing to refuse on the host
            self.assertIn(facts['sha'], (out/'page'/(name+'.sha256')).read_text())
            self.assertTrue((out/'archive'/name).exists())              # the file to upload to Drive
            self.assertIn(drive, (out/'archive/ABOUT.txt').read_text())
            self.assertNotRegex(page, r'\{[A-Z_]+(-[a-z-]+)?\}')
            self.assertNotIn('drive.google', page.split('<div class="reveal"')[0])   # nothing before the reveal points anywhere
            plain = (Path(folder)/'draft/page/index.html').read_text(encoding='utf-8')
            self.assertNotIn('Download anyway', plain)

    def test_stand_in_art_is_only_for_a_draft(self):
        pictures, stand_ins = gift_package.art()
        self.assertEqual(set(pictures), set(gift_package.ART))
        with tempfile.TemporaryDirectory() as folder:
            apk, facts = self.facts(folder)
            if stand_ins:
                with self.assertRaises(SystemExit):
                    gift_package.build(apk, 'https://example.com/a', Path(folder)/'final', False, facts)
                self.assertFalse((Path(folder)/'final').exists())
            gift_package.build(apk, 'https://example.com/a', Path(folder)/'draft', True, facts)
            page = (Path(folder)/'draft/page/index.html').read_text(encoding='utf-8')
            self.assertIn('class="draft"', page)

    def test_the_letter_is_word_for_word(self):
        import html as markup, re
        approved = (gift_package.ROOT/'tools/gift/letter.txt').read_text(encoding='utf-8')
        with tempfile.TemporaryDirectory() as folder:
            apk, facts = self.facts(folder)
            gift_package.build(apk, 'https://example.com/a', Path(folder)/'g', True, facts)
            page = (Path(folder)/'g/page/index.html').read_text(encoding='utf-8')
        article = page.split('<article class="paper">')[1].split('</article>')[0]
        shown = [markup.unescape(re.sub(r'<[^>]+>', '', part)) for part in re.findall(r'<p[^>]*>(.*?)</p>', article, re.S)]
        # Word for word; only the apostrophes are typeset (Eren, December 23). The source keeps its own.
        self.assertEqual('\n\n'.join(shown), approved.strip('\n').replace("'", '\u2019'))
        self.assertIn("'", approved)
        self.assertNotIn("'", '\n'.join(shown))
        self.assertEqual(len(shown), 10)
        # The envelope comes first and names nothing; the game is named only in the reveal.
        self.assertIn('<title>For Daelyn</title>', page)
        self.assertNotIn('Moonburrow', page.split('<div class="reveal"')[0].split('</style>')[1])
        self.assertLess(page.index('data-stage="envelope"'), page.index('data-stage="letter"'))
        self.assertLess(page.index('A little place of your own.</p>'), page.index('data-stage="moonburrow"'))
        self.assertIn('Download Moonburrow', page)
        self.assertIn('href="#letter">Read the letter again', page)
        self.assertIn('prefers-reduced-motion', page)
        # Everything it needs is beside it: nothing is fetched from anywhere else.
        for address in re.findall(r'(?:src|href)=["\']?([^"\' >]+)', page) + re.findall(r'url\(([^)]+)\)', page):
            self.assertNotRegex(address, r'^(https?:)?//', address)
        self.assertNotIn('<audio', page)

    def test_a_final_address_is_unlisted(self):
        self.assertIsNone(gift_package.address_problem(ADDRESS))
        for url in ['https://example.com/a', 'https://example.com/moonburrow/'+'x'*30, 'https://example.com/for-daelyn/', 'https://eren.example.com/'+'x'*30,
                    'https://example.com/'+'x'*23+'/']:
            self.assertIsNotNone(gift_package.address_problem(url), url)

    def test_only_the_approved_host_may_say_christmas(self):
        secret = 'Wq3vY7nR0aLk2Pz9XcT5bJ1m'
        self.assertIsNone(gift_package.address_problem('https://christmas-keepsake.web.app/' + secret + '/'))
        for url in ['https://christmas-keepsake.web.app/christmas-' + secret + '/',   # the path keeps every rule
                    'https://christmas-keepsake.web.app/' + secret + '-daelyn/',
                    'https://christmas-keepsake.web.app/' + 'x'*23 + '/',
                    'https://christmas-keepsake.web.app/',
                    'https://christmas-keepsake.firebaseapp.com/' + secret + '/',     # only the exact host
                    'https://christmas-keepsake2.web.app/' + secret + '/',
                    'https://x.christmas-keepsake.web.app/' + secret + '/',
                    'https://christmas-keepsake.web.app.example.com/' + secret + '/',
                    'https://christmas.example.com/' + secret + '/',
                    'https://moonburrow-9f7a3.web.app/' + secret + '/']:
            self.assertIsNotNone(gift_package.address_problem(url), url)

    def test_the_handwriting_falls_back_to_the_font(self):
        path, shown = gift_package.hand('hand-unused-slot', 'For Daelyn')
        self.assertIsNone(path)
        self.assertEqual(shown, 'For Daelyn')

    def test_a_changed_letter_is_refused(self):
        real = gift_package.LETTER_SHA
        gift_package.LETTER_SHA = '0'*64
        try:
            with self.assertRaises(SystemExit):
                gift_package.letter()
        finally:
            gift_package.LETTER_SHA = real


if __name__ == '__main__':
    unittest.main()
