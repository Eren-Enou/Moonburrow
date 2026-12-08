"""Original AI-assisted, editable SVG Keeper portrait pilot.

No external images, Picrew parts, private artwork or photographic inputs.
This coordinated pilot establishes geometry, not final release art approval.
Reproduce from repository root using Python standard library.
"""
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/keepers/pilot-v1'
INK = '#32273d'
PARTS = []


def path(d, fill='none', stroke=INK, width=3.5, extra=''):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'


def svg(name, body):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT/(name+'.svg')).write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="640" viewBox="0 0 512 640">'
        '<defs><linearGradient id="shade" x1="0" y1="0" x2=".6" y2="1">'
        '<stop stop-color="#fff"/><stop offset=".48" stop-color="#f0edf2"/><stop offset="1" stop-color="#b9b3c4"/></linearGradient>'
        '<radialGradient id="skin"><stop stop-color="#fff"/><stop offset="1" stop-color="#d3cbd6"/></radialGradient>'
        '</defs>'+body+'</svg>\n', encoding='utf-8')
    return 'res://assets/keepers/pilot-v1/'+name+'.svg'


def pair(name, shape, strokes='', gradient='shade'):
    return [svg(name+'_color', path(shape, f'url(#{gradient})', 'none')),
            svg(name+'_ink', path(shape)+strokes)]


def layer(art, order, channel='', pattern=False):
    return dict(art=art, order=order, channel=channel, hair_pattern=pattern)


def part(id_, name, slot, layers, starter=True, entitlement=''):
    PARTS.append(dict(id=id_, name=name, slot=slot, layers=layers, starter=starter, frame_version=1,
                      entitlement=entitlement, compatible_bases=['keeper_bust_v1'], excludes=[]))


def colored_part(id_, name, slot, shape, strokes, order, channel, pattern=False):
    fill, ink = pair(id_, shape, strokes)
    part(id_, name, slot, [layer(fill, order, channel, pattern), layer(ink, order+1)])


def rgba(hex_):
    return [int(hex_[i:i+2], 16)/255 for i in [0, 2, 4]]+[1.0]


def generate():
    PARTS.clear()
    body = 'M219 383 L219 443 Q208 457 181 463 Q122 475 97 523 L70 640 H442 L415 523 Q390 475 331 463 Q304 457 293 443 L293 383 Z'
    body_fill, body_ink = pair('body', body, path('M220 428 Q256 445 292 428', stroke='#8e798f', width=2), 'skin')
    face = 'M168 193 C150 225 154 314 177 351 Q214 400 256 413 Q298 400 335 351 C358 314 362 225 344 193 C314 138 198 138 168 193 Z'
    head_fill, head_ink = pair('head', face, '', 'skin')
    blush = svg('face_blush', '<ellipse cx="195" cy="324" rx="22" ry="8" fill="#c98396" opacity=".16"/><ellipse cx="317" cy="324" rx="22" ry="8" fill="#c98396" opacity=".16"/>')
    bases = [dict(id='keeper_bust_v1', name='Keeper portrait', frame_version=1, canvas=[512, 640],
                  anchors=dict(frame=[0, 0], crown=[256, 136], eye_left=[211, 278], eye_right=[301, 278], nose=[256, 319], cheek_left=[195, 324], cheek_right=[317, 324],
                               mouth=[256, 359], ear_left=[162, 306], ear_right=[350, 306], neck=[256, 442], shoulders=[256, 510]),
                  layers=[layer(body_fill, 20, 'skin'), layer(body_ink, 21), layer(head_fill, 50, 'skin'), layer(head_ink, 51), layer(blush, 59)])]

    # Hair frame: each independently selectable section shares the same pose.
    hair = [
        ('rear_waves', 'Long waves', 'rear_hair',
         'M157 181 C122 226 139 286 116 343 C91 402 143 442 112 502 Q88 550 113 618 Q153 641 183 594 Q165 530 199 477 L313 477 Q347 530 329 594 Q359 641 399 618 Q424 550 400 502 C369 442 421 402 396 343 C373 286 390 226 355 181 C330 99 183 99 157 181 Z',
         'M154 264 C133 350 174 366 146 437 S165 540 137 589 M358 264 C379 350 338 366 366 437 S347 540 375 589 M173 394 Q158 432 175 460 M339 394 Q354 432 337 460', 10),
        ('rear_bob', 'Soft bob', 'rear_hair',
         'M158 177 Q118 223 129 312 L122 403 Q155 447 205 418 L307 418 Q357 447 390 403 L383 312 Q394 223 354 177 Q256 93 158 177 Z',
         'M148 263 L148 386 Q166 408 184 406 M364 263 L364 386 Q346 408 328 406 M161 292 L163 380 M351 292 L349 380', 10),
        ('rear_crop', 'Cropped silhouette', 'rear_hair',
         'M158 202 L142 180 157 170 150 151 175 151 Q192 99 245 106 Q306 87 343 139 L366 143 358 166 375 183 356 211 350 338 330 360 182 360 162 338 Z',
         'M167 164 Q183 136 212 132 M307 124 Q330 137 340 158', 10),
        ('rear_curls', 'Cloud curls', 'rear_hair',
         'M144 189 Q108 167 132 135 Q126 105 166 103 Q183 70 215 90 Q247 62 278 87 Q315 70 335 102 Q375 98 379 135 Q409 156 382 188 Q411 215 388 245 Q413 275 391 305 Q420 338 393 367 Q412 408 378 425 Q397 464 359 475 L153 475 Q115 464 134 425 Q100 408 119 367 Q92 338 121 305 Q99 275 124 245 Q101 215 144 189 Z',
         'M148 148 q-15 -21 10 -23 M186 113 q5 -22 28 -8 M249 108 q12 -20 30 0 M320 121 q18 -16 30 6 M360 166 q23 1 13 21 M137 278 q24 -17 23 7 M371 278 q-24 -17 -23 7 M143 376 q-22 6 -9 25 M369 376 q22 6 9 25 M165 423 q-17 22 7 24 M347 423 q17 22 -7 24', 10),
        ('front_parted', 'Curtain locks', 'front_hair',
         'M156 201 Q171 117 257 126 Q341 117 356 201 Q367 266 347 365 L325 407 332 302 Q343 226 307 197 Q271 182 257 153 Q241 183 205 197 Q169 226 180 302 L187 407 165 365 Q145 266 156 201 Z',
         'M247 151 Q211 169 187 209 M265 151 Q301 169 325 209 M171 268 L174 351 M341 268 L338 351', 100),
        ('front_swept', 'Side swept', 'front_hair',
         'M153 204 Q164 121 251 120 Q341 115 358 191 L349 255 Q335 209 299 184 Q261 228 179 235 L183 356 163 339 Q143 272 153 204 Z',
         'M167 208 Q237 207 284 163 M190 193 Q243 178 273 144 M309 157 Q333 171 342 195', 100),
        ('front_short', 'Tousled fringe frame', 'front_hair',
         'M151 201 Q149 155 180 139 Q202 104 235 118 Q278 93 317 128 Q353 134 364 183 L350 225 335 199 309 209 292 182 266 209 248 181 219 207 203 184 178 221 165 208 163 267 151 251 Z',
         'M175 179 l20 -21 M224 155 l18 -17 M272 145 l19 -8 M314 160 l14 15', 100),
        ('fringe_blunt', 'Blunt fringe', 'fringe',
         'M177 177 Q256 129 335 177 L337 233 305 229 287 239 260 230 244 240 217 229 178 235 Z',
         'M196 182 L195 219 M222 174 L222 218 M249 170 L250 222 M278 175 L278 222 M310 184 L315 219', 110),
        ('fringe_wisps', 'Face-framing wisps', 'fringe',
         'M197 163 Q183 216 188 253 Q207 229 215 175 L244 163 Q242 191 257 213 Q259 178 273 162 L300 176 Q309 227 327 248 Q332 207 315 163 Q256 132 197 163 Z',
         'M202 179 L196 224 M305 183 L319 223', 110),
        ('fringe_curl', 'Little curl', 'fringe',
         'M188 161 Q219 129 254 145 Q285 133 313 165 Q277 157 272 185 Q267 209 246 207 Q227 205 236 185 Q241 176 249 181 Q236 155 208 177 Z',
         'M249 181 Q259 191 248 195', 110),
    ]
    for id_, name, slot, shape, strands, order in hair:
        strokes = path(strands, stroke='#51415e', width=2.4, extra='opacity=".7"')
        colored_part(id_, name, slot, shape, strokes, order, 'hair_primary', True)

    # Ears use their own anatomical frame, independent of animal bases.
    human_ears = 'M166 272 Q139 258 145 295 Q145 324 167 328 L174 310 Z M346 272 Q373 258 367 295 Q367 324 345 328 L338 310 Z'
    elf_ears = 'M170 275 L105 235 Q112 298 165 329 L177 308 Z M342 275 L407 235 Q400 298 347 329 L335 308 Z'
    for id_, name, shape in [('ears_human', 'Round ears', human_ears), ('ears_elf', 'Woodland ears', elf_ears)]:
        colored_part(id_, name, 'ears', shape, path('M157 284 Q148 290 161 307 M355 284 Q364 290 351 307', stroke='#967e94', width=2), 40, 'skin')

    # Eye whites/ink are never recolored; each iris is an independent channel.
    for id_, name, style in [('eyes_soft', 'Soft gaze', 0), ('eyes_almond', 'Almond gaze', 1), ('eyes_round', 'Wide-eyed', 2), ('eyes_dreamy', 'Dreamy gaze', 3)]:
        whites, details = '', ''
        iris_layers = []
        for side, x in [('left', 211), ('right', 301)]:
            if style == 0: d = f'M{x-25} 279 Q{x} 255 {x+25} 279 Q{x} 299 {x-25} 279 Z'
            elif style == 1: d = f'M{x-28} 283 Q{x} 253 {x+25} 272 Q{x+24} 298 {x-28} 283 Z'
            elif style == 2: d = f'M{x-24} 278 C{x-23} 247 {x+23} 247 {x+24} 278 C{x+23} 309 {x-23} 309 {x-24} 278 Z'
            else: d = f'M{x-27} 273 Q{x} 265 {x+27} 273 Q{x+13} 299 {x-14} 291 Z'
            mirror = f'transform="translate({x*2} 0) scale(-1 1)"' if side == 'left' else ''
            whites += path(d, '#fff5e5', INK, 3, mirror)
            iris = svg(id_+'_'+side, f'<ellipse cx="{x}" cy="{281 if style == 3 else 278}" rx="10" ry="{8 if style == 3 else 12}" fill="url(#shade)"/>')
            iris_layers.append(layer(iris, 71, 'eye_'+side))
            details += f'<ellipse cx="{x}" cy="280" rx="4" ry="8" fill="{INK}"/><circle cx="{x-3}" cy="272" r="3.5" fill="#fffaf0"/>'
            details += path(f'M{x-26} 276 Q{x-2} {255 if style != 3 else 265} {x+25} 273', width=4, extra=mirror)
            if style in [0, 2]: details += path(f'M{x+20} 270 l8 -6', width=3, extra=mirror)
        part(id_, name, 'eyes', [layer(svg(id_+'_whites', whites), 70)]+iris_layers+[layer(svg(id_+'_details', details), 72)])

    for id_, name, d in [('brows_soft', 'Gentle brows', 'M187 247 Q209 237 231 245 M281 245 Q303 237 325 247'),
                          ('brows_bold', 'Straight brows', 'M186 243 L231 241 M281 241 L326 243'),
                          ('brows_playful', 'Quizzical brows', 'M186 243 Q209 228 232 240 M281 250 Q303 245 326 252')]:
        art = svg(id_, path(d, stroke='#a59aa9', width=6 if id_ == 'brows_bold' else 4))
        part(id_, name, 'brows', [layer(art, 75, 'hair_primary')])
    for id_, name, d in [('nose_soft', 'Soft nose', 'M254 308 L250 326 Q256 332 263 326'),
                          ('nose_angular', 'Angular nose', 'M258 304 L248 328 264 327')]:
        part(id_, name, 'nose', [layer(svg(id_, path(d, stroke='#785d77', width=2.5)), 80)])
    for id_, name, shape, detail in [
        ('mouth_smile', 'Little smile', 'M237 354 Q256 370 275 354 Q256 381 237 354 Z', path('M244 355 Q256 362 268 355', stroke='#fff1e6', width=3)),
        ('mouth_calm', 'Quiet', 'M244 359 Q256 363 268 359', ''),
        ('mouth_smirk', 'Wry smile', 'M235 360 Q258 370 277 349', ''),
        ('mouth_fangs', 'Playful fangs', 'M234 352 Q256 370 278 352 Q256 388 234 352 Z', '<path d="M240 355 l4 10 5 -8 M263 357 l5 8 4 -10" fill="#fff3df"/>')]:
        layers = []
        if id_ in ['mouth_smile', 'mouth_fangs']:
            layers.append(layer(svg(id_+'_color', path(shape, 'url(#shade)', 'none')), 84, 'lip'))
        layers.append(layer(svg(id_, path(shape, 'none', '#7b536f', 2.5)), 85))
        if detail: layers.append(layer(svg(id_+'_detail', detail), 86))
        part(id_, name, 'mouth', layers)
    freckles = ''.join(f'<circle cx="{x}" cy="{y}" r="1.8" fill="#885c6b" opacity=".65"/>' for x,y in [(186,316),(196,311),(205,319),(214,314),(298,314),(307,319),(316,311),(326,316)])
    part('freckles', 'Scattered freckles', 'markings', [layer(svg('freckles', freckles), 88)])
    markings = path('M184 315 l4 8 8 4 -8 4 -4 8 -4 -8 -8 -4 8 -4 Z M328 315 l4 8 8 4 -8 4 -4 8 -4 -8 -8 -4 8 -4 Z', '#d9c191', '#796080', 1.5)
    part('star_marks', 'Starlit cheeks', 'markings', [layer(svg('star_marks', markings), 88)])

    # Four distinct shoulder-up silhouettes, independently recolorable fabric.
    outfits = [
        ('midnight_lace', 'Midnight lace', 'M219 446 L256 474 293 446 326 463 Q390 477 412 524 L442 640 H70 L100 524 Q122 477 186 463 Z',
         path('M219 446 L199 476 231 492 256 474 281 492 313 476 293 446', '#564058', '#d0b5bd', 2)+
         ''.join(path(f'M{x} 504 l14 14 -14 14 -14 -14 Z', stroke='#b79aac', width=1.5) for x in range(145, 376, 38))+
         path('M256 491 L256 640 M114 535 L144 640 M398 535 L368 640', stroke='#b49bab', width=2)+
         ''.join(f'<circle cx="256" cy="{y}" r="3" fill="#d8c29a"/>' for y in range(513, 630, 26))),
        ('hearth_sweater', 'Hearth sweater', 'M207 439 Q256 464 305 439 L335 463 Q393 468 422 520 L448 640 H64 L90 520 Q119 468 177 463 Z',
         path('M207 439 Q256 484 305 439 L310 462 Q256 500 202 462 Z', '#d3bbc5', '#534052', 3)+
         ''.join(path(f'M{110+i*22} 524 q-10 20 0 40 t0 40 t0 36', stroke='#e3d6dc', width=2, extra='opacity=".65"') for i in range(14))),
        ('mosswild_collar', 'Mosswild collar', 'M213 441 Q256 465 299 441 L330 465 Q385 476 416 522 L442 640 H70 L96 522 Q127 476 182 465 Z',
         path('M214 447 Q193 462 178 496 Q221 494 248 464 M298 447 Q319 462 334 496 Q291 494 264 464', '#9caa80', '#425149', 3)+
         path('M195 482 l28 -22 M317 482 l-28 -22 M256 478 L256 640', stroke='#d0bf91', width=2)+
         '<circle cx="256" cy="486" r="7" fill="#e2c595" stroke="#51424b" stroke-width="2"/>'+path('M121 535 q22 -18 39 8 M391 535 q-22 -18 -39 8', stroke='#b5c18f', width=3)),
        ('celestial_drape', 'Celestial drape', 'M214 443 Q256 471 298 443 L344 467 Q391 483 418 524 L450 640 H62 L94 524 Q121 483 168 467 Z',
         path('M214 443 L240 500 190 640 M298 443 L272 500 322 640', stroke='#d8bd87', width=3)+
         path('M210 515 l6 13 14 2 -10 10 3 14 -13 -7 -13 7 3 -14 -10 -10 14 -2 Z M345 562 l4 9 10 1 -7 7 2 10 -9 -5 -9 5 2 -10 -7 -7 10 -1 Z', '#d8bd87', 'none')+
         path('M149 586 q24 -30 42 0 q-22 27 -42 0 M363 508 q-24 -30 -42 0 q22 27 42 0', stroke='#9c89bc', width=2))]
    for id_, name, shape, details in outfits:
        fill, outline = pair(id_, shape)
        part(id_, name, 'clothing', [layer(fill, 30, 'cloth_primary'), layer(outline, 31), layer(svg(id_+'_details', details), 32)])

    cat_ears = path('M154 174 Q130 127 135 83 Q177 106 203 151 Z M309 151 Q335 106 377 83 Q382 127 358 174 Z', '#8c7897', INK, 4)+path('M151 112 l27 30 -22 9 Z M361 112 l-27 30 22 9 Z', '#d5a9bc', 'none')
    horns = path('M168 180 Q135 157 153 108 Q147 151 183 155 Z M344 180 Q377 157 359 108 Q365 151 329 155 Z', '#dfcfad', INK, 3)+path('M161 151 l14 5 M351 151 l-14 5', stroke='#9e8796', width=2)
    part('cat_ears', 'Mooncat ears', 'head_feature', [layer(svg('cat_ears', cat_ears), 120)])
    part('little_horns', 'Crescent horns', 'head_feature', [layer(svg('little_horns', horns), 120)])
    glasses = '<g fill="none" stroke="#d8bc8c" stroke-width="4"><ellipse cx="211" cy="278" rx="33" ry="29"/><ellipse cx="301" cy="278" rx="33" ry="29"/>'+path('M244 276 Q256 269 268 276 M178 270 l-23 -7 M334 270 l23 -7', stroke='#d8bc8c', width=4)+'</g>'
    part('round_glasses', 'Round glasses', 'glasses', [layer(svg('round_glasses', glasses), 140)])
    star = path('M320 181 l6 13 15 2 -11 10 3 15 -13 -7 -13 7 3 -15 -11 -10 15 -2 Z', '#e0c596', '#695271', 2)
    part('evening_clip', 'Evening star clip', 'hair_clip', [layer(svg('evening_clip', star), 130)])
    earrings = '<g fill="none" stroke="#dbbd89" stroke-width="3"><ellipse cx="159" cy="330" rx="9" ry="14"/><ellipse cx="353" cy="330" rx="9" ry="14"/></g>'
    part('hoop_earrings', 'Little hoops', 'earrings', [layer(svg('hoop_earrings', earrings), 145)])
    choker = path('M220 431 Q256 445 292 431 L292 441 Q256 455 220 441 Z', '#443349', '#b8a3b6', 2)+path('M251 440 l5 -4 5 4 -5 6 Z', '#d8bf90', 'none')
    part('velvet_choker', 'Velvet choker', 'choker', [layer(svg('velvet_choker', choker), 146)])
    piercing = '<path d="M251 330 C245 344 267 344 261 330" fill="none" stroke="#e0c9b2" stroke-width="2.8"/>'
    part('crescent_piercing', 'Crescent piercing', 'piercing', [layer(svg('crescent_piercing', piercing), 142)])
    pendant = path('M214 447 Q256 480 298 447', stroke='#dec698', width=2.5)+path('M261 475 A12 12 0 1 0 267 493 A11 11 0 0 1 261 475', '#e1c78e', '#806484', 1.5)
    part('keeper_keepsake', 'Crescent keepsake', 'necklace', [layer(svg('keeper_keepsake', pendant), 150)], False, 'moon_pendant')

    # Backgrounds deliberately differ without requiring a second room system.
    for id_, name, bg, accents in [
        ('back_midnight', 'Midnight window', '#30283f', '#c9af83'),
        ('back_moss', 'Woodland dusk', '#384a49', '#b4c69d'),
        ('back_prism', 'Prismatic daydream', '#685575', '#e5b3cb')]:
        drawing = f'<rect width="512" height="640" rx="34" fill="{bg}"/>'
        drawing += f'<rect x="18" y="18" width="476" height="604" rx="24" fill="none" stroke="{accents}" stroke-width="2" opacity=".6"/>'
        if id_ == 'back_midnight':
            drawing += path('M53 550 V195 Q52 66 256 40 Q460 66 459 195 V550', stroke=accents, width=1.5)
            drawing += ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{accents}" opacity=".65"/>' for x,y,r in [(70,83,2),(433,96,3),(88,218,2),(424,366,2),(72,426,3),(403,70,2)])
        elif id_ == 'back_moss':
            for x, sign in [(43, 1), (469, -1)]:
                drawing += path(f'M{x} 600 Q{x+sign*50} 430 {x} 265', stroke=accents, width=2)
                for y in range(300, 560, 44):
                    drawing += path(f'M{x+sign*12} {y+15} q{sign*46} -30 {sign*24} -43 q{-sign*33} 13 {-sign*24} 43 Z', accents, 'none', extra='opacity=".4"')
        else:
            for x,y,r,color in [(82,112,43,'#b5c7ce'),(435,194,34,'#d7b484'),(80,390,51,'#b5b1db'),(427,486,57,'#a6c6bd')]:
                drawing += f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}" opacity=".3"/>'
            drawing += path('M47 158 Q256 35 465 158 M43 178 Q256 55 469 178', stroke=accents, width=1.5)
        part(id_, name, 'background', [layer(svg(id_, drawing), 0)])

    palettes = {name: rgba(color) for name,color in {
        'ink':'42384f', 'ivory':'eaddc6', 'rose':'ce91ac', 'teal':'68b3b6', 'lilac':'ac91c8', 'copper':'cc8d61',
        'cobalt':'668dc5', 'moss':'92ab80', 'cream_skin':'e9bdad', 'tan_skin':'bc8876', 'deep_skin':'80574f',
        'violet_skin':'bf9dc7', 'blue_skin':'99b9ce', 'amber':'bb8b49', 'forest':'5a8e7a', 'lip':'bd8294',
        'blond':'dcc08c', 'plum':'755b87', 'chocolate':'705750', 'snow':'e7e0e5'}.items()}
    slots = {s: dict(required=s in ['background','clothing','eyes','brows','nose','mouth','ears']) for s in dict.fromkeys(p['slot'] for p in PARTS)}
    anchors_by_slot = {'background':['frame'], 'rear_hair':['crown'], 'front_hair':['crown'], 'fringe':['crown'],
                       'ears':['ear_left','ear_right'], 'eyes':['eye_left','eye_right'], 'brows':['eye_left','eye_right'],
                       'nose':['nose'], 'mouth':['mouth'], 'markings':['cheek_left','cheek_right'], 'clothing':['shoulders'],
                       'head_feature':['crown'], 'glasses':['eye_left','eye_right'], 'hair_clip':['crown'],
                       'earrings':['ear_left','ear_right'], 'choker':['neck'], 'piercing':['nose'], 'necklace':['neck']}
    for component in PARTS: component['requires_anchors'] = anchors_by_slot[component['slot']]
    default = dict(version=1, base='keeper_bust_v1', hair_pattern='split',
                   parts=dict(background='back_midnight', rear_hair='rear_waves', front_hair='front_parted', fringe='fringe_wisps',
                              clothing='midnight_lace', ears='ears_human', eyes='eyes_soft', brows='brows_soft', nose='nose_soft', mouth='mouth_smile'),
                   colors={k:palettes[v] for k,v in dict(skin='cream_skin',hair_primary='ink',hair_secondary='rose',eye_left='amber',eye_right='amber',cloth_primary='ink',lip='lip').items()})
    looks = []
    presets = [
        ('Midnight ink', dict(rear_hair='rear_waves', front_hair='front_parted', fringe='fringe_blunt', clothing='midnight_lace', eyes='eyes_almond', mouth='mouth_smirk', glasses='round_glasses', choker='velvet_choker', piercing='crescent_piercing'), dict(hair_primary='ink',hair_secondary='rose',cloth_primary='ink'), 'split'),
        ('Woodland spell', dict(rear_hair='rear_bob',front_hair='front_swept',fringe='', clothing='mosswild_collar',ears='ears_elf',eyes='eyes_round',markings='freckles',hair_clip='evening_clip'), dict(hair_primary='copper',hair_secondary='blond',skin='tan_skin',cloth_primary='moss',eye_left='forest',eye_right='amber'), 'streaks'),
        ('Hearth daydream', dict(rear_hair='rear_curls',front_hair='front_short',fringe='fringe_curl',clothing='hearth_sweater',eyes='eyes_soft',brows='brows_bold',mouth='mouth_calm',nose='nose_angular',earrings='hoop_earrings',background='back_prism'), dict(skin='deep_skin',hair_primary='chocolate',hair_secondary='copper',cloth_primary='rose',eye_left='forest',eye_right='forest'), 'gradient'),
        ('Astral afterglow', dict(rear_hair='rear_crop',front_hair='front_short',fringe='',clothing='celestial_drape',ears='ears_elf',head_feature='little_horns',eyes='eyes_dreamy',mouth='mouth_fangs',markings='star_marks',necklace='keeper_keepsake'), dict(skin='blue_skin',hair_primary='teal',hair_secondary='lilac',cloth_primary='plum',eye_left='cobalt',eye_right='rose'), 'split'),
        ('Soft mooncat', dict(rear_hair='rear_bob',front_hair='front_parted',fringe='fringe_wisps',clothing='hearth_sweater',head_feature='cat_ears',mouth='mouth_smile',earrings='hoop_earrings',background='back_prism'), dict(skin='violet_skin',hair_primary='snow',hair_secondary='lilac',cloth_primary='teal',eye_left='rose',eye_right='cobalt'), 'gradient'),
        ('Forest midnight', dict(rear_hair='rear_crop',front_hair='front_swept',fringe='',clothing='mosswild_collar',eyes='eyes_almond',brows='brows_bold',mouth='mouth_smirk',nose='nose_angular',piercing='crescent_piercing',background='back_moss'), dict(skin='tan_skin',hair_primary='ink',hair_secondary='teal',cloth_primary='ink',eye_left='amber',eye_right='amber'), 'streaks')]
    for name, choices, colors, pattern in presets:
        look = json.loads(json.dumps(default))
        for slot,id_ in choices.items():
            if id_: look['parts'][slot] = id_
            else: look['parts'].pop(slot, None)
        for channel,color in colors.items(): look['colors'][channel] = palettes[color]
        look['hair_pattern'] = pattern
        looks.append(dict(name=name, appearance=look))
    data = dict(version=1, provenance='keeper-vector-pilot-v1', bases=bases, parts=PARTS, slots=slots,
                palettes=palettes, hair_patterns=['solid','split','streaks','gradient'], default_appearance=default, review_looks=looks)
    (ROOT/'content/keeper_portraits.json').write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')
    # No saved IDs use these old, empty drawing contributions. Keep useful
    # source layers, not transparent full-frame textures without artwork.
    for name in ['mouth_calm_detail.svg', 'mouth_smirk_detail.svg']:
        for suffix in ['', '.import']:
            obsolete = OUT/(name+suffix)
            obsolete.resolve().relative_to(OUT.resolve())
            if obsolete.exists(): obsolete.unlink()
    for imported in OUT.glob('*.svg.import'):
        text = imported.read_text(encoding='utf-8')
        if 'process/size_limit=0' in text:
            imported.write_text(text.replace('process/size_limit=0', 'process/size_limit=512'), encoding='utf-8')


if __name__ == '__main__': generate()
